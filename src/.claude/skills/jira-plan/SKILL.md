---
name: jira-plan
description: "Build the full context for a Jira ticket (ticket, comments, linked issues, Confluence spec, analytics/tracking requirements, Figma) into one task note under .tasks/, resolve ambiguities with the user, and write a step-by-step implementation plan. Stops when the plan is written; never implements. Use when: /jira-plan <jira url or key>, planning a ticket, preparing a task before implementation."
argument-hint: "Jira ticket URL or key (e.g. PROJ-123), or a short task description for work without a ticket"
---

# Plan a task

Turn a Jira ticket into a single task note that holds every relevant link, the facts gathered from each source, the decisions agreed with the user, and a step-by-step implementation plan. The skill ends when the plan is written. Implementation is a separate flow the user starts later by pointing at the note.

Hard boundaries:

- Never modify or create source files, never create branches, never run build, lint, type-check or test scripts.
- The task note is the only file written.
- Never ask questions about the task before all sources have been read. Questions come from conflicts and gaps between sources, not from not having looked. The only earlier question allowed is which Jira site to use, when step 1 cannot determine it.

## 1. Resolve the input and the note path

Parse the argument:

- A Jira URL (`https://<site>.atlassian.net/browse/PROJ-123`) or a bare key (`PROJ-123`) → ticket mode.
- Free text with no key → no-ticket mode. Prefix is `TASK`.

In ticket mode, resolve the Jira site (the `cloudId` the Atlassian MCP tools need):

- From a URL: use its host.
- From a bare key: call the Atlassian MCP tool that lists accessible sites (`getAccessibleAtlassianResources`). If it returns one site, use it. If it returns several, ask the user which one.

The note lives at `.tasks/<PREFIX>-<slug>.md` in the repository root. The slug is kebab-case, derived from the ticket summary, at most six words, articles and filler dropped. Examples: `PROJ-123-checkout-address-validation.md`, `TASK-settings-modal-consolidation.md`.

Create `.tasks/` if missing. Check whether git ignores it (`git check-ignore .tasks`). If it does not, do not edit any ignore file: tell the user in the final reply so they can ignore it or decide to commit the notes.

If a note with that key prefix already exists, this is a resume: read it, honor its `Status:` line, and continue from that stage instead of starting over. Never overwrite recorded decisions.

## 2. Gather context

Read every source before writing anything about them. Record findings as you go so partial progress survives a crash.

### 2.1 Jira ticket

Atlassian MCP `getJiraIssue` with the resolved `cloudId`, `responseContentFormat` `markdown`, and fields:

```
summary, description, issuetype, status, priority, labels, parent, subtasks,
issuelinks, comment, attachment
```

Some teams keep instructions for coding agents in a dedicated custom field. If the user or the project's instructions name such a field, add it to the list and treat its content as constraints, not as a finished plan. Convert any ADF to readable markdown; never paste raw JSON into the note.

Collect from description, comments and attachments every URL to Confluence, Figma, GitHub, Loom, Google Docs or other tickets.

### 2.2 Linked issues

For every entry in `issuelinks`, `parent` and `subtasks`: fetch summary, issuetype, status and description. Classify each one as spec, design, analytics/tracking, backend, prerequisite, or unrelated. Analytics and tracking requirements can live in a linked ticket (possibly in another project), in a Confluence page, or in a ticket comment: read all three places.

### 2.3 Remote links

Atlassian MCP `getJiraIssueRemoteIssueLinks`. Add any Confluence, Figma or PR links to the collected set.

### 2.4 Confluence

For each Confluence URL, `getConfluencePage` in markdown. Keep title, URL and the parts that state behavior, acceptance criteria, copy, tracking events or constraints. Follow a nested Confluence link one level deep only when the page clearly defers to it for the spec.

### 2.5 Figma

For each Figma URL, extract file key and node id and use the Figma MCP (`get_design_context`, then `get_screenshot` for the exact node). If the repository documents its styling conventions or design tokens, read that first. Record a design contract: exact copy, dimensions, spacing, typography, colors with token names, states and breakpoints, with node ids as evidence. Note any visible property the Figma data does not expose as a gap, do not guess it.

### 2.6 Codebase

Use the `Explore` agent (thoroughness `medium`) to find the closest analogous feature, the files the task will touch, the data fetching and routing already in place, and any existing feature flag, experiment, localization or platform-variant concern. Prefer concrete file paths. Do not design the solution yet.

### 2.7 Write the context

Write the note from `jira-plan-template.md` next to this file, filling the Links, Goal, Sources and Codebase sections. Set `Status: context`. Summaries plus links, never tool dumps. Quote acceptance criteria and copy verbatim.

## 3. Disambiguate with the user

List every point where the sources conflict, a required fact is missing, scope is unclear, or more than one reasonable technical approach exists and the choice changes the plan. Drop anything answerable from the sources or the code.

Ask with `AskUserQuestion`, up to four questions per call, each with a recommended option first. Several rounds are fine. Write every answer, including custom ones, under `Decisions (agreed)` in the note, numbered, with a one-line rationale. Points the user defers go under `Assumptions and open items` with the assumption the plan proceeds on.

If nothing is ambiguous, say so in one line and move on.

## 4. Write the plan

Design the approach from the agreed decisions, then write the plan into the note:

- Steps ordered by dependency, numbered, each with a title, the files to create or change, what changes and why, the existing pattern to follow, and how to verify it.
- Each step should translate to one coherent, reviewable commit. This is a guideline, not a rule. A small task may be a single step.
- Add a file map, an out-of-scope list, and a draft of QA impact notes when the change is user-facing.
- Feature flags, experiments, localization and platform variants are part of the plan when the task touches them, not follow-ups.

Set `Status: plan-ready`.

## 5. Finish

Reply with the note path, the number of steps, the open items, and a notice if `.tasks/` is not ignored by git. Then stop. Do not offer to implement. The user starts implementation separately with the note as input.
