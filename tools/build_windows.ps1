[CmdletBinding()]
param(
    [Parameter(Mandatory=$true)][string]$Godot,
    [switch]$CheckOnly,
    [switch]$Internal,
    [switch]$Local
)
$ErrorActionPreference = 'Stop'
$projectRoot = Split-Path -Parent $PSScriptRoot
$Godot = (Resolve-Path -LiteralPath $Godot).Path
Push-Location $projectRoot
try {
    $revision = (& git rev-parse HEAD).Trim()
    if ($LASTEXITCODE -ne 0) { throw 'Cannot identify the source commit.' }
    $changes = @(& git status --porcelain --untracked-files=all)
    if ($LASTEXITCODE -ne 0) { throw 'Cannot check the source tree.' }
    if ($changes.Count -and !$Local) { throw 'A shared build requires a clean checkout. Use -Local only for local testing.' }
    $source = Get-Content -LiteralPath 'net/net.gd' -Raw
    if ($source -notmatch 'const GAME_VERSION := "([^"]+)"') { throw 'Shared version not found.' }
    $releaseVersion = $Matches[1]
    if ($source -notmatch 'const STEAM_APP_ID := (\d+)') { throw 'Steam app ID not found.' }
    $appId = [uint32]$Matches[1]
    $protocolSource = Get-Content -LiteralPath 'net/steam_auth.gd' -Raw
    if ($protocolSource -notmatch 'const PROTOCOL := "([^"]+)"') { throw 'Network version unavailable.' }
    $protocol = $Matches[1]
    $engineVersion = ((& $Godot --version) -join '').Trim()
    if ($LASTEXITCODE -ne 0 -or $engineVersion -notmatch '^4\.7\.2\.') { throw "Use Godot 4.7.2 for this release. Found: $engineVersion" }
    $preset = if ($Internal) { 'Windows Internal' } else { 'Windows Desktop' }
    $features = if ($Internal) { 'topdog_internal' } else { '' }
    $presets = Get-Content -LiteralPath 'export_presets.cfg' -Raw
    $entry = @($presets -split '(?m)^\[preset\.' | Where-Object { $_ -match ('(?m)^name="' + $preset + '"\r?$') })
    if ($entry.Count -ne 1 -or $entry[0] -notmatch ('(?m)^custom_features="' + $features + '"\r?$')) {
        throw 'Export preset and developer feature selection do not match.'
    }
    $dependencies = @('steam_api64.dll','libgodotsteam.windows.template_release.x86_64.dll')
    $sources = @('net/net.gd','net/steam_auth.gd','palette/house_atlas.png.import','export_presets.cfg') + @($dependencies | ForEach-Object { 'addons/godotsteam/win64/' + $_ })
    $before = @(Get-FileHash -LiteralPath $sources -Algorithm SHA256 | ForEach-Object { $_.Hash })
    if ($CheckOnly) {
        [pscustomobject]@{ Version=$releaseVersion; Commit=$revision; Godot=$engineVersion; Preset=$preset; Local=[bool]$Local; Result='READY' }
        return
    }
    if (Get-Process -Name TopDog -ErrorAction SilentlyContinue) { throw 'Close TopDog before rebuilding.' }
    New-Item -ItemType Directory -Force -Path 'builds' | Out-Null
    $buildLog = Join-Path ([IO.Path]::GetTempPath()) ('topdog-export-' + [Guid]::NewGuid().ToString('N') + '.log')
    & $Godot --headless --path $projectRoot --export-release $preset 'builds/TopDog.exe' *> $buildLog
    if ($LASTEXITCODE -ne 0 -or (Select-String -LiteralPath $buildLog -Pattern '^(SCRIPT ERROR|ERROR):' -Quiet)) { throw "Export failed or logged errors. See $buildLog" }
    if (Select-String -LiteralPath $buildLog -Pattern 'Storing File: res://(?:builds/|tests/|docs/|tools/|steam_appid\.txt)' -Quiet) {
        throw "Local files were included in the game pack. See $buildLog"
    }
    if (!(Select-String -LiteralPath $buildLog -SimpleMatch 'Storing File: res://data/pinata_rewards.json' -Quiet)) {
        throw "Reward catalog missing from game pack. See $buildLog"
    }
    $after = @(Get-FileHash -LiteralPath $sources -Algorithm SHA256 | ForEach-Object { $_.Hash })
    if (($before -join '|') -ne ($after -join '|')) { throw 'Source version, import settings, preset or Steam dependency changed during export.' }
    $head = (& git rev-parse HEAD).Trim()
    if ($LASTEXITCODE -ne 0 -or $head -ne $revision) { throw 'Source revision changed during export.' }
    $changes = @(& git status --porcelain --untracked-files=all)
    if ($LASTEXITCODE -ne 0 -or ($changes.Count -and !$Local)) { throw 'Checkout changed during shared build.' }
    $files = [ordered]@{}
    foreach ($name in (@('TopDog.exe') + $dependencies)) {
        $hash = (Get-FileHash -LiteralPath (Join-Path 'builds' $name) -Algorithm SHA256).Hash
        if ($name -in $dependencies -and (Get-FileHash -LiteralPath (Join-Path 'addons/godotsteam/win64' $name) -Algorithm SHA256).Hash -ne $hash) {
            throw "Exported dependency does not match source: $name"
        }
        $files[$name] = $hash
    }
    $info = [ordered]@{
        version=$releaseVersion; commit=$revision; godot=$engineVersion
        preset=$preset; internal=[bool]$Internal; local_build=[bool]$Local; local_changes=($changes.Count -gt 0)
        steam_app_id=$appId; network_protocol=$protocol; executable_sha256=$files['TopDog.exe']; files=$files
    }
    $info | ConvertTo-Json -Depth 3 | Set-Content -LiteralPath 'builds/build-info.json' -Encoding UTF8
    [pscustomobject]@{ Version=$releaseVersion; Commit=$revision; Preset=$preset; Executable=(Join-Path $projectRoot 'builds/TopDog.exe'); Log=$buildLog }
} finally { Pop-Location }
