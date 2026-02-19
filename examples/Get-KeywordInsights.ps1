<#
.SYNOPSIS
    Example: pull keyword insights, sentiment, reviews, or dashboard data.

.DESCRIPTION
    Routes to the appropriate BirdEye module function based on -ReportType.
    Credentials come from config/birdeye.config.json — no API key in this file.

    Available report types:
      Dashboard        — Overall positive/neutral/negative sentiment + avg rating
      Reviews          — Individual reviews with optional comment keyword filter
      Keyword          — Top keywords/adjectives (requires Competitive Insights add-on)
      Theme            — Sentiment by theme     (requires Competitive Insights add-on)
      Category         — Sentiment by category  (requires Competitive Insights add-on)

.PARAMETER ReportType
    Required. One of: Dashboard, Reviews, Keyword, Theme, Category.

.PARAMETER StartDate
    Start date MM/dd/yyyy. Default: 90 days ago.

.PARAMETER EndDate
    End date MM/dd/yyyy. Default: today.

.PARAMETER Sources
    Review sources. Defaults to config DefaultSources.

.PARAMETER Sentiment
    Filter: -1 (negative), 0 (all), 1 (positive). Default: 0.

.PARAMETER TopCount
    Number of top keywords/themes to return. Default: 25.

.PARAMETER OrderBy
    'occurrence', 'atoz', or 'ztoa'. Default: 'occurrence'.

.PARAMETER CommentFilter
    For Reviews: only return reviews whose comment contains one of these keywords.

.EXAMPLE
    .\Get-KeywordInsights.ps1 -ReportType Dashboard

.EXAMPLE
    .\Get-KeywordInsights.ps1 -ReportType Reviews -StartDate "01/01/2026" -CommentFilter @("bathroom","clean")

.EXAMPLE
    .\Get-KeywordInsights.ps1 -ReportType Keyword

.EXAMPLE
    .\Get-KeywordInsights.ps1 -ReportType Theme -Sentiment -1 -TopCount 50
#>

[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [ValidateSet('Dashboard', 'Reviews', 'Keyword', 'Theme', 'Category')]
    [string]$ReportType,

    [string]$StartDate,
    [string]$EndDate,

    [string[]]$Sources,

    [ValidateSet(-1, 0, 1)]
    [int]$Sentiment = 0,

    [int]$TopCount = 25,

    [ValidateSet('occurrence', 'atoz', 'ztoa')]
    [string]$OrderBy = 'occurrence',

    [string[]]$CommentFilter
)

$VerbosePreference = 'Continue'
Import-Module (Join-Path $PSScriptRoot '../BirdEye/BirdEye.psd1') -Force

$outputFile = "BirdEye_${ReportType}_$(Get-Date -Format 'yyyyMMdd_HHmmss').json"

switch ($ReportType) {

    'Dashboard' {
        $result = Get-BirdEyeDashboard

        Write-Verbose "--- All Time ---"
        Write-Verbose "  Avg Rating : $($result.allTime.avgRating.rating)"
        Write-Verbose "  Reviews    : $($result.allTime.reviewCount.count)"
        Write-Verbose "  Positive   : $($result.allTime.sentiments.positive)"
        Write-Verbose "  Neutral    : $($result.allTime.sentiments.neutral)"
        Write-Verbose "  Negative   : $($result.allTime.sentiments.negative)"
        Write-Verbose "--- Last 30 Days ---"
        Write-Verbose "  Avg Rating : $($result.last30Days.avgRating.rating)"
        Write-Verbose "  Reviews    : $($result.last30Days.reviewCount.count)"
        Write-Verbose "  Positive   : $($result.last30Days.sentiments.positive)"
        Write-Verbose "  Neutral    : $($result.last30Days.sentiments.neutral)"
        Write-Verbose "  Negative   : $($result.last30Days.sentiments.negative)"
    }

    'Reviews' {
        $params = @{}
        if ($StartDate)    { $params.FromDate      = $StartDate }
        if ($EndDate)      { $params.ToDate        = $EndDate }
        if ($Sources)      { $params.Sources       = $Sources }
        if ($CommentFilter){ $params.CommentFilter = $CommentFilter }

        $result  = Get-BirdEyeReviews @params
        $reviews = @($result)

        $positive = ($reviews | Where-Object { $_.rating -ge 4 }).Count
        $neutral  = ($reviews | Where-Object { $_.rating -eq 3 }).Count
        $negative = ($reviews | Where-Object { $_.rating -le 2 }).Count

        Write-Verbose "Reviews retrieved: $($reviews.Count)"
        Write-Verbose "  Positive (4-5★): $positive"
        Write-Verbose "  Neutral  (3★)  : $neutral"
        Write-Verbose "  Negative (1-2★): $negative"

        foreach ($r in $reviews | Select-Object -First 5) {
            Write-Verbose "  [$($r.rating)★] $($r.sourceType) — $($r.reviewDate)"
            if ($r.comments) {
                Write-Verbose "    $($r.comments.Substring(0, [Math]::Min(150, $r.comments.Length)))..."
            }
        }
    }

    default {
        # Keyword, Theme, Category — all route to Get-BirdEyeKeywordInsights
        $params = @{ ReportType = $ReportType; Sentiment = $Sentiment; TopCount = $TopCount; OrderBy = $OrderBy }
        if ($StartDate) { $params.FromDate = $StartDate }
        if ($EndDate)   { $params.ToDate   = $EndDate }
        if ($Sources)   { $params.Sources  = $Sources }

        $result = Get-BirdEyeKeywordInsights @params
    }
}

$result | ConvertTo-Json -Depth 10 | Out-File -FilePath $outputFile -Encoding UTF8
Write-Verbose "Results exported to: $outputFile"

return $result
