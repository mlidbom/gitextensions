<#
.SYNOPSIS
    Builds our Git Extensions and makes it the one Windows starts: from the Start menu, taskbar pins and Explorer's
    context menu.

.DESCRIPTION
    1. Builds the native helpers and the solution in Release.
    2. Backs up your Git Extensions settings, once, before our build first uses them.
    3. Copies the app, with the files the installer adds to it, into a new folder of its own under
       %LOCALAPPDATA%\Programs\GitExtensions-ours, named for the time and the commit. A copy that is running is never
       touched, so this can run while you use Git Extensions: the next start runs the new build.
    4. Makes Explorer's context menu start the new build. The installed shell extension starts GitExtensions.exe from
       the InstallDir in HKCU\SOFTWARE\GitExtensions, read at each click.
    5. Points the Start menu shortcut "Git Extensions (ours)", and any taskbar pin or desktop shortcut to our build, at
       the new folder.
    6. Deletes older builds, keeping the newest three and any that is running.

    Our build shares the settings and recent repositories of the installed Git Extensions. The installed one stays,
    and so does its shell extension, which builds the context menu.

.PARAMETER NoBuild
    Skip the build: deploy what was built last.

.PARAMETER Start
    Start the new build once it is in place.

.PARAMETER RestoreInstalled
    Undo: make Explorer start the installed Git Extensions again, and remove the Start menu shortcut to ours.
#>
[CmdletBinding()]
param(
    [switch] $NoBuild,
    [switch] $Start,
    [switch] $RestoreInstalled
)

$ErrorActionPreference = 'Stop'

$configuration = 'Release'
$artifactsBin = Join-Path $PSScriptRoot "artifacts\$configuration\bin"
$appBuildOutput = Join-Path $artifactsBin 'GitExtensions\net10.0-windows'
$installerAssets = Join-Path $PSScriptRoot 'setup\assets'
$deployRoot = Join-Path $env:LOCALAPPDATA 'Programs\GitExtensions-ours'
$buildFolderPattern = '^\d{8}-\d{6}-[0-9a-f]+(-dirty)?$'
$buildsToKeep = 3
$registryKey = 'HKCU:\SOFTWARE\GitExtensions'
$installDirBackup = Join-Path $deployRoot 'InstallDir-before-our-build.txt'
$settingsFolder = Join-Path $env:APPDATA 'GitExtensions'
$settingsBackup = Join-Path $env:APPDATA 'GitExtensions-backup-before-our-build'
$programsFolder = [Environment]::GetFolderPath('Programs')
$startMenuShortcut = Join-Path $programsFolder 'Git Extensions (ours).lnk'
$shortcutFolders = @(
    $programsFolder
    (Join-Path $env:APPDATA 'Microsoft\Internet Explorer\Quick Launch\User Pinned\TaskBar')
    [Environment]::GetFolderPath('Desktop')
)

if ($RestoreInstalled) {
    if (Test-Path $installDirBackup) {
        Set-ItemProperty $registryKey InstallDir (Get-Content $installDirBackup -Raw).Trim()
        Remove-Item $installDirBackup
    }
    Remove-Item $startMenuShortcut -ErrorAction SilentlyContinue
    Write-Host "Explorer starts the installed Git Extensions again, from $((Get-ItemProperty $registryKey).InstallDir)"
    exit 0
}

if (-not $NoBuild) {
    dotnet build (Join-Path $PSScriptRoot 'src\native\build.proj') -c $configuration -nologo -v q
    if ($LASTEXITCODE -ne 0) { throw 'The native build failed.' }
    dotnet build (Join-Path $PSScriptRoot 'GitExtensions.slnx') -c $configuration -nologo -v q -maxCpuCount:8 -lowPriority
    if ($LASTEXITCODE -ne 0) { throw 'The build failed.' }
}

if (-not (Test-Path (Join-Path $appBuildOutput 'GitExtensions.exe'))) {
    throw "No build at $appBuildOutput. Run this without -NoBuild."
}

if ((Test-Path $settingsFolder) -and -not (Test-Path $settingsBackup)) {
    Copy-Item $settingsFolder $settingsBackup -Recurse
    Write-Host "Backed up your settings to $settingsBackup"
}

function Copy-Folder([string] $source, [string] $destination) {
    robocopy $source $destination /E /NFL /NDL /NJH /NJS /NP | Out-Null
    if ($LASTEXITCODE -ge 8) { throw "Copying $source to $destination failed: robocopy exit code $LASTEXITCODE." }
}

# Copy the app, and what the installer adds to it, into a new folder named for the time and the commit built
$commit = git -C $PSScriptRoot rev-parse --short HEAD
$dirty = if (git -C $PSScriptRoot status --porcelain) { '-dirty' } else { '' }
$buildFolder = Join-Path $deployRoot ('{0:yyyyMMdd-HHmmss}-{1}{2}' -f (Get-Date), $commit, $dirty)
Copy-Folder $appBuildOutput $buildFolder
Copy-Item (Join-Path $artifactsBin 'GitExtSshAskPass\GitExtSshAskPass.exe') $buildFolder
Copy-Item (Join-Path $artifactsBin 'GitExtensionsShellEx\GitExtensionsShellEx*.dll') $buildFolder
Copy-Item (Join-Path $installerAssets 'gitex.cmd') $buildFolder
Copy-Folder (Join-Path $installerAssets 'Dictionaries') (Join-Path $buildFolder 'Dictionaries')
Copy-Folder (Join-Path $installerAssets 'Diff-Scripts') (Join-Path $buildFolder 'Diff-Scripts')
$exe = Join-Path $buildFolder 'GitExtensions.exe'

# Make Explorer's context menu start the new build, remembering the installed one's folder the first time
if (-not (Test-Path $registryKey)) { New-Item $registryKey | Out-Null }
$installDir = (Get-ItemProperty $registryKey).InstallDir
if (-not (Test-Path $installDirBackup) -and $installDir -and $installDir -notlike "$deployRoot\*") {
    Set-Content $installDirBackup $installDir
}
Set-ItemProperty $registryKey InstallDir $buildFolder

# Point every shortcut to our build at the new one, creating the Start menu shortcut the first time
$shell = New-Object -ComObject WScript.Shell
$shortcuts = @($shortcutFolders | Where-Object { Test-Path $_ } |
    ForEach-Object { Get-ChildItem $_ -Filter *.lnk -File } |
    Where-Object { $shell.CreateShortcut($_.FullName).TargetPath -like "$deployRoot\*" } |
    ForEach-Object FullName)
if ($startMenuShortcut -notin $shortcuts) { $shortcuts += $startMenuShortcut }
foreach ($path in $shortcuts) {
    $shortcut = $shell.CreateShortcut($path)
    $shortcut.TargetPath = $exe
    $shortcut.WorkingDirectory = $buildFolder
    $shortcut.IconLocation = "$exe,0"
    $shortcut.Description = 'Git Extensions, built from our fork'
    $shortcut.Save()
}
Write-Host "Our Git Extensions is now $buildFolder"

# Delete older builds, keeping the newest few and any that is running
$runningFolders = @(Get-Process GitExtensions -ErrorAction SilentlyContinue | Where-Object Path |
    ForEach-Object { Split-Path $_.Path })
Get-ChildItem $deployRoot -Directory | Where-Object Name -match $buildFolderPattern |
    Sort-Object Name -Descending | Select-Object -Skip $buildsToKeep |
    Where-Object FullName -notin $runningFolders |
    ForEach-Object { Remove-Item $_.FullName -Recurse -Force -ErrorAction Continue }

if ($Start) { Start-Process $exe -WorkingDirectory $buildFolder }
exit 0
