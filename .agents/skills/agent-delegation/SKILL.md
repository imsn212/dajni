---
name: agent-delegation
description: >
  Manage and delegate tasks to background subagents in Antigravity IDE. Covers spawning
  agents for research, running long tests, or implementing isolated features in parallel.
  Use to maximize productivity.
---

# Agent Delegation & Subagents

## Purpose

Antigravity IDE allows the primary AI agent to spawn *Subagents*. Subagents are independent
instances of the AI that can run tasks in the background in parallel. This skill teaches you
when and how to instruct the primary agent to delegate work, drastically speeding up
development time for isolated or research-heavy tasks.

## When to Activate

- When you need to research a new package or API while continuing to code
- Running extensive test suites that take a long time
- Refactoring multiple isolated files simultaneously
- Writing documentation for a large module

## When NOT to Activate

- When tasks are highly interdependent (e.g., Agent A cannot write the UI until Agent B finishes the API client).
- For very small, quick edits (spawning an agent takes time; it's overkill for a 2-line change).

---

## 1. How to Delegate (Prompt Examples)

You must explicitly tell the primary agent to use a subagent.

### Research Tasks
> "I need to integrate a payment gateway, but I'm not sure if we should use Stripe or Razorpay. Please spawn a subagent to research both packages on pub.dev, compare their Flutter support, and write a summary artifact. Meanwhile, let's keep working on the UI."

### Parallel Refactoring
> "We need to update all our Repositories to use the new `Either<Failure, T>` return type. There are 4 repositories. Please spawn 2 subagents. Assign subagent A to refactor the Auth and User repos, and subagent B to refactor the Cart and Product repos."

### Documentation Generation
> "Spawn a subagent to read through `lib/features/auth` and generate a `README.md` explaining the authentication flow. While it does that, let's move on to the next task."

---

## 2. Managing Subagent Context

Subagents start with a blank slate. They do not know what you and the primary agent were just talking about unless the primary agent tells them.

**Crucial Instruction for the Primary Agent:**
> "When you spawn the subagent, make sure to pass it the `implementation_plan.md` and tell it specifically that we are using Riverpod and Clean Architecture."

---

## 3. Handling Subagent Returns

When a subagent finishes, it returns a report to the primary agent. 

**Reviewing the work:**
Always instruct the primary agent to review the subagent's work before moving on.
> "Once the subagent finishes writing the unit tests, please review its code to ensure it followed our `mocking` skill guidelines."

---

## 4. The Schedule Tool (Waiting for Agents)

If you spawn multiple subagents and have nothing else to do, you need to wait. The primary agent can use the `schedule` tool to wait for them.

> "Spawn the subagents to handle the refactoring. Then, use the `schedule` tool to set a 5-minute timer. Go idle. When they finish (or the timer wakes you up), report back to me with the results."

---

## Anti-Patterns

❌ **Delegating conflicting file edits** — Never tell Subagent A to edit `main.dart` and Subagent B to edit `main.dart` at the same time. They will overwrite each other or cause merge conflicts. Assign them isolated domains.
❌ **Vague subagent tasks** — Telling a subagent "Fix the bugs in the app" will result in chaos. Subagent tasks must be highly specific ("Run flutter analyze and fix all missing trailing commas").
❌ **Forgetting to check the work** — Subagents can hallucinate just like the main agent. Always verify their commits or code changes.

---

## Implementation Checklist

- [ ] Subagents are used for parallelizable, isolated tasks (research, docs, isolated refactors).
- [ ] The primary agent provides the subagent with full context (paths, architecture rules) in its prompt.
- [ ] Subagents are not assigned overlapping files to edit simultaneously.
- [ ] The primary agent reviews the subagent's return report for quality assurance.

---

## References

- [Antigravity IDE Subagent Architecture](https://antigravity.dev/docs/subagents)
