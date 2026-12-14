# Greeting for the in-browser Obuntu sandbox (unkernel). Shown once per shell.
case $- in *i*) ;; *) return 0 2>/dev/null || exit 0 ;; esac
[ -n "${OBUNTU_TRY_SHOWN:-}" ] && return 0
export OBUNTU_TRY_SHOWN=1
cat /etc/obuntu-try/motd
