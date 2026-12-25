# Copies the addon into the game. -WowPath: the folder that contains Interface (found by itself in the usual places).
param([string]$WowPath)
$ErrorActionPreference = 'Stop'
$from = Join-Path $PSScriptRoot 'addon\GreedyGoblin'
if (-not $WowPath) {
    $roots = foreach ($d in (Get-PSDrive -PSProvider FileSystem)) { foreach ($p in 'Program Files (x86)\', 'Program Files\', 'Games\', '') { "$($d.Root)$($p)World of Warcraft\_forever_" } }
    $WowPath = $roots | Where-Object { Test-Path -LiteralPath $_ } | Select-Object -First 1
}
if (-not $WowPath -or -not (Test-Path -LiteralPath $WowPath)) { Write-Host 'WoW Forever not found. Run: install.ps1 -WowPath "D:\...\World of Warcraft\_forever_"'; exit 1 }
$to = Join-Path $WowPath 'Interface\AddOns\GreedyGoblin'
$new = -not (Test-Path -LiteralPath $to)
New-Item -ItemType Directory -Force -Path $to | Out-Null
Copy-Item -Path (Join-Path $from '*') -Destination $to -Recurse -Force
Write-Host "Greedy Goblin installed to $to"
Write-Host $(if ($new) { 'Restart the game completely: a /reload does not find new addons.' } else { 'Type /reload in game (restart the game if files were added).' })
