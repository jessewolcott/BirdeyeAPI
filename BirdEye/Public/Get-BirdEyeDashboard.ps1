function Get-BirdEyeDashboard {
<#
.SYNOPSIS
    Returns the BirdEye sentiment dashboard for a business.

.DESCRIPTION
    Calls the /v1/reports/smb endpoint which returns overall sentiment
    statistics (positive/neutral/negative counts, average rating, review count)
    broken down by all-time and last-30-days windows.

    No special permissions required.

.PARAMETER Config
    Config object from Get-BirdEyeConfig. Loaded automatically if omitted.

.PARAMETER ApiKey
    Overrides the ApiKey in the config.

.PARAMETER BusinessId
    Overrides the BusinessId in the config.

.EXAMPLE
    $dash = Get-BirdEyeDashboard
    $dash.allTime.avgRating.rating
    $dash.last30Days.reviewCount.count

.EXAMPLE
    Get-BirdEyeDashboard | Select-Object -ExpandProperty last30Days | ConvertTo-Json
#>
    [CmdletBinding()]
    param(
        [Parameter(Mandatory = $false)]
        [PSCustomObject]$Config,

        [Parameter(Mandatory = $false)]
        [string]$ApiKey,

        [Parameter(Mandatory = $false)]
        [string]$BusinessId
    )

    if (-not $Config) { $Config = Get-BirdEyeConfig }
    if (-not $ApiKey)     { $ApiKey     = $Config.ApiKey }
    if (-not $BusinessId) { $BusinessId = $Config.BusinessId }

    Write-Verbose "Fetching dashboard for business $BusinessId..."
    return Invoke-BirdEyeApi -Endpoint "/v1/reports/smb?api_key=$ApiKey&bid=$BusinessId" -Method GET
}
