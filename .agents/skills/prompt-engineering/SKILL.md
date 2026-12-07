---
name: prompt-engineering
description: >
  Write effective prompts and maintain .agents/skills instructions for Codex, Cursor, or
  other coding agents. Use when creating or updating SKILL.md files, defining agent rules,
  converting repeated feedback into reusable guidance, or improving planning/execution prompts.
---

# Prompt Engineering And Agent Skills

## Purpose

Turn repeated preferences into durable instructions that are easy for an AI coding agent to
apply. A good prompt or skill is specific enough to guide behavior, but short enough to stay
usable.

## Skill Writing Rules

- Keep `SKILL.md` focused on actions and decisions, not long essays.
- Put only `name` and a clear `description` in frontmatter unless extra metadata is required.
- The description should say when the skill should trigger.
- Prefer examples that match the current codebase.
- End with a checklist the agent can actually verify.
- Move long references into `references/` instead of bloating `SKILL.md`.

## Prompt Template For Coding Tasks

```text
Goal:
[What should change?]

Context:
[Files, feature area, constraints, screenshots, data examples]

Rules:
[Architecture/style/testing requirements]

Acceptance:
[How we know it is done]
```

## Good Agent Instructions

- Name the exact feature area or files when possible.
- Say whether the agent should edit code, only review, or only plan.
- Include the preferred project convention, such as `lib/pages/<feature>/controllers/models/services/ui`.
- Mention testing expectations: analyze, unit tests, widget tests, or manual verification.
- Keep "do not" rules rare and important.

## Maintaining This Repo's Skills

- Update skills when feedback repeats more than once.
- Prefer repository-specific guidance over generic Flutter ideals.
- Avoid telling agents to migrate architecture unless the user explicitly asks.
- Keep encoding clean UTF-8; avoid mojibake such as broken checkmark/cross characters.

## Checklist For AI

- [ ] Is the prompt/skill clear about when it applies?
- [ ] Does it match the current repository conventions?
- [ ] Is it shorter than the problem it solves?
- [ ] Does it include concrete acceptance criteria or a checklist?
- [ ] Are examples current and free of stale tool names?
