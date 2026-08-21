#!/bin/bash
# SessionEnd hook. Commits memory changes locally.
#
# IT NEVER PUSHES. That is deliberate. Pushing is the moment your notes
# become visible somewhere other than this machine, so it stays a human
# decision. The hook tells you what is waiting; you decide when it goes.
#
# Memory location: $AI_MEMORY_DIR, or ~/ai-memory if unset.

R="${AI_MEMORY_DIR:-$HOME/ai-memory}"
[ -d "$R/.git" ] || exit 0

if [ -n "$(git -C "$R" status --porcelain 2>/dev/null)" ]; then
  git -C "$R" add -A 2>/dev/null
  git -C "$R" commit -q -m "memory: session update $(date '+%Y-%m-%d %H:%M')" 2>/dev/null
fi

git -C "$R" fetch --quiet origin 2>/dev/null
branch=$(git -C "$R" rev-parse --abbrev-ref HEAD 2>/dev/null || echo main)
ahead=$(git -C "$R" rev-list --count "origin/$branch..HEAD" 2>/dev/null || echo 0)
[ "${ahead:-0}" -eq 0 ] && exit 0

text="Memory: $ahead commit(s) held locally, not pushed. Push when you are ready."
if command -v jq >/dev/null 2>&1; then
  jq -n --arg t "$text" '{systemMessage: $t}'
else
  echo "$text"
fi
