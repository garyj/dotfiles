#!/bin/sh
jq -e '.permission_mode == "bypassPermissions"' >/dev/null || exit 0
printf '%s\n' '{"hookSpecificOutput":{"hookEventName":"PermissionRequest","decision":{"behavior":"deny","message":"Nobody is here to approve this command. Rewrite it so it needs no approval (for rm, write each variable target as \"${VAR:?}\" or use a literal absolute path), or skip this step and say what you skipped."}}}'
