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

# Remove Adobe CEP PlayerDebugMode and unlink this extension from After Effects
$ErrorActionPreference = "Stop"

$extDir = Split-Path -Parent (Split-Path -Parent $MyInvocation.MyCommand.Path)
. (Join-Path $PSScriptRoot "_logger.ps1")
Start-CliLog -ExtDir $extDir -Name "clean"

try {
$manifestPath = Join-Path $extDir "CSXS\manifest.xml"

if (Test-Path $manifestPath) {
    [xml]$manifest = Get-Content -Path $manifestPath -Raw
    $bundleName = $manifest.ExtensionManifest.ExtensionBundleName
    $safeName = ($bundleName -replace '[^a-zA-Z0-9_-]', '')
    if (-not $safeName) { $safeName = "AEExtension" }

    $targetDir = Join-Path (Join-Path $env:APPDATA "Adobe\CEP\extensions") $safeName
    Write-Host "1. Removing extension from After Effects CEP: $targetDir" -ForegroundColor Cyan
    if (Test-Path $targetDir) {
        $item = Get-Item -Path $targetDir -Force
        if ($item.Attributes -band [IO.FileAttributes]::ReparsePoint) {
            cmd /c rmdir "`"$targetDir`"" | Out-Null
        } else {
            Remove-Item -Path $targetDir -Recurse -Force
        }
        Write-Host "   Removed $safeName from Adobe CEP extensions." -ForegroundColor Green
    } else {
        Write-Host "   Not installed in Adobe CEP extensions (skipped)." -ForegroundColor DarkGray
    }
}

Write-Host "2. Removing Adobe CEP PlayerDebugMode (CSXS.4 - CSXS.12)..." -ForegroundColor Cyan
$removedCount = 0
foreach ($ver in 4..12) {
    $regPath = "HKCU:\Software\Adobe\CSXS.$ver"
    if (Test-Path $regPath) {
        $prop = Get-ItemProperty -Path $regPath -Name "PlayerDebugMode" -ErrorAction SilentlyContinue
        if ($null -ne $prop) {
            Remove-ItemProperty -Path $regPath -Name "PlayerDebugMode" -ErrorAction SilentlyContinue
            $removedCount++
        }
    }
}
Write-Host "   Cleared PlayerDebugMode from $removedCount CSXS registry key(s)." -ForegroundColor Green

$stageDir = Join-Path $extDir "dist\zxp-staging"
if (Test-Path $stageDir) {
    Remove-Item -Path $stageDir -Recurse -Force
}

Write-Host ""
Write-Host "Done! Debug mode and extension link have been cleaned." -ForegroundColor Green
} finally {
    Stop-CliLog
}
