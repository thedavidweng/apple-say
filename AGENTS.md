# Apple Say

- Run `mise run gate` before every push (`hk.pkl` enforces this on `pre-push`).
- Keep this single root `AGENTS.md`; never add `CLAUDE.md`, `GEMINI.md`, `.cursorrules`, `.windsurfrules`, or `.clinerules`.
- Standards baseline: `thedavidweng/home` (`docs/standards.md`).

## Agent skills

### Issue tracker

Issues and PRDs live in GitHub Issues; use the `gh` CLI. See `docs/agents/issue-tracker.md`.

### Triage labels

Use the default labels: `needs-triage`, `needs-info`, `ready-for-agent`, `ready-for-human`, and `wontfix`. See `docs/agents/triage-labels.md`.

### Domain docs

This is a single-context repo; read root `GLOSSARY.md` and `docs/adr/` as relevant. See `docs/agents/domain.md`.

### Minimal footprint

Pursue minimal app and repo footprint. Write zero dead or redundant code; always prefer compressed, compact assets and size-optimized builds.
