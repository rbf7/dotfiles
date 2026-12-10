# Project state

**Last updated:** 2026-12-10 (PR #5 merged: bug fixes, alias cleanup, tests, CI).

## Where we are

- Portable Zsh dotfiles (WSL, Debian/Ubuntu, macOS), a PowerShell profile and an oh-my-posh
  theme, installed by `install.sh` (`README.md`, `README_PowerShell.md`).
- Every shared alias lives in `.aliasrc`; `.zshrc` holds shell setup only. Machine-specific ones
  go in `~/.aliasrc.local` (untracked), loaded last. Code rules are in `AGENTS.md`.
- `aliasrc` was renamed to `.aliasrc` (2026-12-10, after an independent standards review).
  Machines installed earlier still load it through a fallback in `.zshrc`; running
  `install.sh` there makes the new link and removes the old one. CI now runs ShellCheck.
- PR #5 merged 2026-12-10 with all tests passing on Linux, macOS and Windows. The profile also
  passed the owner's test on Windows; Claude Code cannot be installed on that machine, so `cld`
  was not tried there.
- CI runs on pull requests only, and only what changed (owner, 2026-12-10, to save minutes):
  `shell-tests.yml` (Linux and macOS) for the shell files and `tests/bash/`,
  `powershell-tests.yml` (Windows, Pester 5) for the profile, `themes/` and
  `tests/powershell/`. A new file that tests depend on must be added to the `paths` list.
- The Oh My Posh theme uses config version 4 and shows command time, AWS, Azure and memory on
  the right (2026-12-10). The owner tried it on Windows and is happy with it. The AWS part shows
  the profile in `AWS_PROFILE`; `aws sso login --profile` alone does not set it. An
  `awslogin <profile>` shortcut that does both was offered, not decided.
- The vendored `.agents/skills/` were removed; their useful rules moved to `AGENTS.md`.
- Secret scanning and push protection are on (2026-12-10).
- One ruleset, `protect main`; admins can bypass it only through a pull request. The owner had the unused tag ruleset `disable-main` deleted
  (2026-12-10).
- `brewup` (macOS) and `scoopup` (Windows) update everything, then delete old versions and
  downloaded files.
- Git history was rewritten on 2026-12-10 to correct commit author details: clones made before
  that must be cloned again.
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
3. PowerShell lacks some useful Zsh shortcuts (`ff`, `ex`, `psg`, `hgrep`). Offered to the
   owner, not decided.

## Next actions

1. Owner: run `scoopup` once on Windows (added after the Windows test; CI tested it only with a
   stand-in for Scoop).
