#!/bin/bash
set -euo pipefail

# Get absolute path of statusline.sh in this repository directory
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
STATUSLINE_PATH="${SCRIPT_DIR}/statusline.sh"

echo "=== Installing agycli-statusline ==="

# 1. Make statusline.sh executable
if [ -f "$STATUSLINE_PATH" ]; then
    chmod +x "$STATUSLINE_PATH"
    echo "✔ Made statusline.sh executable"
else
    echo "❌ Error: statusline.sh not found at ${STATUSLINE_PATH}"
    exit 1
fi

# 2. Check for jq dependency
if ! command -v jq &> /dev/null; then
    echo "⚠️  Warning: 'jq' command is not installed. The status line requires 'jq' to parse data."
    if [[ "$OSTYPE" == "darwin"* ]]; then
        echo "   Please install it using Homebrew: brew install jq"
    else
        echo "   Please install it using your package manager (e.g., 'sudo apt install jq' or 'sudo dnf install jq')."
    fi
else
    echo "✔ Dependency 'jq' is installed"
fi

# 3. Update ~/.gemini/antigravity-cli/settings.json
echo "Updating Antigravity CLI configuration..."

PYTHON_CMD=""
if command -v python3 &> /dev/null; then
    PYTHON_CMD="python3"
elif command -v python &> /dev/null; then
    # Verify python version can parse JSON
    if python -c "import json" &> /dev/null; then
        PYTHON_CMD="python"
    fi
fi

if [ -n "$PYTHON_CMD" ]; then
    "$PYTHON_CMD" -c '
import json
import os
import sys

settings_dir = os.path.expanduser("~/.gemini/antigravity-cli")
settings_file = os.path.join(settings_dir, "settings.json")
script_path = os.path.abspath(sys.argv[1])

# Ensure directory exists
os.makedirs(settings_dir, exist_ok=True)

# Load existing settings or initialize empty
data = {}
if os.path.exists(settings_file):
    try:
        with open(settings_file, "r") as f:
            data = json.load(f)
    except Exception as e:
        print(f"⚠️  Warning: Could not parse existing settings.json ({e}). Recreating file.")

# Update statusLine config
data["statusLine"] = {
    "type": "command",
    "command": script_path,
    "enabled": True
}

# Write back settings.json
with open(settings_file, "w") as f:
    json.dump(data, f, indent=2)

print("✔ Successfully configured settings.json!")
' "$STATUSLINE_PATH"
else
    echo "❌ Error: python/python3 is required to update settings.json safely, but it was not found."
    echo "Please manually add the following to ~/.gemini/antigravity-cli/settings.json:"
    echo "{"
    echo "  \"statusLine\": {"
    echo "    \"type\": \"command\","
    echo "    \"command\": \"${STATUSLINE_PATH}\","
    echo "    \"enabled\": true"
    echo "  }"
    echo "}"
    exit 1
fi

echo "=== Installation complete! ==="
