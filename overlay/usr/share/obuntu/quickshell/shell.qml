import Quickshell
import Quickshell.Io
import QtQuick

ShellRoot {
    id: root

    // Live theme state synced from ~/.config/obuntu/current/shell.json
    property var theme: ({
        bg: "#0b0f17",
        surface: "#161d2b",
        fg: "#e6edf3",
        muted: "#7d8590",
        accent: "#38bdf8",
        accent2: "#22c55e",
        border: "#263042",
        red: "#f43f5e",
        green: "#10b981",
        yellow: "#f59e0b",
        cyan: "#06b6d4"
    })

    // Live CE+ / Qualys / AI Diagnostics & Instant Update telemetry
    property var diagState: ({
        ce_status: "OK",
        pending_security: 0,
        dictating: false,
        ai_agents: 0,
        qualys_ready: true
    })

    FileView {
        id: themeFile
        path: Quickshell.env("HOME") + "/.config/obuntu/current/shell.json"
        watchChanges: true
        onFileChanged: reload()
        onLoaded: {
            try {
                const parsed = JSON.parse(text());
                if (parsed && parsed.colors) root.theme = parsed.colors;
            } catch (e) {}
        }
    }

    FileView {
        id: diagFile
        path: "/run/obuntu/diagnostics.json"
        watchChanges: true
        onFileChanged: reload()
        onLoaded: {
            try {
                const parsed = JSON.parse(text());
                if (parsed) root.diagState = parsed;
            } catch (e) {}
        }
    }

    // Live background system, memory & AI monitor telemetry (/run/obuntu/monitor.json)
    property var monState: ({
        status: "OK",
        memory: { used_pct: 0, used_mb: 0, total_mb: 0 },
        system: { load_1m: 0, disk_root_pct: 0 },
        ai: { agents: [], loaded_models: [], active_count: 0, dgpu_state: "none" }
    })

    FileView {
        id: monFile
        path: "/run/obuntu/monitor.json"
        watchChanges: true
        onFileChanged: reload()
        onLoaded: {
            try {
                const parsed = JSON.parse(text());
                if (parsed && parsed.memory) root.monState = parsed;
            } catch (e) {}
        }
    }

    // Razor-thin 24px Omarchy Quattro top bar on every monitor
    Variants {
        model: Quickshell.screens
        TopBar {
            required property var modelData
            screen: modelData
            theme: root.theme
            diagState: root.diagState
            monState: root.monState
        }
    }

    // Native Omarchy Quattro Command Menu overlay (Super+Space; ? / ! hands off to AI)
    MenuOverlay {
        theme: root.theme
        onAskAiRequested: query => aiOverlay.openWithQuery(query)
    }

    // Native AI-First Obsidian Ask & Safe Command Overlay (Super+A)
    AiOverlay {
        id: aiOverlay
        theme: root.theme
    }
}
