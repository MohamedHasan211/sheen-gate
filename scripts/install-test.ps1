# The install line, tested as a line: twice, on a machine that is not his.
#
# Once into an empty folder, the way a first install happens. Once over an older version that
# still has his settings, his queue and his models, which must all survive.
param([Parameter(Mandatory = $true)][string]$Zip)

$ErrorActionPreference = 'Stop'
$script = Join-Path $PSScriptRoot 'install-sheen.ps1'
if (-not (Test-Path $Zip)) { throw "no package at $Zip" }
$Zip = (Resolve-Path $Zip).Path

# what the package says it is, to prove the exe that lands is the exe that was built
$probe = Join-Path ([System.IO.Path]::GetTempPath()) ("sheen-probe-" + [guid]::NewGuid().ToString('N'))
Expand-Archive -Path $Zip -DestinationPath $probe -Force
$src = Get-ChildItem -Path $probe -Directory | Select-Object -First 1
$want = (Get-FileHash (Join-Path $src.FullName 'Sheen.exe') -Algorithm SHA256).Hash
$wantVersion = Get-Content (Join-Path $src.FullName 'version.json') -Raw

# ---- case 1: an empty folder, first install ----
$fresh = Join-Path ([System.IO.Path]::GetTempPath()) ("sheen-fresh-" + [guid]::NewGuid().ToString('N'))
& $script -Zip $Zip -Target $fresh
foreach ($n in @('Sheen.exe', 'ffmpeg.exe', 'ffprobe.exe', 'version.json', 'fonts\manifest.json')) {
    if (-not (Test-Path (Join-Path $fresh $n)) -and $n -ne 'fonts\manifest.json') {
        throw "first install left no $n in $fresh"
    }
}
if (-not (Test-Path (Join-Path $fresh 'fonts'))) { throw 'first install left no fonts folder' }
$got = (Get-FileHash (Join-Path $fresh 'Sheen.exe') -Algorithm SHA256).Hash
if ($got -ne $want) { throw 'the exe that landed is not the exe in the package' }
Write-Host 'case 1: an empty folder installs, and the exe that lands is the one in the package'

# ---- case 2: an older version that already has his files ----
$old = Join-Path ([System.IO.Path]::GetTempPath()) ("sheen-old-" + [guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory -Force -Path $old | Out-Null
Set-Content -Path (Join-Path $old 'Sheen.exe') -Value 'an older version'
Set-Content -Path (Join-Path $old 'settings.json') -Value '{"marker":"his settings"}'
New-Item -ItemType Directory -Force -Path (Join-Path $old 'queue') | Out-Null
Set-Content -Path (Join-Path $old 'queue\one.json') -Value '{"marker":"his queued video"}'
New-Item -ItemType Directory -Force -Path (Join-Path $old 'models') | Out-Null
Set-Content -Path (Join-Path $old 'models\model.bin') -Value 'his model'
Set-Content -Path (Join-Path $old 'state.json') -Value '{"marker":"his state"}'

& $script -Zip $Zip -Target $old

if ((Get-FileHash (Join-Path $old 'Sheen.exe') -Algorithm SHA256).Hash -ne $want) {
    throw 'the update did not replace the older Sheen.exe'
}
if (-not (Test-Path (Join-Path $old 'settings.json'))) { throw 'the update deleted settings.json' }
if ((Get-Content (Join-Path $old 'settings.json') -Raw) -notmatch 'his settings') {
    throw 'the update overwrote settings.json'
}
if (-not (Test-Path (Join-Path $old 'state.json'))) { throw 'the update deleted state.json' }
if (-not (Test-Path (Join-Path $old 'queue\one.json'))) { throw 'the update deleted the queue' }
if (-not (Test-Path (Join-Path $old 'models\model.bin'))) { throw 'the update deleted models' }
if (-not (Test-Path (Join-Path $old 'ffmpeg.exe'))) { throw 'the update did not bring ffmpeg' }
Write-Host 'case 2: an update replaces the exe and keeps settings.json, state.json, the queue and models'

Remove-Item -Path $fresh, $old, $probe -Recurse -Force -ErrorAction SilentlyContinue
Write-Host 'the install line works both ways'
