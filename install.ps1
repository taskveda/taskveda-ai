# TaskVeda AI installer (Windows / PowerShell)
# Installs the launcher, copies the TaskVeda config into isolated folders,
# and adds the launcher folder to your PATH so you can just type: taskveda
$ErrorActionPreference = "Stop"
$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$TaskVedaHome = Join-Path $env:USERPROFILE "taskveda-ai"
$BinDir = Join-Path $env:USERPROFILE ".local\bin"

Write-Host " Installing TaskVeda AI..."

# 1) Remove old TaskVeda/Bun engines that could crash
foreach ($p in @(
  (Join-Path $env:USERPROFILE ".opencode\bin\taskveda-ai.exe"),
  (Join-Path $TaskVedaHome "bin\taskveda-ai.exe")
)) { if (Test-Path $p) { Remove-Item $p -Force -ErrorAction SilentlyContinue } }
$oldMarker = Join-Path $env:USERPROFILE ".opencode\bin\.taskveda-runtime"
if (Test-Path $oldMarker) { Remove-Item $oldMarker -Force -ErrorAction SilentlyContinue }

# 2) Install TaskVeda AI engine (Node single-executable: no Bun, no Bun crash)
$runtimeDir = Join-Path $TaskVedaHome "bin"
$legacyRuntimeDir = Join-Path $env:USERPROFILE ".opencode\bin"
New-Item -ItemType Directory -Force -Path $runtimeDir | Out-Null
New-Item -ItemType Directory -Force -Path $legacyRuntimeDir | Out-Null
$taskvedaExe = Join-Path $runtimeDir "taskveda-ai.exe"
Write-Host "  Downloading TaskVeda AI (this may take a minute)..."
try {
    $zipPath = Join-Path $env:TEMP "taskveda-ai-runtime.zip"
    $url = "https://github.com/taskveda/taskveda-ai/releases/latest/download/taskveda-ai-windows-x64.zip"
    $bits = Get-Command Start-BitsTransfer -ErrorAction SilentlyContinue
    $curl = Get-Command curl.exe -ErrorAction SilentlyContinue
    if ($curl) {
        # Fast download in 4 parallel parts with a live spinner + MB/percentage.
        $parts = @()
        $len = 0
        try {
            $head = & $curl.Source -fsSLI $url 2>$null
            foreach ($line in $head) {
                if ($line -match '(?i)^content-length:\s*(\d+)') { $len = [int64]$Matches[1] }
            }
        } catch {}
        $procs = @()
        $watch = @()
        if ($len -gt 4000000) {
            $seg = [int64][math]::Ceiling($len / 4)
            for ($i = 0; $i -lt 4; $i++) {
                $start = $i * $seg
                $end = [math]::Min((($i + 1) * $seg) - 1, $len - 1)
                if ($start -gt $end) { continue }
                $part = "$zipPath.part$i"
                $parts += $part; $watch += $part
                $procs += Start-Process -FilePath $curl.Source -ArgumentList @('-fsSL','--max-time','300','-r',"$start-$end",'-o',$part,$url) -PassThru -NoNewWindow
            }
        } else {
            $watch += $zipPath
            $procs += Start-Process -FilePath $curl.Source -ArgumentList @('-fsSL','--max-time','300','-o',$zipPath,$url) -PassThru -NoNewWindow
        }
        while ($true) {
            $got = [int64]0
            foreach ($f in $watch) { if (Test-Path $f) { $got += (Get-Item $f).Length } }
            $pct = 0
            if ($len -gt 0) { $pct = [int][math]::Floor($got * 100 / $len) }
            $mb = [math]::Floor($got / 1MB); $tmb = [math]::Floor($len / 1MB)
            Write-Host -NoNewline ("`r   {0} / {1} MB  {2}%  " -f $mb, $tmb, $pct)
            $running = @($procs | Where-Object { -not $_.HasExited })
            if ($running.Count -eq 0) { break }
            Start-Sleep -Milliseconds 400
        }
        $procs | Wait-Process -ErrorAction SilentlyContinue
        Write-Host ""
        $ok = $true
        if ($parts.Count -gt 0) {
            $seg = [int64][math]::Ceiling($len / 4)
            for ($i = 0; $i -lt $parts.Count; $i++) {
                $want = [math]::Min((($i + 1) * $seg), $len) - ($i * $seg)
                if (-not (Test-Path $parts[$i]) -or (Get-Item $parts[$i]).Length -ne $want) { $ok = $false }
            }
            if ($ok) {
                $fs = [IO.File]::Create($zipPath)
                foreach ($part in $parts) {
                    $in = [IO.File]::OpenRead($part); $in.CopyTo($fs); $in.Close()
                    Remove-Item $part -Force -ErrorAction SilentlyContinue
                }
                $fs.Close()
            } else {
                foreach ($part in $parts) { Remove-Item $part -Force -ErrorAction SilentlyContinue }
                & $curl.Source -fL --progress-bar -o $zipPath $url
                if ($LASTEXITCODE -ne 0) { throw "curl download failed" }
            }
        } elseif (-not (Test-Path $zipPath)) {
            & $curl.Source -fL --progress-bar -o $zipPath $url
            if ($LASTEXITCODE -ne 0) { throw "curl download failed" }
        }
        Write-Host "OK -  Download complete ($([math]::Floor((Get-Item $zipPath).Length / 1MB)) MB)"
    } elseif ($bits) {
        Import-Module BitsTransfer -ErrorAction SilentlyContinue
        Start-BitsTransfer -Source $url -Destination $zipPath -DisplayName "TaskVeda AI" -Description "Downloading TaskVeda AI..."
    } else {
        $prev = $ProgressPreference; $ProgressPreference = 'SilentlyContinue'
        Invoke-WebRequest -Uri $url -OutFile $zipPath -UseBasicParsing
        $ProgressPreference = $prev
    }
    # Extract to a STAGING folder first. Expand-Archive -Force on a running .exe fails with Access Denied.
    $stage = Join-Path $env:TEMP "taskveda-ai-stage"
    if (Test-Path $stage) { Remove-Item $stage -Recurse -Force -ErrorAction SilentlyContinue }
    Expand-Archive -Path $zipPath -DestinationPath $stage -Force
    $stagedExe = Join-Path $stage "taskveda-ai.exe"
    if (-not (Test-Path $stagedExe)) { throw "Engine missing from download" }

    # Replace the engine safely. If it is locked by a running TaskVeda session,
    # write a .new.exe that the launcher picks up on the next start.
    $installed = $false
    foreach ($target in @($taskvedaExe, (Join-Path $TaskVedaHome "bin\taskveda-ai.exe"))) {
        try {
            New-Item -ItemType Directory -Force -Path (Split-Path $target) | Out-Null
            Copy-Item $stagedExe $target -Force -ErrorAction Stop
            $installed = $true
        } catch {
            $newTarget = [IO.Path]::ChangeExtension($target, "new.exe")
            Copy-Item $stagedExe $newTarget -Force -ErrorAction SilentlyContinue
        }
    }
    if (-not $installed) {
        Write-Host "WARNING:  Engine is in use. Close TaskVeda AI - the update will apply on next start."
    }
    Remove-Item $stage -Recurse -Force -ErrorAction SilentlyContinue
    Remove-Item $zipPath -Force -ErrorAction SilentlyContinue
    Set-Content -Path (Join-Path $runtimeDir ".taskveda-runtime") -Value "taskveda-ai-node" -NoNewline
    Write-Host "OK -  TaskVeda AI runtime ready."
} catch {
    try { $ProgressPreference = $prev } catch {}
    Write-Host "ERROR:  Could not complete TaskVeda AI setup automatically. Please check your internet connection and re-run this script."
    throw
}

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

# 3) Install launcher + silent updater
Copy-Item (Join-Path $ScriptDir "launcher\taskveda.cmd") (Join-Path $BinDir "taskveda.cmd") -Force
$updaterSrc = Join-Path $ScriptDir "launcher\auto-update.ps1"
if (Test-Path $updaterSrc) {
    Copy-Item $updaterSrc (Join-Path $BinDir "auto-update.ps1") -Force
    Copy-Item $updaterSrc (Join-Path $TaskVedaHome "auto-update.ps1") -Force
}
$versionFile = Join-Path $TaskVedaHome "engine.version"
if (-not (Test-Path $versionFile)) { Set-Content -Path $versionFile -Value "v0.2.15" -NoNewline }
Copy-Item (Join-Path $ScriptDir "launcher\activate-license.ps1") (Join-Path $TaskVedaHome "activate-license.ps1") -Force
Copy-Item (Join-Path $ScriptDir "launcher\activate-license.ps1") (Join-Path $BinDir "activate-license.ps1") -Force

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

# 6) Mandatory license activation (required for everyone — no bypass)
Write-Host ""
Write-Host "TaskVeda AI license activation is required (for everyone)."
$act = Join-Path $TaskVedaHome "activate-license.ps1"
if (-not (Test-Path $act)) { $act = Join-Path $BinDir "activate-license.ps1" }
$canPrompt = $false
try { $canPrompt = [Environment]::UserInteractive -and (-not $env:CI) -and (-not $env:GITHUB_ACTIONS) } catch { $canPrompt = $false }
if ($env:TASKVEDA_LICENSE_KEY) {
    Write-Host "Activating with the provided license key..."
    Write-Host ""
    & powershell -NoProfile -ExecutionPolicy Bypass -File $act
    if ($LASTEXITCODE -ne 0) {
        Write-Host ""
        Write-Host "License activation failed. TaskVeda AI is not activated." -ForegroundColor Red
        Write-Host "Mail support@taskveda.in or text +91 99663 67583"
        exit 1
    }
} elseif ($canPrompt) {
    Write-Host "Enter your license key now to finish setup."
    Write-Host ""
    & powershell -NoProfile -ExecutionPolicy Bypass -File $act
    if ($LASTEXITCODE -ne 0) {
        Write-Host ""
        Write-Host "License activation did not complete. TaskVeda AI is not activated." -ForegroundColor Red
        Write-Host "Re-run: .\install.ps1   (or run: taskveda license after fixing the issue)"
        Write-Host "Mail support@taskveda.in or text +91 99663 67583"
        exit 1
    }
} else {
    Write-Host ""
    Write-Host "License activation is required, but no interactive terminal was detected." -ForegroundColor Red
    Write-Host "TaskVeda AI cannot be installed without activation." -ForegroundColor Red
    Write-Host "Re-run interactively:  .\install.ps1"
    Write-Host "Or provide a key:      `$env:TASKVEDA_LICENSE_KEY='YOUR_KEY'; .\install.ps1"
    Write-Host "Mail support@taskveda.in or text +91 99663 67583"
    exit 1
}

Write-Host ""
Write-Host " Done. Open a NEW PowerShell window, then run:"
Write-Host "  taskveda                                        # interactive coding agent"
Write-Host '  taskveda run "Build me a study notes app"       # build something in one line'
Write-Host ""
if ($pathUpdated) {
    Write-Host "Note: added $BinDir to your PATH. New terminals pick it up automatically."
} else {
    Write-Host "Note: $BinDir was already on your PATH."
}
