# AGENTS.md — Dotfiles Management & Agent Behavior Guidelines

## 🛠️ Engineering & Configuration Standards

### 1. Language & Configuration Consistency
- **Strict English Rule**: All dotfiles, configurations, scripts, code, inline comments, commit messages, and documentation within this repository **MUST be written in standard English**.
- **No Non-ASCII Comments**: Configurations (TOML, YAML, Lua, JSON, Shell, PowerShell, etc.) must not contain non-English comments to ensure clean cross-platform rendering and avoid encoding issues across systems.
- **Exception for Rime Input Method**: Since Rime is fundamentally a Chinese input method engine, configuration files and schema patches under `rime/` (such as `default.custom.yaml`, `double_pinyin_flypy.custom.yaml`, `weasel.custom.yaml`) are allowed to retain Chinese comments, annotations, and Chinese font names.

### 2. Version Control with Jujutsu (`jj`) & Git
- **VCS Co-located Mode**: This repository is co-located with Jujutsu (`jj git init --colocate`). `jj` and `git` can be used seamlessly together.
- **Commit Message Specification**:
  - All commit messages and change descriptions **MUST be in standard English**.
  - Recommended format: Gitmoji + Conventional Commits (e.g., `feat: ...`, `fix: ...`, `chore: ...`, `refactor: ...`, `docs: ...`).
- **Jujutsu Best Practices**:
  - Describe current working change: `jj describe -m "<gitmoji> <message>"`
  - Finalize and start clean working copy: `jj new`
  - Absorb minor revisions: `jj absorb`
  - Push tracking bookmarks: `jj git push --bookmark <branch>` or `git push`

### 3. Dotfiles Management with mise
- **Cross-platform Strategy (Option A - Variants)**:
  - Keep a unified `config.toml` under `~/.config/mise/config.toml` (tracked via `~/.dotfiles/.config/mise/config.toml`).
  - Use `variants = [{ os = "windows", target = "..." }, { os = "linux", target = "..." }]` to dispatch targets per operating system.
  - Platforms that do not match an entry's variant must gracefully skip deployment without error.
- **Deploy & Sync Commands**:
  - Check status: `mise dot status` / `mise dot status --verbose`
  - Preview changes: `mise dot diff` or `mise dot apply --dry-run`
  - Apply configurations: `mise dot apply`
