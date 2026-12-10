# PowerShell test coverage

Needs PowerShell 7 and Pester 5. From the repository root:

```powershell
Invoke-Pester -Path .\tests\powershell
```

| File | Covers |
|------|--------|
| `profile.Tests.ps1` | syntax, theme lookup, Kiro and VS Code guards, aliases, `codexr` |
| `behaviour.Tests.ps1` | loads the profile in a new `pwsh`: Git shortcuts, `grep`, argument forwarding, `gitpush`, `scoopup`, `la`, `devinfo`, `reload`, Copilot and AI shortcuts, `vim` |
| `README_profile_consistency.Tests.ps1` | `README_PowerShell.md` agrees with the profile |

## Not covered

- `edit-profile`, the VPN functions.
- The prompt itself (Oh My Posh).
