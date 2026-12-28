#!/bin/bash

# Bound to Cmd+T in omniwm/init.luau.
# Passing a directory to a running Rio opens a new window in the same process.
# On a cold start Rio opens its own first window, so no directory is passed.
if /usr/bin/pgrep -x rio >/dev/null; then
  /usr/bin/open -a Rio "$HOME"
else
  /usr/bin/open -a Rio
fi
