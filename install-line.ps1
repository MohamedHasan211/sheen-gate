$ErrorActionPreference = 'Stop'
$target = if ($env:SHEEN_INSTALL_TO) { $env:SHEEN_INSTALL_TO } else { 'B:\Sheen' }
$ver = '1.2.6'
$bytes = 87279844
$sha = '300e4a1ddb753768d013497967dbda1e0277ae03b657506c09519136a41a5b29'
$parts = @('11c91OM4wgTjjuB_ZnckteZHUXaUnR3Sk','1vCbfjhCh-7EhZNuhAI28ex9tSwGu5Z1Z','10rYyjj8V1uJE72-QNHRhRpCsbwy8g8MJ','1hJufdSTsXRYzLSb33XsWDDpkC5lgQ-AT','1HOFlohlF_OaEtmQk0tR6aeiHQ5BZpAxL')
$tmp = Join-Path $env:TEMP ('sheen-' + [guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory -Force $tmp | Out-Null
$zip = Join-Path $tmp "sheen-$ver-windows.zip"
$out = [System.IO.File]::Create($zip)
foreach ($id in $parts) {
  $piece = Join-Path $tmp 'piece'
  Invoke-WebRequest -Uri "https://drive.usercontent.google.com/download?id=$id&export=download&confirm=t" -OutFile $piece
  $b = [System.IO.File]::ReadAllBytes($piece)
  $out.Write($b, 0, $b.Length)
}
$out.Close()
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
