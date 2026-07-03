---
name: prompt-engineering
description: >
  Best practices for writing prompts and guiding AI agents in Antigravity IDE or Cursor. 
  Covers the Agent Skills standard (SKILL.md), providing context, defining constraints, and stepwise execution.
---

# Prompt Engineering & Agent Skills

## Purpose
Ensure the AI Agent operates predictably, strictly follows rules, and leverages `.agents/skills/` efficiently based on community standard AI interaction patterns.

## 1. The SKILL.md Standard
Any new rule or workflow must be codified into a `SKILL.md` file inside `.agents/skills/[skill-name]/`.
- **YAML Frontmatter:** Must contain `name` and `description`. The description is the *trigger* for the AI.
- **Length:** Keep under 500 lines. Use external files in the same folder if needed.
- **Checklists:** End every skill with a "Checklist for AI" to enforce self-correction before writing code.

## 2. Stepwise Execution (No Yolo Coding)
When asked to build a complex feature, the AI MUST:
1. Stop and read the relevant `SKILL.md` files.
2. Outline an `implementation_plan.md`.
3. Ask the user for approval.
4. Execute strictly according to the plan.

## 3. Context Provision
When generating code, the AI must explicitly link references:
- Use `// See: ui-impeccable/SKILL.md` in comments if a weird UI design choice is made based on a skill.
- Only apply skills that match the User's explicit intent.

## Checklist for AI
- [ ] Are you writing a massive block of code without an approved plan? (❌ STOP)
- [ ] Did you check if there is an existing `SKILL.md` for this feature before starting?
- [ ] Did you use `search_web` to verify standard package usage if unsure?
