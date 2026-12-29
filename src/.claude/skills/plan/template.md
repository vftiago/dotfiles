# <KEY> — <Ticket summary>

Status: context | plan-ready | in-progress | done
Ticket: <jira url>
Branch: <branch name if known>

## 1. Links

- Design: <figma url(s) with node ids>
- Spec: <confluence url(s)>
- Tracking: <ticket, page or comment url, or "none">
- Related: <KEY-1 (what), KEY-2 (what)>
- PRs: <if any>

## 2. Goal

<Two to five sentences. What changes for the user, where, and why.>

## 3. Sources

### 3.1 Ticket

<Description in readable form. Acceptance criteria verbatim. Agent instructions field if present. Relevant comments with author and date.>

### 3.2 Spec (Confluence)

<Per page: title, url, the behavior, copy and constraints it states.>

### 3.3 Analytics / tracking

<Events, properties, triggers. Or "No tracking needed" with the source of that statement.>

### 3.4 Design contract (Figma)

<Per screen or node: node id, copy, layout, typography, colors as tokens, states, breakpoints. Gaps listed explicitly.>

### 3.5 Linked issues

| Key | Type | Status | Relevance |
|---|---|---|---|

## 4. Codebase

- Closest analogous feature: <path and why>
- Files touched: <paths>
- Data: <endpoints and data access already in place>
- Routing: <where the entry point is registered, and the pattern>
- Flags, experiments, localization, platform variants: <what applies>

## 5. Decisions (agreed)

1. <Decision> — <rationale>

## 6. Assumptions and open items

- **A1.** <Assumption the plan proceeds on, and how it gets verified>

## 7. Plan

<One pull request: `Branch:` and the `### Steps` list, as `plan-format.md` gives them. Several: one `## Part <k> — <title>` section each, with its own steps.>

- [ ] **Step 1 — <title>**
  - Files: <paths>
  - Change: <what and why>
  - Pattern: <existing file to follow>
  - Verify: <a command and what it must show, or the behavior to observe and where>
- [ ] **Step 2 — <title>**
  - ...

## 8. File map

- `path` — new | modified — <purpose>

## 9. Out of scope

- <item>

## 10. How to check, and QA impact notes (draft)

- <what a person looks at once the pull request is open; user-visible checks for QA>
