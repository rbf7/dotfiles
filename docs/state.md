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
- A ruleset protects `main` (confirmed by the owner, 2026-12-10).

## Open items

None is urgent; the owner picks.

1. `install.sh` runs remote installer scripts from moving branches (zplug `master`, Homebrew
   `HEAD`). Pin zplug to a commit for stricter installs.
2. PowerShell `reload` has no lasting effect (it dot-sources inside a function scope). Use
   `. $PROFILE` instead.
3. `ghcs`/`ghce`/`ghcg` use the `gh copilot` extension, which GitHub is believed to have
   retired (not verified).

## Next actions

1. **Pending, on the owner's Windows PC:** try the profile in real use. CI cannot check the
   Oh My Posh prompt or `mise`. Also: `Get-Command gl, gcm, gcb` shows three functions and
   `'abc' | grep a` matches.
2. Owner: merge the pull request.
3. **With the owner, later:** review the repository's two rulesets.
