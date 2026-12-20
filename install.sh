#!/usr/bin/env bash
# Builds Status Trio from this folder and installs the app into a folder you choose.
# Usage: bash install.sh [install_folder]     (default: /Applications)
set -euo pipefail

ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
DEST="${1:-/Applications}"

[[ "$(uname)" == "Darwin" ]] || { echo "This only runs on macOS." >&2; exit 1; }
command -v swift >/dev/null || { echo "Swift not found. Install Xcode (or run: xcode-select --install)." >&2; exit 1; }
SDK="$(xcrun --sdk macosx --show-sdk-version 2>/dev/null || echo 0)"
if [[ "${SDK%%.*}" -lt 26 ]]; then
  echo "Your macOS SDK is $SDK but this project needs 26 or newer (update Xcode)." >&2
  exit 1
fi
case "$ROOT" in
  "$HOME/Documents"*|"$HOME/Desktop"*|"$HOME/Downloads"*)
    echo "Note: building from a protected folder can trigger permission prompts. Consider moving this folder." ;;
esac
mkdir -p "$DEST"

echo "Building (first build takes a few minutes)..."
cd "$ROOT"
# No-privileged-helper + no auto-update (updates would pull the original author's builds over yours).
PRIVILEGED_HELPER=0 DISABLE_PRODUCTION_UPDATES=1 bash scripts/build-app.sh release no-open

APP="$ROOT/dist/StatusTrio.app"
[[ -d "$APP" ]] || { echo "Build finished but $APP not found." >&2; exit 1; }

NAME="Status Trio.app"
rm -rf "$DEST/$NAME"
cp -R "$APP" "$DEST/$NAME"
echo "Installed to: $DEST/$NAME"
open "$DEST/$NAME"
