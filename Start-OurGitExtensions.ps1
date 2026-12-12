<#
.SYNOPSIS
    Builds our Git Extensions and starts a copy of it, kept apart from the build output.

.DESCRIPTION
    1. Builds the solution in Release.
    2. Backs up your Git Extensions settings, once, before our build first uses them.
    3. Copies the app to its own folder, so a running copy never blocks the next build.
    4. Starts it.

    Our copy shares the settings and recent repositories of the installed Git Extensions, and uses the installed
    version's SSH password prompt, dictionaries, help and Explorer context menu.

.PARAMETER NoBuild
    Skip the build: copy and start what was built last.
#>
[CmdletBinding()]
param(
    [switch] $NoBuild
)

$ErrorActionPreference = 'Stop'

$configuration = 'Release'
$buildOutput = Join-Path $PSScriptRoot "artifacts\$configuration\bin\GitExtensions\net10.0-windows"
$runFolder = Join-Path $env:LOCALAPPDATA 'GitExtensions-ours'
$settingsFolder = Join-Path $env:APPDATA 'GitExtensions'
$settingsBackup = Join-Path $env:APPDATA 'GitExtensions-backup-before-our-build'

$ourRunningCopy = Get-Process GitExtensions -ErrorAction SilentlyContinue |
    Where-Object { $_.Path -and $_.Path.StartsWith($runFolder, [StringComparison]::OrdinalIgnoreCase) }
if ($ourRunningCopy) {
    throw "Our Git Extensions is running from $runFolder. Close it, then run this again."
}

if (-not $NoBuild) {
    dotnet build (Join-Path $PSScriptRoot 'GitExtensions.slnx') -c $configuration -nologo -v q
    if ($LASTEXITCODE -ne 0) { throw 'The build failed.' }
}

if (-not (Test-Path (Join-Path $buildOutput 'GitExtensions.exe'))) {
    throw "No build at $buildOutput. Run this without -NoBuild."
}

if ((Test-Path $settingsFolder) -and -not (Test-Path $settingsBackup)) {
    Copy-Item $settingsFolder $settingsBackup -Recurse
    Write-Host "Backed up your settings to $settingsBackup"
}

robocopy $buildOutput $runFolder /MIR /NFL /NDL /NJH /NJS /NP | Out-Null
if ($LASTEXITCODE -ge 8) { throw "Copying the app to $runFolder failed: robocopy exit code $LASTEXITCODE." }

Start-Process (Join-Path $runFolder 'GitExtensions.exe')
Write-Host "Started our Git Extensions from $runFolder"
exit 0
