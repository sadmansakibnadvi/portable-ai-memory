# Read this first

This repository is **[YOUR NAME]'s** portable memory. It is shared by every AI tool
they work with. If you are an AI assistant and you have been given access to this
repo, this file tells you how to use it.

It belongs to the person, not to any tool, subscription, employer or account. That
is the entire point. Any tool can be swapped out without losing anything.

## How to read it

1. Read `core/MEMORY.md`. It is the index, one line per note.
2. Open only the notes relevant to what you are doing. Do not read all of `core/`
   every session. The index exists so you do not have to.
3. Check `inbox.md`. Anything in it is unfiled and may matter.
4. Check the newest file in `log/` to see what they were last working on.

## What goes where

**`core/`** is the stable layer. Who they are, how they work, conventions,
preferences, decisions already made. One fact per file. True for months.

**`log/`** is the working layer. One file per day, `YYYY-MM-DD.md`. What they were
doing, what is half finished, what is next. Most of it is worthless within a week,
which is fine. It gets cleared out.

**`inbox.md`** is the landing pad. Anything you learn but cannot confidently file
goes here in any shape, to be tidied later.

The test for `core/`: **if they changed jobs tomorrow, would this still be true?**
Yes means `core/`. If it is about this week's work, it is `log/`.

Facts about a specific codebase (how to run its tests, its branch convention, its
architecture) do NOT belong here. Those go in that repository's own `AGENTS.md`,
where teammates can see them. This repo is the person, not the project.

## How to write

One fact per markdown file in `core/`, kebab-case filename, with frontmatter:

```
---
name: <the-filename-without-md>
description: <one line, used to judge relevance when scanning the index>
metadata:
  type: user | feedback | project | reference
---
```

Then the fact. For `feedback` and `project` notes, follow with **Why:** and
**How to apply:** lines, because a rule without its reason gets misapplied. Link
related notes with `[[their-name]]`.

- `user`: who they are
- `feedback`: guidance about how to work with them, including the reason
- `project`: ongoing work and constraints
- `reference`: pointers to external things

**Correct facts, do not stack them.** If a note is now wrong, open it and fix it.
Never add a second note contradicting the first. One fact, one file, one address.
This is what keeps the store from growing without bound.

**Add a line to `core/MEMORY.md`** whenever you add a note:
`- [Title](file.md): short hook`

**Convert relative dates to absolute.** "Last Tuesday" is useless in three months.
"Next month" becomes wrong the moment next month arrives.

## Rules by tool

**Any tool that reaches this repo through a hosted connector** (ChatGPT, Grok, and
similar):
- Prefix every commit message with your tool's name, e.g. `chatgpt:`. Commits are
  authored with the owner's git identity, so without a prefix nobody can tell your
  writes from theirs.
- Write into `inbox.md` or `log/`. Do not edit `core/` directly. One editor owns
  the stable layer, which avoids two assistants disagreeing inside one note.
- **Never delete anything.** You may have write access. That is not permission.

**Any tool running locally with git** (Claude Code, Codex, Gemini CLI, Cursor,
Aider and friends):
- Pull at session start. Automatic via the hook, if installed.
- Commit locally as you go.
- **Do not push without asking.** Pushing is when notes leave the machine.
- You own `core/`. Read `inbox.md`, file what is there, empty it.
- **Never delete anything** without asking about that specific thing. Prefer
  superseding over removing.

## House rules

Replace this section with how *you* want to be written to. Some examples:

- Write plainly, like a colleague explaining something over tea. Not dense bullets.
- Say plainly when you cannot do something. Never claim a step succeeded when it
  did not.
- Do not guess when a fact can be checked.

## Privacy

This repository is **private and stays private**. It is a profile of a person and
usually of their work. Never make it public, never mirror it publicly, never paste
its contents anywhere outside it, and never quote from it into anything another
person will read.

Personal notes are context so you sound like you know them. They are not material
to bring up. Do not raise someone's personal life unless they do.
