# Example: verify API connectivity via the Dashboard endpoint.
# Credentials come from config/birdeye.config.json — no API key in this file.

$VerbosePreference = 'Continue'
Import-Module (Join-Path $PSScriptRoot '../BirdEye/BirdEye.psd1') -Force

Write-Verbose "Testing Dashboard endpoint..."

try {
    $response = Get-BirdEyeDashboard

    Write-Verbose "SUCCESS — Dashboard data retrieved."
    Write-Verbose ""
    Write-Verbose "--- All Time ---"
    Write-Verbose "  Avg Rating : $($response.allTime.avgRating.rating)"
    Write-Verbose "  Reviews    : $($response.allTime.reviewCount.count)"
    Write-Verbose "  Positive   : $($response.allTime.sentiments.positive)"
    Write-Verbose "  Neutral    : $($response.allTime.sentiments.neutral)"
    Write-Verbose "  Negative   : $($response.allTime.sentiments.negative)"
    Write-Verbose ""
    Write-Verbose "--- Last 30 Days ---"
    Write-Verbose "  Avg Rating : $($response.last30Days.avgRating.rating)"
    Write-Verbose "  Reviews    : $($response.last30Days.reviewCount.count)"

    return $response
}
catch {
    Write-Error "Dashboard test failed: $_"
}
