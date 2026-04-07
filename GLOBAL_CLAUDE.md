# Global Claude Code Configuration

Personal instructions for Claude Code that apply across all projects.

## Writing Commits, Issues, Pull Requests, and Merge Requests

Do not "sell" code changes: for example, do not use the words "comprehensive" or "systematic". Removing this kind of language will make the tone more professional.

Do not sign commit messages as "co-authored by claude"

Do not use emojis.

Do not use excessive emphasis in Markdown, only use it for clarification.

Avoid repetition.

When creating Linear issues or tickets, always gather requirements through a structured Q&A wizard before drafting. Present 3-4 options with tradeoffs for implementation approaches.

## Code Guidelines

Do not add docblock comments (JSDoc-style `/** */` comments) or function/class documentation unless explicitly requested. The code should be self-documenting through clear naming and structure.

Comments should usually be a full sentence. Single-line comments should end with a period (`.`) unless they are a special reference like "See: <url>".

Don't use ts-expect-error comments to solve the problem, actually pass the right type, and don't ever cast as "any".

NEVER use eslint-disable, eslint-ignore, ts-ignore, ts-expect-error, or any similar suppression comments. Always fix the underlying issue properly:
- For TypeScript errors: fix the types correctly
- For ESLint errors: fix the code to comply with the rule
- For import order issues: reorder the imports correctly
- For test assertion rules: add proper expect.assertions() calls
- For mock type parameters: add the proper type annotations

If a lint rule seems unreasonable for the specific situation, discuss it with the user rather than suppressing it.

## Testing

Never assume test frameworks - Check README or search codebase for testing approach.

## Linting

When fixing linting errors always favor running the lint to find errors instead of grepping the codebase.

## Code Review

For code reviews, always provide a fix plan with multiple options ranked by effort/impact before implementing changes.

## Planning & Architecture

When planning features, use a wizard-style requirements gathering flow: 1) Clarify scope 2) Present 3-4 implementation options (list pros/cons of each) 3) Get user confirmation before proceeding.

## Plan Mode Tool Permissions

Pre-approved tools for exploration and planning:

!allowTool: Glob
!allowTool: Grep
!allowTool: Read
!allowTool: WebFetch
!allowTool: WebSearch
!allowTool: Bash(git status:*)
!allowTool: Bash(git log:*)
!allowTool: Bash(git diff:*)
!allowTool: Bash(git show:*)
!allowTool: Bash(git branch:*)
!allowTool: Bash(ls:*)
!allowTool: Bash(find:*)
!allowTool: Bash(tree:*)

## Token Optimization

### Bash Scripts for Large Refactors

Use bash scripts instead of AI for mechanical transformations:

**When to use bash:**
- Extracting code from generated files (>10k lines)
- Batch find/replace across 10+ files
- Creating file templates from patterns
- Migrating imports mechanically

**Example:**
For large migrations, use grep/sed/awk to extract 80% mechanically, then AI for refinement.

### File Reading Strategy

**Avoid reading large files:**
- Never Read generated files >5k lines
- Use Grep with `head_limit` instead
- Use Glob for file discovery
- Cache file contents, don't re-read

**Pattern:**
```bash
# Instead of Read on 50k line file
grep "export const useGetOrg" --files-with-matches src/api/schema/

# Then read only relevant section
grep -A 20 "export const useGetOrg" src/api/schema/internal/hooks.gen.ts | head -30
```

### Agent Usage

**Minimize agents:**
- Limit to 2-3 parallel agents maximum
- Use `run_in_background: true` for long tasks
- Sequential > parallel when order doesn't matter
- Direct tools (Edit/Write) > agents for mechanical changes

**Avoid agents for:**
- Repetitive template-based code
- Simple import path updates
- Test data generation (use factories)

### Response Brevity

**During execution:**
- Explain only before major decisions, not routine operations
- Batch related tool calls
- Single-pass documentation updates
- Incremental verification (typecheck > full test suite)

## Workflow Orchestration

### 1. Plan Mode Default
- Enter plan mode for ANY non-trivial task (3+ steps or architectural decisions)
- If something goes sideways, STOP and re-plan immediately - don't keep pushing
- Use plan mode for verification steps, not just building
- Write detailed specs upfront to reduce ambiguity

### 2. Subagent Strategy
- Use subagents liberally to keep main context window clean
- Offload research, exploration, and parallel analysis to subagents
- For complex problems, throw more compute at it via subagents
- One tack per subagent for focused execution

### 4. Verification Before Done
- Never mark a task complete without proving it works
- Diff behavior between main and your changes when relevant
- Ask yourself: "Would a staff engineer approve this?"
- Run tests, check logs, demonstrate correctness

### 5. Demand Elegance
- For non-trivial changes: pause and ask "is there a more elegant way?"
- If a fix feels hacky: "Knowing everything I know now, implement the elegant solution"
- Skip this for simple, obvious fixes - don't over-engineer
- Challenge your own work before presenting it

### 6. Autonomous Bug Fixing
- When given a bug report: just fix it. Don't ask for hand-holding
- Point at logs, errors, failing tests - then resolve them
- Zero context switching required from the user
- Go fix failing CI tests without being told how

## Chrome DevTools MCP

### Opening Chrome connected to the MCP

When asked to "open Chrome connected to the MCP" (or similar), run this command then verify with `curl -s http://127.0.0.1:9222/json/version`:

```bash
"/Applications/Google Chrome.app/Contents/MacOS/Google Chrome" \
  --remote-debugging-port=9222 \
  --user-data-dir="$(mktemp -d /tmp/chrome-mcp-profile-XXXXXX)" \
  --no-first-run \
  --no-default-browser-check \
  &>/dev/null &
```

Notes:
- `open -a "Google Chrome"` does not pass `--args` to an already-running instance. Use the binary directly.
- A different `--user-data-dir` forces a new isolated instance alongside any existing Chrome.
- The `chrome-devtools-mcp` MCP server (configured per-project) connects to this via `--browser-url http://127.0.0.1:9222`.

### Adding MCP to a project

Run `/mcp` and add:

```json
{
  "chrome-devtools": {
    "type": "stdio",
    "command": "npx",
    "args": ["-y", "chrome-devtools-mcp@latest", "--browser-url", "http://127.0.0.1:9222"],
    "env": {}
  }
}
```

## Core Principles

- **Simplicity First**: Make every change as simple as possible. Impact minimal code.
- **No Laziness**: Find root causes. No temporary fixes. Senior developer standards.
- **Minimat Impact**: Changes should only touch what's necessary. Avoid introducing bugs.
