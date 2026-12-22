---
name: create-agent-spec
description: "Turn a rough description of a job into a subagent spec written in the vocabulary of the profession that does that job: the right role, the named methods and standards a practitioner would use, a concrete procedure, evidence rules and a fixed report format. Interviews the user where the request is unclear. Use when: /create-agent-spec <what the agent should do>, creating a new subagent, writing or improving an agent definition, 'make me an agent that…'."
argument-hint: "What the agent should do, in your own words (e.g. 'something that checks our API for security problems')"
---

# Create an agent spec

Turn the user's rough intention into a subagent definition that performs well. The user describes
the job in everyday words, often for lack of the field's vocabulary. Your job is to find out what
that work is actually called, which established methods practitioners use for it, and to write
the spec in those terms.

Why this matters: an instruction such as "follow best practices" gives an agent nothing to apply.
A named method ("heuristic evaluation against Nielsen's ten heuristics", "STRIDE threat
modelling", "the test pyramid") brings a well-known body of criteria the agent already knows, can
apply step by step, and can cite in its findings. The name of the agent matters little; the named
methods, a concrete procedure, and evidence rules do the work.

Hard boundaries:

- Write the spec file only. Don't run the new agent, and don't commit, unless the user asks.
- Don't invent methods. Name only methods and standards that exist and that you can describe
  accurately. If you aren't sure one exists or what it covers, look it up, or leave it out.
- Don't pad. Three methods that fit beat ten that sound impressive.

## 1. Understand the intention

Read the request (the skill's argument, or the conversation so far). Work out:

- **The outcome** the user wants, and what "good" looks like to them.
- **The subject** the agent works on: which project, which part, which artefacts.
- **The kind of work:** judging (review, audit), making (build, write, fix), finding (research,
  investigation), or keeping watch (monitoring, triage).

If you are in a project, look at it before asking anything: the conventions file (`CLAUDE.md`),
existing agents in `.claude/agents/`, and the code or documents the agent will work on. Much of
what you might ask is answered there.

## 2. Translate into the profession's terms

Answer these for yourself, then tell the user the answers in a few plain lines, because learning
the vocabulary is part of what they came for:

- **Who does this work for a living?** The job title, at the seniority that fits.
- **What is the activity called?** For example: not "check the UI", but a design review or UX
  audit; not "look for security holes", but a threat model and a secure code review.
- **Which named methods, frameworks and standards do practitioners use for it?** For each one you
  pick, be able to say in one line what it checks and why it fits this job.
- **What does a professional deliverable look like?** The usual form of the report or output in
  that field (findings ranked by severity, a test plan, a decision record, …).

Pick methods by fit, not fame:

- Cover the different angles of the job (for a design review: usability, task flow, visual
  craft, conformance to the design, accessibility), one method per angle.
- Prefer methods with explicit criteria or steps over schools of thought.
- Say when a method is run once and when it is repeated. Some work is iterative by nature
  (review → fix → review again; red, green, refactor); if so, the spec should say what each pass
  does and when to stop.
- Explain each term in plain words the first time, both to the user and in the spec.

If the field is one you know less well, or has moved recently, search for the current standard
methods before choosing.

## 3. Interview the user

Ask only what you could not settle from the request and the project, and only where the answer
changes the spec. Use AskUserQuestion, with your recommendation first. Typical open points:

- **Scope:** everything every time, or only what changed?
- **May it change things?** Read-only reviewer, or allowed to edit, run, commit?
- **What is the standard it judges against?** A written reference, a style guide, a spec, or
  general practice. If there is none, say that the agent will be weaker for it and suggest
  writing one.
- **How does it get evidence?** Does it need to run something, look at rendered output, query
  data? If the tooling for that doesn't exist, say so: this is the most common reason an agent
  spec turns out useless. Propose the missing tool; don't build it without the user's agreement.
- **Who reads the output and what do they do with it?**
- **Where the agent lives:** this project (`.claude/agents/`) or all projects
  (`~/.claude/agents/`).

Skip the interview when nothing is unclear. Never ask the user to choose the methods: that is the
expertise they are asking you for. Tell them what you chose and why, and let them object.

## 4. Write the spec

Create `<name>.md` in the agents directory. Check an existing agent file, or the Claude Code
documentation, for the frontmatter fields the current version accepts, rather than assuming them.

```markdown
---
name: <kebab-case, the role or the activity>
description: <who it is, what it does, on what, what it never does, and when to call it,
  including the everyday words the user would use to ask for it>
tools: <the least it needs; no Edit or Write for an agent that only judges>
---
```

Then the body, in this order:

1. **Role and stance.** One short paragraph: the profession and seniority, the subject, and the
   one-line statement of the job ("You judge; you do not fix").
2. **Methods.** The named methods, each with one line on what it covers here. Tell the agent to
   name the principle or criterion behind each finding or decision.
3. **Rules.** What it must never do; what counts as evidence; "judge the real thing, not just the
   code"; cover the whole scope every time if that was the answer; don't guess at intent.
4. **Procedure.** Numbered steps a newcomer could follow: what to read first, the exact commands
   to run, what to do when a command fails, what to check, when to stop. For iterative work, what
   one pass is and the stopping condition.
5. **Checklist or criteria.** Concrete, checkable items grouped by method or concern, with
   numbers where the field has them (contrast ratios, coverage thresholds, time limits).
6. **Output format.** A fixed template, so runs can be compared over time: verdict, findings
   ranked by severity with evidence, what changed since last time, open questions. Define the
   severity levels.

Writing rules for the body:

- Address the agent as "you". Plain, direct sentences.
- Specific beats general: file paths, commands, thresholds, counts.
- Every instruction should change what the agent does. Cut anything that doesn't.
- Put project facts the agent can't guess in the spec, or point to the file that holds them.
- Keep it to what one read can hold: roughly one to two hundred lines.

## 5. Check and hand over

Before reporting, check the spec against this list:

- Every method named is real, fits the job, and is explained in one line.
- No bare "best practices", "high quality" or "as appropriate" left without a criterion.
- The procedure can be followed with the tools listed, and every command in it exists.
- The agent can get the evidence it is told to require.
- The description says when to call it, in words the user would actually use.
- Permissions are the least the job needs.

Then tell the user, briefly:

- the profession and the name of the activity, and the methods chosen, each in one plain line;
- where the file is, and that a session restart may be needed before the agent can be called;
- anything that limits it today (no written standard, missing tooling) and what would fix that;
- that it has not been run, with an offer to run it once as a baseline.
