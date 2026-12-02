<#
**************************************************************************************************
*
* SYT TEAM
* Copyright (c) 2026 SYT Team
* All Rights Reserved.
*
* NOTICE:
* SYT Team permits you to:
*   * Use this PowerShell script.
*   * Modify and customize its commands and functions.
*   * Modify, add, or remove PowerShell automation features.
*   * Distribute and redistribute modified versions.
*
* CEP RESOURCE ATTRIBUTION:
*   * The CEP folder included in this project originates from Adobe's official GitHub
*     repository, Adobe CEP Resources:
*     https://github.com/Adobe-CEP/CEP-Resources
*
*   * The contents of the CEP folder remain untouched and unmodified by SYT Team.
*   * All rights and ownership of the original CEP resources remain with Adobe.
*
* Retaining the original SYT Team copyright notice is required.
*
**************************************************************************************************
#>

# Build signed ZXP package into .\dist\ for distribution to After Effects users
param(
    [string]$ExtensionName = "",
    [string]$CertPassword = "cep-zxp-password",
    [string]$OrgName = "",
    [string]$CountryCode = "US",
    [string]$StateOrProvince = "CA",
    [string]$ZXPSignCmdPath = ""
)

$ErrorActionPreference = "Stop"

$extDir = Split-Path -Parent (Split-Path -Parent $MyInvocation.MyCommand.Path)
. (Join-Path $PSScriptRoot "_logger.ps1")
Start-CliLog -ExtDir $extDir -Name "build-zxp" -Details @{
    ExtensionName = $ExtensionName
    OrgName       = $OrgName
}

try {
$manifestPath = Join-Path $extDir "CSXS\manifest.xml"

if (-not (Test-Path $manifestPath)) {
    throw "manifest.xml not found at $manifestPath"
}

[xml]$manifest = Get-Content -Path $manifestPath -Raw
$bundleName = $manifest.ExtensionManifest.ExtensionBundleName
$authorName = $manifest.ExtensionManifest.Author

if (-not $ExtensionName) {
    $ExtensionName = if ($bundleName) { $bundleName } else { "AEExtension" }
}
if (-not $OrgName) {
    $OrgName = if ($authorName) { $authorName } else { $ExtensionName }
}

$safeName = ($ExtensionName -replace '[^a-zA-Z0-9_-]', '')
if (-not $safeName) { $safeName = "AEExtension" }

$distDir = Join-Path $extDir "dist"
$stageDir = Join-Path $distDir "zxp-staging"
$certPath = Join-Path $distDir "$safeName-cert.p12"
$zxpPath = Join-Path $distDir "$safeName.zxp"

# Locate ZXPSignCmd.exe
if (-not $ZXPSignCmdPath) {
    $cmd = Get-Command ZXPSignCmd -ErrorAction SilentlyContinue
    if ($cmd) {
        $ZXPSignCmdPath = $cmd.Source
    } elseif (Test-Path (Join-Path $extDir "tools\ZXPSignCmd.exe")) {
        $ZXPSignCmdPath = Join-Path $extDir "tools\ZXPSignCmd.exe"
    } elseif ($env:ZXPSIGNCMD_PATH -and (Test-Path $env:ZXPSIGNCMD_PATH)) {
        $ZXPSignCmdPath = $env:ZXPSIGNCMD_PATH
    }
}

if (-not $ZXPSignCmdPath -or -not (Test-Path $ZXPSignCmdPath)) {
    Write-Host "ERROR: ZXPSignCmd.exe not found." -ForegroundColor Red
    Write-Host "Place ZXPSignCmd.exe in: $extDir\tools\ZXPSignCmd.exe (or add it to PATH) and re-run." -ForegroundColor Yellow
    exit 1
}

New-Item -ItemType Directory -Path $distDir -Force | Out-Null
if (Test-Path $stageDir) {
    Remove-Item -Path $stageDir -Recurse -Force
}
New-Item -ItemType Directory -Path $stageDir -Force | Out-Null

# Stage only clean extension runtime files (excludes .debug, build/install scripts, XSD, dist, tools)
$foldersToCopy = @("CSXS", "pages", "components", "jsx")
foreach ($folder in $foldersToCopy) {
    $src = Join-Path $extDir $folder
    if (Test-Path $src) {
        Copy-Item -Path $src -Destination (Join-Path $stageDir $folder) -Recurse -Force
    }
}

$cepStage = Join-Path $stageDir "CEP_4.x"
New-Item -ItemType Directory -Path $cepStage -Force | Out-Null
Copy-Item -Path (Join-Path $extDir "CEP_4.x\CSInterface.js") -Destination (Join-Path $cepStage "CSInterface.js") -Force

if (-not (Test-Path $certPath)) {
    Write-Host "Generating self-signed certificate: $certPath" -ForegroundColor Cyan
    & $ZXPSignCmdPath -selfSignedCert $CountryCode $StateOrProvince $OrgName $OrgName $CertPassword $certPath
    if ($LASTEXITCODE -ne 0) {
        throw "Failed to generate self-signed certificate."
    }
}

if (Test-Path $zxpPath) {
    Remove-Item -Path $zxpPath -Force
}

Write-Host "Signing and packaging $zxpPath..." -ForegroundColor Cyan
& $ZXPSignCmdPath -sign $stageDir $zxpPath $certPath $CertPassword -tsa http://timestamp.digicert.com
if ($LASTEXITCODE -ne 0) {
    Write-Host "Timestamp server failed, retrying without -tsa..." -ForegroundColor Yellow
    & $ZXPSignCmdPath -sign $stageDir $zxpPath $certPath $CertPassword
    if ($LASTEXITCODE -ne 0) {
        throw "ZXPSignCmd -sign failed."
    }
}

Remove-Item -Path $stageDir -Recurse -Force

# Generate matching installer scripts inside dist/
$installerPs1 = Join-Path $distDir "Install-$safeName.ps1"
$installerBat = Join-Path $distDir "Install-$safeName.bat"

$ps1Content = @"
# Installs $safeName.zxp directly into Adobe After Effects CEP extensions
param(
    [string]`$ZxpPath = ""
)

`$ErrorActionPreference = "Stop"
`$scriptDir = Split-Path -Parent `$MyInvocation.MyCommand.Path
if (-not `$ZxpPath) {
    `$ZxpPath = Join-Path `$scriptDir "$safeName.zxp"
}

if (-not (Test-Path `$ZxpPath)) {
    Write-Host "ERROR: $safeName.zxp not found at `$ZxpPath" -ForegroundColor Red
    exit 1
}

`$cepDir = Join-Path `$env:APPDATA "Adobe\CEP\extensions"
`$targetDir = Join-Path `$cepDir "$safeName"
`$tempZip = Join-Path `$env:TEMP "${safeName}_install_temp.zip"

Write-Host "Enabling Adobe CEP PlayerDebugMode (CSXS.4 - CSXS.12)..." -ForegroundColor Cyan
foreach (`$ver in 4..12) {
    `$regPath = "HKCU:\Software\Adobe\CSXS.`$ver"
    if (-not (Test-Path `$regPath)) {
        New-Item -Path `$regPath -Force | Out-Null
    }
    Set-ItemProperty -Path `$regPath -Name "PlayerDebugMode" -Value "1" -Type String
}

if (-not (Test-Path `$cepDir)) {
    New-Item -ItemType Directory -Path `$cepDir -Force | Out-Null
}

if (Test-Path `$targetDir) {
    Remove-Item -Path `$targetDir -Recurse -Force
}

Copy-Item -Path `$ZxpPath -Destination `$tempZip -Force
Expand-Archive -Path `$tempZip -DestinationPath `$targetDir -Force
Remove-Item -Path `$tempZip -Force

Write-Host ""
Write-Host "Installed $ExtensionName from ZXP to: `$targetDir" -ForegroundColor Green
Write-Host "Restart Adobe After Effects and open: Window -> Extensions -> $ExtensionName" -ForegroundColor Yellow
"@

$batContent = @"
@echo off
powershell -ExecutionPolicy Bypass -File "%~dp0Install-$safeName.ps1"
pause
"@

Set-Content -Path $installerPs1 -Value $ps1Content -Encoding UTF8
Set-Content -Path $installerBat -Value $batContent -Encoding ASCII

Write-Host ""
Write-Host "Successfully created: $zxpPath" -ForegroundColor Green
Write-Host "Installer scripts generated in: $distDir" -ForegroundColor Yellow
} finally {
    Stop-CliLog
}





