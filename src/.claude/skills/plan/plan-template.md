# Plan template

The plan is one `## Plan` section. Everything `/implement` needs is in it and in the spec above it.

## One pull request

```markdown
## Plan

Branch: <suggested branch name>

### Codebase

- Closest analogous feature: <path and why>
- <Other facts the steps rely on: where the entry point is registered, data access already in place, flags, localization>

### Steps

- [ ] **Step 1 — <title>**
  - Files: <paths to create or change>
  - Change: <what and why>
  - Pattern: <existing file to follow>
  - Verify: <a command and what it must show; or, where no command can show it, the behavior to observe and where>
- [ ] **Step 2 — <title>**
  - ...

### Out of scope

- <item>

### How to check

- <What a person looks at once the pull request is open: a command, a page, a flow>
```

Rules for a step:

- One step is one commit: one responsibility, working on its own once the steps before it are done. A small task may be a single step.
- Steps are in dependency order. A step never depends on a later one.
- `Verify` is what the step's review is held to. Prefer a command that gives the same answer each time it runs on unchanged code. Never a check that would pass without the step's work.
- The checkbox is the step's state. `/implement` ticks it and appends the commit: `- [x] **Step 1 — <title>** (abc1234)`. Never tick one while planning.

## Several pull requests

The spec stays the parent and gets this section; each part is its own issue (or its own section, where there are no issues) with a one-pull-request plan as above.

```markdown
## Plan

Split into <n> parts, one pull request each, in this order:

- [ ] Part 1 — <title>: <issue address> (<repository when not this one>)
- [ ] Part 2 — <title>: <issue address>, after part 1

Why split: <one line>
```

A part's issue body:

```markdown
Part <k> of <parent issue address>: <the parent's title>

## Scope

<What this part delivers on its own, in two to four sentences, and which of the spec's design points and decisions it realizes. What it leaves to the other parts.>

## Plan

<As for one pull request.>
```

Rules for a split:

- Each part is reviewable and mergeable on its own, and leaves the default branch working.
- Split by repository first (one pull request cannot span two), then by seams where a part is useful or at least harmless alone. Never split only to make the parts look small.
- State the order. A part that needs another's code says so.
