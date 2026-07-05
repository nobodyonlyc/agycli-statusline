# agycli-statusline

Custom status line script for the Google Antigravity CLI (`agy`).

It formats and displays the current state of the CLI agent, active LLM model, context window token usage, and git branch status (if inside a repository).

Example output:
```
● idle │ 🤖 Gemini 3.5 Flash (Medium) │ 📊 100% rem. (0/1.0M)
```

## Features

- **Agent State Indicator**: Shows states like `idle` (green `●`), `thinking` (yellow `◆`), `working` (blue `⚙`), or `error` (red `✖`).
- **Model Info**: Displays the currently active model (e.g. `Gemini 3.5 Flash (Medium)`).
- **Token / Context Usage**: Displays percentage remaining and active usage vs context limit in a compact format (e.g., `12k/1.0M`).
- **VCS Integration**: Displays the active Git branch and dirty status (`*` indicator) if running inside a repository.

## Requirements

- `bash` (4.0+)
- `jq` (JSON processor)
- `python3` (for automated configuration installation)
- An ANSI-color-capable terminal

## Installation

To install or update the status line configuration automatically:

1. **Clone this repository** to your target PC:
   ```bash
   git clone git@github.com:nobodyonlyc/agentcli-statusline.git
   ```

2. **Run the installer script** inside the cloned directory:
   ```bash
   cd agentcli-statusline
   ./install.sh
   ```

The script will automatically make `statusline.sh` executable, verify your dependencies, and configure your `~/.gemini/antigravity-cli/settings.json` file.