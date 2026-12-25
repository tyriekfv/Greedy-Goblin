# Builds the desktop app, puts it into %LOCALAPPDATA%\GreedyGoblin\app and a shortcut on the desktop.
param([switch]$NoStart)
$ErrorActionPreference = 'Stop'
if (-not (Get-Command dotnet -ErrorAction SilentlyContinue)) { Write-Host 'The .NET 8 SDK is needed: https://dotnet.microsoft.com/download/dotnet/8.0'; exit 1 }
$project = Join-Path $PSScriptRoot 'desktop'
$to = Join-Path $env:LOCALAPPDATA 'GreedyGoblin\app'
$exe = Join-Path $to 'GreedyGoblin.exe'
dotnet build $project -c Release -v q --nologo
if ($LASTEXITCODE) { Write-Host 'The app could not be built.'; exit 1 }
# a running copy of this very app can't be replaced
Get-Process GreedyGoblin -ErrorAction SilentlyContinue | Where-Object { $_.Path -eq $exe } | ForEach-Object { $_ | Stop-Process; $_.WaitForExit(5000) | Out-Null }
New-Item -ItemType Directory -Force -Path $to | Out-Null
Copy-Item -Path (Join-Path $project 'bin\Release\net8.0-windows\*') -Destination $to -Recurse -Force
$link = (New-Object -ComObject WScript.Shell).CreateShortcut((Join-Path ([Environment]::GetFolderPath('Desktop')) 'Greedy Goblin.lnk'))
$link.TargetPath = $exe
$link.WorkingDirectory = $to
$link.Save()
Write-Host "Installed to $to, with a shortcut on the desktop."
if (-not $NoStart) { Start-Process $exe }
