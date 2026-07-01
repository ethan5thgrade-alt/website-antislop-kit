#!/usr/bin/env bash
# Website Anti-Slop Kit — installer
# Copies the agents and skills into your Claude Code config (~/.claude).
# Safe to re-run. Existing files are backed up to ~/.claude/_antislop-kit-backup-<timestamp>.

set -euo pipefail

KIT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CLAUDE_DIR="${CLAUDE_CONFIG_DIR:-$HOME/.claude}"
AGENTS_DST="$CLAUDE_DIR/agents"
SKILLS_DST="$CLAUDE_DIR/skills"
STAMP="$(date +%Y%m%d-%H%M%S)"
BACKUP="$CLAUDE_DIR/_antislop-kit-backup-$STAMP"

echo "Installing Website Anti-Slop Kit"
echo "  from: $KIT_DIR"
echo "  into: $CLAUDE_DIR"
echo

mkdir -p "$AGENTS_DST" "$SKILLS_DST"

backup_if_exists() {
  local target="$1"
  if [ -e "$target" ]; then
    mkdir -p "$BACKUP/$(dirname "${target#$CLAUDE_DIR/}")"
    cp -R "$target" "$BACKUP/${target#$CLAUDE_DIR/}"
  fi
}

# --- Agents ---
for item in "$KIT_DIR/agents/"*; do
  name="$(basename "$item")"
  backup_if_exists "$AGENTS_DST/$name"
  rm -rf "$AGENTS_DST/$name"
  cp -R "$item" "$AGENTS_DST/"
  echo "  agent  ✓ $name"
done

# --- Skills ---
for item in "$KIT_DIR/skills/"*/; do
  name="$(basename "$item")"
  backup_if_exists "$SKILLS_DST/$name"
  rm -rf "$SKILLS_DST/$name"
  cp -R "$item" "$SKILLS_DST/"
  echo "  skill  ✓ $name"
done

echo
if [ -d "$BACKUP" ]; then
  echo "Existing files were backed up to: $BACKUP"
fi
echo "Done. Restart Claude Code (or run /agents and /skills) to pick everything up."
