<#
.SYNOPSIS
    Example: average ratings for all locations over the last N days.

.DESCRIPTION
    Thin wrapper around Get-BirdEyeRatings. Credentials come from
    config/birdeye.config.json — no API key in this file.

.PARAMETER DaysBack
    Number of days to look back. Default is 7.

.PARAMETER Sources
    Review sources (e.g. 'google', 'facebook'). Defaults to config DefaultSources.

.PARAMETER OutputPath
    Optional path to write a JSON export.

.EXAMPLE
    .\Get-7DayRatingsByLocation.ps1

.EXAMPLE
    .\Get-7DayRatingsByLocation.ps1 -DaysBack 14 -Sources @("google","facebook")

.EXAMPLE
    $result = .\Get-7DayRatingsByLocation.ps1
    $result.Locations | Format-Table Location, AverageRating, ReviewCount
#>

[CmdletBinding()]
param(
    [int]$DaysBack = 7,

    [string[]]$Sources,

    [string]$OutputPath
)

$VerbosePreference = 'Continue'
Import-Module (Join-Path $PSScriptRoot '../BirdEye/BirdEye.psd1') -Force

$params = @{ DaysBack = $DaysBack }
if ($Sources)    { $params.Sources    = $Sources }
if ($OutputPath) { $params.OutputPath = $OutputPath }

$result = Get-BirdEyeRatings @params

Write-Verbose ("=" * 70)
Write-Verbose "  ${DaysBack}-Day Average Ratings by Location  ($($result.DateRange.From) - $($result.DateRange.To))"
Write-Verbose ("=" * 70)

foreach ($loc in $result.Locations) {
    $rating = if ($null -ne $loc.AverageRating) { "$($loc.AverageRating) stars" } else { "no reviews" }
    $range  = if ($null -ne $loc.MinRating)     { "(Min: $($loc.MinRating)  Max: $($loc.MaxRating))" } else { "" }
    Write-Verbose "  $($loc.Location)"
    Write-Verbose "    $($rating.PadRight(12))  Reviews: $($loc.ReviewCount)  $range"
}

Write-Verbose ""
Write-Verbose "Total reviews in window: $($result.TotalReviews)"

$outputFile = Join-Path $PSScriptRoot "BirdEye_7DayRatings_$(Get-Date -Format 'yyyyMMdd_HHmmss').csv"
$result.Locations | Export-Csv -NoTypeInformation -Encoding utf8 -Path $outputFile
Write-Verbose "Results exported to: $outputFile"
