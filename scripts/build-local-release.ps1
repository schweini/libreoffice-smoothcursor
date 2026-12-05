<#
.SYNOPSIS
    Local Windows fallback script to build a branded LibreOffice Smooth Cursor .msi
    and optionally publish it to GitHub Releases via gh.

.EXAMPLE
    .\scripts\build-local-release.ps1 -CoreDir J:\AIdev\libreofficesmoothcursor\core -Publish
#>
param(
    [string]$CoreDir = 'J:\AIdev\libreofficesmoothcursor\core',
    [string]$DepsDir = 'J:\AIdev\libreofficesmoothcursor\deps',
    [string]$TmpDir  = 'J:\AIdev\libreofficesmoothcursor\tmp',
    [string]$Repo    = 'schweini/libreoffice-smoothcursor',
    [string]$UpstreamTag = '',
    [switch]$Publish
)

$ErrorActionPreference = 'Stop'
$RepoRoot = Split-Path -Parent $PSScriptRoot
$PatchVer = (Get-Content (Join-Path $RepoRoot 'PATCH_VERSION') -Raw).Trim()

if (-not (Test-Path $CoreDir)) {
    if (-not $UpstreamTag) {
        $UpstreamTag = (git ls-remote --tags https://github.com/LibreOffice/core.git 'refs/tags/libreoffice-*' |
            ForEach-Object { ($_ -split "`t")[1] -replace '^refs/tags/', '' } |
            Where-Object { $_ -match '^libreoffice-\d+\.\d+\.\d+\.\d+$' } |
            Sort-Object { [version]($_ -replace '^libreoffice-', '') } |
            Select-Object -Last 1)
    }
    Write-Host "Cloning $UpstreamTag into $CoreDir..."
    git clone --depth 1 --branch $UpstreamTag --config core.autocrlf=false https://github.com/LibreOffice/core.git $CoreDir
} elseif (-not $UpstreamTag) {
    $desc = (git -C $CoreDir describe --tags --exact-match 2>$null)
    if ($desc -and $desc -match '^libreoffice-') {
        $UpstreamTag = $desc.Trim()
    } else {
        $UpstreamTag = 'libreoffice-' + (Get-Date -Format 'yyyy.MM.dd')
    }
}

$UpstreamVer = $UpstreamTag -replace '^libreoffice-', ''
$ReleaseTag = "v$UpstreamVer-smoothcursor.$PatchVer"

$patchFile = Join-Path $RepoRoot 'patches\smooth-cursor.patch'
$checkOut = git -C $CoreDir apply --check --whitespace=nowarn $patchFile 2>&1
if ($LASTEXITCODE -eq 0) {
    Write-Host "Applying $patchFile..."
    git -C $CoreDir apply --whitespace=nowarn $patchFile
} else {
    Write-Host "Patch did not apply cleanly to $CoreDir (it may already be applied). Checking reverse..."
    git -C $CoreDir apply --reverse --check --whitespace=nowarn $patchFile 2>&1 | Out-Null
    if ($LASTEXITCODE -ne 0) {
        throw "Patch neither applies cleanly nor is already applied cleanly in $CoreDir."
    }
    Write-Host "Patch is already applied."
}

$autogenInput = @"
--host=x86_64-pc-cygwin
--disable-ccache
--with-visual-studio=2022
--enable-release-build
--with-vendor=schweini (SmoothCursor)
--with-extra-buildid=SmoothCursor-$PatchVer
--with-package-format=msi
--enable-python=fully-internal
--without-lxml
--without-java
--without-junit
--without-help
--without-myspell-dicts
--disable-odk
--without-dotnet
--disable-online-update
--without-doxygen
--disable-symbols
--with-external-tar=$DepsDir\lo-externaltar
--with-strawberry-perl-portable=$DepsDir\spp
"@
Set-Content -Path (Join-Path $CoreDir 'autogen.input') -Value $autogenInput -Encoding ascii

$corePosix = ($CoreDir -replace '\\', '/') -replace '^([A-Za-z]):', { '/' + $args[0].Groups[1].Value.ToLower() }
$depsBinPosix = (($DepsDir + '\bin') -replace '\\', '/') -replace '^([A-Za-z]):', { '/' + $args[0].Groups[1].Value.ToLower() }
$tmpPosix = ($TmpDir -replace '\\', '/') -replace '^([A-Za-z]):', { '/' + $args[0].Groups[1].Value.ToLower() }

New-Item -ItemType Directory -Force -Path $TmpDir | Out-Null
$bashCmd = "export PATH=`"${depsBinPosix}:`$PATH`"; export TMP=`"$tmpPosix`"; export TEMP=`"$tmpPosix`"; cd `"$corePosix`" && ./autogen.sh && make build"
Write-Host "Running local build in Git Bash..."
& 'C:\Program Files\Git\bin\bash.exe' -lc $bashCmd
if ($LASTEXITCODE -ne 0) {
    throw "LibreOffice build failed with exit code $LASTEXITCODE"
}

$msi = Get-ChildItem -Path (Join-Path $CoreDir 'workdir\installation') -Filter *.msi -Recurse |
    Sort-Object Length -Descending |
    Select-Object -First 1
if (-not $msi) {
    throw "No .msi file produced under $CoreDir\workdir\installation"
}

$distDir = Join-Path $RepoRoot 'dist'
New-Item -ItemType Directory -Force -Path $distDir | Out-Null
$outName = "LibreOffice-$UpstreamVer-SmoothCursor.$PatchVer-Win_x86-64.msi"
$outPath = Join-Path $distDir $outName
Copy-Item -Path $msi.FullName -Destination $outPath -Force

$sumPath = Join-Path $distDir 'SHA256SUMS.txt'
$hash = (Get-FileHash -Path $outPath -Algorithm SHA256).Hash.ToLowerInvariant()
"$hash  $outName" | Set-Content -Path $sumPath -Encoding ascii

Write-Host "Built: $outPath"
Write-Host "SHA256: $hash"

if ($Publish) {
    $ghCmd = Get-Command gh -ErrorAction SilentlyContinue
    $gh = if ($ghCmd) { $ghCmd.Source } else { 'C:\Program Files\GitHub CLI\gh.exe' }
    $notes = "Local Windows build of ``$UpstreamTag`` with the Smooth Cursor patch (v$PatchVer)."
    if (& $gh release view $ReleaseTag --repo $Repo 2>$null) {
        & $gh release upload $ReleaseTag $outPath $sumPath --repo $Repo --clobber
    } else {
        & $gh release create $ReleaseTag $outPath $sumPath --repo $Repo --title "LibreOffice $UpstreamVer + Smooth Cursor (v$PatchVer)" --notes $notes
    }
}
