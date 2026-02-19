function Get-BirdEyeKeywordInsights {
<#
.SYNOPSIS
    Returns keyword, theme, or category insights from BirdEye Competitive Insights.

.DESCRIPTION
    Wraps the /v1/competitors/competitive-insight/* endpoints.

    NOTE: These endpoints require the Competitive Insights add-on to be enabled
    on your BirdEye account. If you receive error 4011 ("User is not authorized"),
    contact BirdEye support to enable this feature.

    Available report types:
      Keyword  — Top keywords and adjectives from reviews
      Theme    — Sentiment by topic theme
      Category — Sentiment scores by category

.PARAMETER ReportType
    'Keyword', 'Theme', or 'Category'. Required.

.PARAMETER Config
    Config object from Get-BirdEyeConfig. Loaded automatically if omitted.

.PARAMETER ApiKey
    Overrides the ApiKey in the config.

.PARAMETER BusinessId
    Overrides the BusinessId in the config. For competitive endpoints this is
    used as the business number in the URL path.

.PARAMETER Sources
    Review sources to include. Defaults to config DefaultSources.

.PARAMETER FromDate
    Start date (MM/dd/yyyy). Default: 90 days ago.

.PARAMETER ToDate
    End date (MM/dd/yyyy). Default: today.

.PARAMETER Sentiment
    Filter by sentiment: -1 (negative), 0 (all), 1 (positive). Default: 0.

.PARAMETER TopCount
    Number of top keywords/themes to return. Default: 25.

.PARAMETER OrderBy
    Sort order for results: 'occurrence', 'atoz', 'ztoa'. Default: 'occurrence'.

.EXAMPLE
    Get-BirdEyeKeywordInsights -ReportType Keyword

.EXAMPLE
    Get-BirdEyeKeywordInsights -ReportType Theme -Sentiment -1 -TopCount 50

.EXAMPLE
    Get-BirdEyeKeywordInsights -ReportType Category -Sources @("google","yelp")
#>
    [CmdletBinding()]
    param(
        [Parameter(Mandatory = $true)]
        [ValidateSet('Keyword', 'Theme', 'Category')]
        [string]$ReportType,

        [Parameter(Mandatory = $false)]
        [PSCustomObject]$Config,

        [Parameter(Mandatory = $false)]
        [string]$ApiKey,

        [Parameter(Mandatory = $false)]
        [string]$BusinessId,

        [Parameter(Mandatory = $false)]
        [string[]]$Sources,

        [Parameter(Mandatory = $false)]
        [string]$FromDate,

        [Parameter(Mandatory = $false)]
        [string]$ToDate,

        [Parameter(Mandatory = $false)]
        [ValidateSet(-1, 0, 1)]
        [int]$Sentiment = 0,

        [Parameter(Mandatory = $false)]
        [int]$TopCount = 25,

        [Parameter(Mandatory = $false)]
        [ValidateSet('occurrence', 'atoz', 'ztoa')]
        [string]$OrderBy = 'occurrence'
    )

    if (-not $Config) { $Config = Get-BirdEyeConfig }
    if (-not $ApiKey)     { $ApiKey     = $Config.ApiKey }
    if (-not $BusinessId) { $BusinessId = $Config.BusinessId }
    if (-not $Sources)    { $Sources    = if ($Config.DefaultSources) { $Config.DefaultSources } else { @('google') } }
    if (-not $FromDate)   { $FromDate   = (Get-Date).AddDays(-90).ToString('MM/dd/yyyy') }
    if (-not $ToDate)     { $ToDate     = (Get-Date).ToString('MM/dd/yyyy') }

    $segmentMap = @{
        Keyword  = 'keywords'
        Theme    = 'themes'
        Category = 'categories'
    }

    $segment  = $segmentMap[$ReportType]
    $endpoint = "/v1/competitors/competitive-insight/${segment}/${BusinessId}?api_key=$ApiKey"

    $body = @{
        sourceType = 'review'
        sources    = $Sources
        startDate  = $FromDate
        endDate    = $ToDate
        sentiment  = $Sentiment
        orderBy    = $OrderBy
    }

    switch ($ReportType) {
        'Keyword' { $body.topKW = $TopCount; $body.topAd = $TopCount }
        'Theme'   { $body.topThm = $TopCount }
    }

    Write-Verbose "Fetching $ReportType insights ($FromDate - $ToDate)..."
    Write-Warning "Competitive Insights requires a special add-on. Contact BirdEye support if you receive error 4011."

    return Invoke-BirdEyeApi -Endpoint $endpoint -Method POST -Body $body
}
