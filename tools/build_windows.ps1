[CmdletBinding()]
param(
    [Parameter(Mandatory=$true)][string]$Godot,
    [switch]$CheckOnly
)
$ErrorActionPreference = 'Stop'
$projectRoot = Split-Path -Parent $PSScriptRoot
$Godot = (Resolve-Path -LiteralPath $Godot).Path
Push-Location $projectRoot
try {
    $revision = (& git rev-parse HEAD).Trim()
    if ($LASTEXITCODE -ne 0) { throw 'Cannot identify the source commit.' }
    $dirty = & git status --porcelain --untracked-files=no
    if ($dirty) { throw 'Tracked source has local changes. Commit or resolve them before creating a shared build.' }
    $source = Get-Content -LiteralPath 'net/net.gd' -Raw
    if ($source -notmatch 'const GAME_VERSION := "([^"]+)"') { throw 'Shared version not found.' }
    $releaseVersion = $Matches[1]
    $engineVersion = ((& $Godot --version) -join '').Trim()
    if ($LASTEXITCODE -ne 0 -or $engineVersion -notmatch '^4\.7\.2\.') { throw "Use Godot 4.7.2 for this release. Found: $engineVersion" }
    if ($CheckOnly) {
        [pscustomobject]@{ Version=$releaseVersion; Commit=$revision; Godot=$engineVersion; Result='READY' }
        return
    }
    if (Get-Process -Name TopDog -ErrorAction SilentlyContinue) { throw 'Close TopDog before rebuilding.' }
    New-Item -ItemType Directory -Force -Path 'builds' | Out-Null
    $buildLog = Join-Path ([IO.Path]::GetTempPath()) ('topdog-export-' + [Guid]::NewGuid().ToString('N') + '.log')
    & $Godot --headless --path $projectRoot --export-release 'Windows Desktop' 'builds/TopDog.exe' *> $buildLog
    if ($LASTEXITCODE -ne 0 -or (Select-String -LiteralPath $buildLog -Pattern '^(SCRIPT ERROR|ERROR):' -Quiet)) { throw "Export failed or logged errors. See $buildLog" }
    & git diff --exit-code -- net/net.gd palette/house_atlas.png.import | Out-Null
    if ($LASTEXITCODE -ne 0) { throw 'Export changed version or atlas import settings; review before sharing.' }
    $info = [ordered]@{ version=$releaseVersion; commit=$revision; godot=$engineVersion; executable_sha256=(Get-FileHash -LiteralPath 'builds/TopDog.exe' -Algorithm SHA256).Hash }
    $info | ConvertTo-Json | Set-Content -LiteralPath 'builds/build-info.json' -Encoding UTF8
    [pscustomobject]@{ Version=$releaseVersion; Commit=$revision; Executable=(Join-Path $projectRoot 'builds/TopDog.exe'); Log=$buildLog }
} finally { Pop-Location }
