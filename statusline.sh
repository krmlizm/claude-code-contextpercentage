#!/bin/bash
INPUT=$(cat)
TRANSCRIPT=$(echo "$INPUT" | jq -r '.transcript_path')
TRANSCRIPT_DIR=$(dirname "$TRANSCRIPT")

if [ -f "$TRANSCRIPT" ] && [ -d "$TRANSCRIPT_DIR" ]; then
  # Get the LAST message's usage (most recent context state)
  LAST_USAGE=$(cat "$TRANSCRIPT" | jq -s 'last | .message.usage // {}' 2>/dev/null)

  # Extract token counts from last message
  INPUT_TOKENS=$(echo "$LAST_USAGE" | jq '.input_tokens // 0')
  OUTPUT_TOKENS=$(echo "$LAST_USAGE" | jq '.output_tokens // 0')
  CACHE_READ=$(echo "$LAST_USAGE" | jq '.cache_read_input_tokens // 0')
  CACHE_CREATE=$(echo "$LAST_USAGE" | jq '.cache_creation_input_tokens // 0')

  # Context calculation matching Claude Code:
  # Total used = cache_read + cache_create + input + output
  CONTEXT_USED=$((CACHE_READ + CACHE_CREATE + INPUT_TOKENS + OUTPUT_TOKENS))
else
  CONTEXT_USED=0
fi

# Budget and remaining (subtract 45k autocompact buffer)
CONTEXT_BUDGET=200000
AUTOCOMPACT_BUFFER=45000
FREE_SPACE=$((CONTEXT_BUDGET - CONTEXT_USED - AUTOCOMPACT_BUFFER))
PERCENTAGE=$((FREE_SPACE * 100 / CONTEXT_BUDGET))

# Color based on remaining percentage
if [ $PERCENTAGE -lt 10 ]; then
  COLOR="\033[31m"  # Red
elif [ $PERCENTAGE -lt 20 ]; then
  COLOR="\033[33m"  # Yellow
else
  COLOR="\033[32m"  # Green
fi
RESET="\033[0m"

# Display: simplified format matching Claude Code's "Free space"
FREE_K=$((FREE_SPACE / 1000))
echo -e "${COLOR}${FREE_K}k left (${PERCENTAGE}%)${RESET}"
