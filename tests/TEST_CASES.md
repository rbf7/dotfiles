# Test coverage

Run the shell tests from the repository root (macOS or Linux, needs `zsh`):

```bash
npm ci
npx bats tests/bash
```

| File | Covers |
|------|--------|
| `bash/aliasrc.bats` | `ex`, safe file aliases, `gitpush`, `brewup`, `~/.aliasrc.local`, VS Code and AI shortcuts |
| `bash/install.bats` | symlinks, backups, zplug ghost entries, macOS without Homebrew |
| `bash/zshrc.bats` | with and without zplug, missing tools, Codex stubs, keybindings, syntax, aliases only in `.aliasrc`, local overrides, `devinfo` |

PowerShell: see [powershell/TEST_CASES.md](powershell/TEST_CASES.md).

## Not covered

- The `j` fallback when autojump is missing.
- The prompt badges.
- Answering "yes" to the installer's prompts (it would install software).
