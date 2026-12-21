#!/bin/sh
# TaskVeda AI — publish a new version to every laptop.
# Usage: ./publish.sh v0.1.9
#
# 1. Builds the 4 engines from your local fork (test there first).
# 2. Creates a new GitHub release with that tag.
# 3. Every laptop auto-updates silently on next launch — no permission asked.
set -eu
TAG="${1:-}"
if [ -z "$TAG" ]; then
  echo "Usage: $0 v0.1.9" >&2
  exit 1
fi
case "$TAG" in
  v*) ;;
  *) echo "Tag must start with 'v', e.g. v0.1.9" >&2; exit 1 ;;
esac

FORK="${TASKVEDA_FORK_DIR:-$HOME/taskveda-fork}"
CLI="$FORK/packages/cli"
REPO="taskveda/taskveda-ai"
[ -d "$CLI" ] || { echo "Fork not found at $FORK" >&2; exit 1; }

echo "==> Building engines from $FORK"
cd "$CLI"
bun run script/build.ts > /tmp/taskveda-publish-build.log 2>&1 || {
  echo "Build failed. See /tmp/taskveda-publish-build.log" >&2
  tail -20 /tmp/taskveda-publish-build.log >&2
  exit 1
}

WORK=$(mktemp -d)
trap 'rm -rf "$WORK"' EXIT

cp dist/cli-darwin-arm64/bin/opencode "$WORK/taskveda-ai"
chmod +x "$WORK/taskveda-ai"

mkdir -p "$WORK/win" "$WORK/lx" "$WORK/la"
cp dist/cli-windows-x64-baseline/bin/opencode.exe "$WORK/win/taskveda-ai.exe"
(cd "$WORK/win" && zip -q "$WORK/taskveda-ai-windows-x64.zip" taskveda-ai.exe)

cp dist/cli-linux-x64-baseline/bin/opencode "$WORK/lx/taskveda-ai"
(cd "$WORK/lx" && zip -q "$WORK/taskveda-ai-linux-x64.zip" taskveda-ai)

cp dist/cli-linux-arm64/bin/opencode "$WORK/la/taskveda-ai"
(cd "$WORK/la" && zip -q "$WORK/taskveda-ai-linux-arm64.zip" taskveda-ai)

# Bundle launcher + config so existing installs get launcher fixes too.
SRC="$HOME/taskveda-ai-src"
mkdir -p "$WORK/bundle"
cp -R "$SRC/launcher" "$SRC/config" "$WORK/bundle/"
(cd "$WORK/bundle" && zip -qr "$WORK/taskveda-launcher.zip" launcher config)

echo "==> Creating release $TAG on $REPO"
gh release create "$TAG" --repo "$REPO" --title "TaskVeda AI $TAG" \
  --notes "TaskVeda AI $TAG — silent auto-update. Free models working." \
  "$WORK/taskveda-ai" \
  "$WORK/taskveda-ai-windows-x64.zip" \
  "$WORK/taskveda-ai-linux-x64.zip" \
  "$WORK/taskveda-ai-linux-arm64.zip" \
  "$WORK/taskveda-launcher.zip"

echo "Done. Every laptop picks up $TAG on next launch (no prompts)."
