---
allowed-tools: Bash(git:*), Bash(glab:*), Read, Glob, Grep, mcp__linear-server__*, AskUserQuestion
description: Push to origin and create/update a GitLab MR with Linear integration
argument-hint: "[draft|ready] [additional context]"
---

Push to origin and create or update a GitLab Merge Request with Linear issue integration.

## Arguments

- **No arguments** (`/push`): Push and prompt for MR status (draft or ready)
- **With status** (`/push draft`): Push and create/update MR as draft
- **With status and context** (`/push ready fixes auth bug`): Push ready MR with context for description

## Workflow

### 1. Check Current State

First, analyze the repository state:

```bash
git status
git branch --show-current
git log --oneline -10
git remote -v
```

Identify:
- Any uncommitted changes (warn user)
- Current branch name
- Recent commits for MR description
- Remote repository URL (to detect monorepo setups)

### 2. Push to Origin

```bash
git push -u origin <branch-name>
```

**If push fails due to diverged history** (and NOT on protected branch):
1. Explain the situation clearly to the user
2. Show what commits would be overwritten: `git log origin/<branch>..HEAD` and `git log HEAD..origin/<branch>`
3. **NEVER force push without explicit user confirmation** - use `AskUserQuestion` tool
4. Wait for user to explicitly confirm (e.g., "yes", "confirm"). If confirmed, use `git push --force-with-lease`
5. If user declines or doesn't respond clearly, abort and suggest alternatives (rebase, merge, new branch)

### 3. Create or Update Merge Request

Check if MR already exists:
```bash
glab mr list --source-branch=<branch-name>
```

**If MR exists:**
- Check current status (draft or not)
- If user wants to change status, update it:
  ```bash
  glab mr update <mr-iid> --ready  # Mark as ready for review
  ```

**If no MR exists:**

Determine MR status from `$ARGUMENTS` or ask user:
- **Draft**: Work in progress, not ready for review
- **Ready**: Ready for code review

Generate default MR content by analyzing commits:
1. Analyze commit messages to draft a conventional commit style title: `<linear-issue-id>: <short description>`
2. Generate description with:
```
### Proposed changes
<summary of what was done>

### Testing
<straight forward testing instructions
```
3. Follow existing template format (no overselling, plain language)

Present approval wizard to user using `AskUserQuestion`:
1. Show the default title and ask if they want to use it or customize
2. Show the default description preview and ask if they want to use it or customize
3. For each question:
   - Header: "MR Title" or "MR Body"
   - Question text includes the default value
   - Options: "Use default (Recommended)" or "Customize"
   - If user selects "Customize", they can provide custom text via "Other" input

Parse user responses:
- If "Use default" selected: use the generated defaults
- If "Customize" selected: use the text from "Other" field
- If "Other" was selected directly: use that custom text

Create the MR with approved content:
```bash
# For draft MR
glab mr create --draft --push \
  --title "<approved-title>" \
  --description "$(cat <<'EOF'
<approved-description>
EOF
)"

# For ready MR (remove --draft)
glab mr create --push \
  --title "<approved-title>" \
  --description "$(cat <<'EOF'
<approved-description>
EOF
)"
```

**Note**: Do NOT use `--fill` together with `--title` or `--description` - they are mutually exclusive. Use `--fill` only when you want glab to auto-generate title/description from commits.

### 4. Show Result

Display the created/updated MR:
```bash
glab mr view --web
```

Or show MR details:
```bash
glab mr view
```

## Examples

### Push as Draft
```
/push draft
```
Creates a draft MR, indicating work is still in progress.

### Push Ready for Review
```
/push ready
```
Creates an MR ready for code review.

### Push with Context
```
/push ready implements user session timeout
```
Creates a ready MR with the provided context used in the description.

## Error Handling

- **Uncommitted changes**: Warn user, suggest committing first (can use `/commit`)
- **No commits ahead of remote**: Inform user there's nothing to push
- **Push rejected (diverged)**:
  - On protected branch → explain and stop, never offer force push
  - On personal branch → **require explicit user confirmation** before force push (use AskUserQuestion)
- **Force-with-lease rejected**: Remote has new commits you haven't fetched. Run `git fetch`, review new commits with `git log HEAD..origin/<branch>`, then ask user how to proceed (rebase or force push)
- **No remote configured**: Help user set up the remote
- **MR already exists**: Update existing MR instead of creating new one

## Notes

- Force push uses `--force-with-lease` which is safer than `--force` as it fails if remote has commits you haven't fetched
