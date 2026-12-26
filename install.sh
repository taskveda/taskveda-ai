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
SUPPORT="Mail support@taskveda.in or text +91 99663 67583"

echo "🚀 Installing TaskVeda AI..."

mkdir -p "$BIN_DIR" "$LOCAL_BIN" "$TASKVEDA_HOME/config-home/opencode" "$TASKVEDA_HOME/data-home" "$TASKVEDA_HOME/cache-home"

# 1) Install TaskVeda AI runtime (Node single-executable: no Bun, no Bun crash)
OS="$(uname -s 2>/dev/null || echo unknown)"
ARCH="$(uname -m 2>/dev/null || echo unknown)"
BASE="https://github.com/taskveda/taskveda-ai/releases/latest/download"

# Remove old Bun-based TaskVeda engines that could crash (do NOT delete user's opencode)
rm -f "$HOME/bin/taskveda-ai" "$HOME/.opencode/bin/taskveda-ai" 2>/dev/null || true

echo "⬇️  Downloading TaskVeda AI for $OS/$ARCH (this may take a minute)..."
mkdir -p "$BIN_DIR" "$HOME/.opencode/bin"
TMPD=$(mktemp -d)

# 4-way parallel download with live spinner + MB/percentage, safe fallback to one stream.
report_progress() {
  while :; do
    alive=0
    for p in $PROGRESS_PIDS; do kill -0 "$p" 2>/dev/null && alive=1; done
    got=0
    for f in $PROGRESS_FILES; do
      if [ -f "$f" ]; then n=$(wc -c < "$f" 2>/dev/null | tr -d ' '); case "$n" in ''|*[!0-9]*) n=0 ;; esac; got=$((got + n)); fi
    done
    pct=0; [ "$PROGRESS_TOTAL" -gt 0 ] && pct=$((got * 100 / PROGRESS_TOTAL))
    printf '\r⏳ ⬇️  %s / %s MB  %s%%  ' "$((got / 1048576))" "$((PROGRESS_TOTAL / 1048576))" "$pct" >&2
    [ "$alive" -eq 0 ] && break
    sleep 0.4
  done
  printf '\n' >&2
}
fast_dl() {
  url="$1"; out="$2"
  len=$(curl -fsSLI "$url" 2>/dev/null | tr -d '\r' | awk 'tolower($1)=="content-length:"{print $2}' | tail -n1)
  case "$len" in ''|*[!0-9]*) len=0 ;; esac
  PROGRESS_TOTAL="$len"; PROGRESS_FILES=""; PROGRESS_PIDS=""
  if [ "$len" -gt 4000000 ]; then
    seg=$(( (len + 3) / 4 ))
    i=0
    while [ $i -lt 4 ]; do
      s=$((i * seg)); e=$(( (i + 1) * seg - 1 ))
      [ $e -ge $len ] && e=$((len - 1))
      [ $s -gt $e ] && break
      f="$out.part$i"
      curl -fsSL --max-time 300 -r "$s-$e" -o "$f" "$url" 2>/dev/null &
      PROGRESS_PIDS="$PROGRESS_PIDS $!"; PROGRESS_FILES="$PROGRESS_FILES $f"; i=$((i + 1))
    done
    report_progress
    ok=1
    for p in $PROGRESS_PIDS; do wait "$p" 2>/dev/null || ok=0; done
    if [ $ok -eq 1 ]; then
      : > "$out"
      j=0
      while [ $j -lt $i ]; do cat "$out.part$j" >> "$out" 2>/dev/null || ok=0; rm -f "$out.part$j"; j=$((j + 1)); done
    fi
    got=$(wc -c < "$out" 2>/dev/null | tr -d ' ' || echo 0)
    [ $ok -eq 1 ] && [ "$got" = "$len" ] && { printf '✅ Download complete (%s MB)\n' "$((len / 1048576))" >&2; return 0; }
    rm -f "$out" "$out".part* 2>/dev/null || true
  fi
  PROGRESS_FILES="$out"
  curl -fsSL --max-time 300 -o "$out" "$url" 2>/dev/null &
  PROGRESS_PIDS="$!"
  report_progress
  wait $PROGRESS_PIDS 2>/dev/null || true
  [ -s "$out" ] && { printf '✅ Download complete\n' >&2; return 0; }
  return 1
}

case "$OS-$ARCH" in
  Darwin-arm64)
    fast_dl "$BASE/taskveda-ai" "$TMPD/taskveda-ai" ;;
  Linux-x86_64|Linux-amd64)
    fast_dl "$BASE/taskveda-ai-linux-x64.zip" "$TMPD/p.zip" && unzip -oq "$TMPD/p.zip" -d "$TMPD" ;;
  Linux-aarch64|Linux-arm64)
    fast_dl "$BASE/taskveda-ai-linux-arm64.zip" "$TMPD/p.zip" && unzip -oq "$TMPD/p.zip" -d "$TMPD" ;;
  *)
    fast_dl "https://github.com/anomalyco/opencode/releases/latest/download/opencode-darwin-x64.zip" "$TMPD/p.zip" && unzip -oq "$TMPD/p.zip" -d "$HOME/.opencode/bin" ;;
esac
if [ -f "$TMPD/taskveda-ai" ]; then
  chmod +x "$TMPD/taskveda-ai"
  mv "$TMPD/taskveda-ai" "$TASKVEDA_BIN"
  if [ "$OS" = "Darwin" ] && command -v xattr >/dev/null 2>&1; then xattr -d com.apple.quarantine "$TASKVEDA_BIN" >/dev/null 2>&1 || true; fi
  echo "✅ Installed TaskVeda AI to $TASKVEDA_BIN"
elif [ -x "$HOME/.opencode/bin/opencode" ]; then
  echo "✅ TaskVeda AI runtime ready."
else
  echo "❌ Could not install TaskVeda AI for this platform." >&2
  rm -rf "$TMPD"
  exit 1
fi
rm -rf "$TMPD"

# 2) Create isolated TaskVeda AI folders and copy config
# Back up an existing config before refreshing (preserves any local customizations)
if [ -f "$TASKVEDA_HOME/config-home/opencode/opencode.jsonc" ]; then
  cp "$TASKVEDA_HOME/config-home/opencode/opencode.jsonc" "$TASKVEDA_HOME/config-home/opencode/opencode.jsonc.bak"
  echo "Backed up existing config to $TASKVEDA_HOME/config-home/opencode/opencode.jsonc.bak"
fi
cp "$CONFIG_SRC/config.jsonc" "$TASKVEDA_HOME/config-home/opencode/opencode.jsonc"
cp "$CONFIG_SRC/cli.json" "$TASKVEDA_HOME/config-home/opencode/cli.json"
cp "$CONFIG_SRC/license.required" "$TASKVEDA_HOME/license.required"

# 3) Install launcher + silent updater (both bin folders, so it is found whichever is on PATH)
cp "$LAUNCHER_SRC" "$BIN_DIR/taskveda"
cp "$LAUNCHER_SRC" "$LOCAL_BIN/taskveda"
if [ -f "$SCRIPT_DIR/launcher/auto-update.sh" ]; then
  cp "$SCRIPT_DIR/launcher/auto-update.sh" "$BIN_DIR/auto-update.sh"
  cp "$SCRIPT_DIR/launcher/auto-update.sh" "$LOCAL_BIN/auto-update.sh"
  chmod +x "$BIN_DIR/auto-update.sh" "$LOCAL_BIN/auto-update.sh" 2>/dev/null || true
fi
# Record which release the installed engine came from (auto-updater compares this)
if [ ! -f "$TASKVEDA_HOME/engine.version" ]; then
  printf 'v0.2.15' > "$TASKVEDA_HOME/engine.version" 2>/dev/null || true
fi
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
  echo "✅ Verified: the taskveda command runs."
else
  echo "Installed, but the version check failed. Open a NEW terminal and try: taskveda --version"
fi

# 6) Mandatory license activation (required for everyone — no bypass)
echo ""
echo "🔐 TaskVeda AI license activation is required (for everyone)."
if [ -n "${TASKVEDA_LICENSE_KEY:-}" ]; then
  echo "   Activating with the provided license key..."
  echo ""
  if ! TASKVEDA_AI_HOME="$TASKVEDA_HOME" "$BIN_DIR/taskveda" __activate__; then
    echo "" >&2
    echo "❌ License activation failed. TaskVeda AI is not activated." >&2
    echo "   Mail support@taskveda.in or text +91 99663 67583" >&2
    exit 1
  fi
elif [ -t 0 ] || [ -t 1 ]; then
  echo "   Enter your license key now to finish setup."
  echo ""
  if ! TASKVEDA_AI_HOME="$TASKVEDA_HOME" "$BIN_DIR/taskveda" __activate__; then
    echo "" >&2
    echo "❌ License activation did not complete. TaskVeda AI is not activated." >&2
    echo "   Re-run: ./install.sh   (or run: taskveda license after fixing the issue)" >&2
    echo "   Mail support@taskveda.in or text +91 99663 67583" >&2
    exit 1
  fi
elif ( : </dev/tty ) 2>/dev/null; then
  echo "   Enter your license key now to finish setup."
  echo ""
  if ! TASKVEDA_AI_HOME="$TASKVEDA_HOME" "$BIN_DIR/taskveda" __activate__ </dev/tty; then
    echo "" >&2
    echo "❌ License activation did not complete. TaskVeda AI is not activated." >&2
    echo "   Re-run: ./install.sh   (or run: taskveda license after fixing the issue)" >&2
    echo "   $SUPPORT" >&2
    exit 1
  fi
else
  echo "" >&2
  echo "❌ License activation is required, but no interactive terminal was detected." >&2
  echo "   TaskVeda AI cannot be installed without activation." >&2
  echo "   Re-run interactively:  ./install.sh" >&2
  echo "   Or provide a key:      TASKVEDA_LICENSE_KEY=YOUR_KEY ./install.sh" >&2
  echo "   $SUPPORT" >&2
  exit 1
fi

echo ""
echo "🎉 Done. Open a NEW terminal window, then run:"
echo "  taskveda                                        # interactive coding agent"
echo "  taskveda run \"Build me a study notes app\"       # build something in one line"
echo ""
if [ "$PATH_UPDATED" = "1" ]; then
  echo "Note: added ~/bin and ~/.local/bin to your PATH in $RC_FILE."
  echo "Until you reopen the terminal, use the full path: ~/bin/taskveda"
else
  echo "Note: your PATH already includes the TaskVeda folders."
fi
