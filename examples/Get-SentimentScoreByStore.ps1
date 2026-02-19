<#
.SYNOPSIS
    Example: sentiment breakdown (positive/neutral/negative) per store location.

.DESCRIPTION
    Fetches reviews for each location over the last N days and computes a
    sentiment breakdown based on star rating (4-5★ = positive, 3★ = neutral,
    1-2★ = negative). Credentials come from config/birdeye.config.json.

.PARAMETER DaysBack
    Number of days to look back. Default: 30.

.PARAMETER Sources
    Review sources. Defaults to config DefaultSources.

.PARAMETER MinReviews
    Only include locations with at least this many reviews. Default: 1.

.EXAMPLE
    .\Get-SentimentScoreByStore.ps1

.EXAMPLE
    .\Get-SentimentScoreByStore.ps1 -DaysBack 7 -MinReviews 3
#>

[CmdletBinding()]
param(
    [int]$DaysBack = 30,

    [string[]]$Sources,

    [int]$MinReviews = 1
)

$VerbosePreference = 'Continue'
Import-Module (Join-Path $PSScriptRoot '../BirdEye/BirdEye.psd1') -Force

$config  = Get-BirdEyeConfig
$apiKey  = $config.ApiKey
if (-not $Sources) { $Sources = if ($config.DefaultSources) { $config.DefaultSources } else { @('google') } }

$fromDate = (Get-Date).AddDays(-$DaysBack).ToString('MM/dd/yyyy')
$toDate   = (Get-Date).ToString('MM/dd/yyyy')

Write-Verbose "Sentiment by store — last $DaysBack days ($fromDate - $toDate)"
Write-Verbose "Sources: $($Sources -join ', ')"
Write-Verbose ""

$locations = Get-BirdEyeLocations -Sources $Sources

$sentimentSummaries = foreach ($loc in $locations) {
    $childConfig = [PSCustomObject]@{
        ApiKey          = $apiKey
        BusinessId      = [string]$loc.businessNumber
        DefaultSources  = $Sources
        DefaultPageSize = $config.DefaultPageSize
    }

    $reviews = @(Get-BirdEyeReviews -Config $childConfig -FromDate $fromDate -ToDate $toDate)

    if ($reviews.Count -lt $MinReviews) { continue }

    $positive = ($reviews | Where-Object { $_.rating -ge 4 }).Count
    $neutral  = ($reviews | Where-Object { $_.rating -eq 3 }).Count
    $negative = ($reviews | Where-Object { $_.rating -le 2 }).Count
    $total    = $reviews.Count

    [PSCustomObject]@{
        Location       = $loc.label
        LocationId     = [string]$loc.businessNumber
        TotalReviews   = $total
        Positive       = $positive
        Neutral        = $neutral
        Negative       = $negative
        PositivePct    = if ($total -gt 0) { [math]::Round($positive / $total * 100, 1) } else { 0 }
        NegativePct    = if ($total -gt 0) { [math]::Round($negative / $total * 100, 1) } else { 0 }
        SentimentScore = if ($total -gt 0) { [math]::Round(($positive - $negative) / $total * 100, 1) } else { 0 }
    }
}

$sentimentSummaries = @($sentimentSummaries | Sort-Object SentimentScore -Descending)

foreach ($s in $sentimentSummaries) {
    Write-Verbose "  $($s.Location)"
    Write-Verbose "    Reviews: $($s.TotalReviews)  Positive: $($s.Positive) ($($s.PositivePct)%)  Neutral: $($s.Neutral)  Negative: $($s.Negative) ($($s.NegativePct)%)  Score: $($s.SentimentScore)"
}

$outputFile = "BirdEye_SentimentByStore_$(Get-Date -Format 'yyyyMMdd_HHmmss').json"
$sentimentSummaries | ConvertTo-Json -Depth 5 | Out-File -FilePath $outputFile -Encoding UTF8
Write-Verbose "Results exported to: $outputFile"

return $sentimentSummaries
