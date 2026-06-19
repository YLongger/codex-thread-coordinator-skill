param(
    [ValidateSet("Codex", "CcSwitch")]
    [string]$Target = "Codex",
    [switch]$NoBackup
)

$ErrorActionPreference = "Stop"

$RepoRoot = Split-Path -Parent $PSScriptRoot
$Source = Join-Path $RepoRoot "skills\codex-thread-coordinator"

if (!(Test-Path (Join-Path $Source "SKILL.md"))) {
    throw "Missing skill source: $Source"
}

if ($Target -eq "Codex") {
    $DestRoot = Join-Path $env:USERPROFILE ".codex\skills"
} else {
    $DestRoot = Join-Path $env:USERPROFILE ".cc-switch\skills"
}

$Dest = Join-Path $DestRoot "codex-thread-coordinator"
New-Item -ItemType Directory -Force -Path $DestRoot | Out-Null

if ((Test-Path $Dest) -and -not $NoBackup) {
    $Stamp = Get-Date -Format "yyyyMMdd-HHmmss"
    $BackupRoot = Join-Path $env:USERPROFILE "codex-thread-coordinator-skill-backups"
    New-Item -ItemType Directory -Force -Path $BackupRoot | Out-Null
    $Backup = Join-Path $BackupRoot "codex-thread-coordinator-$Stamp"
    Copy-Item -Recurse -Force -LiteralPath $Dest -Destination $Backup
    Write-Host "Backup created: $Backup"
}

if (Test-Path $Dest) {
    Remove-Item -Recurse -Force -LiteralPath $Dest
}

Copy-Item -Recurse -Force -LiteralPath $Source -Destination $Dest
Write-Host "Installed codex-thread-coordinator to: $Dest"

if ($Target -eq "CcSwitch") {
    Write-Host "Note: CC Switch environments may need their own refresh or metadata registration step."
}
