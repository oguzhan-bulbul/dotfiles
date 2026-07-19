---
name: github-task
description: >-
  Create a well-structured GitHub Issue from a plain-English story and add it to
  the repository's linked GitHub Projects (v2) board with labels, Status, and
  Priority. Use this whenever the user wants to create a task, open/file/make a
  GitHub issue, turn an idea or story into a tracked task, write up work to do,
  or add something to their project board — even when they describe the work
  informally ("we need to…", "I want to build…", "there's a bug where…") without
  saying the word "task" or "issue". The skill interviews the user to fill gaps
  (scope, acceptance criteria, definition of done), shows a preview, and only
  then creates the issue via the gh CLI. Triggers on "create a task", "new
  task", "make/open/file an issue for…", "add this to the board", or
  /github-task.
---

# github-task

Turn a plain-English story into **one well-formed GitHub Issue in a consistent
template** and add it to the repository's linked GitHub Projects (v2) board.

The value of this skill is consistency and quality: every task comes out in the
same shape, with a real definition of done and verifiable acceptance criteria,
so the board stays legible and nothing ships half-specified. You do the thinking
(interview, recommend, draft); `gh` does the writing.

## Operating principles

- **Adaptive interview, not an interrogation.** Read the user's story, silently
  draft every section you can infer, then ask ONLY about what's genuinely
  missing or ambiguous — one question at a time, each with a recommended answer.
  A story that already implies the scope shouldn't get a "what's the scope?"
  question.
- **Recommend, don't dictate.** For every gap and every metadata field, propose
  a value with a one-line rationale. The user confirms or overrides.
- **Nothing is written to GitHub until the user approves the preview.** Creating
  issues is outward-facing and awkward to undo, so the preview gate is not
  optional. Surface any `gh` error verbatim and stop rather than guessing.

## Step 0 — Preflight

Confirm the tooling once, quietly:

```bash
gh auth status          # must be logged in
```

If `gh` is missing or not authenticated, tell the user and stop. If a later
board write fails with a scope error, the fix is:

```bash
gh auth refresh -s project
```

## Step 1 — Resolve the target repository

Read the current repo's remote and parse `owner/repo`:

```bash
git remote get-url origin
```

- `https://github.com/OWNER/REPO.git` and `git@github.com:OWNER/REPO.git` both
  reduce to `OWNER/REPO` (strip the trailing `.git`).
- **No remote / not a git repo** → list the user's repos and ask which one:
  ```bash
  gh repo list --limit 30
  ```

Never assume the repo — infer it from the remote or ask.

## Step 2 — Resolve the linked Project board

Find boards linked to this repo (a repo can have several, or none):

```bash
gh api graphql -f query='
query($owner:String!,$repo:String!){
  repository(owner:$owner, name:$repo){
    projectsV2(first:10){ nodes{ title number id } }
  }
}' -F owner=OWNER -F repo=REPO
```

- **Exactly one** → use it.
- **Several** → show titles + numbers, ask which.
- **None** → tell the user, then offer two paths: (a) create an issue-only task
  (skip Steps 6–7), or (b) pick any board they own:
  ```bash
  gh project list --owner @me
  ```

Keep the board's `number` and its node `id` (the `project-id` needed later).

## Step 3 — Interview (adaptive, gaps-only)

Draft all six template sections from the story. Then, for each section that is
missing or ambiguous, ask a single focused question with a recommended answer.
Cover, in roughly this order, skipping whatever the story already settled:

- **Context / Why** — the problem or motivation. If the story is all "what" and
  no "why", ask what pain this removes.
- **Description / What** — usually inferable; confirm only if fuzzy.
- **Scope** — the highest-value question. Draft in-scope bullets; propose an
  out-of-scope bullet or two to prevent creep and ask if they're right.
- **Acceptance criteria** — propose a checklist of verifiable conditions. Ask
  only if you can't infer what "done and correct" looks like.
- **Definition of Done** — the cross-cutting bar (tests pass, docs updated,
  reviewed/merged/deployed). Default to a sensible checklist; confirm.
- **Dependencies** — ask only if the story hints at ordering or blockers;
  otherwise default to "None".

**Split check (once).** If the story clearly spans separable pieces of work,
say so and offer to split it into a parent issue + sub-issues. Default to a
single task unless the user opts in. Don't force a split on a cohesive story.

Then decide the metadata and recommend values:

- **Labels / type** — map the task kind to `feature` | `bug` | `chore` (plus
  any obvious repo label). Verify the label exists before using it:
  ```bash
  gh label list --repo OWNER/REPO
  ```
  If a needed label is missing, offer to create it (`gh label create`) or drop
  it — don't let a missing label abort the create.
- **Status** — the starting board column (e.g. Todo/Backlog).
- **Priority** — infer from urgency in the story; recommend, let user override.

## Step 4 — Preview and confirm (the gate)

Render the complete issue exactly as it will be created, followed by the planned
metadata, and ask for approval. Use this exact body template:

```markdown
## Context
<why this task exists — the problem or motivation>

## Description
<what is being built or changed>

## Scope
**In scope**
- <bullet>

**Out of scope**
- <bullet, or "Nothing explicitly excluded">

## Acceptance criteria
- [ ] <verifiable condition>

## Definition of Done
- [ ] <cross-cutting bar: tests pass, docs updated, reviewed>

## Dependencies
- <#123, or "None">
```

Show below it: **Repo**, **Board**, **Labels**, **Status**, **Priority**, and
(if splitting) the parent + child titles. Ask the user to approve or edit. Make
no GitHub write until they approve.

## Step 5 — Create the issue

Write the approved body to a temp file (so markdown and newlines survive), then:

```bash
gh issue create \
  --repo OWNER/REPO \
  --title "TITLE" \
  --body-file /tmp/github-task-body.md \
  --label "feature"
```

Capture the printed issue URL and number — both are needed next.

## Step 6 — Add to the board and set fields

```bash
# add the issue to the board; returns the item id
gh project item-add NUMBER --owner OWNER --url ISSUE_URL --format json

# discover field + option ids for this specific board
gh project field-list NUMBER --owner OWNER --format json
```

From the field list, find the **Status** and **Priority** single-select fields,
match the recommended option label to its option id, then set each:

```bash
gh project item-edit \
  --id ITEM_ID \
  --project-id PROJECT_ID \
  --field-id FIELD_ID \
  --single-select-option-id OPTION_ID
```

If the board has no Status or no Priority field, skip that field and note it in
your summary rather than failing.

## Step 7 — Split path (only if the user opted in)

Create the parent issue first (Steps 5–6). For each child:

1. Create the child issue (Step 5) and add it to the board (Step 6).
2. Link it under the parent via the sub-issues API. `sub_issue_id` is the
   child's numeric database id (`gh issue view N --repo OWNER/REPO --json id`
   gives the node id; use `gh api repos/OWNER/REPO/issues/N --jq .id` for the
   database id):
   ```bash
   gh api --method POST \
     repos/OWNER/REPO/issues/PARENT_NUMBER/sub_issues \
     -F sub_issue_id=CHILD_DATABASE_ID
   ```

## Step 8 — Report

Give the user a short summary: issue URL(s), which board, and the fields that
were set. If anything was skipped (missing label, missing board field), say so
plainly.

## Edge cases

- **Not authenticated / missing `project` scope** — stop and give the exact
  `gh auth refresh -s project` fix.
- **No linked board** — offer issue-only or a board picker (Step 2); never
  silently drop the board step.
- **`gh` command fails** — surface stderr verbatim and stop; don't retry blindly
  or fabricate success.
- **User's story is a bug report** — same template; Context = symptom + impact,
  Acceptance criteria = the bug no longer reproduces plus a regression check.
