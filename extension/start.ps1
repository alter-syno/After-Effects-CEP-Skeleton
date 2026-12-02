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

# CLI Launcher for After Effects CEP Extension Skeleton
param(
    [Parameter(Position = 0)]
    [string]$Command = "",
    [Parameter(ValueFromRemainingArguments = $true)]
    [string[]]$ExtraArgs
)

$ErrorActionPreference = "Stop"
$extDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$cliDir = Join-Path $extDir "cli"

$aliases = @{
    "init"           = "init-extension.ps1"
    "init-extension" = "init-extension.ps1"
    "debug"          = "debug.ps1"
    "build"          = "build-zxp.ps1"
    "build-zxp"      = "build-zxp.ps1"
    "cep"            = "set-cep.ps1"
    "set-cep"        = "set-cep.ps1"
    "clean"          = "clean.ps1"
}

if (-not $Command) {
    $scripts = @(
        @{ Key = "init-extension"; Desc = "Initialize extension name, author, and debug port" },
        @{ Key = "debug";          Desc = "Enable PlayerDebugMode and link extension to After Effects" },
        @{ Key = "set-cep";        Desc = "Switch bundled CEP SDK folder (e.g. CEP_4.x -> CEP_12.x)" },
        @{ Key = "build-zxp";      Desc = "Package and sign extension into .\dist\" },
        @{ Key = "clean";          Desc = "Remove PlayerDebugMode and unlink extension from After Effects" }
    )

    Write-Host "AE CEP Extension CLI" -ForegroundColor Cyan
    for ($i = 0; $i -lt $scripts.Count; $i++) {
        Write-Host ("  [{0}] {1,-16} - {2}" -f ($i + 1), $scripts[$i].Key, $scripts[$i].Desc)
    }

    $choice = Read-Host "Select a command (1-$($scripts.Count))"
    $index = 0
    if (-not [int]::TryParse($choice, [ref]$index) -or $index -lt 1 -or $index -gt $scripts.Count) {
        throw "Invalid selection: '$choice'."
    }
    $Command = $scripts[$index - 1].Key
}

$normalized = ($Command -replace '\.ps1$', '').ToLower()
$scriptName = if ($aliases.ContainsKey($normalized)) { $aliases[$normalized] } else { "$normalized.ps1" }
$targetScript = Join-Path $cliDir $scriptName

if (-not (Test-Path $targetScript)) {
    throw "Unknown command '$Command'. Available scripts in cli\: init-extension, debug, set-cep, build-zxp, clean."
}

& $targetScript @ExtraArgs
