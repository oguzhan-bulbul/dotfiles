# Design: `start-github-task` skill

**Status:** Approved 2026-07-18
**Type:** Global personal skill (`~/.claude/skills/start-github-task/`)
**Owner:** oguzhan-bulbul

## Purpose

Read a GitHub Issue the user names, load its content into context, then invoke
`superpowers:brainstorming` with the issue as the seed idea. Bridges a created
task straight into designing it.

Pairs with `github-task`: that skill **creates** a well-formed task; this skill
**starts** work on one by kicking off a design brainstorm from its content.

## Trigger

Fires on: "brainstorm issue #42", "let's design task #7", "start work on issue
X", "brainstorm this task", or `/start-github-task`.

## Execution model

Pure skill — single `SKILL.md`, no scripts. Claude fetches the issue with `gh`
inline, then invokes the brainstorming skill via the Skill tool. Prereq: `gh`
authenticated (same as github-task).

## Runtime flow

1. **Get the issue ref** — number (`#42` / `42`) or a full issue URL from the
   user. If none given, ask for it.
2. **Resolve the repo** —
   - URL given → parse `owner/repo` directly from the URL.
   - Otherwise → cwd `origin` remote (`git remote get-url origin`) → `owner/repo`.
   - No remote → ask which repo.
3. **Fetch the issue** —
   ```bash
   gh issue view <ref> --repo OWNER/REPO \
     --json number,title,body,url,state,labels
   ```
   (With a URL, `--repo` is optional.)
4. **Confirm** — show the title + URL so the user knows the right task loaded.
5. **Hand off** — the issue body is now in context. Invoke
   `superpowers:brainstorming`; it runs its normal flow with the issue as the
   seed idea (raw pass-through — no pre-framing), ending at a design spec →
   writing-plans.

## Edge cases

- **Closed issue** — note that it's closed, ask whether to continue.
- **Issue not found / `gh` error** — surface stderr verbatim and stop.
- **No ref supplied** — ask for the number or URL rather than guessing.

## Non-goals (YAGNI)

- No pre-summarizing or open-question extraction — brainstorming decides what to
  ask (user chose raw pass-through).
- No issue editing/creating — read-only; creation is `github-task`'s job.
- No board interaction.

## File layout

```
~/.claude/skills/start-github-task/
  SKILL.md
  DESIGN.md
```
