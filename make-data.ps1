# Builds the website's data.json from saved db_get / db_list export files.
# Usage: make-data.ps1 -Out <data.json> -League <league export file> -Weeks <weeks export file> [<more weeks files>]
param([string]$Out, [string]$League, [string[]]$Weeks, [string]$Live)

function Read-Docs([string]$path) {
  Get-Content -LiteralPath $path -Encoding UTF8 | ForEach-Object {
    $line = $_ -replace '^\s*\d+\t', ''
    if ($line.TrimStart().StartsWith('{')) { try { ($line | ConvertFrom-Json) } catch {} }
  } | Where-Object { $_ -and $_.data }
}

$lg = (Read-Docs $League | Select-Object -First 1).data
$wk = @(); foreach ($f in $Weeks) { $wk += @(Read-Docs $f | ForEach-Object { $_.data }) }
$season = [int]$lg.season
$wk = @($wk | Where-Object { [int]$_.s -eq $season })

$lv = $null
if ($Live -and (Test-Path -LiteralPath $Live)) { $lv = (Read-Docs $Live | Select-Object -First 1).data }
$obj = [ordered]@{ updated = (Get-Date).ToUniversalTime().ToString('o'); league = $lg; weeks = $wk; live = $lv }
$json = $obj | ConvertTo-Json -Depth 12 -Compress
[System.IO.File]::WriteAllText($Out, $json, (New-Object System.Text.UTF8Encoding $false))
"Wrote $Out : $($lg.players.Count) players, $($wk.Count) weeks"
