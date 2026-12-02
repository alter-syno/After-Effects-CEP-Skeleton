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

# Initialize a copied Skeleton folder for a new After Effects CEP Extension
param(
    [string]$Name = "",
    [string]$Id = "",
    [string]$Author = "",
    [string]$Version = "1.0.0",
    [int]$DebugPort = 8088
)

$ErrorActionPreference = "Stop"
$extDir = Split-Path -Parent (Split-Path -Parent $MyInvocation.MyCommand.Path)
. (Join-Path $PSScriptRoot "_logger.ps1")
Start-CliLog -ExtDir $extDir -Name "init-extension"

try {

if (-not $Name) {
    $Name = (Read-Host "Extension Name (e.g. My New Extension)").Trim()
    if (-not $Name) {
        throw "Extension Name is required."
    }
}

if (-not $Author) {
    $authorInput = (Read-Host "Author Name (press Enter for 'Your Name')").Trim()
    $Author = if ($authorInput) { $authorInput } else { "Your Name" }
}

if (-not $PSBoundParameters.ContainsKey("DebugPort")) {
    $portInput = (Read-Host "Debug Port (press Enter for 8088)").Trim()
    if ($portInput) {
        $parsedPort = 0
        if (-not [int]::TryParse($portInput, [ref]$parsedPort) -or $parsedPort -lt 1 -or $parsedPort -gt 65535) {
            throw "Invalid port number: '$portInput'."
        }
        $DebugPort = $parsedPort
    }
}

$nameSlug = ($Name.ToLower() -replace '[^a-z0-9]', '')
if (-not $nameSlug) { $nameSlug = "aeextension" }

$authorSlug = ($Author.ToLower() -replace '[^a-z0-9]', '')
if (-not $authorSlug -or $authorSlug -eq "yourname") { $authorSlug = "example" }

if (-not $Id) {
    $Id = "com.$authorSlug.$nameSlug"
}
$panelId = "$Id.panel"

# Update CSXS/manifest.xml
$manifestPath = Join-Path $extDir "CSXS\manifest.xml"
[xml]$manifest = Get-Content -Path $manifestPath -Raw
$manifest.ExtensionManifest.ExtensionBundleId = $Id
$manifest.ExtensionManifest.ExtensionBundleVersion = $Version
$manifest.ExtensionManifest.ExtensionBundleName = $Name
$manifest.ExtensionManifest.Author = $Author
$manifest.ExtensionManifest.ExtensionList.Extension.Id = $panelId
$manifest.ExtensionManifest.ExtensionList.Extension.Version = $Version
$manifest.ExtensionManifest.DispatchInfoList.Extension.Id = $panelId
$manifest.ExtensionManifest.DispatchInfoList.Extension.DispatchInfo.UI.Menu = $Name
$manifest.Save($manifestPath)

# Update .debug
$debugPath = Join-Path $extDir ".debug"
[xml]$debugXml = Get-Content -Path $debugPath -Raw
$debugXml.ExtensionList.Extension.Id = $panelId
$debugXml.ExtensionList.Extension.HostList.Host.Port = [string]$DebugPort
$debugXml.Save($debugPath)

# Update pages/index.html title & header
$indexPath = Join-Path $extDir "pages\index.html"
$html = Get-Content -Path $indexPath -Raw
$html = $html -replace '<title>.*?</title>', "<title>$Name</title>"
$html = $html -replace '<span id="extension-title"[^>]*>.*?</span>', "<span id=`"extension-title`" class=`"title`">$Name</span>"
Set-Content -Path $indexPath -Value $html -Encoding UTF8

Write-Host ""
Write-Host "Initialized extension template:" -ForegroundColor Green
Write-Host "  Name:   $Name"
Write-Host "  Id:     $Id (auto-generated)"
Write-Host "  Author: $Author"
Write-Host "  Port:   $DebugPort"
Write-Host ""
Write-Host "Note: You can modify Name, Id, and Author anytime in:" -ForegroundColor Cyan
Write-Host "  $manifestPath"
Write-Host "  (and Port in: $debugPath)" -ForegroundColor DarkGray
} finally {
    Stop-CliLog
}
