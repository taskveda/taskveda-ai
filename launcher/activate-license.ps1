$ErrorActionPreference = 'Stop'
$Support = 'Mail support@taskveda.in or text +91 99663 67583'
$Endpoint = 'https://script.google.com/macros/s/AKfycbwKkdFN1J_zCy9OkoCPXU56ZZpUE5G1L2kb42rAS0YsYl5a9-NmZZItulvyGnlJnWMujQ/exec'
$homeDir = $env:TASKVEDA_AI_HOME
if (-not $homeDir) { $homeDir = Join-Path $env:USERPROFILE 'taskveda-ai' }
$deviceFile = Join-Path $homeDir 'device.id'
$metaFile = Join-Path $homeDir 'license.meta'
$licenseFile = Join-Path $homeDir 'license.json'
$keyFile = Join-Path $homeDir 'license.key'
New-Item -ItemType Directory -Force -Path $homeDir | Out-Null

$deviceId = if (Test-Path $deviceFile) { (Get-Content $deviceFile -Raw).Trim() } else { '' }
if (-not $deviceId) {
  $deviceId = [guid]::NewGuid().ToString()
  Set-Content -Path $deviceFile -Value $deviceId -NoNewline
}

function Post-Json([string]$payload) {
  $bytes = [Text.Encoding]::UTF8.GetBytes($payload)
  $req = [Net.HttpWebRequest]::Create($Endpoint)
  $req.Method = 'POST'
  $req.ContentType = 'application/json'
  $req.ContentLength = $bytes.Length
  $req.Timeout = 30000
  $req.ReadWriteTimeout = 30000
  $stream = $req.GetRequestStream()
  $stream.Write($bytes, 0, $bytes.Length)
  $stream.Close()
  $resp = $req.GetResponse()
  $reader = New-Object IO.StreamReader($resp.GetResponseStream())
  $body = $reader.ReadToEnd()
  $reader.Close(); $resp.Close()
  return $body | ConvertFrom-Json
}

$force = $false
foreach ($a in $args) { if ($a -eq '--force' -or $a -eq 'force') { $force = $true } }
if ($env:TASKVEDA_LICENSE_FORCE -eq '1') { $force = $true }

# Re-check saved licence at most once per 24h. Fast timeout so low-end/slow networks do not hang.
if (-not $force -and (Test-Path $metaFile)) {
  try {
    $meta = Get-Content $metaFile -Raw | ConvertFrom-Json
    if ($meta.status -eq 'active' -and $meta.device_id -eq $deviceId) {
      $exp = [string]$meta.expires_at
      if ($exp -and ([datetime]::Parse($exp) -lt [datetime]::UtcNow)) {
        $expiredRole = [string]$meta.role
        Remove-Item $metaFile -Force -ErrorAction SilentlyContinue
        Remove-Item $licenseFile -Force -ErrorAction SilentlyContinue
        if ($expiredRole -eq 'trial') {
          Write-Host ''
          Write-Host 'Your free TaskVeda AI trial has ended.'
          Write-Host 'To continue using TaskVeda AI, upgrade your batch/access or contact TaskVeda.'
          Write-Host $Support
          Write-Host ''
          Write-Host 'Already have a new license key? Run: taskveda license'
          exit 1
        }
        # Non-trial expired: fall through to re-activation prompt below.
        throw 'expired'
      }
      $last = 0
      try { $last = [int64]$meta.last_check } catch { $last = 0 }
      $now = [DateTimeOffset]::UtcNow.ToUnixTimeSeconds()
      if (($now - $last) -gt 86400) {
        try {
          $payload = '{"action":"check","key_hash":"' + $meta.key_hash + '","device_id":"' + $deviceId + '"}'
          $r = Post-Json $payload
          if (-not $r.ok) {
            $err = [string]$r.error
            if ($err -eq 'expired' -or $err -eq 'trial_expired') {
              Remove-Item $metaFile -Force -ErrorAction SilentlyContinue
              Remove-Item $licenseFile -Force -ErrorAction SilentlyContinue
              Write-Host ''
              Write-Host 'Your free TaskVeda AI trial has ended.'
              Write-Host 'To continue using TaskVeda AI, upgrade your batch/access or contact TaskVeda.'
              Write-Host $Support
              Write-Host ''
              Write-Host 'Already have a new license key? Run: taskveda license'
              exit 1
            }
            Write-Host "TaskVeda AI access blocked: $err"
            Write-Host $Support
            exit 1
          }
          $meta | Add-Member -NotePropertyName last_check -NotePropertyValue $now -Force
          $meta | ConvertTo-Json -Compress | Set-Content $metaFile
        } catch {
          # offline/slow: allow the local record
        }
      }
      exit 0
    }
  } catch {
    Remove-Item $metaFile -Force -ErrorAction SilentlyContinue
  }
}

$key = ''
if ($env:TASKVEDA_LICENSE_KEY) { $key = $env:TASKVEDA_LICENSE_KEY.Trim() }
if (-not $key -and (Test-Path $keyFile)) { $key = (Get-Content $keyFile -Raw).Trim() }
if (-not $key) {
  Write-Host 'TaskVeda AI - activation required.'
  $key = Read-Host 'Enter your TaskVeda AI license key'
  $key = $key.Trim()
}
if (-not $key) { Write-Host 'License key is required.'; Write-Host $Support; exit 1 }

# One 7-day trial per laptop: block re-entering a trial key already used here.
$hashBytesCheck = [Security.Cryptography.SHA256]::Create().ComputeHash([Text.Encoding]::UTF8.GetBytes($key))
$keyHashCheck = [BitConverter]::ToString($hashBytesCheck).Replace('-', '').ToLower()
$trialUsed = Join-Path $homeDir 'trial.used'
if (Test-Path $trialUsed) {
  if ((Get-Content $trialUsed) -contains $keyHashCheck) {
    Write-Host ''
    Write-Host 'Your free TaskVeda AI trial has already been used on this laptop.'
    Write-Host 'To continue using TaskVeda AI, upgrade your batch/access or contact TaskVeda.'
    Write-Host $Support
    exit 1
  }
}

$hint = "$env:OS|$([Environment]::OSVersion.VersionString)|$env:COMPUTERNAME"
$hint = $hint.Substring(0, [Math]::Min(120, $hint.Length))
$name = $env:TASKVEDA_LICENSE_NAME
function Send-Activate([string]$who) {
  $p = @{ action = 'activate'; key = $key; device_id = $deviceId; machine_hint = $hint }
  if ($who) { $p['name'] = $who }
  Write-Host -NoNewline 'Activating...'
  $result = Post-Json ($p | ConvertTo-Json -Compress)
  Write-Host ' done'
  return $result
}
try {
  $r = Send-Activate $name
} catch {
  # one retry for cold-start / slow networks
  try {
    $r = Send-Activate $name
  } catch {
    Write-Host ' failed'
    Write-Host 'Cannot reach the TaskVeda AI license server. Check your internet, then run: taskveda license'
    Write-Host $Support
    exit 1
  }
}
if ($r.error -eq 'needs_name') {
  $name = Read-Host 'Enter your name for this TaskVeda AI access'
  $name = $name.Trim()
  if (-not $name) { Write-Host 'Name is required for this access.'; Write-Host $Support; exit 1 }
  try { $r = Send-Activate $name } catch { Write-Host 'Cannot reach the license server.'; exit 1 }
}
if (-not $r.ok) {
  $err = [string]$r.error
  if ($err -eq 'expired' -or $err -eq 'trial_expired') {
    Write-Host ''
    Write-Host 'Your free TaskVeda AI trial has ended.'
    Write-Host 'To continue using TaskVeda AI, upgrade your batch/access or contact TaskVeda.'
    Write-Host $Support
    exit 1
  }
  Write-Host "Activation failed: $err"
  Write-Host 'This key may be invalid, revoked, expired, or already used on another device.'
  Write-Host $Support
  exit 1
}

$hashBytes = [Security.Cryptography.SHA256]::Create().ComputeHash([Text.Encoding]::UTF8.GetBytes($key))
$hash = [BitConverter]::ToString($hashBytes).Replace('-', '').ToLower()
$meta = @{
  status = 'active'; device_id = $deviceId; key_hash = $hash
  role = [string]$r.role; name = [string]$name; expires_at = [string]$r.expires_at
  last_check = [DateTimeOffset]::UtcNow.ToUnixTimeSeconds()
}
$meta | ConvertTo-Json -Compress | Set-Content $metaFile
if ([string]$r.role -eq 'trial') {
  if (-not (Test-Path $trialUsed)) { New-Item -ItemType File -Force -Path $trialUsed | Out-Null }
  if ((Get-Content $trialUsed) -notcontains $keyHashCheck) { Add-Content -Path $trialUsed -Value $keyHashCheck }
}
Write-Host 'TaskVeda AI activated on this device.'
exit 0
