# ------------------------------------------------------------------------------
# Console & Output Encoding (Ensures UTF-8 across all PowerShell versions)
# ------------------------------------------------------------------------------
if ($PSVersionTable.PSVersion.Major -lt 7) {
    $OutputEncoding = [console]::InputEncoding = [console]::OutputEncoding = New-Object System.Text.UTF8Encoding
}

# ------------------------------------------------------------------------------
# Sync Environment PATH (Machine + User)
# ------------------------------------------------------------------------------
$env:Path = [Environment]::GetEnvironmentVariable('Path', 'Machine') + ';' + [Environment]::GetEnvironmentVariable('Path', 'User')
$env:AGENT_BROWSER_CDP = [Environment]::GetEnvironmentVariable('AGENT_BROWSER_CDP', 'User')
$env:AGENT_BROWSER_AUTO_CONNECT = [Environment]::GetEnvironmentVariable('AGENT_BROWSER_AUTO_CONNECT', 'User')

# ------------------------------------------------------------------------------
# Modern CLI Aliases (grep, bat, eza)
# ------------------------------------------------------------------------------
Set-Alias -Name grep -Value rg -Option AllScope -Force -ErrorAction SilentlyContinue
Set-Alias -Name cat -Value bat -Option AllScope -Force -ErrorAction SilentlyContinue
Set-Alias -Name ls -Value eza -Option AllScope -Force -ErrorAction SilentlyContinue
Set-Alias -Name exa -Value eza -Option AllScope -Force -ErrorAction SilentlyContinue
function global:l { eza -l --icons --git @args }
function global:la { eza -la --icons --git @args }
function global:ll { eza -l --icons --git @args }
function global:lt { eza --tree --level=2 --icons @args }

# ------------------------------------------------------------------------------
# SSH Utilities (Expose Git for Windows' ssh-copy-id while keeping native ssh)
# ------------------------------------------------------------------------------
function global:ssh-copy-id {
    $gitSh = "$env:ProgramFiles\Git\bin\sh.exe"
    if (Test-Path $gitSh) {
        & $gitSh /usr/bin/ssh-copy-id @args
    } else {
        Write-Error "Git for Windows sh.exe not found at $gitSh"
    }
}

# ------------------------------------------------------------------------------
# z.lua (Fast Cache Init)
# ------------------------------------------------------------------------------
$zlScript = "$HOME\scoop\apps\z.lua\current\z.lua"
if (Test-Path $zlScript) {
    $zlCache = "$HOME\.cache\z.lua.ps1"
    if (-not (Test-Path $zlCache) -or (Get-Item $zlScript).LastWriteTime -gt (Get-Item $zlCache).LastWriteTime) {
        New-Item -ItemType Directory -Force (Split-Path $zlCache) | Out-Null
        (lua $zlScript --init powershell enhanced fzf) -join "`n" | Set-Content $zlCache
    }
    . $zlCache
}

# ------------------------------------------------------------------------------
# Personal Utility Module (HandyKit - Autoloading Enabled)
# ------------------------------------------------------------------------------
# Ensure PSModulePath includes PowerShell Core modules directory when running in Windows PowerShell 5.1
$pwshCoreModules = Join-Path ([Environment]::GetFolderPath('MyDocuments')) 'PowerShell\Modules'
if ($PSVersionTable.PSVersion.Major -lt 7 -and (Test-Path $pwshCoreModules)) {
    if ($env:PSModulePath -notlike "*$pwshCoreModules*") {
        $env:PSModulePath = "$pwshCoreModules;$env:PSModulePath"
    }
}

# ------------------------------------------------------------------------------
# mise (Polyglot Runtime & Toolchain Manager - Direct Activation)
# Always activate from the live environment; never cache the activation script,
# because its output embeds a PATH snapshot that goes stale across PATH changes.
# ------------------------------------------------------------------------------
if (Get-Command mise -ErrorAction SilentlyContinue) {
    if ($PSVersionTable.PSVersion.Major -lt 7) {
        $env:MISE_PWSH_CHPWD_WARNING = '0'
    }
    mise activate pwsh | Out-String | Invoke-Expression
}

# ------------------------------------------------------------------------------
# Terminal Configuration (Oh My Posh - Deferred Initialization)
# ------------------------------------------------------------------------------
function global:prompt {
    if (Get-Command oh-my-posh -ErrorAction SilentlyContinue) {
        oh-my-posh init pwsh --config cert | Invoke-Expression
        & $Function:prompt
    } else {
        "PS $($executionContext.SessionState.Path.CurrentLocation)> "
    }
}
