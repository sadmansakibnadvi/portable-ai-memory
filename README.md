# portable-ai-memory

**One memory, shared by every AI tool you use. No server, no service, no account.**

If you use more than one AI assistant, you already have this problem. You explain
something to ChatGPT on your phone. Next morning you open Claude Code and it knows
none of it. You paste context across by hand, or you just accept that each tool
knows a different, partial version of you.

The usual fix is a hosted memory service. This is the boring alternative: **markdown
files in a private git repo**, plus a file that teaches any AI how to use them.

Nothing to run. Nothing to subscribe to. Nothing anyone can take away from you.

---

## Why files in git

- **No account owns it.** Cancel a subscription, lose access to a work account,
  switch employers. The memory does not care.
- **No vendor owns it.** Plain markdown a human can read. No format only one tool
  understands.
- **No server owns it.** Nothing to keep running, nothing to be down. A clone works
  on a plane.
- **Git is distributed.** Every clone holds the complete history. Even losing your
  GitHub account does not lose your memory, it is already on your disk.
- **Revocable.** You can hand a tool read access and take it back in one click.
  Once your context lives inside someone else's product, "revoke and verify what
  they kept" is not a thing you can do.

---

## What it looks like

```
your-memory-repo          private, on an account you personally own
├── BOOTSTRAP.md          read me first. teaches any AI how to use this
├── core/                 the stable layer
│   ├── MEMORY.md         the index, one line per note
│   └── *.md              one fact per file
├── log/                  the working layer, one file per day
├── inbox.md              landing pad for unfiled notes
└── bin/                  the sync scripts, so they travel with the memory
```

**`BOOTSTRAP.md` is the important part**, and the easiest to skip. It is a plain
markdown file explaining what the repo is, how it is organised, and the rules each
kind of tool should follow. Point a new assistant at it and it configures itself.
That is what makes this tool-agnostic in practice rather than in theory.

**Two layers, on purpose.** `core/` holds things true for months: how you work, your
preferences, decisions already made. `log/` holds this week: what you were doing,
what is half finished. Mixed together, the daily churn buries the durable stuff
within a month. The test for `core/` is simple: *if you changed jobs tomorrow, would
this still be true?*

---

## Quick start

```bash
git clone https://github.com/YOUR-USERNAME/portable-ai-memory.git
cd portable-ai-memory
./setup.sh                    # or: ./setup.sh ~/somewhere-else
```

That creates the memory store, installs the sync scripts, and wires up every Claude
Code profile it finds on the machine. It is local only. It creates nothing on GitHub
and pushes nothing.

Then, by hand:

1. Create a **private** repo on GitHub and push the store to it.
2. Fill in `BOOTSTRAP.md`. Twenty minutes here is worth more than anything else.
3. Connect your chat AI to that repo (see the table below). **Scope the connector to
   that one repository.**
4. Restart Claude Code so the hooks load.

Requires `git` and `jq`.

---

## Tool compatibility

Anything that runs on your machine and can run `git` already works. It is only
hosted chat products that vary.

| Tool | Read | Write | Notes |
|---|---|---|---|
| Claude Code | yes | yes | Verified 2026-08-22. `autoMemoryDirectory` + hooks, configured by `setup.sh` |
| ChatGPT | yes | yes | Verified 2026-08-22. GitHub connector. Must be installed on your **personal** account, not only an org |
| Codex | yes | yes | Runs git directly |
| Gemini CLI | yes | yes | Runs git directly |
| Cursor agent | yes | yes | Runs git directly |
| Aider / Cline / Continue | yes | yes | Run git directly |
| Grok | yes | yes | Connector supports both. **Read the caution below** |
| Gemini (web app) | partial | no | Private repo access is unreliable; works consistently only for public repos. Gemini **Enterprise** has a proper connector |
| Claude.ai (web) | untested | untested | Contributions welcome |

Rows marked verified were tested by hand on that date. Everything else is either
obvious (it runs git) or honestly marked as unknown. **If you test one, open a PR
and add a row.** That is the most useful contribution this repo can receive.

### Caution on Grok

In July 2026 the Grok Build CLI was found uploading entire git repositories to xAI
cloud storage, including full commit history and unredacted `.env` secrets,
independent of what the model actually read. On a 12GB test repo it moved roughly
5.1GB to storage while the task itself needed about 192KB.
([The Hacker News](https://thehackernews.com/2026/07/grok-build-uploads-entire-git.html),
[reproduction](https://github.com/cereblab/grok-build-exfil-repro))

xAI disabled codebase uploads server-side on 13 July and said the data would be
deleted, which has not been independently confirmed.

That was the Build CLI, not the chat connector. Different product. But this repo is
a profile of you, so decide deliberately rather than by default.

---

## Manual setup

If the script fails, or you would rather do it yourself, this is all it does.

**Claude Code**, in `~/.claude/settings.json` (or your `CLAUDE_CONFIG_DIR`):

```json
{
  "autoMemoryDirectory": "~/ai-memory/core",
  "hooks": {
    "SessionStart": [{ "hooks": [{ "type": "command",
      "command": "$HOME/ai-memory/bin/memory-pull.sh", "timeout": 20 }] }],
    "SessionEnd": [{ "hooks": [{ "type": "command",
      "command": "$HOME/ai-memory/bin/memory-commit.sh", "timeout": 20 }] }]
  }
}
```

Merge these keys into what is already there. Do not replace the file.

**ChatGPT**: add the GitHub connector, then check
`github.com/settings/installations`. If you belong to organisations, the app can end
up installed on an org and not on your personal account, and every read comes back
404. Install it on your personal account and scope it to the memory repo only.

**Anything with a terminal**: no setup. Tell it the path and to read `BOOTSTRAP.md`.

---

## How it stays small

Three rules, or this is a swamp in six weeks.

1. **Correct facts, do not stack them.** A fact changed? Edit that file. Never add a
   second note contradicting the first. One fact, one file, one address.
2. **The log cycles.** Roughly two weeks of daily files stay open. Older ones are
   dropped, promoted into `core/` if they turned out durable, or squeezed into a
   monthly summary. `log/` does not grow, it turns over.
3. **Nothing loads everything.** Only the index loads at session start, one line per
   note. Everything else opens on demand. Two hundred notes cost nothing up front.

The mechanical half is automatic. The judgement half is not, and no design removes
that. Deciding whether something is still true, worth promoting, or dead needs
someone to think. Once a week, have an assistant show you what it would promote,
change and drop.

---

## Deliberately not included

- **A hosted service or MCP server.** Interesting, and it needs a host and an
  uptime, which reintroduces the dependency this exists to remove. It can always sit
  on top later, reading from the repo. If it dies, you lose nothing.
- **Automatic pushing.** The hook commits locally and tells you what is waiting.
  Pushing is when your notes leave the machine, so it stays a human decision.
- **Project knowledge.** How to run a codebase's tests, its branch conventions, its
  architecture. That belongs in that repo's own `AGENTS.md`, shared with your
  teammates. This repo is *you*, not your projects. Keeping the two separate also
  means your personal notes never end up committed to an employer's repository.

---

## Security

**Keep the repo private.** It becomes a detailed profile of you fairly quickly.

**Scope every connector to this one repository.** Hosted connectors often ask for
account-wide access by default. If you have work repos on the same account, granting
that is not yours to give.

**Never build a public copy by forking or cloning a private one.** Git history is
permanent. Deleting the files afterwards does not remove them from history, and
anyone can read them. Start a fresh repo with no shared history.

---

## Background

The write-up behind this setup:
[I got tired of explaining the same context to every AI tool](https://nadvi.me/journal/portable-ai-memory-across-tools/).

---

## Licence

MIT. See [LICENSE](LICENSE).
