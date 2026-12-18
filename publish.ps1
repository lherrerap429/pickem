# Rebuilds data.json from saved database export files and pushes it to GitHub Pages if anything changed.
# Usage: powershell -ExecutionPolicy Bypass -File publish.ps1 -League <league export file> -Weeks <weeks export file> [<more>]
param([string]$League, [string[]]$Weeks)
$ErrorActionPreference = 'Stop'
$env:PATH = "C:\Program Files\Git\cmd;C:\Program Files\GitHub CLI;$env:PATH"
Set-Location $PSScriptRoot
$old = if (Test-Path data.json) { (Get-Content data.json -Raw | ConvertFrom-Json) } else { $null }
& "$PSScriptRoot\make-data.ps1" -Out "$PSScriptRoot\data.json" -League $League -Weeks $Weeks
$new = Get-Content data.json -Raw | ConvertFrom-Json
$a = if ($old) { ($old.league | ConvertTo-Json -Depth 12 -Compress) + ($old.weeks | ConvertTo-Json -Depth 12 -Compress) } else { '' }
$b = ($new.league | ConvertTo-Json -Depth 12 -Compress) + ($new.weeks | ConvertTo-Json -Depth 12 -Compress)
if ($a -eq $b) { git checkout -- data.json; 'Site unchanged, nothing pushed.'; exit 0 }
git add data.json
git commit -q -m "Update standings $(Get-Date -Format 'yyyy-MM-dd HH:mm')"
git push -q
'Site updated and pushed.'
