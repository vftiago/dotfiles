---
name: plan
description: "Turn a spec into a step-by-step implementation plan: commit-sized steps for one pull request, split into several parts when one pull request cannot hold it. Takes a GitHub issue, a Jira ticket or a local spec file; reads every source and the code, resolves what is still ambiguous with the user, and writes the plan where the spec lives. Stops when the plan is written; never implements. Use when: /plan <issue number, issue or ticket address, Jira key, or spec file>, planning a ticket, preparing a task before implementation."
argument-hint: "A spec: GitHub issue number or address, Jira ticket address or key (e.g. PROJ-123), or the path of a spec file"
---

# Plan a task

Turn a spec into a plan: steps that are each one commit, together one pull request. When the work cannot be one pull request, split it into parts that are each one. The skill ends when the plan is written. Implementation is a separate flow the user starts later by pointing at the plan.

The input is always a spec that already exists. Given free text or nothing, do not plan from it: say in one line that `/plan` takes a spec and that `/spec` writes one from the conversation, and stop.

Hard boundaries:

- Never modify or create source files, never create branches, never run build, lint, type-check or test scripts.
- The only things written are the plan, in its home (step 1), and the issues a split creates (step 5).
- Never ask questions about the task before all sources have been read. Questions come from conflicts and gaps between sources, not from not having looked. The only earlier question allowed is which Jira site to use, when step 1 cannot determine it.
- No AI attribution line in anything written.

## 1. Resolve the input and the plan's home

Parse the argument:

- A GitHub issue address, or a bare number (`42`, `#42`) → **GitHub mode**. A bare number is an issue of the current repository.
- A Jira address (`https://<site>.atlassian.net/browse/PROJ-123`) or a bare key (`PROJ-123`) → **Jira mode**.
- A path to an existing file → **file mode**.

The plan lives where the spec lives:

| Mode | The plan's home |
|---|---|
| GitHub | The issue's own body: a `## Plan` section appended under the spec. |
| File | The spec file: a `## Plan` section appended under the spec. |
| Jira | A task note at `.tasks/<KEY>-<slug>.md` in the repository root, written from `template.md`. |

In Jira mode, resolve the Jira site (the `cloudId` the Atlassian MCP tools need): from an address, use its host; from a bare key, call `getAccessibleAtlassianResources`, use the one site it returns, and ask the user when it returns several. The note's slug is kebab-case, derived from the ticket summary, at most six words. Create `.tasks/` if missing. Check whether git ignores it (`git check-ignore .tasks`); when it does not, do not edit any ignore file: tell the user in the final reply.

**Resume.** When the home already holds a `## Plan` section (or, in Jira mode, a note with that key exists): read it. Never overwrite recorded decisions, and never touch a ticked step. When every step is unticked, ask whether to replan or keep it. When some are ticked, replan only the unticked ones, and only when the user asks. A Jira note also carries a `Status:` line: continue from that stage.

## 2. Gather context

Read every source before writing anything about them.

### 2.1 The spec

- **GitHub:** `gh issue view <n> --json number,title,body,comments,labels,state,url`, with `-R <owner>/<repo>` when the issue is in another repository. Read the comments: a later comment may correct the body. Check whether it already has a parent or sub-issues (`gh api repos/<owner>/<repo>/issues/<n>/sub_issues`, and the `parent` endpoint): a sub-issue is one part of a split, so read its parent for the spec and plan only this part.
- **File:** read it whole.
- **Jira:** Atlassian MCP `getJiraIssue` with the resolved `cloudId`, `responseContentFormat` `markdown`, and fields `summary, description, issuetype, status, priority, labels, parent, subtasks, issuelinks, comment, attachment`. Some teams keep instructions for coding agents in a dedicated custom field. If the user or the project's instructions name such a field, add it to the list and treat its content as constraints, not as a finished plan. Convert any ADF to readable markdown; never paste raw JSON into the note.

From the body, the comments and the attachments, collect every address of Confluence, Figma, GitHub, Loom, Google Docs or another ticket.

### 2.2 Linked sources

Follow what the spec points at, whichever mode:

- **Linked issues** (Jira `issuelinks`, `parent`, `subtasks`; GitHub issues the spec names): fetch summary, type, status and description. Classify each as spec, design, analytics/tracking, backend, prerequisite, or unrelated. Analytics and tracking requirements can live in a linked ticket (possibly in another project), in a Confluence page, or in a comment: read all three places.
- **Jira remote links:** `getJiraIssueRemoteIssueLinks`. Add any Confluence, Figma or pull request links to the collected set.
- **Confluence:** `getConfluencePage` in markdown. Keep title, address and the parts that state behavior, acceptance criteria, copy, tracking events or constraints. Follow a nested link one level deep only when the page clearly defers to it for the spec.
- **Figma:** extract file key and node id and use the Figma MCP (`get_design_context`, then `get_screenshot` for the exact node). If the repository documents its styling conventions or design tokens, read that first. Record a design contract: exact copy, dimensions, spacing, typography, colors with token names, states and breakpoints, with node ids as evidence. Note any visible property the Figma data does not expose as a gap, do not guess it.

Skip a kind of source the spec does not point at.

### 2.3 Codebase

The spec says *what*; this step finds *how*. Use the `Explore` agent (thoroughness `medium`) to find the closest analogous feature, the files the task will touch, the data fetching and routing already in place, and any existing feature flag, experiment, localization or platform-variant concern. Prefer concrete file paths. When the spec names other repositories, explore each one that is checked out locally, and say which were not. Do not design the solution yet.

### 2.4 Write the context (Jira mode only)

Write the note from `template.md` next to this file, filling the Links, Goal, Sources and Codebase sections. Set `Status: context`. Summaries plus links, never tool dumps. Quote acceptance criteria and copy verbatim.

In GitHub and file mode the spec is already written: nothing is written in this step.

## 3. Disambiguate with the user

List every point where the sources conflict, a required fact is missing, scope is unclear, or more than one reasonable technical approach exists and the choice changes the plan. Drop anything answerable from the sources or the code. A spec written by `/spec` should leave little here.

Ask with `AskUserQuestion`, up to four questions per call, each with a recommended option first. Several rounds are fine. Write every answer, including custom ones, into the spec's decisions, numbered, with a one-line rationale: the `## Decisions` section of the issue or file, or `Decisions (agreed)` in the Jira note. Points the user defers go under the spec's open questions (`Assumptions and open items` in the note) with the assumption the plan proceeds on.

If nothing is ambiguous, say so in one line and move on.

## 4. One pull request, or several

Design the approach from the spec and the agreed decisions, then decide the cut before writing steps.

One spec is one pull request unless one of these holds:

- it changes more than one repository: one pull request cannot span two
- it is too large to review in one sitting: as a rule of thumb, more than about ten steps, or steps that fall into groups a reviewer would rather approve separately
- part of it must be merged or released before the rest can be built or tried: a migration, a backend endpoint the frontend needs

When it is one pull request, go to step 6.

## 5. Split

Read `plan-format.md` next to this file for what a part is and the rules for a split. Then show the user the parts (title, repository, what each delivers, the order) and why, and ask once whether to split that way. Nothing is created before a yes; a correction is applied and asked again.

**GitHub mode.** The spec issue becomes the parent. For each part, in order:

1. Write the part's body to a temporary file, with its own plan (step 6).
2. Create it as a sub-issue, in the repository the part changes:
   - Same owner as the parent, and `gh issue create --help` lists `--parent`: `gh issue create -R <owner>/<repo> --title "<title>" --body-file <file> --parent <parent address>`.
   - Same owner, and `gh` has no `--parent`: create the issue without it, then link it: `gh api repos/<owner>/<parent repo>/issues/<parent n>/sub_issues -F sub_issue_id=<id>`, where `<id>` is the new issue's database id (`gh api repos/<owner>/<repo>/issues/<n> --jq .id`), not its number.
   - Another owner (a personal account and an organization are different owners): GitHub refuses the link. Create a plain issue; the parent's list of parts is the only link.
3. When the part must come after another: `gh issue edit <n> --add-blocked-by <address>`, or with an older `gh`, `gh api repos/<owner>/<repo>/issues/<n>/dependencies/blocked_by -F issue_id=<id of the blocking issue>`. When that is refused, the order stated in the parent is enough.

Then append the parent's `## Plan` section listing the parts.

**File mode.** No issues exist: write each part as its own `## Part <k> — <title>` section in the spec file, with a one-pull-request plan inside it.

**Jira mode.** Write the parts into the note the same way. Do not create Jira tickets on your own: say in the final reply that the ticket would become an epic with one task per part (or get one sub-task per part), and create them only when the user asks.

## 6. Write the plan

Write the plan in the format of `plan-format.md`, into its home:

- Steps ordered by dependency, each with a title, the files to create or change, what changes and why, the existing pattern to follow, and a `Verify` line.
- **One step is one commit**: one responsibility, working on its own once the steps before it are done. A small task may be a single step.
- **`Verify` is acceptance.** It is what the step's review is held to: a command and what it must show, or, where no command can show it, the behavior to observe and where. Never a check that would pass without the step's work.
- Every step starts unticked. The checkbox is its state.
- Add an out-of-scope list, and a `How to check` list of what a person looks at once the pull request is open.
- Feature flags, experiments, localization and platform variants are part of the plan when the task touches them, not follow-ups.

Where it goes:

- **GitHub:** read the issue's current body, append the `## Plan` section (and any decisions from step 3) to it, and write it back whole: `gh issue edit <n> --body-file <file>`. Change nothing else in the body. A part's plan is in its own issue's body from step 5.
- **File:** append the `## Plan` section to the spec file.
- **Jira:** fill the note's Plan, File map, Out of scope and Impact notes sections, and set `Status: plan-ready`.

## 7. Finish

Reply with where the plan is (the issue's address, each part's address, or the path), the number of steps per part, the open items, and, in Jira mode, a notice if `.tasks/` is not ignored by git. Then stop. Do not offer to implement. The user starts implementation separately with the plan as input.
