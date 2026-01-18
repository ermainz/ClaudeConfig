#!/bin/bash

# Read JSON input from stdin
input=$(cat)

# Extract current directory
cwd=$(echo "$input" | jq -r '.workspace.current_dir')

# Replace home directory with ~
display_cwd="${cwd/#$HOME/~}"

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
GREEN='\033[32m'
ORANGE='\033[33m'
RED='\033[31m'
RESET='\033[0m'

# Determine context color based on remaining percentage
if [ -n "$remaining_int" ] && [ "$remaining_int" -gt 40 ]; then
  CONTEXT_COLOR="$GREEN"
elif [ -n "$remaining_int" ] && [ "$remaining_int" -gt 20 ]; then
  CONTEXT_COLOR="$ORANGE"
else
  CONTEXT_COLOR="$RED"
fi

# Build status line: blue_cwd :worktree (branch) colored_context
printf "${BLUE}%s${RESET}" "$display_cwd"
printf " :%s" "$worktree"
if [ -n "$branch" ]; then
  printf " (%s)" "$branch"
fi
printf " ${CONTEXT_COLOR}%s${RESET}\n" "$context"
