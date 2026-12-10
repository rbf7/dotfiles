# PowerShell 7+ Profile — Windows 11/10
# Prompt:  Oh My Posh (Tokyo Night theme)
# Modules: PSReadLine
# Mirrors the Zsh dotfiles developer config in style and aliases
# =============================================================================


# =============================================================================
# 0. SAFETY — abort gracefully if running in a restricted/non-interactive scope
# =============================================================================

if (-not $Host.UI.RawUI) { return }


# =============================================================================
# 1. OH MY POSH — Tokyo Night theme
#    Install: scoop install oh-my-posh
#    Docs:    https://ohmyposh.dev
# =============================================================================

if (Get-Command oh-my-posh -ErrorAction SilentlyContinue) {

    # Prefer profile-home theme path for production usage.
    # Keep repo paths as fallback for local dotfiles development.
    $profile_Home = Split-Path -Parent $PROFILE
    $ompThemeCandidates = @(
        (Join-Path $profile_Home 'tokyo-dev.omp.json'),
        (Join-Path $PSScriptRoot 'themes\powershell\tokyo-dev.omp.json'),
        (Join-Path $HOME 'dotfiles\themes\powershell\tokyo-dev.omp.json'),
        '\\wsl.localhost\Debian\root\dotfiles\themes\powershell\tokyo-dev.omp.json'
    )
    $OmpTheme = $ompThemeCandidates | Where-Object { Test-Path $_ } | Select-Object -First 1
    # POSH_THEMES_PATH is not always set, and Join-Path fails on an empty path.
    if (-not $OmpTheme -and $env:POSH_THEMES_PATH) {
        $OmpTheme = Join-Path $env:POSH_THEMES_PATH 'tokyo.omp.json'
    }

    if ($OmpTheme -and (Test-Path $OmpTheme)) {
        oh-my-posh init pwsh --config $OmpTheme | Invoke-Expression
    } else {
        # Theme file not found — render a minimal pure-PowerShell Tokyo Night
        # prompt so the profile never crashes or falls back to the default.
        Write-Host "  [oh-my-posh] theme not found (repo or built-in): $OmpTheme" -ForegroundColor DarkGray
        Write-Host "  Run: oh-my-posh font install    then restart terminal." -ForegroundColor DarkGray

        function prompt {
            $lastOk    = $?
            $gitBranch = ""
            if (Get-Command git -ErrorAction SilentlyContinue) {
                $branch = git branch --show-current 2>$null
                if ($branch) { $gitBranch = " ($branch)" }
            }
            $path   = $ExecutionContext.SessionState.Path.CurrentLocation.Path `
                      -replace [regex]::Escape($HOME), "~"
            $blue   = "`e[38;5;111m"
            $purple = "`e[38;5;141m"
            $cyan   = "`e[38;5;117m"
            $green  = "`e[38;5;114m"
            $red    = "`e[38;5;210m"
            $grey   = "`e[38;5;60m"
            $reset  = "`e[0m"
            $arrow  = if ($lastOk) { "${green}❯${reset}" } else { "${red}❯${reset}" }
            "${blue}$env:USERNAME${reset}${grey}@${reset}${purple}$env:COMPUTERNAME${reset} ${cyan}${path}${reset}${green}${gitBranch}${reset}`n${arrow} "
        }
    }

} else {
    Write-Host ""
    Write-Host "  Oh My Posh is not installed." -ForegroundColor DarkGray
    Write-Host "  Install with:  scoop install oh-my-posh" -ForegroundColor DarkGray
    Write-Host "  Then restart this terminal." -ForegroundColor DarkGray
    Write-Host ""
}


# =============================================================================
# MISE — tool version manager (https://mise.jdx.dev)
#    Keep it here: after Oh My Posh, so mise's prompt hook is not overwritten,
#    and before the Get-Command checks below, so tools installed by mise are found.
# =============================================================================

if (Get-Command mise -ErrorAction SilentlyContinue) {
    (& mise activate pwsh) | Out-String | Invoke-Expression
}


# =============================================================================
# 2. KIRO — Terminal shell integration
#    Kiro is Amazon's AI code editor (https://kiro.dev)
#    This line enables shell integration features inside Kiro's terminal
# =============================================================================

if (($env:TERM_PROGRAM -eq "kiro") -and (Get-Command kiro -ErrorAction SilentlyContinue)) {
    $kiroIntegrationPath = kiro --locate-shell-integration-path pwsh 2>$null
    if ($kiroIntegrationPath) { . $kiroIntegrationPath }
}


# =============================================================================
# 3. PSREADLINE — history, autosuggestions, syntax highlighting
#    Install: scoop install psreadline  (or: Install-Module PSReadLine -Force)
# =============================================================================

$psReadLineLoaded = Get-Module -Name PSReadLine -ErrorAction SilentlyContinue
if (-not $psReadLineLoaded -and (Get-Module -ListAvailable -Name PSReadLine)) {
    try {
        Import-Module PSReadLine -ErrorAction Stop
    } catch {
        Write-Host ""
        Write-Host "  PSReadLine failed to import: $($_.Exception.Message)" -ForegroundColor DarkGray
        Write-Host ""
    }
}

if (Get-Command Set-PSReadLineOption -ErrorAction SilentlyContinue) {
    # Behaviour
    Set-PSReadLineOption -EditMode Emacs                          # familiar keybindings
    Set-PSReadLineOption -HistorySearchCursorMovesToEnd           # cursor at end on history search
    Set-PSReadLineOption -MaximumHistoryCount 200000
    Set-PSReadLineOption -HistoryNoDuplicates

    # Autosuggestions (like zsh-autosuggestions).
    # Some non-interactive hosts do not support prediction rendering.
    try {
        Set-PSReadLineOption -PredictionSource History
        Set-PSReadLineOption -PredictionViewStyle ListView        # dropdown list view
    } catch {}

    # Tokyo Night colours for syntax highlighting
    Set-PSReadLineOption -Colors @{
        Command            = "`e[38;5;111m"   # soft blue    — commands
        Parameter          = "`e[38;5;117m"   # sky cyan     — parameters
        String             = "`e[38;5;114m"   # muted green  — strings
        Variable           = "`e[38;5;141m"   # soft purple  — variables
        Operator           = "`e[38;5;210m"   # soft red     — operators
        Number             = "`e[38;5;215m"   # warm orange  — numbers
        Comment            = "`e[38;5;60m"    # grey-blue    — comments
        Keyword            = "`e[38;5;176m"   # orchid       — keywords
        Type               = "`e[38;5;74m"    # teal         — types
        InlinePrediction   = "`e[38;5;60m"    # grey-blue    — suggestions
    }

    # Keybindings to mirror Zsh config
    Set-PSReadLineKeyHandler -Chord "Ctrl+p"        -Function HistorySearchBackward
    Set-PSReadLineKeyHandler -Chord "Ctrl+n"        -Function HistorySearchForward
    Set-PSReadLineKeyHandler -Chord "Ctrl+f"        -Function AcceptSuggestion       # accept inline suggestion
    Set-PSReadLineKeyHandler -Chord "Ctrl+Spacebar" -Function AcceptSuggestion
    Set-PSReadLineKeyHandler -Chord "UpArrow"       -Function HistorySearchBackward
    Set-PSReadLineKeyHandler -Chord "DownArrow"     -Function HistorySearchForward
    Set-PSReadLineKeyHandler -Chord "Tab"           -Function MenuComplete

} else {
    Write-Host ""
    Write-Host "  PSReadLine not found. Install with:" -ForegroundColor DarkGray
    Write-Host "  Install with:  scoop install psreadline" -ForegroundColor DarkGray
    Write-Host "  Or via PS Gallery: Install-Module PSReadLine -Force -Scope CurrentUser" -ForegroundColor DarkGray
    Write-Host ""
}


# =============================================================================
# 4. DEVINFO — print all installed tool versions (mirrors Zsh devinfo)
# =============================================================================

function devinfo {
    Write-Host ""
    Write-Host "  🖥  OS        : $([System.Runtime.InteropServices.RuntimeInformation]::OSDescription.Trim())" -ForegroundColor DarkGray

    $tools = @(
        @{ cmd = "python";    label = "🐍 Python   "; args = "--version" },
        @{ cmd = "node";      label = "⬡  Node      "; args = "--version" },
        @{ cmd = "npm";       label = "📦 npm       "; args = "--version" },
        @{ cmd = "java";      label = "☕ Java      "; args = "-version" },
        @{ cmd = "terraform"; label = "🏗  Terraform "; args = "version -json" },
        @{ cmd = "docker";    label = "🐳 Docker    "; args = "--version" },
        @{ cmd = "aws";       label = "☁️  AWS CLI   "; args = "--version" },
        @{ cmd = "go";        label = "🐹 Go        "; args = "version" },
        @{ cmd = "rustc";     label = "🦀 Rust      "; args = "--version" },
        @{ cmd = "ruby";      label = "💎 Ruby      "; args = "--version" },
        @{ cmd = "php";       label = "🐘 PHP       "; args = "--version" },
        @{ cmd = "git";       label = "🌿 Git       "; args = "--version" },
        @{ cmd = "codex";     label = "🤖 Codex     "; args = "--version" }
    )

    foreach ($t in $tools) {
        if (Get-Command $t.cmd -ErrorAction SilentlyContinue) {
            try {
                $output = & $t.cmd ($t.args -split " ") 2>&1
                if ($t.cmd -eq "terraform") {
                    # Terraform returns JSON over several lines — parse all of it
                    $ver = ($output | Out-String | ConvertFrom-Json).terraform_version
                } else {
                    $ver = $output | Select-Object -First 1
                }
                Write-Host "  $($t.label): $ver" -ForegroundColor Gray
            } catch {
                Write-Host "  $($t.label): (error reading version)" -ForegroundColor DarkGray
            }
        }
    }
    Write-Host ""
}


# =============================================================================
# 5. ALIASES — mirrors aliasrc from Zsh config
# =============================================================================

# --- Navigation ---
function .. { Set-Location .. }
function ... { Set-Location ../.. }
function .... { Set-Location ../../.. }
function ~ { Set-Location $HOME }

# --- File listing (mirrors ls aliases) ---
function l   { Get-ChildItem -Force @args }
function ll  { Get-ChildItem -Force @args | Format-List }
function la  { Get-ChildItem -Force @args }
function lt  { Get-ChildItem -Force @args | Sort-Object LastWriteTime -Descending }
# Not 'lS': names ignore case, so the built-in 'ls' alias would win.
function lsize { Get-ChildItem -Force @args | Sort-Object Length -Descending }

# --- Editor ---
# No 'vim' alias: a name aliased to itself stops PowerShell finding vim.exe.
Set-Alias -Name vi  -Value vim  -Option AllScope -Force -ErrorAction SilentlyContinue

# --- Grep equivalent ---
# Works both ways: 'grep text file.txt' and 'something | grep text'
function grep {
    if ($MyInvocation.ExpectingInput) { $input | Select-String @args }
    else { Select-String @args }
}
function ftext { Get-ChildItem -Recurse | Select-String @args }

# --- Git ---
function gitpush {
    param([Parameter(Mandatory)][string]$Message)
    # Stop at the first step that fails
    git add .
    if ($LASTEXITCODE -ne 0) { return }
    git commit -m $Message
    if ($LASTEXITCODE -ne 0) { return }
    git pull --rebase
    if ($LASTEXITCODE -ne 0) { return }
    git push
}

function gitupdate {
    # Update key path to match your SSH key filename
    $keyPath = "$HOME\.ssh\id_ed25519"
    if (Test-Path $keyPath) {
        ssh-add $keyPath
        ssh -T git@github.com
    } else {
        Write-Host "SSH key not found at $keyPath — update gitupdate in your profile." -ForegroundColor Yellow
    }
}

# NOTE: 'gp' is reserved by PowerShell (Get-ItemProperty) — using 'gpush' instead
# NOTE: always use -Force on Set-Alias to avoid read-only conflicts on re-load
Set-Alias -Name gpush -Value gitpush  -Force
Set-Alias -Name gup   -Value gitupdate -Force

# gl, gcm and gcb are built-in aliases (Get-Location, Get-Command, Get-Clipboard).
# Aliases win over functions, so remove them or the functions below never run.
Remove-Item -Path Alias:gl, Alias:gcm, Alias:gcb -Force -ErrorAction SilentlyContinue

function gs  { git status @args }
function gl  { git log --oneline --graph --decorate -15 @args }
function gco { git checkout @args }
function gcb { git checkout -b @args }
function gaa { git add -A @args }
function gcm { git commit -m @args }
function gd  { git diff @args }
function gds { git diff --staged @args }
function grb { git rebase @args }
function gst { git stash @args }
function gstp{ git stash pop @args }

# --- Python ---
Set-Alias -Name py -Value python -Force

function venv {
    python -m venv .venv
    .\.venv\Scripts\Activate.ps1
}
function activate { .\.venv\Scripts\Activate.ps1 }
function pyver { python --version }

# --- Node / React ---
function nodever { node --version; npm --version }
function nr  { npm run @args }
function nrd { npm run dev @args }
function nrb { npm run build @args }
function nrt { npm run test @args }
function nri { npm install @args }

# --- Terraform ---
# Always pass @args on: without it 'tfd -target=x' would destroy everything.
Set-Alias -Name tf -Value terraform -Force
function tfi { terraform init @args }
function tfp { terraform plan @args }
function tfa { terraform apply @args }
function tfd { terraform destroy @args }
function tfver { terraform version }
function tfw { terraform workspace list @args }

# --- Java ---
function javaver { java -version }
function mvnw { .\mvnw @args }
function gradlew { .\gradlew @args }

# --- Go ---
function gorun   { go run . @args }
function gobuild { go build ./... @args }
function gotest  { go test ./... @args }
function gotidy  { go mod tidy @args }
function gover   { go version }

# --- Rust ---
function cb     { cargo build @args }
function cr     { cargo run @args }
function ct     { cargo test @args }
function ccheck { cargo check @args }
function cfmt   { cargo fmt @args }
function rustver{ rustc --version }

# --- Ruby ---
function rubyver { ruby --version }
function be  { bundle exec @args }
function bi  { bundle install @args }
function rs  { bundle exec rails server @args }
function rc  { bundle exec rails console @args }

# --- PHP ---
function phpver { php --version }
function cpa { composer install @args }
function cpu { composer update @args }
function cpd { composer dump-autoload @args }

# --- Docker ---
Set-Alias -Name dk -Value docker -Force
function dkc    { docker compose @args }
function dkcu   { docker compose up -d @args }
function dkcd   { docker compose down @args }
function dkps   { docker ps --format "table {{.Names}}\t{{.Status}}\t{{.Ports}}" @args }
function dkclean{ docker system prune @args } # prompts unless you pass -f
function dklogs { docker logs -f @args }

# --- Utilities ---
function ports  { netstat -ano | Select-String "LISTENING" }
function myip   { (Invoke-RestMethod ifconfig.me/ip).Trim() }
function path   { $env:PATH -split ";" }
function now    { Get-Date -Format "yyyy-MM-dd HH:mm:ss" }
function cls    { Clear-Host }

# reload — run the profile again in the current session.
# A plain function cannot: whatever it dot-sources vanishes when it returns.
# A function inside a module can run the profile in the caller's scope.
$null = New-Module -Name ProfileReload -ScriptBlock {
    function reload {
        [CmdletBinding()]
        param()
        $PSCmdlet.SessionState.InvokeCommand.InvokeScript(
            $PSCmdlet.SessionState, [scriptblock]::Create('. $PROFILE'))
    }
}

# Open profile in editor
function edit-profile {
    # $env:EDITOR is a Unix convention — not set on Windows by default.
    # Falls back: VS Code → Notepad++ → Notepad
    if     (Get-Command code      -ErrorAction SilentlyContinue) { code      $PROFILE }
    elseif (Get-Command notepad++ -ErrorAction SilentlyContinue) { notepad++ $PROFILE }
    else                                                          { notepad   $PROFILE }
}

# --- VPN (OpenVPN via sc/services — rename to match your service name) ---
function vpn-start  { Start-Service  "OpenVPNServiceInteractive" -ErrorAction SilentlyContinue }
function vpn-stop   { Stop-Service   "OpenVPNServiceInteractive" -ErrorAction SilentlyContinue }
function vpn-status { Get-Service    "OpenVPNServiceInteractive" -ErrorAction SilentlyContinue }


# =============================================================================
# 6. IDE TERMINAL INTEGRATION
# =============================================================================

# --- VS Code ---
# Enables shell integration: command decorations, terminal history, quick fix
# Only activates when running inside VS Code's integrated terminal
if ($env:TERM_PROGRAM -eq "vscode") {
    if (Get-Command code -ErrorAction SilentlyContinue) {
        $vscodeIntegrationPath = code --locate-shell-integration-path pwsh 2>$null
        if ($vscodeIntegrationPath) { . $vscodeIntegrationPath }
    }
}

# Useful VS Code shortcuts
function vsc  { code . }                        # open current dir in VS Code
function vscd { code --diff @args }             # diff two files: vscd file1 file2
function vsca { code --add @args }              # add folder to current workspace


# --- IntelliJ IDEA ---
# Opens current directory or a specific file/project in IDEA
# Requires: Tools → Create Command-line Launcher in IDEA (creates 'idea' binary)
function idea {
    $ideaCmd = Get-Command idea -CommandType Application -ErrorAction SilentlyContinue
    if ($ideaCmd) {
        & $ideaCmd.Source @args
    } else {
        # Fallback: try common install paths
        $ideaPaths = @(
            "$env:LOCALAPPDATA\JetBrains\Toolbox\apps\IDEA-U\ch-0\*\bin\idea64.exe",
            "$env:LOCALAPPDATA\JetBrains\Toolbox\apps\IDEA-C\ch-0\*\bin\idea64.exe",
            "C:\Program Files\JetBrains\IntelliJ IDEA*\bin\idea64.exe"
        )
        $ideaBin = $ideaPaths | ForEach-Object { Get-Item $_ -ErrorAction SilentlyContinue } |
                   Select-Object -First 1
        if ($ideaBin) { & $ideaBin.FullName @args }
        else { Write-Host "IDEA not found. Enable 'idea' CLI in Tools → Create Command-line Launcher." -ForegroundColor Yellow }
    }
}


# --- PyCharm ---
# Requires: Tools → Create Command-line Launcher in PyCharm (creates 'charm' binary)
function charm {
    $charmCmd = Get-Command charm -CommandType Application -ErrorAction SilentlyContinue
    if ($charmCmd) {
        & $charmCmd.Source @args
    } else {
        $charmPaths = @(
            "$env:LOCALAPPDATA\JetBrains\Toolbox\apps\PyCharm-P\ch-0\*\bin\pycharm64.exe",
            "$env:LOCALAPPDATA\JetBrains\Toolbox\apps\PyCharm-C\ch-0\*\bin\pycharm64.exe",
            "C:\Program Files\JetBrains\PyCharm*\bin\pycharm64.exe"
        )
        $charmBin = $charmPaths | ForEach-Object { Get-Item $_ -ErrorAction SilentlyContinue } |
                    Select-Object -First 1
        if ($charmBin) { & $charmBin.FullName @args }
        else { Write-Host "PyCharm not found. Enable 'charm' CLI in Tools → Create Command-line Launcher." -ForegroundColor Yellow }
    }
}


# =============================================================================
# 7. GITHUB COPILOT / CODEX CLI
# =============================================================================

# --- GitHub Copilot CLI ---
# Install: winget install GitHub.Copilot   (or: scoop install copilot-cli)
# Usage:
#   ghcs "how do I list files by size"     — suggest a command
#   ghce "why is my docker build failing"  — explain a command or error
#   ghcg "undo my last commit"             — suggest a git command
function Invoke-CopilotPrompt([string] $Prompt) {
    if (-not (Get-Command copilot -ErrorAction SilentlyContinue)) {
        Write-Host "GitHub Copilot CLI not found. Install: winget install GitHub.Copilot" -ForegroundColor Yellow
        return
    }
    # -p answers and exits, with no tools pre-approved; -s prints only the answer
    copilot -s -p $Prompt
}

function ghcs { Invoke-CopilotPrompt "Suggest a PowerShell command and explain it briefly: $args" }
function ghce { Invoke-CopilotPrompt "Explain this command or error: $args" }
function ghcg { Invoke-CopilotPrompt "Suggest a git command and explain it briefly: $args" }

# Tab completion for gh if not already registered
if ((Get-Command gh -ErrorAction SilentlyContinue) -and -not (Get-Command __gh_complete -ErrorAction SilentlyContinue)) {
    gh completion -s powershell | Out-String | Invoke-Expression
}


# --- OpenAI Codex CLI ---
# Install: npm install -g @openai/codex
# Usage:
#   codex
#   codexr   — resume all tasks (workspace-write, no approval prompts)
if (Get-Command codex -ErrorAction SilentlyContinue) {
    # Enable tab completion — codex uses 'powershell' not 'pwsh' as the shell name.
    # Guard against empty output to avoid 'Cannot bind argument' errors.
    try {
        $codexCompletion = codex completion powershell 2>$null
        if ($codexCompletion) { $codexCompletion | Out-String | Invoke-Expression }
    } catch {}

    function codexr {
        codex -C . -s workspace-write -a never resume --all @args
    }
} else {
    function codex {
        Write-Host "Codex CLI not found." -ForegroundColor Yellow
        Write-Host "Install: npm install -g @openai/codex" -ForegroundColor DarkGray
    }
    function codexr {
        Write-Host "Codex CLI not found." -ForegroundColor Yellow
        Write-Host "Install: npm install -g @openai/codex" -ForegroundColor DarkGray
    }
}


# =============================================================================
# 8. STARTUP MESSAGE
# =============================================================================

Write-Host ""
Write-Host "  PowerShell $($PSVersionTable.PSVersion) — Developer Profile loaded." -ForegroundColor DarkGray
Write-Host "  Run devinfo to see installed tool versions." -ForegroundColor DarkGray
Write-Host ""




