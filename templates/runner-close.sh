# on-exit: close — run the command once; the window closes when it exits.
printf '\e]0;%s\a' "$TITLE"
eval "$RUN_COMMAND"
