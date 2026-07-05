#!/bin/bash
set -euo pipefail

# Read JSON payload from stdin
INPUT_JSON=$(cat)

# Parse JSON from stdin using a robust multiline read pattern
{
  read -r STATE
  read -r MODEL_NAME
  read -r MODEL_ID
  read -r USED_PCT
  read -r REM_PCT
  read -r INPUT_TOKENS
  read -r OUTPUT_TOKENS
  read -r CTX_LIMIT
  read -r VCS_BRANCH
  read -r VCS_DIRTY
} <<< "$(
  echo "$INPUT_JSON" | jq -r '
    (.agent_state // "idle"),
    (.model.display_name // ""),
    (.model.id // ""),
    (.context_window.used_percentage // 0),
    (.context_window.remaining_percentage // 100),
    (.context_window.total_input_tokens // 0),
    (.context_window.total_output_tokens // 0),
    (.context_window.context_window_size // 0),
    (.vcs.branch // ""),
    (.vcs.dirty // false)
  ' 2>/dev/null || printf "idle\n\n\n0\n100\n0\n0\n0\n\nfalse"
)"

# Define styling/colors
RESET="\033[0m"
BOLD="\033[1m"
DIM="\033[2m"

# Foreground Colors
CYAN="\033[36m"
GREEN="\033[32m"
YELLOW="\033[33m"
MAGENTA="\033[35m"
RED="\033[31m"
BLUE="\033[34m"
GRAY="\033[90m"

# Map state to icon/color
STATE_ICON="●"
STATE_COLOR=$GREEN
if [ "$STATE" = "thinking" ]; then
  STATE_ICON="◆"
  STATE_COLOR=$YELLOW
elif [ "$STATE" = "working" ]; then
  STATE_ICON="⚙"
  STATE_COLOR=$BLUE
elif [ "$STATE" = "error" ]; then
  STATE_ICON="✖"
  STATE_COLOR=$RED
fi

# Format model name (fallback to model ID if display name is empty)
MODEL="${MODEL_NAME:-$MODEL_ID}"
if [ -z "$MODEL" ]; then
  MODEL="Gemini"
fi

# Calculate used tokens
TOTAL_USED=$((INPUT_TOKENS + OUTPUT_TOKENS))

# Helper to format token counts compactly (e.g. 1.2k / 1.0M)
format_num() {
  local num=$1
  if [ "$num" -ge 1000000 ]; then
    echo "$((num / 1000000)).$(((num % 1000000) / 100000))M"
  elif [ "$num" -ge 1000 ]; then
    echo "$((num / 1000)).$(((num % 1000) / 100))k"
  else
    echo "$num"
  fi
}


USED_FMT=$(format_num $TOTAL_USED)
LIMIT_FMT=$(format_num $CTX_LIMIT)

# Format remaining token percentage with appropriate status colors
PCT_COLOR=$GREEN
if [ "$REM_PCT" -lt 20 ]; then
  PCT_COLOR=$RED
elif [ "$REM_PCT" -lt 50 ]; then
  PCT_COLOR=$YELLOW
fi

# Build status segments
STATUS=""

# 1. State segment
STATUS="${STATUS}${STATE_COLOR}${BOLD}${STATE_ICON} ${STATE}${RESET} "

# 2. Divider
STATUS="${STATUS}${GRAY}│${RESET} "

# 3. Model segment
STATUS="${STATUS}${CYAN}${BOLD}🤖 ${MODEL}${RESET} "

# 4. Divider
STATUS="${STATUS}${GRAY}│${RESET} "

# 5. Token usage & remaining percentage
STATUS="${STATUS}${PCT_COLOR}${BOLD}📊 ${REM_PCT}% rem.${RESET} ${DIM}(${USED_FMT}/${LIMIT_FMT})${RESET} "

# 6. VCS Segment (if inside a Git repo)
if [ -n "$VCS_BRANCH" ]; then
  STATUS="${STATUS}${GRAY}│${RESET} "
  VCS_COLOR=$MAGENTA
  if [ "$VCS_DIRTY" = "true" ]; then
    VCS_COLOR=$YELLOW
    STATUS="${STATUS}${VCS_COLOR}🌿 ${VCS_BRANCH}*${RESET}"
  else
    STATUS="${STATUS}${VCS_COLOR}🌿 ${VCS_BRANCH}${RESET}"
  fi
fi

# Print the formatted status line to stdout
echo -e "$STATUS"
