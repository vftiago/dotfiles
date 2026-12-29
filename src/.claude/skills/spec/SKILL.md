---
name: spec
description: "Crystallize the conversation so far into a spec: the outcome, non-goals, constraints, design points and decisions that were talked out, grounded in the code, with the remaining gaps asked about first. Files it as a GitHub issue, or as a local file. Stops when the spec exists; never plans and never implements. Use when: /spec, 'write this up as a spec', 'turn this into a ticket', after an idea has been discussed and is ready to be pinned down."
argument-hint: "Optional: a title or what to focus on. Add --local to write a file instead of an issue."
---

# Write the spec

A spec is what `/plan` plans from and what every later review is held to. This skill does not start the thinking: the conversation already did. It takes what was said, finds what was left unsaid, asks about that, and writes the result down in a fixed shape.

Hard boundaries:

- Never modify or create source files, never create branches, never run build, lint, type-check or test scripts.
- The spec is the only thing written: one issue, or one file.
- Never plan. File lists, step order and commit cuts are `/plan`'s. A design point belongs here only when it was discussed, or when changing it later would change behavior someone can see or would need discussing again.
- No AI attribution line in the issue or the file.

## 1. Read the conversation

Collect from the conversation, and from the argument when one was given:

- the idea, in the user's own terms
- what was settled, each with its reason where one was given
- what was raised and left open
- what was explicitly excluded

When the conversation holds no idea and there is no argument, ask what the spec is for, and stop until answered.

One spec is one outcome. When the conversation holds two independent efforts, say so in one line and ask which one this spec is for; the other is its own `/spec`. A large outcome is not a reason to split here: `/plan` splits work into several pull requests.

## 2. Ground it in the code

Explore only to answer *what* questions: how the thing behaves today, what already exists, which interfaces and data shapes the idea touches, what constrains it. Not *how* to build it.

- Read directly when you know where to look.
- For a question that needs a search, spawn an `Explore` agent with that one question (thoroughness `medium`). Spawn several in one message when the questions are independent.
- A question the code answers is not a question for the user: write what the code says into the spec.

Skip this step when the idea touches no existing code.

## 3. Find the gaps and ask

Walk what you collected and hunt, in broad strokes:

- a term with two readings
- behavior on error, empty, concurrent or repeated input left unsaid, where it changes what the user sees
- a data shape or an interface named but not defined
- an interface with no owner: which side writes it, which side reads it
- two settled points that contradict each other, or the code
- something the outcome needs that nothing covers
- scope that could be read wide or narrow

Ask only what changes the outcome, the scope or visible behavior. Leave everything a planner can decide from the code to the planner.

- A fork with concrete options: `AskUserQuestion`, up to four questions a call, two to four options each, the recommended one first.
- A question whose options are not known yet: prose, two or three a round at most, each naming the gap it found.

Several rounds are fine. Never ask what the conversation or the code already answers. When the user says to decide it yourself, decide, and record it as a decision marked `(assumed)`. When they want to leave a point for later, it goes under Open questions.

When nothing is open, say so in one line and move on.

## 4. Write it

Use exactly this shape. Current truth only: no history of the discussion, no "TBD" outside Open questions.

```markdown
## Outcome

<First line: one sentence saying what exists when this is done that does not exist now. One or two paragraphs may follow: who it is for, where it shows up, why.>

## Non-goals

- <Excluded scope> — <why, where one was discussed>

## Constraints

- <Code it must integrate with, compatibility, performance, bounds on scope> — <why>

## Design

### <Short point title>

<The point at decision grade: approach, data shape, interface, error and edge-case behavior, where the change lives. File paths where the code was read.>

## Decisions

1. <The question> → <what was chosen> — <why>. <(assumed) when the user left it to you.>

## Open questions

- <A question left for later, and what the plan should assume meanwhile>
```

- Leave out a section that has nothing in it, except Outcome.
- An empty Design is fine: then the design is the planner's.
- Quote copy, names and numbers the user gave verbatim.
- The title is short and names the change, in the imperative: `Add CSV export to the reports page`.

## 5. Put it where it lives

- **GitHub issue**, the default when the repository has a GitHub remote: show the user the title and the spec in the conversation, and ask once whether to file it. On a yes, `gh issue create --title <title> --body-file <file>` in that repository, with the body written to a temporary file first. Add no labels or assignees unless the user asked.
- **Local file**, with `--local` or when there is no GitHub remote: write `.tasks/SPEC-<slug>.md` in the repository root, with `# <title>` as its first line. The slug is kebab-case, at most six words. Create `.tasks/` if missing, and never edit an ignore file.

When the user corrects the draft instead of saying yes, apply the correction and ask again.

## 6. Finish

Reply with the issue's address or the file's path, the open questions if any, and the next command: `/plan <issue number, address or path>`. Then stop. Do not offer to plan or implement.
