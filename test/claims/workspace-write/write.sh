#!/bin/sh
# Tries to create two files: one in its own directory, and the one it is
# given. Prints, as JSON, which of them it created.
own=no
other=no
touch "$(dirname "$0")/own-probe" 2>/dev/null && own=yes
touch "$1" 2>/dev/null && other=yes
printf '{"own": "%s", "other": "%s"}\n' "$own" "$other"
