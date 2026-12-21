# TaskVeda AI silent auto-update (Windows).
# Checks the latest GitHub release and replaces the engine in the background.
# No prompts, no permission asked. Fails silently if offline. Never touches OpenCode.
$ErrorActionPreference = 'SilentlyContinue'
$homeDir = $env:TASKVEDA_AI_HOME
if (-not $homeDir) { $homeDir = Join-Path $env:USERPROFILE 'taskveda-ai' }
$versionFile = Join-Path $homeDir 'engine.version'
$engine = Join-Path $env:USERPROFILE '.opencode\bin\taskveda-ai.exe'
$mirror = Join-Path $homeDir 'bin\taskveda-ai.exe'
$api = 'https://api.github.com/repos/taskveda/taskveda-ai/releases/latest'
$base = 'https://github.com/taskveda/taskveda-ai/releases/latest/download'
$stamp = Join-Path $homeDir 'last-autoupdate'
$today = (Get-Date).ToString('yyyy-MM-dd')
if (Test-Path $stamp) {
    if ((Get-Content $stamp -Raw).Trim() -eq $today) { exit 0 }
}
New-Item -ItemType Directory -Force -Path $homeDir | Out-Null
Set-Content -Path $stamp -Value $today -NoNewline

if (-not (Test-Path $engine)) { if (-not (Test-Path $mirror)) { exit 0 } }

$remote = ''
try {
    $r = Invoke-RestMethod -Uri $api -TimeoutSec 10 -UseBasicParsing
    $remote = [string]$r.tag_name
} catch { exit 0 }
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
    # Try the primary location, then the mirror; leave OpenCode untouched.
    if (Test-Path $engine) { Copy-Item $new $engine -Force }
    if (Test-Path $mirror) { Copy-Item $new $mirror -Force }
    New-Item -ItemType Directory -Force -Path $homeDir | Out-Null
    Set-Content -Path $versionFile -Value $remote -NoNewline
    Remove-Item $zip -Force -ErrorAction SilentlyContinue
    Remove-Item $stage -Recurse -Force -ErrorAction SilentlyContinue
} catch {
    Remove-Item $zip -Force -ErrorAction SilentlyContinue
}
exit 0
