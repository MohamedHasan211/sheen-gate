$ErrorActionPreference = 'Stop'
$target = if ($env:SHEEN_INSTALL_TO) { $env:SHEEN_INSTALL_TO } else { 'B:\Sheen' }
$ver = '1.3.1'
$url = 'https://github.com/MohamedHasan211/sheen-releases/releases/download/v1.3.1/sheen-1.3.1-windows.zip'
$bytes = 87344807
$sha = '89152da8f7fd826b491cde2379fdfb0d874405f55c7b7a3e68811b22b6302b3b'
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

# The marsad runs by itself, starting with the laptop, even if he never opens the program: the
# task is registered here and not by a button. The same script the Marsad screen runs, so the two
# can never disagree. -StartWhenAvailable is what makes a slot missed while the laptop slept run
# when it comes back instead of being lost.
$exe = Join-Path $target 'Sheen.exe'
$action = New-ScheduledTaskAction -Execute $exe -Argument 'marsad' -WorkingDirectory $target
$trigger = New-ScheduledTaskTrigger -Once -At (Get-Date).AddMinutes(2) -RepetitionInterval (New-TimeSpan -Minutes 30) -RepetitionDuration (New-TimeSpan -Days 3650)
$settings = New-ScheduledTaskSettingsSet -StartWhenAvailable -AllowStartIfOnBatteries -DontStopIfGoingOnBatteries -MultipleInstances IgnoreNew
Register-ScheduledTask -TaskName 'Sheen Marsad' -Action $action -Trigger $trigger -Settings $settings -Force | Out-Null
Write-Host "شين $ver اتنزّل في $target"
