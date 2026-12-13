<#
.SYNOPSIS
    Builds the installer of our Git Extensions and installs it over the installed one, in Program Files.

.DESCRIPTION
    1. Builds the native helpers and the solution in Release.
    2. Publishes, which builds the MSI in artifacts\Release\publish, as upstream's CI does.
    3. Installs it with Windows Installer, which asks for UAC approval. The installer upgrades in place, keeping the
       settings, and allows installing the same version again, so each build of ours, all versioned 33.33.33, can be
       installed over the last.

    Git Extensions must be closed while it installs. Building and publishing load the machine: ask machine-manager
    first.

.PARAMETER NoBuild
    Skip the builds and the publish: install the newest MSI there is.
#>
[CmdletBinding()]
param(
    [switch] $NoBuild
)

$ErrorActionPreference = 'Stop'

$configuration = 'Release'
$publishFolder = Join-Path $PSScriptRoot "artifacts\$configuration\publish"
$buildOptions = @('-nologo', '-v:q', '-maxCpuCount:4', '-lowPriority', '-nodeReuse:false')

$running = Get-Process GitExtensions -ErrorAction SilentlyContinue
if ($running) {
    throw "Git Extensions is running ($($running.Count) windows). Close it, then run this again."
}

if (-not $NoBuild) {
    # The build files run vswhere.exe and msbuild.exe by bare name from their own folders, which a process with this
    # variable set, as Claude Code's are, won't find
    Remove-Item Env:NoDefaultCurrentDirectoryInExePath -ErrorAction SilentlyContinue

    dotnet build (Join-Path $PSScriptRoot 'src\native\build.proj') -c $configuration @buildOptions
    if ($LASTEXITCODE -ne 0) { throw 'The native build failed.' }
    dotnet build (Join-Path $PSScriptRoot 'GitExtensions.slnx') -c $configuration @buildOptions
    if ($LASTEXITCODE -ne 0) { throw 'The build failed.' }
    dotnet publish (Join-Path $PSScriptRoot 'GitExtensions.slnx') -c $configuration --no-build @buildOptions
    if ($LASTEXITCODE -ne 0) { throw 'The publish failed.' }
}

$msi = Get-ChildItem $publishFolder -Filter 'GitExtensions-*.msi' -ErrorAction SilentlyContinue |
    Sort-Object LastWriteTime -Descending | Select-Object -First 1
if (-not $msi) {
    throw "No installer in $publishFolder. Run this without -NoBuild."
}

$log = Join-Path $env:TEMP "$($msi.BaseName)-install.log"
Write-Host "Installing $($msi.Name). Approve the UAC prompt."
$installer = Start-Process msiexec.exe -ArgumentList "/i `"$($msi.FullName)`" /passive /norestart /l*v `"$log`"" -PassThru -Wait
if ($installer.ExitCode -notin 0, 3010) {
    throw "The install failed: msiexec exit code $($installer.ExitCode). Its log: $log"
}

Write-Host "Installed $($msi.Name)."
exit 0
