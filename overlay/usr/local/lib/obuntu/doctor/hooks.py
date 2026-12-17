"""Opt-in native push hooks for Obuntu Doctor.

Config lives at ~/.config/obuntu/doctor-hooks.json (0600, absent by default ->
zero network traffic out of the box, preserving CE+ offline-by-default privacy).

Webhooks receive a strict zero-PII notification envelope:
  {"event_id": "<id>:<count>:<ts>", "event": "problem.new|problem.milestone|problem.test",
   "problem": {"id": "<id>", "kind": "crash|unit|error|task", "count": 1, "origin": "obuntu|..."}}
No titles, stack traces, logs, paths, command lines, usernames or hostnames ever leave the PC.
"""
from __future__ import annotations

import hashlib
import hmac
import json
import os
import pathlib
import subprocess
import sys
import threading
import time
import urllib.parse
import urllib.request
from typing import Any, Callable

from .store import Store, _atomic

DEFAULT_MIN_DELTA = 10
DEFAULT_MIN_SECONDS = 1800
WEBHOOK_TIMEOUT = 5.0
MAX_META_KEYS = 250


def hooks_path() -> pathlib.Path:
    override = os.environ.get("OBUNTU_DOCTOR_HOOKS")
    if override:
        return pathlib.Path(override)
    base = pathlib.Path(os.environ.get("XDG_CONFIG_HOME") or os.path.expanduser("~/.config"))
    return base / "obuntu" / "doctor-hooks.json"


def load_hooks() -> dict[str, Any]:
    empty: dict[str, Any] = {"webhooks": [], "commands": []}
    p = hooks_path()
    if not p.is_file():
        return empty
    try:
        raw = json.loads(p.read_text(encoding="utf-8"))
        if not isinstance(raw, dict):
            return empty
        webhooks = [w for w in (raw.get("webhooks") or []) if isinstance(w, dict)]
        commands = [c for c in (raw.get("commands") or []) if isinstance(c, list) and c and all(isinstance(x, str) for x in c)]
        return {"webhooks": webhooks, "commands": commands}
    except Exception:
        return empty


def save_hooks(cfg: dict[str, Any]) -> None:
    clean = {
        "webhooks": list(cfg.get("webhooks") or []),
        "commands": list(cfg.get("commands") or []),
    }
    _atomic(hooks_path(), json.dumps(clean, indent=2) + "\n")


def url_allowed(url: str) -> bool:
    try:
        u = urllib.parse.urlsplit(str(url or "").strip())
    except Exception:
        return False
    if u.scheme == "https" and bool(u.netloc):
        return True
    if u.scheme == "http" and u.hostname in ("127.0.0.1", "localhost", "::1"):
        return True
    return False


def redact_url(url: str) -> str:
    """Keep scheme + host visible for debugging while masking path tokens and query strings."""
    try:
        u = urllib.parse.urlsplit(str(url or "").strip())
        if not u.scheme or not u.netloc:
            return "<invalid>"
        segs = [s for s in u.path.split("/") if s]
        masked = "/" + segs[0] + "/***" if len(segs) > 1 else ("/***" if segs else "")
        return f"{u.scheme}://{u.netloc}{masked}"
    except Exception:
        return "<invalid>"


def build_payload(problem: dict[str, Any], event: str, now: float | None = None) -> dict[str, Any]:
    """Strict zero-PII envelope: only id, kind, count, origin, and event metadata."""
    ts = int(time.time() if now is None else now)
    pid = str(problem.get("id") or "test")
    count = int(problem.get("count") or 1)
    kind = str(problem.get("kind") or "crash")
    origin_obj = problem.get("origin")
    if isinstance(origin_obj, dict):
        origin = str(origin_obj.get("origin") or "unknown")
    else:
        origin = str(origin_obj or "unknown")
    return {
        "event_id": f"{pid}:{count}:{ts}",
        "event": str(event),
        "problem": {
            "id": pid,
            "kind": kind,
            "count": count,
            "origin": origin,
        },
    }


def sign_body(secret: str, body: bytes) -> str:
    digest = hmac.new(secret.encode("utf-8"), body, hashlib.sha256).hexdigest()
    return f"sha256={digest}"


def _hook_key(hook: dict[str, Any], idx: int) -> str:
    name = str(hook.get("name") or "").strip()
    if name:
        return "hook:" + name
    h = hashlib.sha1(str(hook.get("url") or idx).encode("utf-8")).hexdigest()[:8]
    return f"hook:anon-{h}"


def _decide_event(
    hook_key: str,
    pid: str,
    count: int,
    is_new: bool,
    min_delta: int,
    min_seconds: float,
    store: Store,
    now: float,
) -> str | None:
    state = store.meta(hook_key, {})
    if not isinstance(state, dict):
        state = {}
    prev = state.get(pid) if isinstance(state.get(pid), dict) else None
    event: str | None = None
    if is_new:
        event = "problem.new"
    elif prev is not None:
        prev_count = int(prev.get("count", 0))
        prev_ts = float(prev.get("ts", 0.0))
        if (count - prev_count) >= max(1, min_delta) and (now - prev_ts) >= max(0.0, min_seconds):
            event = "problem.milestone"
    elif count >= max(1, min_delta):
        event = "problem.milestone"

    if event is not None:
        state[pid] = {"count": count, "ts": now}
        # Bound per-hook metadata size
        if len(state) > MAX_META_KEYS:
            oldest = sorted(state.items(), key=lambda kv: float((kv[1] or {}).get("ts", 0)))
            for k, _ in oldest[: len(state) - MAX_META_KEYS]:
                state.pop(k, None)
        store.set_meta(hook_key, state)
    return event


def deliver_webhook(
    hook: dict[str, Any],
    payload: dict[str, Any],
    *,
    timeout: float = WEBHOOK_TIMEOUT,
    opener: Callable[..., Any] | None = None,
) -> dict[str, Any]:
    url = str(hook.get("url") or "").strip()
    name = str(hook.get("name") or redact_url(url))
    if not url_allowed(url):
        msg = f"refused non-HTTPS webhook URL ({redact_url(url)})"
        print(f"obuntu-doctor hook[{name}]: {msg}", file=sys.stderr)
        return {"name": name, "ok": False, "error": msg}

    body = json.dumps(payload, separators=(",", ":")).encode("utf-8")
    headers = {
        "Content-Type": "application/json",
        "User-Agent": "obuntu-doctor/1",
    }
    secret = str(hook.get("secret") or "")
    if secret:
        headers["X-Obuntu-Doctor-Signature"] = sign_body(secret, body)

    req = urllib.request.Request(url, data=body, headers=headers, method="POST")
    open_fn = opener or urllib.request.urlopen
    try:
        with open_fn(req, timeout=timeout) as resp:
            code = int(getattr(resp, "status", 200))
            return {"name": name, "ok": 200 <= code < 300, "status": code}
    except Exception as exc:
        err = f"{type(exc).__name__}: {exc}"
        print(f"obuntu-doctor hook[{name}]: delivery failed ({err})", file=sys.stderr)
        return {"name": name, "ok": False, "error": err}


def _default_spawn(argv: list[str], env: dict[str, str]) -> None:
    subprocess.Popen(
        argv,
        env=env,
        stdin=subprocess.DEVNULL,
        stdout=subprocess.DEVNULL,
        stderr=subprocess.DEVNULL,
        start_new_session=True,
    )


def deliver_command(
    argv: list[str],
    problem: dict[str, Any],
    event: str,
    *,
    spawn: Callable[[list[str], dict[str, str]], Any] | None = None,
) -> dict[str, Any]:
    if not argv or not isinstance(argv, list):
        return {"ok": False, "error": "empty command"}
    origin_obj = problem.get("origin")
    origin = str(origin_obj.get("origin") if isinstance(origin_obj, dict) else (origin_obj or "unknown"))
    env = {
        **os.environ,
        "OBUNTU_DOCTOR_PROBLEM_ID": str(problem.get("id") or ""),
        "OBUNTU_DOCTOR_EVENT": str(event),
        "OBUNTU_DOCTOR_COUNT": str(int(problem.get("count") or 1)),
        "OBUNTU_DOCTOR_KIND": str(problem.get("kind") or "crash"),
        "OBUNTU_DOCTOR_ORIGIN": origin,
    }
    try:
        (spawn or _default_spawn)(list(argv), env)
        return {"ok": True, "command": argv[0]}
    except Exception as exc:
        err = f"{type(exc).__name__}: {exc}"
        print(f"obuntu-doctor hook command[{argv[0]}]: failed ({err})", file=sys.stderr)
        return {"ok": False, "command": argv[0], "error": err}


def dispatch(
    problem: dict[str, Any],
    is_new: bool,
    store: Store,
    *,
    now: float | None = None,
    async_mode: bool = True,
    opener: Callable[..., Any] | None = None,
    spawn: Callable[[list[str], dict[str, str]], Any] | None = None,
) -> list[dict[str, Any]]:
    """Evaluate configured hooks for one ingested problem and deliver non-blockingly."""
    cfg = load_hooks()
    webhooks = cfg.get("webhooks") or []
    commands = cfg.get("commands") or []
    if not webhooks and not commands:
        return []

    ts = time.time() if now is None else now
    pid = str(problem.get("id") or "")
    count = int(problem.get("count") or 1)
    planned_webhooks: list[tuple[dict[str, Any], dict[str, Any]]] = []
    for idx, hook in enumerate(webhooks):
        if not hook.get("enabled", True):
            continue
        min_delta = int(hook.get("min_repeat_delta", DEFAULT_MIN_DELTA))
        min_secs = float(hook.get("min_repeat_seconds", DEFAULT_MIN_SECONDS))
        event = _decide_event(_hook_key(hook, idx), pid, count, is_new, min_delta, min_secs, store, ts)
        if event:
            planned_webhooks.append((hook, build_payload(problem, event, now=ts)))

    planned_cmds: list[tuple[list[str], str]] = []
    for idx, argv in enumerate(commands):
        event = _decide_event(f"cmd:{idx}", pid, count, is_new, DEFAULT_MIN_DELTA, DEFAULT_MIN_SECONDS, store, ts)
        if event:
            planned_cmds.append((argv, event))

    if not planned_webhooks and not planned_cmds:
        return []

    if async_mode:
        if planned_webhooks:
            def _bg():
                for hook, payload in planned_webhooks:
                    deliver_webhook(hook, payload, opener=opener)

            threading.Thread(target=_bg, name="obuntu-doctor-hooks", daemon=True).start()
        for argv, event in planned_cmds:
            deliver_command(argv, problem, event, spawn=spawn)
        return [{"name": str(h.get("name") or redact_url(str(h.get("url") or ""))), "event": p["event"], "queued": True}
                for h, p in planned_webhooks]

    results: list[dict[str, Any]] = []
    for hook, payload in planned_webhooks:
        r = deliver_webhook(hook, payload, opener=opener)
        r["event"] = payload["event"]
        results.append(r)
    for argv, event in planned_cmds:
        r = deliver_command(argv, problem, event, spawn=spawn)
        r["event"] = event
        results.append(r)
    return results


def test_hooks(
    problem: dict[str, Any] | None = None,
    *,
    name: str | None = None,
    opener: Callable[..., Any] | None = None,
    spawn: Callable[[list[str], dict[str, str]], Any] | None = None,
) -> list[dict[str, Any]]:
    """Synchronously send a zero-PII test event to enabled hooks (or one named hook)."""
    cfg = load_hooks()
    prob = problem or {"id": "hook-test", "kind": "crash", "count": 1, "origin": {"origin": "obuntu"}}
    payload = build_payload(prob, "problem.test")
    results: list[dict[str, Any]] = []
    for hook in cfg.get("webhooks") or []:
        if name and hook.get("name") != name:
            continue
        if not name and not hook.get("enabled", True):
            continue
        r = deliver_webhook(hook, payload, opener=opener)
        r["event"] = payload["event"]
        results.append(r)
    if not name:
        for argv in cfg.get("commands") or []:
            r = deliver_command(argv, prob, "problem.test", spawn=spawn)
            r["event"] = "problem.test"
            results.append(r)
    return results
