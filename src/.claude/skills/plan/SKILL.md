---
name: plan
description: "Turn a spec into a step-by-step implementation plan: commit-sized steps for one pull request, split into several parts when one pull request cannot hold it. Takes a GitHub issue or a local spec file; reads the spec, what it links to and the code, resolves what is still ambiguous with the user, and writes the plan where the spec lives. Stops when the plan is written; never implements. Use when: /plan <issue number, issue address, or spec file>, planning an issue, preparing a task before implementation. For a Jira ticket use /jira-plan."
argument-hint: "A spec: GitHub issue number or address, or the path of a spec file"
---

# Plan a task

Turn a spec into a plan: steps that are each one commit, together one pull request. When the work cannot be one pull request, split it into parts that are each one. The skill ends when the plan is written. Implementation is a separate flow the user starts later by pointing at the plan.

The input is always a spec that already exists:

- Free text, or nothing → do not plan from it. Say in one line that `/plan` takes a spec and that `/spec` writes one from the conversation, and stop.
- A Jira address or key → say in one line that `/jira-plan` plans Jira tickets, and stop.

Hard boundaries:

- Never modify or create source files, never create branches, never run build, lint, type-check or test scripts.
- The only things written are the plan, in its home (step 1), and the issues a split creates (step 5).
- Never ask questions about the task before the spec, what it links to and the code have been read. Questions come from conflicts and gaps between sources, not from not having looked.
- No AI attribution line in anything written.

## 1. Resolve the input and the plan's home

- A GitHub issue address, or a bare number (`42`, `#42`) → the spec is that issue. A bare number is an issue of the current repository.
- A path to an existing file → the spec is that file.

The plan lives where the spec lives: a `## Plan` section appended under the spec, in the issue's own body or in the file.

**Resume.** When the spec already holds a `## Plan` section, read it. Never overwrite recorded decisions, and never touch a ticked step. When every step is unticked, ask whether to replan or keep it. When some are ticked, replan only the unticked ones, and only when the user asks.

## 2. Gather context

Read every source before writing anything.

### 2.1 The spec

- **Issue:** `gh issue view <n> --json number,title,body,comments,labels,state,url`, with `-R <owner>/<repo>` when the issue is in another repository. Read the comments: a later comment may correct the body. Check whether it has a parent or sub-issues (`gh api repos/<owner>/<repo>/issues/<n>/parent` and `.../sub_issues`): a sub-issue is one part of a split, so read its parent for the spec and plan only this part.
- **File:** read it whole.

### 2.2 What the spec links to

Follow every address in the spec: other issues, pull requests, design files, documents. Read each with whatever this session has for it (`gh`, a connector, a fetch). Keep what states behavior, acceptance criteria, copy or constraints. Name in the final reply any link that could not be read; never guess what it says.

### 2.3 Codebase

The spec says *what*; this step finds *how*. Use the `Explore` agent (thoroughness `medium`) to find the closest analogous feature, the files the task will touch, the data fetching and routing already in place, and any existing feature flag, experiment, localization or platform-variant concern. Prefer concrete file paths. When the spec names other repositories, explore each one that is checked out locally, and say which were not. Do not design the solution yet.

## 3. Disambiguate with the user

List every point where the sources conflict, a required fact is missing, scope is unclear, or more than one reasonable technical approach exists and the choice changes the plan. Drop anything answerable from the sources or the code. A spec written by `/spec` should leave little here.

Ask with `AskUserQuestion`, up to four questions per call, each with a recommended option first. Several rounds are fine. Write every answer, including custom ones, into the spec's `## Decisions` section, numbered, with a one-line rationale. Points the user defers go under the spec's `## Open questions` with the assumption the plan proceeds on.

If nothing is ambiguous, say so in one line and move on.

## 4. One pull request, or several

Design the approach from the spec and the agreed decisions, then decide the cut before writing steps.

One spec is one pull request unless one of these holds:

- it changes more than one repository: one pull request cannot span two
- it is too large to review in one sitting: as a rule of thumb, more than about ten steps, or steps that fall into groups a reviewer would rather approve separately
- part of it must be merged or released before the rest can be built or tried: a migration, a backend endpoint the frontend needs

When it is one pull request, go to step 6.

## 5. Split

Read `plan-template.md` next to this file for what a part is and the rules for a split. Then show the user the parts (title, repository, what each delivers, the order) and why, and ask once whether to split that way. Nothing is created before a yes; a correction is applied and asked again.

**The spec is an issue.** It becomes the parent. For each part, in order:

1. Write the part's body to a temporary file, with its own plan (step 6).
2. Create it as a sub-issue, in the repository the part changes:
   - Same owner as the parent, and `gh issue create --help` lists `--parent`: `gh issue create -R <owner>/<repo> --title "<title>" --body-file <file> --parent <parent address>`.
   - Same owner, and `gh` has no `--parent`: create the issue without it, then link it: `gh api repos/<owner>/<parent repo>/issues/<parent n>/sub_issues -F sub_issue_id=<id>`, where `<id>` is the new issue's database id (`gh api repos/<owner>/<repo>/issues/<n> --jq .id`), not its number.
   - Another owner (a personal account and an organization are different owners): GitHub refuses the link. Create a plain issue; the parent's list of parts is the only link.
3. When the part must come after another: `gh issue edit <n> --add-blocked-by <address>`, or with an older `gh`, `gh api repos/<owner>/<repo>/issues/<n>/dependencies/blocked_by -F issue_id=<id of the blocking issue>`. When that is refused, the order stated in the parent is enough.

Then append the parent's `## Plan` section listing the parts.

**The spec is a file.** No issues exist: write each part as its own `## Part <k> — <title>` section in the spec file, with a one-pull-request plan inside it.

## 6. Write the plan

Write the plan as `plan-template.md` gives it. The layout of the section and the rules for a step are there, and only there: follow them exactly.

Feature flags, experiments, localization and platform variants are part of the plan when the task touches them, not follow-ups.

Where it goes:

- **Issue:** read the issue's current body, append the `## Plan` section (and any decisions from step 3) to it, and write it back whole: `gh issue edit <n> --body-file <file>`. Change nothing else in the body. A part's plan is in its own issue's body from step 5.
- **File:** append the `## Plan` section to the spec file.

## 7. Finish

Reply with where the plan is (the issue's address, each part's address, or the path), the number of steps per part, the open items, and any link that could not be read. Then stop. Do not offer to implement. The user starts implementation separately with the plan as input.
