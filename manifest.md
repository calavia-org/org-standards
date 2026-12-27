# Organizational AGENTS.md Manifest

> **Purpose**: Registry of all organizational-level AGENTS.md files that govern multiple repositories or directories.
>
> **Rule**: The organization-wide rules file is developed in `org-standards` and deployed to `~/.config/calavia-org/AGENTS.md` (symlinked into each harness's global rules file). Per-repo `AGENTS.md` files hold project-specific details only and are auto-discovered by harnesses walking up the directory tree.

## Organizational Hierarchy

```
~/.config/calavia-org/AGENTS.md (organization-wide, deployed) ← BASE
├── (symlinked into ~/.config/opencode/AGENTS.md, ~/.claude/CLAUDE.md, ~/.codex/AGENTS.md)
│
workspace repos (auto-discovered per-repo rules, no relative path needed):
├── 3d-design/AGENTS.md (team: 3D design)
│   ├── keychains-3d/AGENTS.md
│   ├── spool-holder/AGENTS.md
│   └── gardening-tools/AGENTS.md
├── ansible-collection-setup/AGENTS.md
├── board-games-infra/AGENTS.md
├── detect-technologies/AGENTS.md
├── portainer-homelab-catalog/AGENTS.md
├── release-github/AGENTS.md
└── [future repos...]
```

## Registry

### Level 1: Organization-Wide

| Path | Scope | Repository | Governs |
|------|-------|------------|---------|
| `~/.config/calavia-org/AGENTS.md` | calavia-org | `calavia-org/org-standards` | All `calavia-org` repositories (deployed global rules) |
| `org-standards/github-harness/AGENTS.md` | calavia-org | `calavia-org/org-standards` | Source of truth for organization-wide rules |

### Level 2: Team/Domain

| Path | Scope | Team | Governs |
|------|-------|------|---------|
| `3d-design/AGENTS.md` | 3D Design | 3D-printing | All repos under `3d-design/` |

### Level 3: Repository-Specific

| Path | Domain | Repository |
|------|--------|------------|
| `ansible-collection-setup/AGENTS.md` | Ansible | `calavia-org/ansible-collection-setup` |
| `board-games-infra/AGENTS.md` | Terraform | `calavia-org/board-games-infra` |
| `detect-technologies/AGENTS.md` | GitHub Action | `calavia-org/detect-technologies` |
| `portainer-homelab-catalog/AGENTS.md` | Docker/Portainer | `calavia-org/portainer-homelab-catalog` |
| `release-github/AGENTS.md` | GitHub Action | `calavia-org/release-github` |
| `3d-design/keychains-3d/AGENTS.md` | OpenSCAD | `calavia-org/keychains-3d` |
| `3d-design/spool-holder/AGENTS.md` | OpenSCAD | `calavia-org/spool-holder` |
| `3d-design/gardening-tools/AGENTS.md` | OpenSCAD | `calavia-org/gardening-tools` |

## Validation Rules

Every per-repo AGENTS.md MUST:

1. ✅ Not override organization-wide rules (only add project-specific details)
2. ✅ Be listed in this manifest

The org-wide rules are loaded globally via `~/.config/calavia-org/AGENTS.md`; per-repo files no longer carry a `MANDATORY READ ../AGENTS.md` reference.

## Adding New Entries

When creating a new organizational AGENTS.md:

1. Add it to the appropriate table above
2. Update the hierarchy diagram
3. Run `./scripts/verify-agents.sh` to validate
4. Commit with `docs(manifest): add <name> to AGENTS.md registry`

## Checking Consistency

```bash
# Validate deployed rules + symlinks + per-repo files
./scripts/verify-agents.sh

# Deploy latest standards to the machine's config dir
./scripts/sync-to-local.sh
```
