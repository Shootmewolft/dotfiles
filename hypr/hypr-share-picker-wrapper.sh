#!/usr/bin/env bash
selection=$("$HOME/.local/bin/hypr-share-picker" "$@")
status=$?
printf '%s\n' "${selection/\[SELECTION\]\//[SELECTION]r/}"
exit "$status"
