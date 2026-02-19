function Invoke-BirdEyeApi {
<#
.SYNOPSIS
    Core HTTP helper for all BirdEye API calls. Not exported.

.PARAMETER Endpoint
    Path and query string after the base URL (e.g. "/v1/review/businessId/123?api_key=...").

.PARAMETER Method
    HTTP method. Default is GET.

.PARAMETER Body
    Hashtable body serialized to JSON for POST requests.
#>
    [CmdletBinding()]
    param(
        [Parameter(Mandatory = $true)]
        [string]$Endpoint,

        [Parameter(Mandatory = $false)]
        [ValidateSet('GET', 'POST', 'PUT', 'DELETE')]
        [string]$Method = 'GET',

        [Parameter(Mandatory = $false)]
        [hashtable]$Body
    )

    $baseUrl = 'https://api.birdeye.com/resources'
    $headers = @{
        'Content-Type' = 'application/json'
        'Accept'       = 'application/json'
    }

    $params = @{
        Uri     = "$baseUrl$Endpoint"
        Method  = $Method
        Headers = $headers
    }

    if ($Body -and $Method -ne 'GET') {
        $params.Body = $Body | ConvertTo-Json -Depth 10
    }

    Write-Verbose "[$Method] $($params.Uri)"

    try {
        return Invoke-RestMethod @params
    }
    catch {
        $statusCode = $_.Exception.Response.StatusCode.value__
        $detail     = if ($_.ErrorDetails.Message) { $_.ErrorDetails.Message } else { $_.Exception.Message }
        throw "BirdEye API error ($statusCode) on $Method $($params.Uri): $detail"
    }
}
