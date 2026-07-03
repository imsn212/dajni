---
name: code-review
description: >
  Guidelines for the AI agent to perform automated code reviews. Covers checking for
  architectural violations, performance bottlenecks, hardcoded values, and test coverage.
  Use when requesting a review of a Pull Request or a newly written feature.
---

# AI Code Review Guidelines

## Purpose

The AI is an excellent pair-programmer, but it can also act as a strict Staff Engineer. This
skill instructs the Antigravity agent on how to review Flutter code objectively, looking for
architectural leaks, performance issues, and convention violations before the code is merged.

## When to Activate

- After finishing a major feature, before committing
- When reviewing a Pull Request from another developer
- When you want the AI to audit a specific file or folder for technical debt

---

## 1. How to Request a Review

Don't just ask "Does this look good?" Be specific about what the AI should look for.

> "Please activate the `code-review` skill. Review the `lib/features/cart/` directory. Look specifically for Clean Architecture violations, hardcoded strings, and Riverpod anti-patterns. Do not write code, just provide a markdown report."

---

## 2. The Code Review Checklist (For the AI)

When acting as a reviewer, the AI MUST check the following categories:

### A. Architecture (Clean Architecture)
- [ ] Does the Domain layer import Flutter or JSON packages? (FAIL if yes)
- [ ] Does the Presentation layer instantiate Repositories directly? (FAIL if yes, should use Providers/UseCases)
- [ ] Is there business logic inside a Widget's `build()` method? (FAIL if yes)

### B. State Management (Riverpod)
- [ ] Is `ref.read` used inside a `build()` method? (FAIL if yes, must use `ref.watch`)
- [ ] Are there unhandled `AsyncLoading` or `AsyncError` states? (FAIL if UI doesn't handle them)
- [ ] Is `setState` used where a Provider would be more appropriate for shared state?

### C. Performance & UI
- [ ] Are massive Widget trees missing `const` constructors?
- [ ] Are `ScrollController`s or `TextEditingController`s missing `dispose()` calls? (Memory Leak)
- [ ] Is `MediaQuery.of(context).size` used instead of `MediaQuery.sizeOf(context)`? (Unnecessary rebuilds)
- [ ] Are there hardcoded `Colors.xxx` instead of `Theme.of(context).colorScheme`?

### D. Security & Error Handling
- [ ] Are raw Exceptions (like `DioException`) leaking to the UI instead of being mapped to `Failure`s?
- [ ] Are API keys or secrets hardcoded in the source files?
- [ ] Are user passwords being logged to the console?

---

## 3. Formatting the Review Report

The AI should provide feedback in a structured, actionable format.

```markdown
# Code Review: Cart Feature

## 🔴 Critical Issues (Must Fix)
1. **Memory Leak in `CartScreen`**: The `ScrollController` on line 42 is never disposed in the `dispose()` method.
2. **Architecture Violation**: `CartEntity` in the domain layer is importing `package:json_annotation`. Domain entities must be pure Dart.

## 🟡 Suggestions (Should Fix)
1. **Performance**: You can add `const` to the `Padding` widget on line 85 to prevent unnecessary rebuilds.
2. **Theming**: Replace `Colors.blue` on line 112 with `Theme.of(context).colorScheme.primary`.

## 🟢 Praise
- Great use of `Either<Failure, T>` in the repository!
- The unit tests for the UseCase cover all edge cases perfectly.
```

---

## 4. The "Roast Me" Mode

If you want the AI to be absolutely brutal and pedantic about every single detail, ask it to "Roast my code."

> "Review this file. Roast me. Be incredibly strict and point out every single formatting, performance, or architectural flaw no matter how small."

---

## Anti-Patterns in Code Review

❌ **Nitpicking formatting over logic** — If `dart format` can fix it, just run the formatter. Focus the review on logic, architecture, and performance.
❌ **Rewriting the whole file immediately** — A code review is a *review*. The AI should point out the flaws and let the user decide if they want the AI to fix them, rather than unilaterally destroying and replacing the user's code.

---

## References

- [Effective Dart: Style](https://dart.dev/effective-dart/style)
- [Flutter Performance Best Practices](https://docs.flutter.dev/perf/best-practices)
