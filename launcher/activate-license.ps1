$ErrorActionPreference = 'Stop'
$home = $env:TASKVEDA_AI_HOME
if (-not $home) { $home = Join-Path $env:USERPROFILE 'taskveda-ai' }
$required = (Test-Path (Join-Path $home 'license.required'))
$licenseFile = Join-Path $home 'license.json'
$hashesFile = Join-Path $home 'license-hashes.txt'
$deviceFile = Join-Path $home 'device.id'
if (-not $required) { exit 0 }
if (Test-Path $licenseFile) {
  try {
    $did = if (Test-Path $deviceFile) { (Get-Content $deviceFile -Raw).Trim() } else { '' }
    $raw = [IO.File]::ReadAllBytes($licenseFile)
    try { $obj = [Text.Encoding]::UTF8.GetString($raw) | ConvertFrom-Json } catch {
      $salt=[Text.Encoding]::UTF8.GetBytes(('TVAI::'+$did+'::taskveda'))
      $key=[System.Security.Cryptography.SHA256]::Create().ComputeHash($salt)
      $data=[Convert]::FromBase64String([Text.Encoding]::UTF8.GetString($raw))
      $dec=New-Object byte[] $data.Length
      for($i=0;$i -lt $data.Length;$i++){ $dec[$i]=$data[$i] -bxor $key[$i % $key.Length] }
      $obj = [Text.Encoding]::UTF8.GetString($dec) | ConvertFrom-Json
    }
    if ($obj.status -eq 'active' -and $obj.device_id) { exit 0 }
  } catch { }
}
if (-not (Test-Path $hashesFile)) { exit 0 }
Write-Host 'TaskVeda AI activation required.'
$k = Read-Host 'Enter your TaskVeda AI license key'
$k = $k.Trim()
if (-not $k) { Write-Host 'License key is required.'; exit 1 }
$h=[BitConverter]::ToString([System.Security.Cryptography.SHA256]::Create().ComputeHash([Text.Encoding]::UTF8.GetBytes($k))).Replace('-','').ToLower()
$hashes = Get-Content $hashesFile | ForEach-Object { $_.Trim() } | Where-Object { $_ }
if ($hashes -contains $h) {
  $did = if (Test-Path $deviceFile) { (Get-Content $deviceFile -Raw).Trim() } else { [guid]::NewGuid().ToString() }
  Set-Content -Path $deviceFile -Value $did -NoNewline
  $obj=@{status='active';device_id=$did;key_hash=$h;activated_at=[int][DateTimeOffset]::UtcNow.ToUnixTimeSeconds()}
  $raw=[Text.Encoding]::UTF8.GetBytes(($obj|ConvertTo-Json -Compress))
  $salt=[Text.Encoding]::UTF8.GetBytes(('TVAI::'+$did+'::taskveda'))
  $key=[System.Security.Cryptography.SHA256]::Create().ComputeHash($salt)
  $enc=New-Object byte[] $raw.Length
  for($i=0;$i -lt $raw.Length;$i++){ $enc[$i]=$raw[$i] -bxor $key[$i % $key.Length] }
  [IO.File]::WriteAllBytes($licenseFile, [Text.Encoding]::UTF8.GetBytes([Convert]::ToBase64String($enc)))
  Write-Host 'TaskVeda AI activated on this device.'
  exit 0
} else {
  Write-Host 'Activation failed: invalid_key'
  Write-Host 'This license may be invalid. Contact TaskVeda.'
  exit 1
}
