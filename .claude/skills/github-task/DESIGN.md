# Design: `github-task` skill

**Status:** Approved 2026-07-18
**Type:** Global personal skill (`~/.claude/skills/github-task/`)
**Owner:** oguzhan-bulbul

## Purpose

Turn a plain-English story into one well-formed GitHub Issue in a consistent
template, and add it to the repo's linked GitHub Projects (v2) board with
metadata. Interview fills gaps like a lightweight brainstorming session, then
creates the task only after a preview is approved.

Every task comes out in the **same shape** so the board stays consistent and
each task has a good, verifiable definition.

## Trigger

Skill description tuned to fire on: "create a task", "make a github issue
for…", "new task:", "open an issue for…", or explicit `/github-task`.

## Execution model

Pure skill — a single `SKILL.md` of instructions, **no helper scripts**. Claude
runs the interview and issues `gh` CLI commands inline. Board-field IDs are
resolved at runtime via `gh project field-list --format json`.

Prereqs: `gh` authenticated with `repo` + `project` scopes (already present on
this machine).

## Runtime flow

1. **Resolve target repo** — `git remote get-url origin` in cwd, parse
   `owner/repo`. If no remote → list the user's repos (`gh repo list`), ask.
2. **Resolve target board** — GraphQL `repository.projectsV2(first:10)` for
   boards linked to the repo.
   - exactly one → use it
   - several → ask which
   - none → offer issue-only, or let user pick any owned board
     (`gh project list --owner @me`).
3. **Interview (adaptive, gaps-only)** — parse the story, auto-draft every
   template section it can, then ask ONLY about missing/ambiguous sections,
   one question at a time, each with a recommended option. If the story spans
   clearly separable work, flag it and offer a parent + sub-issue split; user
   decides (default: single task).
4. **Preview + confirm (safety gate)** — render the full issue markdown plus
   planned labels / Status / Priority. **No GitHub write happens until the user
   approves.** User may override any field here.
5. **Create issue** — `gh issue create --repo owner/repo --title … --body-file
   <tmp> --label …`; capture the issue URL + number.
6. **Add to board + set fields** —
   - `gh project item-add <num> --owner <owner> --url <issue-url>` → item id
   - `gh project field-list <num> --owner <owner> --format json` → field +
     option ids
   - `gh project item-edit --id <item> --project-id <pid> --field-id <fid>
     --single-select-option-id <oid>` for **Status** and **Priority**
7. **Split path (optional)** — create parent + sub-issues, link via sub-issue
   API (`gh api graphql` / sub-issue REST), add each to the board.

## Task template (fixed issue body)

```markdown
## Context
<why this task exists — problem/motivation>

## Description
<what is being built or changed>

## Scope
**In scope**
- …
**Out of scope**
- …

## Acceptance criteria
- [ ] <verifiable condition>

## Definition of Done
- [ ] <cross-cutting bar: tests pass, docs updated, reviewed, deployed>

## Dependencies
- <#123 refs, or "None">
```

## Metadata (set on create / board)

- **Labels / type** — feature | bug | chore (mapped from task kind), plus any
  repo labels the user confirms.
- **Status** — board Status field; skill recommends a starting column.
- **Priority** — board Priority field; skill recommends from the story, user
  confirms.

(Size/estimate intentionally NOT set — out of scope per brainstorming.)

## Edge cases / safety

- Missing `project` scope → instruct: `gh auth refresh -s project`.
- No linked board → issue-only fallback offered (skill still creates a good
  issue).
- Board lacks a Status/Priority field → skip that field, note it.
- Every GitHub write is gated behind the preview approval.
- `gh` errors surfaced verbatim; skill stops and reports rather than guessing.
- Recommendations are suggestions — user overrides any field at preview.

## Non-goals (YAGNI)

- No size/estimate field, no automated priority scoring model.
- No config-file repo→board mapping (cwd remote inference only).
- No MCP path; `gh` CLI only.
- No editing/closing existing issues — creation only.

## File layout

```
~/.claude/skills/github-task/
  SKILL.md     # frontmatter (name, description) + instructions
  DESIGN.md    # this document
```
