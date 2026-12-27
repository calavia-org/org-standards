#!/usr/bin/env bash
set -euo pipefail

# sync-to-local.sh - Deploy organization standards to the machine's config dir
#
# Writes the org-wide harness to the neutral config home and symlinks each
# harness's native global rules file to it, so every harness auto-loads the
# rules on every session without any relative ../AGENTS.md path.
#
# Usage: ./sync-to-local.sh [CONFIG_DIR]
# Default CONFIG_DIR: ~/.config/calavia-org

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ORG_STANDARDS_DIR="$SCRIPT_DIR/.."
CONFIG_DIR="${1:-$HOME/.config/calavia-org}"

# Colors for output
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Each entry: "harness|native rules file (under $HOME)"
HARNESS_TARGETS=(
  "OpenCode|.config/opencode/AGENTS.md"
  "Claude Code|.claude/CLAUDE.md"
  "Codex|.codex/AGENTS.md"
)

echo "🔄 Deploying organization standards"
echo "===================================="
echo "Source:    $ORG_STANDARDS_DIR/github-harness/AGENTS.md"
echo "Config dir: $CONFIG_DIR"
echo ""

mkdir -p "$CONFIG_DIR"

# 1. Write the canonical neutral copy
if [[ -f "$ORG_STANDARDS_DIR/github-harness/AGENTS.md" ]]; then
    echo "📄 Writing $CONFIG_DIR/AGENTS.md ..."
    cp "$ORG_STANDARDS_DIR/github-harness/AGENTS.md" "$CONFIG_DIR/AGENTS.md"
    echo -e "${GREEN}✓${NC} Canonical copy written"
else
    echo "⚠ Source AGENTS.md not found at $ORG_STANDARDS_DIR/github-harness/AGENTS.md"
    exit 1
fi

# 2. Symlink each harness's native global rules file to the canonical copy
echo ""
echo "🔗 Symlinking harness global rules files..."
for entry in "${HARNESS_TARGETS[@]}"; do
    harness="${entry%%|*}"
    rel="${entry#*|}"
    dest="$HOME/$rel"
    dest_dir="$(dirname "$dest")"

    mkdir -p "$dest_dir"

    # Replace any existing regular file (or dangling symlink) atomically
    if [[ -e "$dest" || -L "$dest" ]] && [[ ! -L "$dest" ]]; then
        echo -e "  ${YELLOW}⚠${NC} $rel exists as a regular file — skipping (manual migration required)"
        continue
    fi

    ln -sfn "$CONFIG_DIR/AGENTS.md" "$dest"
    echo -e "  ${GREEN}✓${NC} $harness → $rel"
done

echo ""
echo -e "${GREEN}✅ Deployment complete!${NC}"
echo ""
echo "The org-wide rules now auto-load in every harness via its global rules file."
echo "Repo local copies are untouched; only the deployed config was written."
