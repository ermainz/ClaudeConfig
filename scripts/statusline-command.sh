#!/bin/bash

# Read JSON input from stdin
input=$(cat)

# Extract current directory
cwd=$(echo "$input" | jq -r '.workspace.current_dir')

# Replace home directory with ~
display_cwd="${cwd/#$HOME/\~}"

# Get git worktree name (basename of the directory)
worktree=$(basename "$cwd")

# Get git branch name
branch=$(git -c core.useBuiltinFSMonitor=false -C "$cwd" rev-parse --abbrev-ref HEAD 2>/dev/null || echo '')

# Get context remaining percentage
remaining=$(echo "$input" | jq -r '.context_window.remaining_percentage // empty')
if [ -n "$remaining" ]; then
  remaining_int=$(printf '%.0f' "$remaining")
  context="${remaining_int}%"
else
  context="--"
fi

# ANSI color codes
BLUE='\033[34m'
ORANGE='\033[33m'
RESET='\033[0m'

# Build status line: blue_cwd :worktree (branch) orange_context
printf "${BLUE}%s${RESET}" "$display_cwd"
printf " :%s" "$worktree"
if [ -n "$branch" ]; then
  printf " (%s)" "$branch"
fi
printf " ${ORANGE}%s${RESET}\n" "$context"
