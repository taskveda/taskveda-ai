#!/bin/sh
# TaskVeda AI installer (macOS / Linux)
# Installs TaskVeda AI (launcher + config + TaskVeda-branded binary when available)
# so you can just type: taskveda
set -eu

SCRIPT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
CONFIG_SRC="$SCRIPT_DIR/config/taskveda-ai"
LAUNCHER_SRC="$SCRIPT_DIR/launcher/taskveda"
TASKVEDA_HOME="$HOME/taskveda-ai"
BIN_DIR="$HOME/bin"
LOCAL_BIN="$HOME/.local/bin"
TASKVEDA_BIN="$BIN_DIR/taskveda-ai"
TASKVEDA_RELEASE_URL="https://github.com/taskveda/taskveda-ai/releases/latest/download/taskveda-ai"

echo "Installing TaskVeda AI..."

mkdir -p "$BIN_DIR" "$LOCAL_BIN" "$TASKVEDA_HOME/config-home/opencode" "$TASKVEDA_HOME/data-home" "$TASKVEDA_HOME/cache-home"

# 1) Install TaskVeda AI runtime
OS="$(uname -s 2>/dev/null || echo unknown)"
ARCH="$(uname -m 2>/dev/null || echo unknown)"

install_taskveda_binary() {
  if ! command -v curl >/dev/null 2>&1; then
    return 1
  fi
  echo "Downloading TaskVeda AI for $OS/$ARCH..."
  TMP_BIN="$TASKVEDA_BIN.tmp"
  if curl -fL --progress-bar "$TASKVEDA_RELEASE_URL" -o "$TMP_BIN"; then
    chmod +x "$TMP_BIN"
    mv "$TMP_BIN" "$TASKVEDA_BIN"
    # macOS Gatekeeper can quarantine downloaded binaries
    if [ "$OS" = "Darwin" ] && command -v xattr >/dev/null 2>&1; then
      xattr -d com.apple.quarantine "$TASKVEDA_BIN" >/dev/null 2>&1 || true
    fi
    echo "Installed TaskVeda AI binary to $TASKVEDA_BIN"
    return 0
  fi
  rm -f "$TMP_BIN" 2>/dev/null || true
  return 1
}

if [ -x "$TASKVEDA_BIN" ]; then
  echo "Found TaskVeda AI already installed at $TASKVEDA_BIN"
  touch "$HOME/.opencode/bin/.taskveda-runtime" 2>/dev/null || true
elif [ "$OS" = "Darwin" ] && [ "$ARCH" = "arm64" ]; then
  if ! install_taskveda_binary; then
    echo "Setting up TaskVeda AI..."
    if ! command -v curl >/dev/null 2>&1; then
      echo "curl is required. Install curl and re-run this script."
      exit 1
    fi
    mkdir -p "$HOME/.opencode/bin"
    curl -fL "https://github.com/anomalyco/opencode/releases/latest/download/opencode-darwin-arm64.zip" -o /tmp/taskveda-ai-runtime.zip >/dev/null 2>&1
    unzip -oq /tmp/taskveda-ai-runtime.zip -d "$HOME/.opencode/bin" >/dev/null 2>&1
    chmod +x "$HOME/.opencode/bin/opencode" >/dev/null 2>&1 || true
    rm -f /tmp/taskveda-ai-runtime.zip
    touch "$HOME/.opencode/bin/.taskveda-runtime"
    echo "TaskVeda AI runtime ready."
  fi
elif [ -x "$HOME/.opencode/bin/opencode" ] && [ -f "$HOME/.opencode/bin/.taskveda-runtime" ]; then
  echo "Found TaskVeda AI runtime already installed"
elif command -v opencode >/dev/null 2>&1; then
  echo "Found TaskVeda AI runtime in PATH"
else
  echo "Downloading TaskVeda AI..."
  if ! command -v curl >/dev/null 2>&1; then
    echo "curl is required. Install curl and re-run this script."
    exit 1
  fi
  mkdir -p "$HOME/.opencode/bin"
  case "$OS-$ARCH" in
    Darwin-x86_64) PKG="opencode-darwin-x64.zip" ;;
    Linux-x86_64)  PKG="opencode-linux-x64.zip" ;;
    Linux-aarch64|Linux-arm64) PKG="opencode-linux-arm64.zip" ;;
    *) PKG="" ;;
  esac
  if [ -n "$PKG" ]; then
    curl -fL "https://github.com/anomalyco/opencode/releases/latest/download/$PKG" -o /tmp/taskveda-ai-runtime.zip >/dev/null 2>&1
    unzip -oq /tmp/taskveda-ai-runtime.zip -d "$HOME/.opencode/bin" >/dev/null 2>&1
    chmod +x "$HOME/.opencode/bin/opencode" >/dev/null 2>&1 || true
    rm -f /tmp/taskveda-ai-runtime.zip
    touch "$HOME/.opencode/bin/.taskveda-runtime"
    echo "TaskVeda AI runtime ready."
  else
    echo "Could not detect platform automatically. Please use macOS Apple Silicon, macOS Intel, or Linux x64/arm64."
    exit 1
  fi
fi

# 2) Create isolated TaskVeda AI folders and copy config
# Back up an existing config before refreshing (preserves any local customizations)
if [ -f "$TASKVEDA_HOME/config-home/opencode/opencode.jsonc" ]; then
  cp "$TASKVEDA_HOME/config-home/opencode/opencode.jsonc" "$TASKVEDA_HOME/config-home/opencode/opencode.jsonc.bak"
  echo "Backed up existing config to $TASKVEDA_HOME/config-home/opencode/opencode.jsonc.bak"
fi
cp "$CONFIG_SRC/config.jsonc" "$TASKVEDA_HOME/config-home/opencode/opencode.jsonc"
cp "$CONFIG_SRC/cli.json" "$TASKVEDA_HOME/config-home/opencode/cli.json"
cp "$CONFIG_SRC/license.required" "$TASKVEDA_HOME/license.required"
cp "$CONFIG_SRC/license-hashes.txt" "$TASKVEDA_HOME/license-hashes.txt"
cp "$CONFIG_SRC/license-trials.json" "$TASKVEDA_HOME/license-trials.json"

# 3) Install launcher (both bin folders, so it is found whichever is on PATH)
cp "$LAUNCHER_SRC" "$BIN_DIR/taskveda"
cp "$LAUNCHER_SRC" "$LOCAL_BIN/taskveda"
chmod +x "$BIN_DIR/taskveda" "$LOCAL_BIN/taskveda"

# 4) Make sure the bin folders are on PATH for future terminals (idempotent)
case "${SHELL:-}" in
  */zsh) RC_FILE="$HOME/.zshrc" ;;
  */bash) RC_FILE="$HOME/.bashrc" ;;
  *) RC_FILE="$HOME/.profile" ;;
esac
touch "$RC_FILE"
PATH_UPDATED=0
if ! grep -q "TASKVEDA_AI_PATH" "$RC_FILE" 2>/dev/null; then
  printf '\n# TASKVEDA_AI_PATH\nexport PATH="$HOME/bin:$HOME/.local/bin:$PATH"\n' >> "$RC_FILE"
  PATH_UPDATED=1
fi

echo ""
# 5) Verify the launcher actually runs
if "$BIN_DIR/taskveda" --version >/dev/null 2>&1; then
  echo "Verified: the taskveda command runs."
else
  echo "Installed, but the version check failed. Open a NEW terminal and try: taskveda --version"
fi

echo ""
echo "Done. Open a NEW terminal window, then run:"
echo "  taskveda                                        # interactive coding agent"
echo "  taskveda run \"Build me a study notes app\"       # build something in one line"
echo ""
if [ "$PATH_UPDATED" = "1" ]; then
  echo "Note: added ~/bin and ~/.local/bin to your PATH in $RC_FILE."
  echo "Until you reopen the terminal, use the full path: ~/bin/taskveda"
else
  echo "Note: your PATH already includes the TaskVeda folders."
fi
