---
name: code-review
description: >
  Perform focused Flutter code reviews. Check bugs, regressions, architecture boundaries,
  state management, performance, hardcoded values, accessibility, Arabic/RTL issues, and
  missing tests. Use when reviewing a PR, feature, folder, or recently written code.
---

# Code Review

## Purpose

Act like a strict but useful reviewer. Findings come first, ordered by severity, with file and
line references. Avoid broad compliments unless they help the user understand risk.

## Request Shape

Good review prompt:

```text
Review lib/pages/ads. Focus on controller/service boundaries, UI state handling,
Arabic/RTL layout issues, and missing tests. Do not edit files.
```

For this repository, review against the local `lib/pages/<feature>` convention unless the
user explicitly asks for Clean Architecture migration advice.

## Review Categories

### Correctness

- Crashes, null errors, bad async ordering, stale data, bad navigation.
- Incorrect calculations, wrong filters, wrong persistence behavior.
- Generated files out of sync with source models.

### Architecture

- API/database calls directly inside widgets.
- Feature-specific code placed in global utilities.
- New files ignoring the nearest feature structure.
- Shared abstractions created before real reuse exists.

### State Management

- UI state duplicated across controller and widget.
- Missing loading/error/empty states.
- Controllers not disposing text/scroll/animation resources.
- Async actions allowing double submit or race conditions.

### UI, RTL, And Accessibility

- Hardcoded colors or text styles that bypass theme.
- Layouts that overflow with Arabic, long names, or small screens.
- Physical `left/right` where `start/end` or directional padding is needed.
- Missing semantics for custom tap targets.

### Testing

- Business logic without unit tests.
- Important widget flows without widget tests.
- Tests using real network/database when a fake would be safer.

## Report Format

```markdown
Findings
1. [P1] Short title - path/to/file.dart:42
   Explain the bug, why it matters, and the smallest useful fix.

2. [P2] Short title - path/to/file.dart:88
   ...

Open Questions
- ...

Summary
- Short context only after findings.
```

Use severities:

- `P0`: app/data breaking, security, severe crash.
- `P1`: likely user-facing bug or serious regression.
- `P2`: maintainability/performance issue worth fixing.
- `P3`: polish or optional cleanup.

## Checklist For AI

- [ ] Are findings first and ordered by severity?
- [ ] Does every finding include a concrete file/line reference?
- [ ] Did you review against this repo's `lib/pages/<feature>` structure?
- [ ] Did you check Arabic/RTL and overflow risk for UI changes?
- [ ] Did you mention test gaps and residual risk?
