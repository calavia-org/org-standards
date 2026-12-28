# Organizational AGENTS.md Manifest

> **Purpose**: Describe how organization-wide agent rules are developed, deployed, and discovered.
>
> **Model**: The org-wide rules file is developed in `org-standards`, deployed by the `omo` Ansible role to `~/.config/calavia-org/AGENTS.md`, and symlinked into each harness's native global rules file. Per-repo `AGENTS.md` files hold project-specific details and are auto-discovered by harnesses walking up the directory tree — no registry, no relative `../AGENTS.md` references.

## Deployment Model

```
org-standards/github-harness/AGENTS.md          ← source of truth (edited here)
        │  omo role clones org-standards
        ▼
~/.config/calavia-org/AGENTS.md                 ← canonical neutral copy
        │  symlink
        ├── ~/.config/opencode/AGENTS.md         ← OpenCode global rules
        ├── ~/.claude/CLAUDE.md                  ← Claude Code global rules
        └── ~/.codex/AGENTS.md                   ← Codex global rules
```

Per-repo `<repo>/AGENTS.md` files are auto-discovered by harnesses walking up from the workspace — they need no reference to the org-wide file.

## Validation Rules

Every per-repo AGENTS.md MUST:

1. ✅ Not override organization-wide rules (only add project-specific details)

The org-wide rules are loaded globally via `~/.config/calavia-org/AGENTS.md`; per-repo files no longer carry a `MANDATORY READ ../AGENTS.md` reference.

## Checking Consistency

```bash
# Validate deployed rules + symlinks + per-repo files
./scripts/verify-agents.sh

# Deploy latest standards to the machine's config dir
./scripts/sync-to-local.sh
```
