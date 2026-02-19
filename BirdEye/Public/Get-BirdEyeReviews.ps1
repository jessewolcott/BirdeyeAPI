function Get-BirdEyeReviews {
<#
.SYNOPSIS
    Returns reviews for a BirdEye business or location with automatic pagination.

.DESCRIPTION
    Fetches all reviews in the specified date window, paginating automatically
    until all records are retrieved. Optionally filters by keyword in comments.

.PARAMETER Config
    Config object from Get-BirdEyeConfig. Loaded automatically if omitted.

.PARAMETER ApiKey
    Overrides the ApiKey in the config.

.PARAMETER BusinessId
    Business or location ID to fetch reviews for. Can be a parent or child ID.
    Defaults to config BusinessId.

.PARAMETER FromDate
    Start of date range in MM/dd/yyyy format. Default: 30 days ago.

.PARAMETER ToDate
    End of date range in MM/dd/yyyy format. Default: today.

.PARAMETER Sources
    Review sources (e.g. 'google', 'facebook'). Defaults to config DefaultSources.

.PARAMETER CommentFilter
    Only return reviews whose comment text contains at least one of these keywords
    (case-insensitive).

.PARAMETER PageSize
    Records per page. Max 100. Defaults to config DefaultPageSize.

.EXAMPLE
    Get-BirdEyeReviews -FromDate "01/01/2026" -ToDate "01/31/2026"

.EXAMPLE
    Get-BirdEyeReviews -FromDate "01/01/2026" -CommentFilter @("bathroom","dirty")

.EXAMPLE
    Get-BirdEyeReviews -BusinessId "176470835477414" -FromDate "02/01/2026"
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
        [string]$FromDate,

        [Parameter(Mandatory = $false)]
        [string]$ToDate,

        [Parameter(Mandatory = $false)]
        [string[]]$Sources,

        [Parameter(Mandatory = $false)]
        [string[]]$CommentFilter,

        [Parameter(Mandatory = $false)]
        [ValidateRange(1, 100)]
        [int]$PageSize
    )

    if (-not $Config) { $Config = Get-BirdEyeConfig }
    if (-not $ApiKey)     { $ApiKey     = $Config.ApiKey }
    if (-not $BusinessId) { $BusinessId = $Config.BusinessId }
    if (-not $Sources)    { $Sources    = if ($Config.DefaultSources) { $Config.DefaultSources } else { @('google') } }
    if (-not $PageSize)   { $PageSize   = if ($Config.DefaultPageSize) { $Config.DefaultPageSize } else { 100 } }
    if (-not $FromDate)   { $FromDate   = (Get-Date).AddDays(-30).ToString('MM/dd/yyyy') }
    if (-not $ToDate)     { $ToDate     = (Get-Date).ToString('MM/dd/yyyy') }

    Write-Verbose "Fetching reviews for $BusinessId ($FromDate - $ToDate)..."

    $allReviews = [System.Collections.Generic.List[object]]::new()
    $pageIndex  = 0

    do {
        $endpoint = "/v1/review/businessId/${BusinessId}?sindex=$pageIndex&count=$PageSize&api_key=$ApiKey"
        $body     = @{
            fromDate = $FromDate
            toDate   = $ToDate
            sources  = $Sources -join ','
        }

        $page = Invoke-BirdEyeApi -Endpoint $endpoint -Method POST -Body $body

        if (-not $page -or $page.Count -eq 0) { break }

        foreach ($r in $page) { $allReviews.Add($r) }

        Write-Verbose "  Page index $pageIndex — $($page.Count) reviews retrieved (total: $($allReviews.Count))"

        if ($page.Count -lt $PageSize) { break }
        $pageIndex += $PageSize

    } while ($true)

    if ($CommentFilter -and $CommentFilter.Count -gt 0) {
        Write-Verbose "Applying comment filter: $($CommentFilter -join ', ')"
        $before = $allReviews.Count
        $allReviews = [System.Collections.Generic.List[object]]@(
            $allReviews | Where-Object {
                $c = $_.comments
                if (-not $c) { return $false }
                foreach ($kw in $CommentFilter) {
                    if ($c -imatch [regex]::Escape($kw)) { return $true }
                }
                return $false
            }
        )
        Write-Verbose "Filtered $before → $($allReviews.Count) reviews."
    }

    return $allReviews
}
