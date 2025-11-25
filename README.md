# Claude Code Context Percentage

Real-time context token tracking statusline for [Claude Code](https://claude.com/claude-code).

## What It Does

Displays remaining context tokens in your Claude Code terminal with color-coded warnings to prevent running out of context mid-session.

**Display format:** `95k left (47%)`

Colors:
- 🟢 Green: >20% remaining (safe)
- 🟡 Yellow: 10-20% remaining (warning)
- 🔴 Red: <10% remaining (critical)

## Features

- **Accurate tracking**: Matches Claude Code's context calculation exactly
- **Real-time updates**: Updates after every message
- **Lightweight**: Simple bash script, no dependencies except `jq`

## Installation

### Prerequisites

- Claude Code installed
- `jq` for JSON parsing:
  ```bash
  sudo apt install jq  # Ubuntu/Debian
  brew install jq      # macOS
  ```

### Setup

1. **Download the script:**
   ```bash
   curl -o ~/.claude/statusline.sh https://raw.githubusercontent.com/krmlizm/claude-code-contextpercentage/main/statusline.sh
   chmod +x ~/.claude/statusline.sh
   ```

2. **Configure Claude Code:**

   Edit `~/.claude/settings.json`:
   ```json
   {
     "statusLine": {
       "type": "command",
       "command": "bash ~/.claude/statusline.sh",
       "padding": 1
     }
   }
   ```

3. **Restart Claude Code:**
   ```bash
   /exit
   claude
   ```

## How It Works

The script calculates context usage by parsing Claude Code's transcript JSON:

```bash
CONTEXT_USED = cache_read + cache_create + input + output
FREE_SPACE = 200,000 - CONTEXT_USED
PERCENTAGE = (FREE_SPACE / 200,000) * 100
```

### Token Types

- **cache_read**: Tokens from previous context being reused from cache
- **cache_create**: NEW tokens being added to cache this turn
- **input**: New user input for this turn only
- **output**: Assistant's response this turn only

## Known Limitations

- **Transcript-based**: Claude Code doesn't expose context data to statuslines ([GitHub Issue #5477](https://github.com/anthropics/claude-code/issues/5477))
- **Percentage match**: Matches Claude Code's "Context left until auto-compact" percentage display
- **Transcript dependency**: Requires transcript files to exist (created automatically by Claude Code)

## Troubleshooting

**Statusline shows nothing:**
- Check if `jq` is installed: `which jq`
- Verify settings.json syntax
- Restart Claude Code

**Numbers seem off:**
- Run `/context` to compare
- Check transcript path exists
- Ensure script has execute permissions

## Contributing

Contributions welcome! This is a community tool to work around Claude Code's limitation of not exposing context data.

**Ideas for improvement:**
- Configuration options (custom thresholds, colors)
- Better estimation algorithms
- Integration with Claude Code's official API when available

## License

MIT License - see [LICENSE](LICENSE)

## Acknowledgments

Created while building [Kokeboka](https://github.com/krmlizm/kokeboka) to solve the problem of unexpectedly running out of context during long sessions.
