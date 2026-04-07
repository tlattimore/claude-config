---
allowed-tools: Bash(git:*), Bash(npm:*), Bash(yarn:*), Bash(pnpm:*), Bash(bun:*), Bash(cargo:*), Bash(go:*), Bash(make:*), Bash(ruff:*), Bash(eslint:*), Bash(tsc:*), Bash(ls:*), Bash(find:*), Read, Glob, Grep
description: Stage, lint, test, and commit changes with a conventional commit message
argument-hint: [optional context]
---

Create a well-structured git commit for current changes following conventional commit format.

## Arguments

- **No arguments** (`/commit`): Analyze changes and generate commit message.
- **With context** (`/commit fix login redirect`): Use provided context to guide the message.

## Workflow

### 1. Understand Changes

```bash
git status
git diff
git diff --cached
```

### 2. Run Linting and Tests

Detect the project type from config files (`package.json`, `Cargo.toml`, `go.mod`, `pyproject.toml`, `Makefile`) and run:
- Lint: `npm run lint`, `cargo clippy`, `ruff check .`, `go vet ./...`, etc.
- Attempt auto-fix if supported (`--fix`, `ruff check --fix`).
- Stop and report if lint errors remain after auto-fix.
- Run tests related to changed files only. Skip if none found. Stop if tests fail.

### 3. Stage Specific Files

Stage the relevant changed files by name. Do not use `git add -A`.

### 4. Generate Commit Message

Extract the Linear issue ID from the branch name (e.g. `CON-555-my-feature` → `CON-555`).

Format:
```
CON-555: short description in imperative mood

Optional body explaining what and why (not how), wrapped at 72 chars.
```

Rules:
- First line: max 72 characters, imperative mood ("add" not "added").
- No `Co-Authored-By` lines.
- Reference issue ID if present; omit the prefix entirely if no issue ID.

### 5. Commit and Show Result

```bash
git commit -m "$(cat <<'EOF'
<message>
EOF
)"
git log -1 --stat
```

## Error Handling

- **Lint failures**: Attempt auto-fix, report remaining issues, stop if critical.
- **Test failures**: Report output, do not commit.
- **No changes**: Inform user there's nothing to commit.
- **Merge conflicts**: Report conflicts, do not attempt to commit.
