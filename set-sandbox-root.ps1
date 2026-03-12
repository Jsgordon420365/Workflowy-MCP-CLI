param(
    [Parameter(Mandatory=$true, Position=0)]
    [string]$NewUUID
)

$configPath = "$env:APPDATA\Claude\claude_desktop_config.json"

if (-not (Test-Path $configPath)) {
    Write-Error "Config not found at: $configPath"
    exit 1
}

if ($NewUUID -notmatch '^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$') {
    Write-Error "Invalid UUID format: $NewUUID"
    exit 1
}

$content = [System.IO.File]::ReadAllText($configPath)

$match = [regex]::Match($content, '--read-root-id=([0-9a-f-]{36})')
if (-not $match.Success) {
    Write-Error "Could not find --read-root-id in config."
    exit 1
}
$OldUUID = $match.Groups[1].Value

if ($OldUUID -eq $NewUUID) {
    Write-Host "UUID is already set to $NewUUID -- no change needed."
    exit 0
}

Copy-Item $configPath "$configPath.bak"
Write-Host "Backup: $configPath.bak"

$updated = $content -replace "--read-root-id=$OldUUID", "--read-root-id=$NewUUID" `
                      -replace "--write-root-id=$OldUUID", "--write-root-id=$NewUUID"

[System.IO.File]::WriteAllText($configPath, $updated)

Write-Host ""
Write-Host "Updated $configPath"
Write-Host "  Old: $OldUUID"
Write-Host "  New: $NewUUID"
Write-Host ""
Write-Host "Restart Claude Desktop to apply."