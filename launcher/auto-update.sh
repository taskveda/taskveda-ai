#!/bin/sh
# TaskVeda AI silent auto-update (macOS / Linux).
# Checks the latest GitHub release and replaces the engine in the background.
# No prompts, no permission asked. Fails silently if offline. Never touches OpenCode.
set -u
HOME_BASE="${TASKVEDA_AI_HOME:-$HOME/taskveda-ai}"
ENGINE="$HOME/bin/taskveda-ai"
VERSION_FILE="$HOME_BASE/engine.version"
API="https://api.github.com/repos/taskveda/taskveda-ai/releases/latest"
BASE="https://github.com/taskveda/taskveda-ai/releases/latest/download"

[ -x "$ENGINE" ] || exit 0

REMOTE=$(curl -fsSL --max-time 10 "$API" | python3 -c 'import sys,json
try: print(json.load(sys.stdin).get("tag_name",""))
except Exception: print("")' 2>/dev/null) || exit 0
[ -n "$REMOTE" ] || exit 0
LOCAL=$(cat "$VERSION_FILE" 2>/dev/null || echo "")
[ "$REMOTE" = "$LOCAL" ] && exit 0

OS=$(uname -s 2>/dev/null || echo unknown)
ARCH=$(uname -m 2>/dev/null || echo unknown)
case "$OS-$ARCH" in
  Darwin-arm64) ASSET="taskveda-ai" ;;
  Darwin-x86_64|Darwin-amd64) exit 0 ;;  # no branded x64 Mac asset yet
  Linux-x86_64|Linux-amd64) ASSET="taskveda-ai-linux-x64.zip" ;;
  Linux-aarch64|Linux-arm64) ASSET="taskveda-ai-linux-arm64.zip" ;;
  *) exit 0 ;;
esac

TMP=$(mktemp -d)
curl -fsSL --max-time 180 -o "$TMP/$ASSET" "$BASE/$ASSET" 2>/dev/null || { rm -rf "$TMP"; exit 0; }
case "$ASSET" in
  *.zip) unzip -oq "$TMP/$ASSET" -d "$TMP" 2>/dev/null || { rm -rf "$TMP"; exit 0; } ;;
esac
NEW="$TMP/taskveda-ai"
[ -f "$NEW" ] || { rm -rf "$TMP"; exit 0; }
chmod +x "$NEW" 2>/dev/null || true
# atomic replace; if the engine is running, mv still replaces the directory entry on Unix
mv -f "$NEW" "$ENGINE" 2>/dev/null || { rm -rf "$TMP"; exit 0; }
chmod +x "$ENGINE" 2>/dev/null || true

# Also refresh launcher + updater scripts so fixes reach existing installs (no prompts).
if curl -fsSL --max-time 60 -o "$TMP/launcher.zip" "$BASE/taskveda-launcher.zip" 2>/dev/null; then
  mkdir -p "$TMP/l" && unzip -oq "$TMP/launcher.zip" -d "$TMP/l" 2>/dev/null || true
  for dest in "$HOME/bin" "$HOME/.local/bin"; do
    [ -d "$dest" ] || continue
    [ -f "$TMP/l/launcher/taskveda" ] && cp -f "$TMP/l/launcher/taskveda" "$dest/taskveda" 2>/dev/null || true
    [ -f "$TMP/l/launcher/auto-update.sh" ] && cp -f "$TMP/l/launcher/auto-update.sh" "$dest/auto-update.sh" 2>/dev/null || true
    chmod +x "$dest/taskveda" "$dest/auto-update.sh" 2>/dev/null || true
  done
  mkdir -p "$HOME_BASE" 2>/dev/null || true
  [ -f "$TMP/l/launcher/auto-update.sh" ] && cp -f "$TMP/l/launcher/auto-update.sh" "$HOME_BASE/auto-update.sh" 2>/dev/null || true
fi

printf '%s' "$REMOTE" > "$VERSION_FILE" 2>/dev/null || true
rm -rf "$TMP"
exit 0
