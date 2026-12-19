# The install step, as a script, so the thing that is tested is the thing that is sent.
#
# It copies over the top of what he already has. It never deletes settings.json, state.json, the
# queue or models: those are his, and a version update must not touch them.
param(
    [Parameter(Mandatory = $true)][string]$Zip,
    [Parameter(Mandatory = $true)][string]$Target
)

$ErrorActionPreference = 'Stop'

if (-not (Test-Path $Zip)) { throw "no package at $Zip" }
if (-not (Test-Path $Target)) { New-Item -ItemType Directory -Force -Path $Target | Out-Null }

$tmp = Join-Path ([System.IO.Path]::GetTempPath()) ("sheen-unpack-" + [guid]::NewGuid().ToString('N'))
Expand-Archive -Path $Zip -DestinationPath $tmp -Force
$src = Get-ChildItem -Path $tmp -Directory | Select-Object -First 1
if (-not $src) { throw "the package has no folder in it: $Zip" }

# the one file that has to arrive, or nothing else matters
if (-not (Test-Path (Join-Path $src.FullName 'Sheen.exe'))) {
    throw "Sheen.exe is not in the package: $Zip"
}

Copy-Item -Path (Join-Path $src.FullName '*') -Destination $Target -Recurse -Force

# Windows marks files that came from the internet; an unblocked exe starts without a warning box
Get-ChildItem -Path $Target -Recurse -File | Unblock-File -ErrorAction SilentlyContinue

Remove-Item -Path $tmp -Recurse -Force -ErrorAction SilentlyContinue

$exe = Join-Path $Target 'Sheen.exe'
if (-not (Test-Path $exe)) { throw "Sheen.exe not found after copying into $Target" }
Write-Host ("installed " + (Get-Item $exe).Length + " bytes into " + $Target)
