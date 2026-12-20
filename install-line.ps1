$ErrorActionPreference = 'Stop'
$target = if ($env:SHEEN_INSTALL_TO) { $env:SHEEN_INSTALL_TO } else { 'B:\Sheen' }
$ver = '1.2.9'
$url = 'https://github.com/MohamedHasan211/sheen-releases/releases/download/v1.2.9/sheen-1.2.9-windows.zip'
$bytes = 87323113
$sha = 'e0aaec107945e3cb5ff854655359db02eabddac2271818db8914fb42f3b610d0'
$tmp = Join-Path $env:TEMP ('sheen-' + [guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory -Force $tmp | Out-Null
$zip = Join-Path $tmp "sheen-$ver-windows.zip"
Invoke-WebRequest -Uri $url -OutFile $zip
if ((Get-Item $zip).Length -ne $bytes) { throw 'the package did not download whole - try the line again' }
if ((Get-FileHash $zip -Algorithm SHA256).Hash.ToLower() -ne $sha) { throw 'the package is not the one it should be - nothing was changed' }
Expand-Archive $zip -DestinationPath $tmp -Force
$src = Join-Path $tmp "sheen-windows-$ver"
if (-not (Test-Path (Join-Path $src 'Sheen.exe'))) { throw 'Sheen.exe is not in the package - nothing was changed' }
if (-not (Test-Path $target)) { New-Item -ItemType Directory -Force $target | Out-Null }
Copy-Item (Join-Path $src '*') $target -Recurse -Force
Get-ChildItem $target -Recurse -File | Unblock-File -ErrorAction SilentlyContinue
Remove-Item $tmp -Recurse -Force
Write-Host "شين $ver اتنزّل في $target"
