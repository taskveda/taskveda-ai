# TaskVeda AI silent auto-update (Windows).
# Checks the latest GitHub release and replaces the engine in the background.
# No prompts, no permission asked. Fails silently if offline. Never touches OpenCode.
$ErrorActionPreference = 'SilentlyContinue'
$homeDir = $env:TASKVEDA_AI_HOME
if (-not $homeDir) { $homeDir = Join-Path $env:USERPROFILE 'taskveda-ai' }
$versionFile = Join-Path $homeDir 'engine.version'
$engine = Join-Path $env:USERPROFILE '.opencode\bin\taskveda-ai.exe'
$mirror = Join-Path $homeDir 'bin\taskveda-ai.exe'
$latest = 'https://github.com/taskveda/taskveda-ai/releases/latest'
$base = 'https://github.com/taskveda/taskveda-ai/releases/latest/download'
New-Item -ItemType Directory -Force -Path $homeDir | Out-Null

if (-not (Test-Path $engine)) { if (-not (Test-Path $mirror)) { exit 0 } }

# Use the release redirect (github.com), NOT api.github.com: the API is limited to
# 60 requests/hour per IP and silently fails for a whole batch on one college network.
$remote = ''
$curl0 = Get-Command curl.exe -ErrorAction SilentlyContinue
if ($curl0) {
    $head = & $curl0.Source -sIL --connect-timeout 4 --max-time 12 $latest 2>$null
    foreach ($line in $head) {
        if ($line -match '(?i)tag/(v\d+\.\d+\.\d+)') { $remote = $Matches[1] }
    }
} else {
    $loc = ''
    try {
        $r = Invoke-WebRequest -Uri $latest -Method Head -MaximumRedirection 0 -TimeoutSec 12 -UseBasicParsing -ErrorAction Stop
        $loc = [string]$r.Headers['Location']
    } catch {
        try { $loc = [string]$_.Exception.Response.Headers['Location'] } catch {}
    }
    if ($loc -match '(?i)tag/(v\d+\.\d+\.\d+)') { $remote = $Matches[1] }
}
if ([string]::IsNullOrWhiteSpace($remote)) { exit 0 }
$local = ''
if (Test-Path $versionFile) { $local = (Get-Content $versionFile -Raw).Trim() }
if ($remote -eq $local) { exit 0 }

$zip = Join-Path $env:TEMP 'taskveda-ai-autoupdate.zip'
$url = "$base/taskveda-ai-windows-x64.zip"
try {
    $curl = Get-Command curl.exe -ErrorAction SilentlyContinue
    if ($curl) {
        & $curl.Source -fsSL --max-time 180 -o $zip $url
        if ($LASTEXITCODE -ne 0) { throw 'download failed' }
    } else {
        Invoke-WebRequest -Uri $url -OutFile $zip -TimeoutSec 180 -UseBasicParsing
    }
    $stage = Join-Path $env:TEMP 'taskveda-ai-autoupdate'
    if (Test-Path $stage) { Remove-Item $stage -Recurse -Force }
    Expand-Archive -Path $zip -DestinationPath $stage -Force
    $new = Join-Path $stage 'taskveda-ai.exe'
    if (-not (Test-Path $new)) { throw 'missing engine' }
    # Try the primary location, then the mirror. If locked by a running session,
    # write .new.exe which the launcher picks up next start. Leave OpenCode untouched.
    foreach ($target in @($engine, $mirror)) {
        try { if (Test-Path $target) { Copy-Item $new $target -Force -ErrorAction Stop } }
        catch {
            $alt = [IO.Path]::ChangeExtension($target, "new.exe")
            Copy-Item $new $alt -Force -ErrorAction SilentlyContinue
        }
    }
    # Refresh launcher + updater scripts so fixes reach existing installs (no prompts).
    $lzip = Join-Path $env:TEMP 'taskveda-launcher.zip'
    try {
        $curl2 = Get-Command curl.exe -ErrorAction SilentlyContinue
        if ($curl2) { & $curl2.Source -fsSL --max-time 60 -o $lzip "$base/taskveda-launcher.zip" }
        else { Invoke-WebRequest -Uri "$base/taskveda-launcher.zip" -OutFile $lzip -TimeoutSec 60 -UseBasicParsing }
        $lstage = Join-Path $env:TEMP 'taskveda-launcher-stage'
        if (Test-Path $lstage) { Remove-Item $lstage -Recurse -Force }
        Expand-Archive -Path $lzip -DestinationPath $lstage -Force
        $binDir = Join-Path $env:USERPROFILE '.local\bin'
        foreach ($f in @('taskveda.cmd','auto-update.ps1','activate-license.ps1')) {
            $src = Join-Path $lstage "launcher\$f"
            if (Test-Path $src) {
                if (Test-Path $binDir) { Copy-Item $src (Join-Path $binDir $f) -Force }
                if (Test-Path $homeDir) { Copy-Item $src (Join-Path $homeDir $f) -Force }
            }
        }
        Remove-Item $lzip -Force -ErrorAction SilentlyContinue
        Remove-Item $lstage -Recurse -Force -ErrorAction SilentlyContinue
    } catch {}
    New-Item -ItemType Directory -Force -Path $homeDir | Out-Null
    Set-Content -Path $versionFile -Value $remote -NoNewline
    Remove-Item $zip -Force -ErrorAction SilentlyContinue
    Remove-Item $stage -Recurse -Force -ErrorAction SilentlyContinue
} catch {
    Remove-Item $zip -Force -ErrorAction SilentlyContinue
}
exit 0
