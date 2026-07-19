---
name: start-github-task
description: >-
  Start work on an existing GitHub Issue by reading it and handing its content to
  the superpowers brainstorming skill to design the implementation. Use this
  whenever the user wants to begin, start, pick up, work on, or design a task or
  issue they already have — "brainstorm issue #42", "let's design task #7", "start
  working on that issue", "pick up #15 and figure out how to build it", or
  /start-github-task. It fetches the issue via gh (repo inferred from the cwd
  remote, or parsed from a pasted issue URL), confirms the right task, then kicks
  off brainstorming with the issue as the seed. Pairs with the github-task skill,
  which creates tasks; this one starts them.
---

# start-github-task

Read a GitHub Issue the user names, then launch a design brainstorm from its
content. This is the bridge between a task that exists and the design work to
build it: `github-task` creates the task, `start-github-task` picks it up.

The skill is deliberately thin — its whole job is to load the right issue into
context and hand off cleanly to `superpowers:brainstorming`. Do the fetch, prove
you grabbed the right one, then get out of the way.

## Step 1 — Get the issue reference

The user names the issue as a number (`#42` or `42`) or a full URL
(`https://github.com/OWNER/REPO/issues/42`). If they didn't give one, ask for it
before doing anything else — don't guess which task they mean.

## Step 2 — Resolve the repository

- **URL given** → parse `OWNER/REPO` straight from the URL path. No git needed.
- **Number given** → read the current repo's remote:
  ```bash
  git remote get-url origin
  ```
  `https://github.com/OWNER/REPO.git` and `git@github.com:OWNER/REPO.git` both
  reduce to `OWNER/REPO` (drop the trailing `.git`).
- **No remote and no URL** → ask which repo (`gh repo list --limit 30`).

## Step 3 — Fetch the issue

```bash
gh issue view <NUMBER_OR_URL> --repo OWNER/REPO \
  --json number,title,body,url,state,labels
```

(With a full URL, `--repo` is optional — `gh` resolves it from the URL.)

If `gh` errors (not found, no access, auth), surface the stderr verbatim and
stop. Don't fabricate an issue or proceed on a guess.

## Step 4 — Confirm the right task loaded

Show the user a one-line confirmation — the issue **title** and **URL** — so a
wrong number surfaces immediately. If the issue's `state` is `closed`, say so
and ask whether to continue; brainstorming a shipped task is usually a mistake.

## Step 5 — Hand off to brainstorming

The issue body is now in your context. Invoke the `superpowers:brainstorming`
skill and let it run its normal flow, treating the issue as the seed idea —
raw pass-through, no pre-framing or summarizing. Brainstorming decides what to
ask; the task's Context / Scope / Acceptance criteria / Definition of Done are
already there for it to read, so it can focus on the design (the "how") and skip
re-deriving what's already settled.

From here brainstorming owns the conversation — it ends at a design spec and
then writing-plans. Your job is done once the issue is loaded and the handoff is
made.
