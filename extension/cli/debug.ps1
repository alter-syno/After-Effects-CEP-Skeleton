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

# Development Debug Linker: enables PlayerDebugMode and links this extension into Adobe After Effects CEP (Windows)
$ErrorActionPreference = "Stop"

$sourceDir = Split-Path -Parent (Split-Path -Parent $MyInvocation.MyCommand.Path)
. (Join-Path $PSScriptRoot "_logger.ps1")
Start-CliLog -ExtDir $sourceDir -Name "debug"

try {
$manifestPath = Join-Path $sourceDir "CSXS\manifest.xml"

if (-not (Test-Path $manifestPath)) {
    throw "manifest.xml not found at $manifestPath"
}

[xml]$manifest = Get-Content -Path $manifestPath -Raw
$bundleName = $manifest.ExtensionManifest.ExtensionBundleName
$safeName = ($bundleName -replace '[^a-zA-Z0-9_-]', '')
if (-not $safeName) { $safeName = "AEExtension" }

$cepExtensionsDir = Join-Path $env:APPDATA "Adobe\CEP\extensions"
$targetDir = Join-Path $cepExtensionsDir $safeName

Write-Host "1. Enabling Adobe CEP PlayerDebugMode for CSXS.4 - CSXS.12..." -ForegroundColor Cyan
foreach ($ver in 4..12) {
    $regPath = "HKCU:\Software\Adobe\CSXS.$ver"
    if (-not (Test-Path $regPath)) {
        New-Item -Path $regPath -Force | Out-Null
    }
    Set-ItemProperty -Path $regPath -Name "PlayerDebugMode" -Value "1" -Type String
}

Write-Host "2. Linking $bundleName to: $targetDir" -ForegroundColor Cyan
if (-not (Test-Path $cepExtensionsDir)) {
    New-Item -ItemType Directory -Path $cepExtensionsDir -Force | Out-Null
}

if (Test-Path $targetDir) {
    Remove-Item -Path $targetDir -Recurse -Force
}


cmd /c mklink /J "`"$targetDir`"" "`"$sourceDir`"" | Out-Null

Write-Host ""
Write-Host "Done! Changes in this folder sync live to After Effects." -ForegroundColor Green
Write-Host "Restart After Effects (or reopen the panel) and open:" -ForegroundColor Yellow
Write-Host "  Window -> Extensions -> $bundleName" -ForegroundColor Yellow
} finally {
    Stop-CliLog
}
