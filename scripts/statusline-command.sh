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

# Calculate context remaining percentage (approximating auto-compact threshold)
CONTEXT_SIZE=$(echo "$input" | jq -r '.context_window.context_window_size // empty')
CURRENT_TOKENS=$(echo "$input" | jq -r '.context_window.current_usage | (.input_tokens + .cache_creation_input_tokens + .cache_read_input_tokens) // empty')

# Auto-compact buffer (tuned for ~22.5% on 200k context)
AUTOCOMPACT_BUFFER=45000

if [ -n "$CONTEXT_SIZE" ] && [ -n "$CURRENT_TOKENS" ] && [ "$CONTEXT_SIZE" -gt 0 ]; then
  USABLE_SIZE=$(( CONTEXT_SIZE - AUTOCOMPACT_BUFFER ))
  if [ "$USABLE_SIZE" -gt 0 ]; then
    USABLE_REMAINING=$(( USABLE_SIZE - CURRENT_TOKENS ))
    remaining_int=$(( USABLE_REMAINING * 100 / USABLE_SIZE ))
    # Cap at 0 if negative
    [ "$remaining_int" -lt 0 ] && remaining_int=0
    context="${remaining_int}%"
  else
    context="--"
  fi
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
