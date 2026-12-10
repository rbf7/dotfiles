# Project state

**Last updated:** 2026-12-10 (bug fixes, alias cleanup, tests, CI workflow, housekeeping).

## Where we are

- Portable Zsh dotfiles (WSL, Debian/Ubuntu, macOS), a PowerShell profile and an oh-my-posh
  theme, installed by `install.sh` (`README.md`, `README_PowerShell.md`).
- Every shared alias lives in `aliasrc`; `.zshrc` holds shell setup only. Machine-specific ones
  go in `~/.aliasrc.local` (untracked), loaded last. Code rules are in `AGENTS.md`.
- PR #5 (2026-12-10), first CI run: shell tests 26 of 26 on Linux and macOS, PowerShell tests
  23 of 23 on Windows.
- `.github/workflows/tests.yml` runs the shell tests on Linux and macOS and the PowerShell
  tests (Pester 5) on Windows, on every pull request.
- The vendored `.agents/skills/` were removed; their useful rules moved to `AGENTS.md`.
- Secret scanning and push protection are on (2026-12-10).
- One ruleset, `protect main`; admins can bypass it only through a pull request. The owner had the unused tag ruleset `disable-main` deleted
  (2026-12-10).
- IntelliJ and PyCharm launchers removed (owner, 2026-12-10). AI shortcuts in both shells:
  `cld`, `cx`, `cop` (+ `c` continue, `r` resume).
- `ghcs`/`ghce`/`ghcg` use the GitHub Copilot CLI (`copilot`); the old `gh` extension was
  retired in 2025. zplug is installed by `git clone` (its old installer address is gone).
- CI keeps all three systems: standard runners are free on public repositories. If this one
  becomes private, drop the macOS job first (about ten times the Linux price per minute).

## Open items

None is urgent; the owner picks.

1. zplug has had no release since 2017. Consider loading the plugins from Homebrew/apt
   packages instead. (Decided 2026-12-10: do not pin its version.)
2. `install.sh` runs the Homebrew installer from its moving `HEAD` branch.

## Next actions

1. **Pending, on the owner's Windows PC:** try the profile in real use. CI cannot check the
   Oh My Posh prompt or `mise`. Also: `Get-Command gl, gcm, gcb` shows three functions and
   `'abc' | grep a` matches.
2. Owner: merge the pull request after the Windows test.
