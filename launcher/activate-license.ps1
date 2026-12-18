$ErrorActionPreference = 'Stop'
$home = $env:TASKVEDA_AI_HOME
if (-not $home) { $home = Join-Path $env:USERPROFILE 'taskveda-ai' }
$required = (Test-Path (Join-Path $home 'license.required'))
$licenseFile = Join-Path $home 'license.json'
$hashesFile = Join-Path $home 'license-hashes.txt'
$trialsFile = Join-Path $home 'license-trials.json'
$deviceFile = Join-Path $home 'device.id'
if (-not $required) { exit 0 }
function Read-License($path,$did){
  $raw = [IO.File]::ReadAllBytes($path)
  try { $obj = [Text.Encoding]::UTF8.GetString($raw) | ConvertFrom-Json } catch {
    $salt=[Text.Encoding]::UTF8.GetBytes(('TVAI::'+$did+'::taskveda'))
    $key=[System.Security.Cryptography.SHA256]::Create().ComputeHash($salt)
    $data=[Convert]::FromBase64String([Text.Encoding]::UTF8.GetString($raw))
    $dec=New-Object byte[] $data.Length
    for($i=0;$i -lt $data.Length;$i++){ $dec[$i]=$data[$i] -bxor $key[$i % $key.Length] }
    $obj = [Text.Encoding]::UTF8.GetString($dec) | ConvertFrom-Json
  }
  return $obj
}
function Write-License($path,$obj,$did){
  $raw=[Text.Encoding]::UTF8.GetBytes(($obj|ConvertTo-Json -Compress))
  $salt=[Text.Encoding]::UTF8.GetBytes(('TVAI::'+$did+'::taskveda'))
  $key=[System.Security.Cryptography.SHA256]::Create().ComputeHash($salt)
  $enc=New-Object byte[] $raw.Length
  for($i=0;$i -lt $raw.Length;$i++){ $enc[$i]=$raw[$i] -bxor $key[$i % $key.Length] }
  [IO.File]::WriteAllBytes($path, [Text.Encoding]::UTF8.GetBytes([Convert]::ToBase64String($enc)))
}
$did = if (Test-Path $deviceFile) { (Get-Content $deviceFile -Raw).Trim() } else { '' }
if (Test-Path $licenseFile) {
  try {
    $obj = Read-License $licenseFile $did
    if ($obj.status -eq 'active' -and $obj.device_id) {
      if ($obj.expires) {
        $exp = [datetime]::Parse($obj.expires)
        if ([datetime]::Today -gt $exp) {
          Write-Host 'Your TaskVeda AI trial access has expired.'
          Write-Host 'Contact TaskVeda to continue with the 45-day program.'
          Remove-Item $licenseFile -Force -ErrorAction SilentlyContinue
        } else { exit 0 }
      } else { exit 0 }
    }
  } catch { }
}
if (-not (Test-Path $hashesFile) -and -not (Test-Path $trialsFile)) { exit 0 }
Write-Host 'TaskVeda AI activation required.'
$k = Read-Host 'Enter your TaskVeda AI license key'
$k = $k.Trim()
if (-not $k) { Write-Host 'License key is required.'; exit 1 }
$h=[BitConverter]::ToString([System.Security.Cryptography.SHA256]::Create().ComputeHash([Text.Encoding]::UTF8.GetBytes($k))).Replace('-','').ToLower()
$ok=$false; $expires=''
if (Test-Path $hashesFile) {
  $hashes = Get-Content $hashesFile | ForEach-Object { $_.Trim() } | Where-Object { $_ }
  if ($hashes -contains $h) { $ok=$true }
}
if (-not $ok -and (Test-Path $trialsFile)) {
  try {
    $trials = Get-Content $trialsFile -Raw | ConvertFrom-Json
    foreach($t in $trials){ if($t.hash -eq $h){ $ok=$true; $expires=$t.expires; break } }
  } catch { }
}
if ($ok) {
  if ($expires) {
    $exp = [datetime]::Parse($expires)
    if ([datetime]::Today -gt $exp) {
      Write-Host 'Activation failed: trial_expired'
      Write-Host 'This trial key has expired. Contact TaskVeda for the 45-day program.'
      exit 1
    }
  }
  if (-not $did) { $did = [guid]::NewGuid().ToString(); Set-Content -Path $deviceFile -Value $did -NoNewline }
  $obj=@{status='active';device_id=$did;key_hash=$h;activated_at=[int][DateTimeOffset]::UtcNow.ToUnixTimeSeconds()}
  if ($expires) { $obj['expires']=$expires }
  Write-License $licenseFile $obj $did
  Write-Host 'TaskVeda AI activated on this device.'
  exit 0
} else {
  Write-Host 'Activation failed: invalid_key'
  Write-Host 'This license key is invalid. Contact TaskVeda.'
  exit 1
}
