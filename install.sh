#!/usr/bin/env bash
set -euo pipefail

command -v jq >/dev/null 2>&1 || { echo "error: jq is required (brew install jq)"; exit 1; }

CLAUDE_DIR="${CLAUDE_DIR:-$HOME/.claude}"
SETTINGS="$CLAUDE_DIR/settings.json"
MARKER="# claude-code-done-sound"

case "$(uname -s)" in
  Darwin) SOUND_CMD="afplay /System/Library/Sounds/Glass.aiff &" ;;
  Linux)  SOUND_CMD="paplay /usr/share/sounds/freedesktop/stereo/complete.oga 2>/dev/null &" ;;
  *)      echo "error: unsupported OS $(uname -s)"; exit 1 ;;
esac

CMD="$SOUND_CMD $MARKER"

mkdir -p "$CLAUDE_DIR"
[ -f "$SETTINGS" ] || echo '{}' > "$SETTINGS"
cp "$SETTINGS" "$SETTINGS.bak.$(date +%s)"

TMP=$(mktemp)
jq --arg marker "$MARKER" --arg cmd "$CMD" '
  .hooks //= {} |
  .hooks.Stop //= [] |
  .hooks.Stop |= map(select(
    (.hooks // []) | map(.command // "") | any(contains($marker)) | not
  )) |
  .hooks.Stop += [{"matcher":"","hooks":[{"type":"command","command":$cmd}]}]
' "$SETTINGS" > "$TMP"
mv "$TMP" "$SETTINGS"

echo "patched: $SETTINGS"
echo "restart Claude Code to hear the chime when a turn ends."
