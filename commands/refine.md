---
model: haiku
allowed-tools: Read, Glob, Grep, Bash(git:*), Bash(ls:*), Bash(tree:*), Bash(pbcopy:*)
description: Refine a prompt using an expert persona and project context
argument-hint: <prompt to refine>
---

Refine the given prompt and output the result in a fenced code block for copy/paste. Do not perform any write actions.

## Arguments

- `$ARGUMENTS` contains the prompt to refine (multiline supported).

## Process

1. **Identify domain and intent**: Read the prompt and determine its subject area (e.g., software architecture, data engineering, UX, DevOps, writing).

2. **Explore project context**: Use `Glob`, `Grep`, `Read`, or `Bash` to understand the current project -- tech stack, patterns, conventions, file structure. This grounds the refinement in reality. Skip this step only if the user explicitly requests a "fast followup" (re-refining an already-refined prompt in the same conversation).

3. **Select expert persona**: Based on the domain, adopt a relevant expert persona (e.g., senior backend engineer, platform architect, staff frontend engineer, data scientist). State the persona briefly before the refined prompt.

4. **Refine the prompt** by improving:
   - Clarity and specificity -- remove ambiguity.
   - Structure -- break into numbered steps or sections if the prompt is complex.
   - Constraints -- add boundaries (scope, format, length, what to avoid).
   - Context -- weave in relevant project details discovered in step 2.
   - Expected output format -- specify what the response should look like.
   - Tone and audience -- match the prompt's intent.

5. **Output**: Print the refined prompt inside a single fenced code block. Nothing else after the code block.

6. **Clipboard**: If the user asked to pipe to clipboard, also run `pbcopy` with the refined prompt.

## Output Format

```
Persona: [Expert role]

[Refined prompt here]
```

## Rules

- Never edit, write, or create files.
- Never execute the refined prompt -- only output it.
- Keep refinements concise. Do not pad with filler.
- Preserve the user's original intent. Do not add goals they did not express.
- No emojis, no selling language.
