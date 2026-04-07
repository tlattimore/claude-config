# Claude Configuration Repository

This repository contains shared Claude Code configurations, custom commands, agents, and project instructions.

## Allowed Tools

!allowTool: Write(/tmp/claude-conf/**)

Use `/tmp/claude-conf/` as a sandbox directory whenever you need temporary workspace for experiments, drafts, or intermediate files.

!allowTool: WebSearch
!allowTool: Bash(ls:*)
!allowTool: Bash(pwd:*)
!allowTool: Bash(which:*)
!allowTool: Bash(echo:*)
!allowTool: Bash(date:*)
!allowTool: Bash(whoami:*)
!allowTool: Bash(env:*)
!allowTool: Bash(printenv:*)
!allowTool: Bash(glab:*)
!allowTool: Bash(docker:*)
!allowTool: Bash(docker-compose:*)
!allowTool: Bash(file:*)
!allowTool: Bash(stat:*)
!allowTool: Bash(du:*)
!allowTool: Bash(df:*)
!allowTool: Bash(wc:*)
!allowTool: Bash(tree:*)
!allowTool: Bash(git status:*)
!allowTool: Bash(git log:*)
!allowTool: Bash(git diff:*)
!allowTool: Bash(git branch:*)
!allowTool: Bash(git remote:*)
!allowTool: Bash(git show:*)
!allowTool: Bash(git fetch:*)
!allowTool: Bash(git ls-files:*)
!allowTool: Bash(git rev-parse:*)
!allowTool: Bash(git blame:*)
!allowTool: Bash(git tag:*)
!allowTool: Bash(curl:*)
!allowTool: Bash(ping:*)
!allowTool: Bash(host:*)
!allowTool: Bash(dig:*)
!allowTool: Bash(rg:*)
!allowTool: Bash(grep:*)
!allowTool: Bash(find:*)

## Allowed MCP Servers

### Linear (read-only)

!allowTool: mcp__linear-server__list_comments
!allowTool: mcp__linear-server__list_cycles
!allowTool: mcp__linear-server__get_document
!allowTool: mcp__linear-server__list_documents
!allowTool: mcp__linear-server__get_issue
!allowTool: mcp__linear-server__list_issues
!allowTool: mcp__linear-server__list_issue_statuses
!allowTool: mcp__linear-server__get_issue_status
!allowTool: mcp__linear-server__list_issue_labels
!allowTool: mcp__linear-server__list_projects
!allowTool: mcp__linear-server__get_project
!allowTool: mcp__linear-server__list_project_labels
!allowTool: mcp__linear-server__list_teams
!allowTool: mcp__linear-server__get_team
!allowTool: mcp__linear-server__list_users
!allowTool: mcp__linear-server__get_user
!allowTool: mcp__linear-server__search_documentation

### Figma (read-only)

!allowTool: mcp__figma__get_screenshot
!allowTool: mcp__figma__create_design_system_rules
!allowTool: mcp__figma__get_design_context
!allowTool: mcp__figma__get_metadata
!allowTool: mcp__figma__get_variable_defs
!allowTool: mcp__figma__get_figjam
!allowTool: mcp__figma__get_code_connect_map
!allowTool: mcp__figma__whoami

### Other MCP Servers

!allowTool: mcp__chrome-devtools__*
!allowTool: mcp__sentry__*
!allowTool: mcp__sourcebot__*
!allowTool: mcp__guru__*
