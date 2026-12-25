# Downloads the official portable Node.js (no administrator rights, nothing added to PATH) into ~\.claude\qa-node.
# The file is used only if its SHA-256 matches the list published by nodejs.org. QA_NODE_MIRROR = another download address.
$ErrorActionPreference = 'Stop'; $ProgressPreference = 'SilentlyContinue'
[Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12
try {
  $base = if ($env:QA_NODE_MIRROR) { $env:QA_NODE_MIRROR.TrimEnd('/') } else { 'https://nodejs.org/dist' }
  $cpu = if ($env:PROCESSOR_ARCHITEW6432) { $env:PROCESSOR_ARCHITEW6432 } else { $env:PROCESSOR_ARCHITECTURE }
  $arch = switch ($cpu) { 'AMD64' { 'x64' } 'ARM64' { 'arm64' } default { throw "there is no current Node.js for this processor ($cpu)" } }
  $web = New-Object Net.WebClient; $web.Proxy = [Net.WebRequest]::GetSystemWebProxy(); $web.Proxy.Credentials = [Net.CredentialCache]::DefaultCredentials
  $line = ($web.DownloadString("$base/latest-v24.x/SHASUMS256.txt") -split "`n") | Where-Object { $_ -match "^([0-9a-f]{64})\s+(node-v[\d.]+-win-$arch)\.zip\s*$" } | Select-Object -First 1
  if (-not $line) { throw "no Windows $arch download is listed at $base" }
  $null = $line -match '^([0-9a-f]{64})\s+(node-v[\d.]+-win-\w+)\.zip'; $sum = $Matches[1]; $name = $Matches[2]
  $dir = Join-Path $env:USERPROFILE '.claude\qa-node'; $null = New-Item -ItemType Directory -Force $dir
  $zip = Join-Path $dir "$name.zip"; $part = Join-Path $dir "part-$PID"
  Write-Host "Downloading $name from $base (about 35 MB)..."
  $web.DownloadFile("$base/latest-v24.x/$name.zip", $zip)
  if ((Get-FileHash $zip -Algorithm SHA256).Hash -ne $sum) { throw 'the downloaded file is damaged or was changed on the way (wrong checksum)' }
  Add-Type -AssemblyName System.IO.Compression.FileSystem
  [IO.Compression.ZipFile]::ExtractToDirectory($zip, $part)
  $dst = Join-Path $dir $name; if (Test-Path $dst) { Remove-Item -Recurse -Force $dst }
  Move-Item (Join-Path $part $name) $dst
  Write-Host "Node.js is ready in $dst"; $code = 0
} catch { Write-Host "Node.js could not be downloaded: $($_.Exception.Message)"; $code = 1 }
foreach ($x in $zip, $part) { if ($x -and (Test-Path $x)) { Remove-Item -Recurse -Force $x -ErrorAction SilentlyContinue } }
exit $code
