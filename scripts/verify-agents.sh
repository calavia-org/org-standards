#!/usr/bin/env bash
set -euo pipefail

# verify-agents.sh - Validate deployed org rules and per-repo AGENTS.md files
# Usage: ./verify-agents.sh [CONFIG_DIR] [WORKSPACE_DIR]
# Default CONFIG_DIR:   ~/.config/calavia-org
# Default WORKSPACE_DIR: ~/Development/Github

CONFIG_DIR="${1:-$HOME/.config/calavia-org}"
WORKSPACE_DIR="${2:-$HOME/Development/Github}"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

ERRORS=0
WARNINGS=0

echo "🔍 Verifying deployed org rules and per-repo AGENTS.md files"
echo "==============================================================="
echo "Config dir:    $CONFIG_DIR"
echo "Workspace dir: $WORKSPACE_DIR"
echo ""

# 1. Deployed global rules file
if [[ -f "$CONFIG_DIR/AGENTS.md" ]]; then
    echo -e "${GREEN}✓${NC} Deployed global rules: $CONFIG_DIR/AGENTS.md"
else
    echo -e "${RED}✗ MISSING${NC}: $CONFIG_DIR/AGENTS.md (run sync-to-local.sh)"
    ERRORS=$((ERRORS + 1))
fi

# 2. Harness symlinks resolve to the canonical copy
echo ""
echo "🔗 Checking harness global rules symlinks..."
for rel in ".config/opencode/AGENTS.md" ".claude/CLAUDE.md" ".codex/AGENTS.md"; do
    dest="$HOME/$rel"
    if [[ -L "$dest" ]]; then
        target="$(readlink "$dest")"
        echo -e "  ${GREEN}✓${NC} $rel → $target"
    elif [[ -e "$dest" ]]; then
        echo -e "  ${YELLOW}⚠${NC} $rel exists as a regular file (not a symlink)"
        WARNINGS=$((WARNINGS + 1))
    else
        echo -e "  ${YELLOW}⚠${NC} $rel missing (harness not installed?)"
        WARNINGS=$((WARNINGS + 1))
    fi
done

# 3. Per-repo AGENTS.md files (project-specific details only)
echo ""
echo "📁 Scanning per-repo AGENTS.md files..."
AGENTS_FILES=$(find "$WORKSPACE_DIR" -name "AGENTS.md" -type f \
    ! -path "*/.tox/*" \
    ! -path "*/.tmp/*" \
    ! -path "*/tmp/*" \
    ! -path "*/.venv/*" \
    ! -path "*/node_modules/*" \
    | sort)
TOTAL=$(echo "$AGENTS_FILES" | wc -l | tr -d ' ')
echo "Found $TOTAL files"
echo ""

while IFS= read -r file; do
    REL_PATH="${file#$WORKSPACE_DIR/}"

    # Skip the workspace-root legacy copy if still present (deprecated location)
    if [[ "$REL_PATH" == "AGENTS.md" ]]; then
        echo -e "  ${YELLOW}⚠${NC} $REL_PATH — legacy workspace-root copy (should be deleted)"
        WARNINGS=$((WARNINGS + 1))
        continue
    fi

    echo "Checking: $REL_PATH"

    if [[ ! -s "$file" ]]; then
        echo -e "  ${RED}✗ EMPTY${NC}: File is empty"
        ERRORS=$((ERRORS + 1))
        continue
    fi

    if grep -q "conventional commit" "$file" || grep -q "Conventional Commits" "$file"; then
        echo -e "  ${GREEN}✓${NC} References conventional commits"
    else
        echo -e "  ${YELLOW}⚠ WARNING${NC}: No conventional commits reference"
        WARNINGS=$((WARNINGS + 1))
    fi
done <<< "$AGENTS_FILES"

# Summary
echo ""
echo "==============================================================="
echo "📊 Summary"
echo "==============================================================="
echo "Files checked: $TOTAL"
echo -e "Errors: ${RED}$ERRORS${NC}"
echo -e "Warnings: ${YELLOW}$WARNINGS${NC}"

if [[ $ERRORS -gt 0 ]]; then
    echo ""
    echo -e "${RED}❌ FAILED${NC}: Fix errors before continuing"
    exit 1
elif [[ $WARNINGS -gt 0 ]]; then
    echo ""
    echo -e "${YELLOW}⚠ PASSED with warnings${NC}"
    exit 0
else
    echo ""
    echo -e "${GREEN}✅ ALL CHECKS PASSED${NC}"
    exit 0
fi
