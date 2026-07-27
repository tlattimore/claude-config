---
allowed-tools: Bash(glab:*), Bash(git:*), Read, Edit, Write, Glob, Grep
description: Address unresolved comments on a GitLab merge request
argument-hint: [mr-number|mr-url] [additional context]
---

Address unresolved inline comments and discussions on a GitLab merge request.

## Arguments

- **No arguments** (`/mr-comments`): Automatically detect and use the MR for the current branch
- **MR number** (`/mr-comments 123`): Address comments on MR !123
- **MR URL** (`/mr-comments https://gitlab.com/org/project/-/merge_requests/123`): Address comments using the MR URL
- **MR with context** (`/mr-comments 123 use option A from comment`): Address MR with additional implementation guidance
- **Context only** (`/mr-comments prefer async approach`): Use current branch's MR with the provided implementation context

When additional context is provided in `$ARGUMENTS`, use it to guide implementation decisions when addressing comments.

## Usage Examples

```bash
# Current branch's MR
/mr-comments

# Specific MR by number
/mr-comments 123

# Specific MR by URL
/mr-comments https://gitlab.com/org/project/-/merge_requests/123

# MR with implementation preference
/mr-comments 123 use the reactive approach suggested in the comments

# Current MR with context
/mr-comments implement using option B
```

## Instructions

1. **Determine MR number:**
   - If `$ARGUMENTS` is empty or doesn't start with a number/URL: fetch current branch's MR using `glab mr view --json iid -q .iid`
   - If `$ARGUMENTS` starts with a number: extract that as the MR number
   - If `$ARGUMENTS` starts with a URL: extract the MR number from the URL path
   - Extract any additional context from `$ARGUMENTS` (text after the MR number/URL) for implementation guidance

2. Fetch unresolved discussions using:
   ```
   glab api "projects/<project-path>/merge_requests/<mr>/discussions?per_page=100" | jq '.[] | select(.notes[0].resolvable == true and .notes[0].resolved == false)'
   ```
   Get the project path from the git remote origin URL.

2. For each unresolved comment:
   - Read the relevant file and understand the context
   - Determine if a code change is needed
   - If code changes are required:
     - make the fix
     - ensure it's already covered by test or tests
     - lint-fix the code
     - commit
     - push

3. Summarize what was done for each comment.


## Guidelines

- Make minimal, focused changes that directly address the feedback
- Use a single commit for the MR as much as possible, with a conventional complete detail of what's been done in the commit as description
- If a comment suggests a change you disagree with, explain your reasoning
- Do not respond to comments in GitLab for me. Ever. Give me a summary of each change, one comment at a time, so I can respond if necessary.
