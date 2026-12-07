#!/bin/sh
# TaskVeda AI installer (macOS / Linux)
set -eu

SCRIPT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
CONFIG_SRC="$SCRIPT_DIR/config/opencode"
LAUNCHER_SRC="$SCRIPT_DIR/launcher/taskveda"
TASKVeda_HOME="$HOME/taskveda-ai"

echo "Installing TaskVeda AI..."

# 1) Ensure the OpenCode engine binary exists
if [ -x "$HOME/.opencode/bin/opencode" ]; then
  echo "Found OpenCode engine at ~/.opencode/bin/opencode"
elif command -v opencode >/dev/null 2>&1; then
  echo "Found OpenCode engine in PATH"
else
  echo "OpenCode engine not found — running the official installer..."
  if ! curl -fsSL https://opencode.ai/install | bash; then
    echo "Could not auto-install OpenCode. Please install it manually from https://opencode.ai and re-run this script."
    exit 1
  fi
fi

# 2) Create isolated TaskVeda AI folders and copy config
mkdir -p "$TASKVeda_HOME/config-home/opencode" "$TASKVeda_HOME/data-home" "$TASKVeda_HOME/cache-home" "$HOME/bin"
cp "$CONFIG_SRC/opencode.jsonc" "$TASKVeda_HOME/config-home/opencode/opencode.jsonc"
cp "$CONFIG_SRC/cli.json" "$TASKVeda_HOME/config-home/opencode/cli.json"

# 3) Install launcher
cp "$LAUNCHER_SRC" "$HOME/bin/taskveda"
chmod +x "$HOME/bin/taskveda"

echo ""
echo "Done. Run TaskVeda AI with:"
echo "  ~/bin/taskveda"
echo ""
echo "Tip: if ~/bin is not in your PATH, run the full path above."
