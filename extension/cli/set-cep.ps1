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

# Switch the CEP SDK folder (e.g. CEP_4.x -> CEP_12.x) across index.html and build-zxp.ps1
param(
    [string]$CepFolder = "",
    [string]$RuntimeVersion = ""
)

$ErrorActionPreference = "Stop"
$extDir = Split-Path -Parent (Split-Path -Parent $MyInvocation.MyCommand.Path)
. (Join-Path $PSScriptRoot "_logger.ps1")
Start-CliLog -ExtDir $extDir -Name "set-cep"

try {

if (-not $CepFolder) {
    $candidates = Get-ChildItem -Path $extDir -Directory -Filter "CEP_*" | Where-Object {
        Test-Path (Join-Path $_.FullName "CSInterface.js")
    } | Sort-Object Name

    if (-not $candidates -or $candidates.Count -eq 0) {
        throw "No CEP_* folders containing CSInterface.js found in $extDir."
    }

    Write-Host "Available CEP folders:" -ForegroundColor Cyan
    for ($i = 0; $i -lt $candidates.Count; $i++) {
        Write-Host ("  [{0}] {1}" -f ($i + 1), $candidates[$i].Name)
    }

    $choice = Read-Host "Select a CEP folder number (1-$($candidates.Count))"
    $index = 0
    if (-not [int]::TryParse($choice, [ref]$index) -or $index -lt 1 -or $index -gt $candidates.Count) {
        throw "Invalid selection: '$choice'."
    }
    $CepFolder = $candidates[$index - 1].Name
}

$cepPath = Join-Path $extDir $CepFolder
if (-not (Test-Path $cepPath)) {
    throw "Folder '$CepFolder' not found in $extDir. Place the downloaded CEP folder there first."
}
if (-not (Test-Path (Join-Path $cepPath "CSInterface.js"))) {
    throw "CSInterface.js not found inside $cepPath."
}

# 1. Update pages/index.html
$indexPath = Join-Path $extDir "pages\index.html"
$html = Get-Content -Path $indexPath -Raw
$html = $html -replace 'src="\.\./CEP_[^/"]+/CSInterface\.js"', "src=`"../$CepFolder/CSInterface.js`""
Set-Content -Path $indexPath -Value $html -Encoding UTF8

# 2. Update build-zxp.ps1
$buildPath = Join-Path $extDir "cli\build-zxp.ps1"
$buildPs1 = Get-Content -Path $buildPath -Raw
$buildPs1 = $buildPs1 -replace 'CEP_[^\\"''\s]+\\CSInterface\.js', "$CepFolder\CSInterface.js"
$buildPs1 = $buildPs1 -replace 'Join-Path \$stageDir "CEP_[^"]+"', "Join-Path `$stageDir `"$CepFolder`""
Set-Content -Path $buildPath -Value $buildPs1 -Encoding UTF8

# 3. Optionally update CSXS RequiredRuntime in CSXS/manifest.xml
if ($RuntimeVersion) {
    $manifestPath = Join-Path $extDir "CSXS\manifest.xml"
    [xml]$manifest = Get-Content -Path $manifestPath -Raw
    $manifest.ExtensionManifest.ExecutionEnvironment.RequiredRuntimeList.RequiredRuntime.Version = $RuntimeVersion
    $manifest.Save($manifestPath)
}

Write-Host "Updated CEP SDK folder to: $CepFolder" -ForegroundColor Green
if ($RuntimeVersion) {
    Write-Host "Updated CSXS RequiredRuntime to: $RuntimeVersion" -ForegroundColor Yellow
} else {
    Write-Host "Kept CSXS RequiredRuntime unchanged in CSXS\manifest.xml (recommended for broad AE compatibility)." -ForegroundColor Cyan
}
} finally {
    Stop-CliLog
}
