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

# Shared logging helper for CLI scripts (writes full transcript to ..\logs\<Name>-<timestamp>.log.txt)
function Start-CliLog {
    param(
        [Parameter(Mandatory = $true)]
        [string]$ExtDir,
        [Parameter(Mandatory = $true)]
        [string]$Name,
        [hashtable]$Details = @{}
    )

    $logsDir = Join-Path $ExtDir "logs"
    if (-not (Test-Path $logsDir)) {
        New-Item -ItemType Directory -Path $logsDir -Force | Out-Null
    }

    $stamp = Get-Date -Format "yyyyMMdd-HHmmss"
    $script:CliLogPath = Join-Path $logsDir "$Name-$stamp.log.txt"
    $script:CliTranscriptActive = $false

    try {
        Start-Transcript -Path $script:CliLogPath -Force | Out-Null
        $script:CliTranscriptActive = $true
    } catch {
        # Fallback if transcript is already active or unsupported in host
    }

    Write-Host "=== $Name ($(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')) ===" -ForegroundColor DarkGray
    Write-Host "Workspace: $ExtDir" -ForegroundColor DarkGray
    foreach ($k in $Details.Keys) {
        Write-Host ("{0}: {1}" -f $k, $Details[$k]) -ForegroundColor DarkGray
    }
}

function Stop-CliLog {
    if ($script:CliTranscriptActive) {
        try {
            Stop-Transcript | Out-Null
        } catch {
        }
        $script:CliTranscriptActive = $false
    }
    if ($script:CliLogPath) {
        Write-Host "Log saved: $script:CliLogPath" -ForegroundColor DarkGray
    }
}
