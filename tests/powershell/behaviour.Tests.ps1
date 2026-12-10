Describe 'Profile behaviour' {
    BeforeAll {
        $repoRoot = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
        $script:profilePath = Join-Path $repoRoot 'Microsoft.PowerShell_profile.ps1'

        # Load the profile in a new pwsh, as a real session would, then run $Code.
        function script:Invoke-WithProfile([string] $Code) {
            $load = ". '$script:profilePath' *> `$null"
            (pwsh -NoProfile -NonInteractive -Command "$load; $Code" | Out-String).Trim()
        }
    }

    It 'gl, gcm and gcb are the Git functions, not the built-in aliases' {
        Invoke-WithProfile '(Get-Command gl, gcm, gcb).CommandType -join [char]44' |
            Should -Be 'Function,Function,Function'
    }

    It 'grep filters piped input' {
        Invoke-WithProfile "('alpha', 'beta' | grep beta).Line" | Should -Be 'beta'
    }

    It 'passes arguments on to terraform' {
        Invoke-WithProfile "function terraform { `"terraform `$args`" }; tfd -target=x" |
            Should -Be 'terraform destroy -target=x'
    }

    It 'gitpush stops when the commit fails' {
        $stubs = "function Read-Host { 'y' }; function git { if (`$args[0] -eq 'status') { ' M file' } else { `$args[0] }; `$global:LASTEXITCODE = [int](`$args[0] -eq 'commit') }"

        Invoke-WithProfile "$stubs; (gitpush 'msg') -join [char]44" | Should -Match 'add,commit$'
    }

    It 'scoopup updates, then deletes old versions and downloads' {
        $stub = "function scoop { `"scoop `$args`" }"

        Invoke-WithProfile "$stub; (scoopup) -join [char]44" |
            Should -Be 'scoop update,scoop update *,scoop cleanup *,scoop cache rm *'
    }

    It 'gitpush does nothing unless you answer yes' {
        $stubs = "function Read-Host { 'n' }; function git { if (`$args[0] -eq 'status') { ' M file' } else { `$args[0] }; `$global:LASTEXITCODE = 0 }"

        $result = Invoke-WithProfile "$stubs; gitpush 'msg'"

        $result | Should -Match 'Cancelled'
        $result | Should -Not -Match '\badd\b'
    }

    It 'la lists hidden and visible files' {
        $dir = Join-Path $TestDrive 'la'
        New-Item -ItemType Directory -Path $dir | Out-Null
        New-Item -ItemType File -Path (Join-Path $dir 'visible.txt') | Out-Null
        $hidden = New-Item -ItemType File -Path (Join-Path $dir '.hidden.txt')
        if ($IsWindows) { $hidden.Attributes = 'Hidden' }

        Invoke-WithProfile "@(la '$dir').Count" | Should -Be '2'
    }

    It 'devinfo reads the version from multi-line terraform JSON' {
        $stub = "function terraform { '{'; '`"terraform_version`": `"9.9.9`"'; '}' }"
        Invoke-WithProfile "$stub; devinfo *>&1 | Out-String" | Should -Match '9\.9\.9'
    }

    It 'reload applies profile changes to the running session' {
        $temp = Join-Path $TestDrive 'changed_profile.ps1'
        Set-Content -Path $temp -Value "function FromReload { 'reloaded' }"

        Invoke-WithProfile "`$PROFILE = '$temp'; reload; FromReload" | Should -Be 'reloaded'
    }

    It 'ghcs sends the question to the Copilot CLI' {
        Invoke-WithProfile "function copilot { `$args -join ' ' }; ghcs list big files" |
            Should -Match '^-s -p .*list big files$'
    }

    It 'AI shortcuts call the right tool with the right option' {
        $stubs = "function claude { `"claude `$args`" }; function codex { `"codex `$args`" }; function copilot { `"copilot `$args`" }"

        Invoke-WithProfile "$stubs; (cldc), (cxc), (copr) -join [char]59" |
            Should -Be 'claude --continue;codex resume --last;copilot --resume'
    }

    It 'does not alias vim to itself' {
        Invoke-WithProfile '[bool](Get-Alias vim -ErrorAction Ignore)' | Should -Be 'False'
    }
}
