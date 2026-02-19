# Example: quick review summary sanity check via Get-BirdEyeReviews.
# Credentials come from config/birdeye.config.json — no API key in this file.

$VerbosePreference = 'Continue'
Import-Module (Join-Path $PSScriptRoot '../BirdEye/BirdEye.psd1') -Force

Write-Verbose "Fetching recent reviews (last 30 days)..."

try {
    $reviews = Get-BirdEyeReviews
    $arr     = @($reviews)

    Write-Verbose "SUCCESS — $($arr.Count) review(s) retrieved"

    if ($arr.Count -gt 0) {
        Write-Verbose ""
        Write-Verbose "Summary:"
        Write-Verbose "  Average Rating : $([math]::Round(($arr | Measure-Object -Property rating -Average).Average, 2))"
        Write-Verbose "  Positive (4-5★): $(($arr | Where-Object { $_.rating -ge 4 }).Count)"
        Write-Verbose "  Neutral  (3★)  : $(($arr | Where-Object { $_.rating -eq 3 }).Count)"
        Write-Verbose "  Negative (1-2★): $(($arr | Where-Object { $_.rating -le 2 }).Count)"
    }

    return $reviews
}
catch {
    Write-Error "Review summary failed: $_"
}
