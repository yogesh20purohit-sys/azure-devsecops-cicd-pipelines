<#
.SYNOPSIS
    Detects Terraform configuration drift against live Azure infrastructure.
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [string]$EnvironmentPath
)

$ErrorActionPreference = 'Stop'

Push-Location $EnvironmentPath
try {
    Write-Host "Initializing backend in $EnvironmentPath..."
    terraform init -input=false | Out-Null

    Write-Host "Running detailed drift plan..."
    & terraform plan -detailed-exitcode -input=false -no-color
    $exitCode = $LASTEXITCODE

    switch ($exitCode) {
        0 { Write-Host "No drift detected. Live state matches IaC." -ForegroundColor Green }
        2 {
            Write-Warning "DRIFT DETECTED in $EnvironmentPath. Review out-of-band changes."
            exit 2
        }
        default {
            throw "Terraform plan failed with exit code $exitCode."
        }
    }
}
finally {
    Pop-Location
}
