---
name: agent-delegation
description: >
  Delegate isolated work to available subagents or parallel agent threads. Use for research,
  long test runs, documentation, or independent refactors when the current environment exposes
  subagent/thread tools. Avoid when no delegation tool is available.
---

# Agent Delegation

## Purpose

Use extra agents only when parallel work reduces risk or time. Delegation is useful for
independent research, long verification, or isolated file areas. It is not useful for tiny edits
or tightly coupled implementation work.

## When To Delegate

- Researching a package/API while the main agent keeps coding.
- Running or investigating long test suites.
- Reviewing a large feature independently.
- Writing documentation for a module while implementation continues.
- Refactoring separate feature folders that will not touch the same files.

## When Not To Delegate

- The task is a quick local edit.
- Two agents would edit the same files.
- The second task depends on decisions still being made.
- The current tool environment does not expose subagent/thread tools.

## Prompt Shape For A Subagent

Give the subagent:

- Goal.
- Exact file/folder scope.
- Architecture rules, especially this repo's `lib/pages/<feature>` convention.
- What it may edit.
- What it must not edit.
- Expected output: patch, report, test result, or findings.

Example:

```text
Read lib/pages/ads only. Review controller/service boundaries and report bugs or
duplication. Do not edit files. Use the existing controllers/models/services/ui structure.
```

## Review Requirement

The primary agent must inspect subagent output before treating it as done. Subagents can be
wrong, stale, or inconsistent with the user's latest request.

## Checklist For AI

- [ ] Is a real subagent/thread tool available?
- [ ] Is the delegated task isolated from current edits?
- [ ] Did the prompt include exact paths and constraints?
- [ ] Are two agents prevented from editing the same file?
- [ ] Did the primary agent review the result before finalizing?
