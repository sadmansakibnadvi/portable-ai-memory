#!/usr/bin/env bash
#
# portable-ai-memory setup
#
# Scaffolds a personal memory repo and wires Claude Code to it.
# Everything it does is local. It creates nothing on GitHub and pushes nothing.
#
#   ./setup.sh                 # sets up ~/ai-memory
#   ./setup.sh ~/my-memory     # sets up somewhere else
#
set -euo pipefail

SRC="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DEST="${1:-$HOME/ai-memory}"
DEST="${DEST/#\~/$HOME}"

ok()   { printf '  \033[32m✓\033[0m %s\n' "$1"; }
skip() { printf '  \033[33m-\033[0m %s\n' "$1"; }
err()  { printf '  \033[31m✗\033[0m %s\n' "$1"; }

echo
echo "portable-ai-memory setup"
echo "  target: $DEST"
echo

# ---------------------------------------------------------------- memory store
if [ -e "$DEST" ] && [ -n "$(ls -A "$DEST" 2>/dev/null)" ]; then
  if [ -d "$DEST/core" ]; then
    skip "$DEST already set up, leaving its contents alone"
  else
    err "$DEST exists and is not empty, and does not look like a memory repo."
    err "Refusing to write into it. Pass a different path."
    exit 1
  fi
else
  mkdir -p "$DEST"
  cp -R "$SRC/template/." "$DEST/"
  ok "memory structure created"
fi

mkdir -p "$DEST/bin"
cp "$SRC/bin/memory-pull.sh" "$SRC/bin/memory-commit.sh" "$DEST/bin/"
chmod +x "$DEST/bin/"*.sh
ok "sync scripts installed (they live in the repo, so they travel with it)"

if [ ! -d "$DEST/.git" ]; then
  git -C "$DEST" init -q -b main 2>/dev/null || git -C "$DEST" init -q
  git -C "$DEST" add -A
  git -C "$DEST" commit -q -m "Initial memory store" || true
  ok "git repository initialised"
else
  skip "already a git repository"
fi

# --------------------------------------------------------------- claude code
echo
if ! command -v jq >/dev/null 2>&1; then
  err "jq not found, so Claude Code was not configured automatically."
  err "Install jq and re-run, or follow the manual steps in the README."
  PROFILES=""
else
  # newline separated, not an array: macOS still ships bash 3.2, where an empty
  # array under `set -u` is an unbound variable error
  PROFILES=""
  for d in "${CLAUDE_CONFIG_DIR:-}" "$HOME/.claude" "$HOME"/.claude-*; do
    [ -n "$d" ] && [ -d "$d" ] || continue
    printf '%s\n' "$PROFILES" | grep -qxF "$d" && continue
    PROFILES="${PROFILES}${d}"$'\n'
  done
fi

if [ -z "$(printf '%s' "$PROFILES" | tr -d '[:space:]')" ]; then
  skip "no Claude Code profiles found, skipping"
else
  printf '%s' "$PROFILES" | while IFS= read -r d; do
    [ -n "$d" ] || continue
    f="$d/settings.json"
    name="$(basename "$d")"
    [ -f "$f" ] || echo '{}' > "$f"
    if ! jq -e . "$f" >/dev/null 2>&1; then
      err "$name: settings.json is not valid JSON, skipped"
      continue
    fi
    # already pointing at THIS memory store? then leave it alone
    if jq -e --arg c "$DEST/bin/memory-pull.sh" \
         '[.hooks.SessionStart // [] | .[].hooks[]?.command] | index($c) != null' "$f" >/dev/null 2>&1; then
      skip "$name: already configured for this store"
      continue
    fi
    cp "$f" "$f.bak-$(date +%Y%m%d-%H%M%S)"
    tmp="$(mktemp)"
    jq --arg mem "$DEST" '
      .autoMemoryDirectory = ($mem + "/core")
      | .hooks = ((.hooks // {}) + {
          SessionStart: (((.hooks // {}).SessionStart // []) + [{
            hooks: [{ type: "command",
                      command: ($mem + "/bin/memory-pull.sh"),
                      timeout: 20,
                      statusMessage: "Syncing shared memory..." }]
          }]),
          SessionEnd: (((.hooks // {}).SessionEnd // []) + [{
            hooks: [{ type: "command",
                      command: ($mem + "/bin/memory-commit.sh"),
                      timeout: 20 }]
          }])
        })
    ' "$f" > "$tmp" && mv "$tmp" "$f"
    ok "$name: configured (backup saved next to settings.json)"
  done
fi

# --------------------------------------------------------------------- done
cat <<EOF

Done. Everything above was local. Nothing was created on GitHub.

Still yours to do:

  1. Create a PRIVATE repo on GitHub, then:
       git -C "$DEST" remote add origin <your-repo-url>
       git -C "$DEST" push -u origin main

  2. Fill in $DEST/BOOTSTRAP.md.
     Replace [YOUR NAME] and the House rules section. That file is what
     teaches every other AI tool how to work with you, so it is worth
     twenty minutes.

  3. Connect your chat AI to the repo. See the README for which tools can
     do this and how. Scope the connector to THIS REPO ONLY.

  4. Restart Claude Code so the hooks load.

  5. Delete the example-*.md files in core/ once you have real notes.

Then ask an assistant to remember something, and check it lands in
$DEST/core/.

EOF
