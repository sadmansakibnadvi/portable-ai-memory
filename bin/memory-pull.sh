#!/bin/bash
# SessionStart hook. Pulls the shared memory before the session starts.
# Read only, never pushes, never fails a session (including offline).
#
# Memory location: $AI_MEMORY_DIR, or ~/ai-memory if unset.

R="${AI_MEMORY_DIR:-$HOME/ai-memory}"
[ -d "$R/.git" ] || exit 0

before=$(git -C "$R" rev-parse HEAD 2>/dev/null) || exit 0
git -C "$R" pull --rebase --autostash --quiet 2>/dev/null
after=$(git -C "$R" rev-parse HEAD 2>/dev/null)

msg=""
if [ "$before" != "$after" ]; then
  n=$(git -C "$R" rev-list --count "$before..$after" 2>/dev/null || echo "?")
  msg="Memory: pulled $n new commit(s)."
fi

ctx=""
inbox="$R/inbox.md"
if [ -f "$inbox" ] && [ "$(tail -n +4 "$inbox" | grep -vc '^[[:space:]]*$')" -gt 0 ]; then
  ctx="The shared memory inbox at $inbox has unfiled notes. Read them, file each into core/ or log/ following BOOTSTRAP.md, then empty the inbox. Contents:
$(tail -n +4 "$inbox")"
  msg="${msg}${msg:+ }Inbox has unfiled notes."
fi

[ -z "$msg" ] && [ -z "$ctx" ] && exit 0

if command -v jq >/dev/null 2>&1; then
  jq -n --arg m "$msg" --arg c "$ctx" \
    '{systemMessage: $m} + (if $c == "" then {} else {hookSpecificOutput: {hookEventName: "SessionStart", additionalContext: $c}} end)'
else
  # jq missing: plain text still reaches the session, just without structured context
  echo "$msg"
  [ -n "$ctx" ] && echo "$ctx"
fi
