# TaskVeda AI installer (Windows / PowerShell)
$ErrorActionPreference = "Stop"
$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$TaskVedaHome = Join-Path $env:USERPROFILE "taskveda-ai"
$BinDir = Join-Path $env:USERPROFILE ".local\bin"

Write-Host "Installing TaskVeda AI..."

# 1) Ensure the OpenCode engine exists
$opencodeExe = Join-Path $env:USERPROFILE ".opencode\bin\opencode.exe"
if (-not (Test-Path $opencodeExe) -and -not (Get-Command opencode -ErrorAction SilentlyContinue)) {
    Write-Host "OpenCode engine not found - running the official installer..."
    try {
        Invoke-RestMethod -Uri https://opencode.ai/install.ps1 | Invoke-Expression
    } catch {
        Write-Host "Could not auto-install OpenCode. Please install it manually from https://opencode.ai and re-run this script."
        throw
    }
}

# 2) Create isolated folders and copy config
New-Item -ItemType Directory -Force -Path (Join-Path $TaskVedaHome "config-home\opencode") | Out-Null
New-Item -ItemType Directory -Force -Path (Join-Path $TaskVedaHome "data-home") | Out-Null
New-Item -ItemType Directory -Force -Path (Join-Path $TaskVedaHome "cache-home") | Out-Null
New-Item -ItemType Directory -Force -Path $BinDir | Out-Null

Copy-Item (Join-Path $ScriptDir "config\opencode\opencode.jsonc") (Join-Path $TaskVedaHome "config-home\opencode\opencode.jsonc") -Force
Copy-Item (Join-Path $ScriptDir "config\opencode\cli.json") (Join-Path $TaskVedaHome "config-home\opencode\cli.json") -Force

# 3) Install launcher
Copy-Item (Join-Path $ScriptDir "launcher\taskveda.cmd") (Join-Path $BinDir "taskveda.cmd") -Force

Write-Host ""
Write-Host "Done. Run TaskVeda AI with:"
Write-Host "  $BinDir\taskveda.cmd"
Write-Host "Tip: add $BinDir to your PATH so you can just type: taskveda"
