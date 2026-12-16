#!/usr/bin/env bash
# install.sh — install the OpenCode configuration carried by this repository.
#
# Usage:
#   ./install.sh                # global config + inherited MCP layer for ~/Projects
#   ./install.sh ~/SomeDir      # put the inherited MCP layer in another directory
#
# Backs up existing state, installs the normal and unlimited OpenCode profiles,
# and never installs or prints authentication files.
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "$(readlink -f "$0")")" && pwd)"
SRC="$REPO_ROOT/config"
DEST="${XDG_CONFIG_HOME:-$HOME/.config}/opencode"
STAMP="$(date +%Y%m%d-%H%M%S)"
BACKUP="$DEST.bak-$STAMP"
UNLIMITED_DEST="${XDG_CONFIG_HOME:-$HOME/.config}/opencode-unlimited"
UNLIMITED_WRAPPER="$HOME/.local/bin/opencode-unlimited"
WORKSPACE="${1:-$HOME/Projects}"

banner() { printf '\n▸ %s\n' "$*"; }

if [ ! -f "$SRC/opencode.jsonc" ] || [ ! -f "$SRC/AGENTS.md" ] || \
   [ ! -f "$SRC/unlimited/opencode/opencode.jsonc" ] || [ ! -f "$SRC/unlimited/opencode/AGENTS.md" ] || \
   [ ! -f "$SRC/unlimited/bin/opencode-unlimited" ]; then
    echo "error: normal or unlimited OpenCode configuration is missing" >&2
    exit 1
fi
if ! command -v opencode >/dev/null 2>&1; then
    echo "warning: opencode is not on PATH; files will still be installed." >&2
fi
if [ -e "$BACKUP" ]; then
    echo "error: backup path already exists: $BACKUP" >&2
    exit 1
fi

mkdir -p "$BACKUP"
for entry in opencode.jsonc opencode.json AGENTS.md agents commands skills cli.json; do
    [ -e "$DEST/$entry" ] && cp -a "$DEST/$entry" "$BACKUP/" || true
done
[ ! -e "$UNLIMITED_DEST" ] || cp -a "$UNLIMITED_DEST" "$BACKUP/opencode-unlimited-profile"
[ ! -e "$UNLIMITED_WRAPPER" ] || cp -a "$UNLIMITED_WRAPPER" "$BACKUP/opencode-unlimited"
banner "Backed up existing state to $BACKUP"

mkdir -p "$DEST/agents" "$DEST/commands" "$DEST/skills"
install -m 600 "$SRC/opencode.jsonc" "$DEST/opencode.jsonc"
# Keep one authoritative global config; the conflicting file is in the backup.
[ ! -f "$DEST/opencode.json" ] || rm -- "$DEST/opencode.json"
install -m 644 "$SRC/AGENTS.md" "$DEST/AGENTS.md"
rm -rf "$DEST/agents"/* "$DEST/commands"/* "$DEST/skills"/*
for entry in agents commands; do
    for file in "$SRC/$entry"/*.md; do
        install -m 644 "$file" "$DEST/$entry/$(basename "$file")"
    done
done
for skill in "$SRC/skills"/*/; do
    name="$(basename "$skill")"
    mkdir -p "$DEST/skills/$name"
    cp -a "$skill"/* "$DEST/skills/$name/"
done
banner "Installed global config, instructions, agents, commands, skills → $DEST"

mkdir -p "$UNLIMITED_DEST/opencode" "$(dirname "$UNLIMITED_WRAPPER")"
install -m 600 "$SRC/unlimited/opencode/opencode.jsonc" "$UNLIMITED_DEST/opencode/opencode.jsonc"
install -m 644 "$SRC/unlimited/opencode/AGENTS.md" "$UNLIMITED_DEST/opencode/AGENTS.md"
install -m 755 "$SRC/unlimited/bin/opencode-unlimited" "$UNLIMITED_WRAPPER"
banner "Installed isolated unlimited profile → $UNLIMITED_DEST"

if [ -d "$WORKSPACE" ]; then
    ws_file="$WORKSPACE/opencode.jsonc"
    ws_file_alt="$WORKSPACE/opencode.json"
    if [ -e "$ws_file" ] || [ -e "$ws_file_alt" ]; then
        existing="$ws_file"; [ -e "$ws_file_alt" ] && existing="$ws_file_alt"
        echo "warning: $existing already exists — not overwriting." >&2
    else
        {
            echo '{'
            echo '  "$schema": "https://opencode.ai/config.json",'
            echo '  // Inherited MCP layer retained for projects below this directory.'
            sed -n '/"mcp": {/,/^  }$/p' "$SRC/opencode.jsonc"
            echo '}'
        } > "$ws_file"
        banner "Installed inherited MCP layer → $ws_file"
    fi
else
    echo "warning: workspace directory '$WORKSPACE' not found — skipping MCP layer." >&2
fi

banner "Done. OpenCode is preconfigured:"
echo '    default    build → deepseek-v4.1-flash#high'
echo '    cheap      free SubQ subagents; quick/maintenance → hy4-flash#none'
echo '    escalation /escalate → kimi-k3.1-pro#max (manual only)'
echo '    unlimited  opencode-unlimited (standalone; all prompts disabled)'
echo '    commands   /review /commit /issue <n> /design /escalate'
echo '    skills     debugging commits tests release'
echo '    mcp        context7 · deepwiki · github(disabled)'
echo
echo '    Connect through /connect → OpenCode if needed; no auth file is installed.'
echo "    Backup created at: $BACKUP"
