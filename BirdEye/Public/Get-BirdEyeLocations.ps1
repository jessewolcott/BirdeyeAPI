function Get-BirdEyeLocations {
<#
.SYNOPSIS
    Returns all child locations for a BirdEye business account.

.DESCRIPTION
    Calls the rating/location report endpoint (12-month window) to retrieve
    every location with its name, business number, and aggregate stats.
    The "Total" aggregate row is automatically excluded.

.PARAMETER Config
    Config object from Get-BirdEyeConfig. Loaded automatically if omitted.

.PARAMETER ApiKey
    Overrides the ApiKey in the config.

.PARAMETER BusinessId
    Overrides the BusinessId in the config.

.PARAMETER Sources
    Review sources to include. Defaults to config DefaultSources.

.PARAMETER Months
    How many months of history to consider when building the location list.
    Default is 12. Increase if some locations have no recent activity.

.PARAMETER SortBy
    Sort locations by 'rating' or 'count'. Default is 'rating'.

.EXAMPLE
    $locations = Get-BirdEyeLocations
    $locations | Select-Object label, businessNumber, averageRating

.EXAMPLE
    Get-BirdEyeLocations -Sources @("google","yelp") | Format-Table label, averageRating
#>
    [CmdletBinding()]
    param(
        [Parameter(Mandatory = $false)]
        [PSCustomObject]$Config,

        [Parameter(Mandatory = $false)]
        [string]$ApiKey,

        [Parameter(Mandatory = $false)]
        [string]$BusinessId,

        [Parameter(Mandatory = $false)]
        [string[]]$Sources,

        [Parameter(Mandatory = $false)]
        [int]$Months = 12,

        [Parameter(Mandatory = $false)]
        [ValidateSet('rating', 'count')]
        [string]$SortBy = 'rating'
    )

    if (-not $Config) { $Config = Get-BirdEyeConfig }
    if (-not $ApiKey)     { $ApiKey     = $Config.ApiKey }
    if (-not $BusinessId) { $BusinessId = $Config.BusinessId }
    if (-not $Sources)    { $Sources    = if ($Config.DefaultSources) { $Config.DefaultSources } else { @('google') } }

    $endpoint = "/v1/reports/rating/location?api_key=$ApiKey&businessId=$BusinessId&sortby=$SortBy&sorder=1"
    $body     = @{ sourceAliases = $Sources; months = $Months }

    Write-Verbose "Fetching location list (months=$Months, sources=$($Sources -join ','))..."
    $response = Invoke-BirdEyeApi -Endpoint $endpoint -Method POST -Body $body

    # Response envelope: { dataPoints: [ {label, businessNumber, ...}, ... ] }
    # First entry is an aggregate "Total" row — filtered out by checking for businessNumber.
    $locations = @($response.dataPoints | Where-Object { $_.businessNumber })

    Write-Verbose "Found $($locations.Count) locations."
    return $locations
}
