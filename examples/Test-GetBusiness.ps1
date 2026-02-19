# Example: fetch raw business info from the BirdEye business endpoint.
# Credentials come from config/birdeye.config.json — no API key in this file.
#
# Note: the /v1/business/{id} endpoint is not wrapped in the module since it
# returns internal account data rather than review/reputation metrics. This
# script calls it directly using credentials from the config.

$VerbosePreference = 'Continue'
Import-Module (Join-Path $PSScriptRoot '../BirdEye/BirdEye.psd1') -Force

$config     = Get-BirdEyeConfig
$apiKey     = $config.ApiKey
$businessId = $config.BusinessId

Write-Verbose "Fetching business info for ID: $businessId"

$endpoint = "https://api.birdeye.com/resources/v1/business/${businessId}?api_key=$apiKey"

try {
    $response = Invoke-RestMethod -Uri $endpoint -Method GET -Headers @{
        'Content-Type' = 'application/json'
        'Accept'       = 'application/json'
    }

    Write-Verbose "SUCCESS"
    Write-Verbose "  Name            : $($response.name)"
    Write-Verbose "  ID              : $($response.id)"
    Write-Verbose "  Business Number : $($response.businessNumber)"

    return $response
}
catch {
    $statusCode = $_.Exception.Response.StatusCode.value__
    $detail     = if ($_.ErrorDetails) { $_.ErrorDetails.Message } else { $_.Exception.Message }
    Write-Error "Failed ($statusCode): $detail"

    if ($statusCode -eq 401) {
        Write-Warning "401 — Check that your ApiKey in birdeye.config.json is valid and has access to this BusinessId."
    }
    elseif ($statusCode -eq 404) {
        Write-Warning "404 — BusinessId '$businessId' not found. Verify the value in birdeye.config.json."
    }
}
