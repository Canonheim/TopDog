[CmdletBinding()]
param(
    [Parameter(Mandatory=$true)][uint32]$AppId,
    [Parameter(Mandatory=$true)][uint32]$DepotId,
    [switch]$Stage
)
# Offline preflight only. No credentials, network calls, or directory cleanup.
$ErrorActionPreference = 'Stop'
Push-Location (Split-Path -Parent (Split-Path -Parent $PSScriptRoot))
try {
    if ($AppId -in 0,480 -or $DepotId -in 0,480 -or $AppId -eq $DepotId) {
        throw 'Set the assigned Steam app and depot IDs for distribution.'
    }
    $manifest = Get-Content -LiteralPath 'builds/build-info.json' -Raw | ConvertFrom-Json
    if ($manifest.preset -cne 'Windows Desktop' -or $manifest.internal -isnot [bool] -or $manifest.internal -or
        $manifest.local_build -isnot [bool] -or $manifest.local_build -or $manifest.local_changes -isnot [bool] -or $manifest.local_changes) {
        throw 'Local and internal builds are for testing only. Make a clean Windows Desktop build first.'
    }
    $src = Get-Content -LiteralPath 'net/net.gd' -Raw
    if ($manifest.steam_app_id -ne $AppId -or $src -notmatch ('const STEAM_APP_ID := ' + $AppId + '\b')) { throw 'Unexpected Steam app ID.' }
    if ($manifest.godot -notmatch '^4\.7\.2\.' -or $src -notmatch 'const GAME_VERSION := "([^"]+)"' -or $Matches[1] -cne $manifest.version) { throw 'Engine or game version mismatch.' }
    $head = (& git rev-parse HEAD).Trim()
    if ($LASTEXITCODE -ne 0 -or $head -ne $manifest.commit) { throw 'Build does not match the checked-out revision.' }
    $changes = @(& git status --porcelain --untracked-files=all)
    if ($LASTEXITCODE -ne 0 -or $changes.Count -gt 0) { throw 'A Steam upload requires a clean checkout.' }
    $names = @('TopDog.exe','steam_api64.dll','libgodotsteam.windows.template_release.x86_64.dll')
    if (@($manifest.files.PSObject.Properties.Name).Count -ne $names.Count) { throw 'Incorrect manifest file list.' }
    $stagePath = Join-Path (Get-Location).Path 'builds\steam_content'
    function Assert-TopDogStage {
        if (!(Test-Path -LiteralPath $stagePath)) { return }
        $directory = Get-Item -LiteralPath $stagePath -Force
        if (!$directory.PSIsContainer -or ($directory.Attributes -band [IO.FileAttributes]::ReparsePoint)) {
            throw 'Steam stage must be a regular directory.'
        }
        foreach ($file in Get-ChildItem -LiteralPath $stagePath -Force) {
            if ($file.PSIsContainer -or ($file.Attributes -band [IO.FileAttributes]::ReparsePoint) -or $file.Name -cnotin $names) {
                throw 'Unexpected stage entry. Inspect builds\steam_content before continuing.'
            }
        }
    }
    function Assert-TopDogFile([string]$path, [string]$name) {
        $item = Get-Item -LiteralPath $path -Force
        if ($item.PSIsContainer -or ($item.Attributes -band [IO.FileAttributes]::ReparsePoint) -or
            (Get-FileHash -LiteralPath $path -Algorithm SHA256).Hash -ne $manifest.files.$name) {
            throw "File missing or different from manifest: $name"
        }
    }
    if ((Get-Item -LiteralPath 'builds').Attributes -band [IO.FileAttributes]::ReparsePoint) { throw 'Unexpected builds directory link.' }
    foreach ($name in $names) {
        Assert-TopDogFile (Join-Path 'builds' $name) $name
        if ($name -ne 'TopDog.exe') { Assert-TopDogFile (Join-Path 'addons\godotsteam\win64' $name) $name }
    }
    Assert-TopDogStage
    if ($Stage) {
        if (!(Test-Path -LiteralPath $stagePath)) { New-Item -ItemType Directory -Path $stagePath | Out-Null }
        foreach ($name in $names) {
            Copy-Item -LiteralPath (Join-Path 'builds' $name) -Destination (Join-Path $stagePath $name) -Force
        }
        Assert-TopDogStage
        foreach ($name in $names) { Assert-TopDogFile (Join-Path $stagePath $name) $name }
    }
    [pscustomobject]@{Result='PASS';Version=$manifest.version;Staged=[bool]$Stage;FileCount=$names.Count}
} finally { Pop-Location }
