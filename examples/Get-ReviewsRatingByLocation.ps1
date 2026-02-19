<#
.SYNOPSIS
    Example: location list with aggregate review counts and average ratings.

.DESCRIPTION
    Calls Get-BirdEyeLocations to retrieve every child location and its
    aggregate rating stats. Credentials come from config/birdeye.config.json.

.PARAMETER Sources
    Review sources. Defaults to config DefaultSources.

.PARAMETER Months
    Months of history to consider. Default: 12.

.PARAMETER SortBy
    'rating' or 'count'. Default: 'rating'.

.EXAMPLE
    .\Get-ReviewsRatingByLocation.ps1

.EXAMPLE
    .\Get-ReviewsRatingByLocation.ps1 -Sources @("google","facebook") -Months 6 -SortBy count
#>

[CmdletBinding()]
param(
    [string[]]$Sources,

    [int]$Months = 12,

    [ValidateSet('rating', 'count')]
    [string]$SortBy = 'rating'
)

$VerbosePreference = 'Continue'
Import-Module (Join-Path $PSScriptRoot '../BirdEye/BirdEye.psd1') -Force

$params = @{ Months = $Months; SortBy = $SortBy }
if ($Sources) { $params.Sources = $Sources }

$locations = Get-BirdEyeLocations @params

Write-Verbose "Locations Found: $($locations.Count)"
Write-Verbose ""

foreach ($loc in $locations) {
    Write-Verbose "--- $($loc.label) ---"
    Write-Verbose "  Business Number : $($loc.businessNumber)"
    Write-Verbose "  Average Rating  : $($loc.averageRating)"
    Write-Verbose "  Review Count    : $($loc.count)"
}

$outputFile = "BirdEye_ReviewsRatingByLocation_$(Get-Date -Format 'yyyyMMdd_HHmmss').json"
$locations | ConvertTo-Json -Depth 10 | Out-File -FilePath $outputFile -Encoding UTF8
Write-Verbose "Results exported to: $outputFile"

return $locations
