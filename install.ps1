# TaskVeda AI installer (Windows / PowerShell)
# Installs the launcher, copies the TaskVeda config into isolated folders,
# and adds the launcher folder to your PATH so you can just type: taskveda
$ErrorActionPreference = "Stop"
$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$TaskVedaHome = Join-Path $env:USERPROFILE "taskveda-ai"
$BinDir = Join-Path $env:USERPROFILE ".local\bin"

Write-Host "Installing TaskVeda AI..."

# 1) Ensure the TaskVeda AI runtime exists (use stable OpenCode engine)
$opencodeExe = Join-Path $env:USERPROFILE ".opencode\bin\opencode.exe"
if (-not (Test-Path $opencodeExe)) {
    Write-Host "Installing TaskVeda AI engine..."
    try {
        $prev = $ProgressPreference; $ProgressPreference = 'SilentlyContinue'
        irm https://opencode.ai/install.ps1 | iex
        $ProgressPreference = $prev
        Write-Host "TaskVeda AI engine ready."
    } catch {
        Write-Host "Could not complete TaskVeda AI setup automatically. Please check your internet connection and re-run this script."
        Write-Host "Or install manually: irm https://opencode.ai/install.ps1 | iex"
        throw
    }
}
# Remove old crashing branded binary if present
$oldBranded = Join-Path $env:USERPROFILE ".opencode\bin\taskveda-ai.exe"
if (Test-Path $oldBranded) { Remove-Item $oldBranded -Force -ErrorAction SilentlyContinue }
$oldBranded2 = Join-Path $TaskVedaHome "bin\taskveda-ai.exe"
if (Test-Path $oldBranded2) { Remove-Item $oldBranded2 -Force -ErrorAction SilentlyContinue }

# 2) Create isolated folders and copy config
New-Item -ItemType Directory -Force -Path (Join-Path $TaskVedaHome "config-home\opencode") | Out-Null
New-Item -ItemType Directory -Force -Path (Join-Path $TaskVedaHome "data-home") | Out-Null
New-Item -ItemType Directory -Force -Path (Join-Path $TaskVedaHome "cache-home") | Out-Null
New-Item -ItemType Directory -Force -Path $BinDir | Out-Null

# Back up an existing config before refreshing (preserves any local customizations)
$existingConfig = Join-Path $TaskVedaHome "config-home\opencode\opencode.jsonc"
if (Test-Path $existingConfig) {
    Copy-Item $existingConfig ($existingConfig + ".bak") -Force
    Write-Host "Backed up existing config to $existingConfig.bak"
}

Copy-Item (Join-Path $ScriptDir "config\taskveda-ai\config.jsonc") (Join-Path $TaskVedaHome "config-home\opencode\opencode.jsonc") -Force
Copy-Item (Join-Path $ScriptDir "config\taskveda-ai\cli.json") (Join-Path $TaskVedaHome "config-home\opencode\cli.json") -Force
Copy-Item (Join-Path $ScriptDir "config\taskveda-ai\license.required") (Join-Path $TaskVedaHome "license.required") -Force

# 3) Install launcher
Copy-Item (Join-Path $ScriptDir "launcher\taskveda.cmd") (Join-Path $BinDir "taskveda.cmd") -Force
Copy-Item (Join-Path $ScriptDir "launcher\activate-license.ps1") (Join-Path $TaskVedaHome "activate-license.ps1") -Force

# 4) Add the launcher folder to the user PATH (idempotent) + refresh this session
$userPath = [Environment]::GetEnvironmentVariable("Path", "User")
$pathUpdated = $false
if ([string]::IsNullOrWhiteSpace($userPath)) {
    [Environment]::SetEnvironmentVariable("Path", $BinDir, "User")
    $pathUpdated = $true
} elseif (($userPath -split ';') -notcontains $BinDir) {
    [Environment]::SetEnvironmentVariable("Path", ($userPath.TrimEnd(';') + ';' + $BinDir), "User")
    $pathUpdated = $true
}
if (($env:Path -split ';') -notcontains $BinDir) { $env:Path = "$env:Path;$BinDir" }

Write-Host ""
# 5) Verify the launcher actually runs
try {
    $version = & (Join-Path $BinDir "taskveda.cmd") --version 2>&1 | Select-Object -First 1
    Write-Host "Verified: $version"
} catch {
    Write-Warning "Installed, but the version check failed. Open a NEW PowerShell window and try: taskveda --version"
}

Write-Host ""
Write-Host "Done. Open a NEW PowerShell window, then run:"
Write-Host "  taskveda                                        # interactive coding agent"
Write-Host '  taskveda run "Build me a study notes app"       # build something in one line'
Write-Host ""
if ($pathUpdated) {
    Write-Host "Note: added $BinDir to your PATH. New terminals pick it up automatically."
} else {
    Write-Host "Note: $BinDir was already on your PATH."
}
