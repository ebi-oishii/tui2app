# on-exit: prompt — when the command exits, offer to restart it in place.
while true; do
  printf '\e]0;%s\a' "$TITLE"
  eval "$RUN_COMMAND"
  rc=$?
  # reset terminal state a TUI may have left behind (alt screen, mouse
  # reporting, bracketed paste, hidden cursor)
  stty sane 2>/dev/null || true
  printf '\e[?1049l\e[?1000;1002;1003;1006l\e[?2004l\e[?25h\e[0m'
  print ""
  print -P "%F{yellow}── $APP_NAME exited (code $rc) ──%f"
  if ! read -r "choice?[Enter] restart / [q] quit > "; then
    exit 0
  fi
  case "$choice" in
    q|Q) exit 0 ;;
  esac
done
