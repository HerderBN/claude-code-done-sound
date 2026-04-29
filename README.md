# claude-code-done-sound

Plays a short chime whenever [Claude Code](https://claude.com/claude-code)
finishes a turn — useful when you alt-tab away and want to know when it's
ready for your next prompt.

Uses macOS's built-in `Glass.aiff` (or Linux's `complete.oga`) via the
`Stop` hook in `~/.claude/settings.json`.

## Install

```bash
git clone https://github.com/HerderBN/claude-code-done-sound.git
cd claude-code-done-sound
./install.sh
```

Then restart Claude Code.

The installer is idempotent — re-running won't add duplicate hooks. It
backs up `~/.claude/settings.json` before patching and dedupes by an
embedded `# claude-code-done-sound` marker.

Requires `jq` (`brew install jq` on macOS).

## Uninstall

```bash
jq '.hooks.Stop |= map(select((.hooks // []) | map(.command // "") | any(contains("# claude-code-done-sound")) | not))' \
  ~/.claude/settings.json > /tmp/s && mv /tmp/s ~/.claude/settings.json
```
