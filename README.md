# calavia-org Organization Standards

Central repository for organization-wide development standards, harnesses, and governance rules.

## Structure

```
.
├── github-harness/
│   └── AGENTS.md              # Organization-wide GitHub workflow rules
├── templates/
│   ├── AGENTS.md.template                # Template for new per-repo AGENTS.md files
│   └── .pre-commit-config.yaml.template  # Canonical pre-commit hook set
├── manifest.md                # Registry of all organizational AGENTS.md locations
└── README.md                  # This file
```

## Usage

### For Development Machines

Local governance rules are distributed by the `calaviaorg.setup.omo` role in `calavia-org/ansible-collection-setup`. After merging a rules change here, re-run that role to sync `~/.cache/org-standards` and update `~/.config/calavia-org/AGENTS.md` (symlinked into `~/.config/opencode/AGENTS.md`, `~/.claude/CLAUDE.md`, `~/.codex/AGENTS.md`).

### For CI/CD

Reference reusable workflows from `calavia-org/workflows-lib`:

```yaml
jobs:
  pr-check:
    uses: calavia-org/workflows-lib/.github/workflows/pr-check-and-test.yml@v0
    secrets:
      github-token: ${{ secrets.GITHUB_TOKEN }}
```

### For New Repositories

1. Copy `templates/AGENTS.md.template` to your new repo
2. Copy `templates/.pre-commit-config.yaml.template` to `.pre-commit-config.yaml` in the new repo, then run `pre-commit install --install-hooks` and `pre-commit install --hook-type commit-msg`
3. Add project-specific details
4. Ensure branch protection rules are configured (see `github-harness/AGENTS.md` Section 1.2)

## Maintenance

When updating organization-wide rules:

1. Edit `github-harness/AGENTS.md` in this repo
2. Open a PR with conventional commit format
3. After merge, re-run the `calaviaorg.setup.omo` role on development machines to distribute the updated rules
4. Update `manifest.md` if new organizational AGENTS.md locations are added

## Related Repositories

| Repository | Purpose |
|------------|---------|
| `calavia-org/workflows-lib` | Reusable GitHub Actions workflows |
| `calavia-org/release-github` | Semantic versioning and release action |
| `<user>/dotfiles` | Personal development environment configuration |

---

**Last Updated**: 2026-12-31
**Maintained By**: calavia-org
**Enforced By**: Pre-commit hooks, branch protection, CI checks
