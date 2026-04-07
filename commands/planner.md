---
allowed-tools: Bash(git:*), Read, Glob, Grep, Task, AskUserQuestion
description: Create a detailed plan with multiple options for any task
argument-hint: [task description]
---

Create an implementation plan by exploring the codebase, asking clarifying questions, and presenting options with tradeoffs.

## Arguments

- **No arguments** (`/planner`): Prompts "What would you like me to plan?"
- **With task** (`/planner Add dark mode support`): Plans the specified task

## Workflow

1. **Explore context**: Use Task tool with Explore agent to find similar patterns, related files, and existing architecture.

2. **Clarify requirements**: Ask 1-4 questions about scope, constraints, and preferences using AskUserQuestion.

3. **Present options**: Generate 3-4 implementation approaches in a table:

   | Option | Description | Complexity | Files | Pros | Cons |
   |--------|-------------|------------|-------|------|------|
   | A (Recommended) | Brief description | Simple/Medium/Complex | ~X files | 2-3 advantages | 2-3 disadvantages |

4. **Get selection**: Use AskUserQuestion to let user choose an option.

5. **Write detailed plan**: Based on selection, provide step-by-step implementation:
   - File paths and specific changes
   - Order of operations
   - Testing approach
   - Verification checklist

## Examples

```bash
/planner Add user authentication
/planner Refactor API client to use async/await
/planner Investigate dashboard performance issues
```

## Notes

- Explore existing patterns before proposing new ones.
- Use plain language, no emojis, no selling language.
- Complexity: Simple, Medium, or Complex only.
- File counts as estimates: "~5 files" or "10-15 files".
