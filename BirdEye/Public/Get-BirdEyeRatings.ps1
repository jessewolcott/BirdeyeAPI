function Get-BirdEyeRatings {
<#
.SYNOPSIS
    Returns average review ratings for every location over a rolling date window.

.DESCRIPTION
    1. Fetches all known locations via Get-BirdEyeLocations.
    2. For each location, fetches reviews in the date window via Get-BirdEyeReviews.
    3. Computes AverageRating, MinRating, MaxRating, and ReviewCount per location.
    4. All locations are included — those with no reviews show ReviewCount = 0
       and AverageRating = $null.
    5. Results are sorted best-to-worst by AverageRating.

.PARAMETER Config
    Config object from Get-BirdEyeConfig. Loaded automatically if omitted.

.PARAMETER ApiKey
    Overrides the ApiKey in the config.

.PARAMETER BusinessId
    Overrides the BusinessId in the config.

.PARAMETER Sources
    Review sources (e.g. 'google', 'facebook'). Defaults to config DefaultSources.

.PARAMETER DaysBack
    Number of days to look back. Default is 7.

.PARAMETER PageSize
    Records per page. Max 100. Defaults to config DefaultPageSize.

.PARAMETER OutputPath
    If specified, writes the result to this JSON file path.

.EXAMPLE
    Get-BirdEyeRatings | Select-Object -ExpandProperty Locations | Format-Table Location, AverageRating, ReviewCount

.EXAMPLE
    $result = Get-BirdEyeRatings -DaysBack 30 -Sources @("google","facebook")
    $result.Locations | Where-Object { $_.AverageRating -lt 4 }

.EXAMPLE
    Get-BirdEyeRatings -DaysBack 7 -OutputPath ".\ratings.json"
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
        [int]$DaysBack = 7,

        [Parameter(Mandatory = $false)]
        [ValidateRange(1, 100)]
        [int]$PageSize,

        [Parameter(Mandatory = $false)]
        [string]$OutputPath
    )

    if (-not $Config) { $Config = Get-BirdEyeConfig }
    if (-not $ApiKey)     { $ApiKey     = $Config.ApiKey }
    if (-not $BusinessId) { $BusinessId = $Config.BusinessId }
    if (-not $Sources)    { $Sources    = if ($Config.DefaultSources) { $Config.DefaultSources } else { @('google') } }
    if (-not $PageSize)   { $PageSize   = if ($Config.DefaultPageSize) { $Config.DefaultPageSize } else { 100 } }

    $toDate   = Get-Date
    $fromDate = $toDate.AddDays(-$DaysBack)
    $from     = $fromDate.ToString('MM/dd/yyyy')
    $to       = $toDate.ToString('MM/dd/yyyy')

    # Step 1 — location list
    $locations = Get-BirdEyeLocations -Config $Config -ApiKey $ApiKey -BusinessId $BusinessId -Sources $Sources
    Write-Verbose "Processing $($locations.Count) locations for ${DaysBack}-day window ($from - $to)..."

    # Step 2 — per-location reviews → averages
    $summaries = foreach ($loc in $locations) {
        $locId   = [string]$loc.businessNumber
        $locName = $loc.label

        Write-Verbose "  $locName"

        # Build a minimal config-like object scoped to this child location
        $childConfig = [PSCustomObject]@{
            ApiKey          = $ApiKey
            BusinessId      = $locId
            DefaultSources  = $Sources
            DefaultPageSize = $PageSize
        }

        $reviews = Get-BirdEyeReviews -Config $childConfig -FromDate $from -ToDate $to
        $ratings = @($reviews | Where-Object { $null -ne $_.rating } | ForEach-Object { [double]$_.rating })

        [PSCustomObject]@{
            LocationId    = $locId
            Location      = $locName
            ReviewCount   = $reviews.Count
            AverageRating = if ($ratings.Count -gt 0) { [math]::Round(($ratings | Measure-Object -Average).Average, 2) } else { $null }
            MinRating     = if ($ratings.Count -gt 0) { ($ratings | Measure-Object -Minimum).Minimum } else { $null }
            MaxRating     = if ($ratings.Count -gt 0) { ($ratings | Measure-Object -Maximum).Maximum } else { $null }
        }
    }

    $summaries = @($summaries | Sort-Object { if ($null -ne $_.AverageRating) { $_.AverageRating } else { -1 } } -Descending)

    $result = [PSCustomObject]@{
        GeneratedAt  = (Get-Date -Format 'o')
        DaysBack     = $DaysBack
        DateRange    = [PSCustomObject]@{ From = $from; To = $to }
        Sources      = $Sources
        TotalReviews = ($summaries | Measure-Object -Property ReviewCount -Sum).Sum
        Locations    = $summaries
    }

    if ($OutputPath) {
        $result | ConvertTo-Json -Depth 10 | Out-File -FilePath $OutputPath -Encoding UTF8
        Write-Verbose "Results written to: $OutputPath"
    }

    return $result
}
