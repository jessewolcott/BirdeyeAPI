# Example: verify API key and connectivity by exercising multiple module functions.
# Credentials come from config/birdeye.config.json — no API key in this file.

$VerbosePreference = 'Continue'
Import-Module (Join-Path $PSScriptRoot '../BirdEye/BirdEye.psd1') -Force

$results = [ordered]@{}

# --- Test 1: Dashboard ---
Write-Verbose "Test 1: Dashboard (Get-BirdEyeDashboard)..."
try {
    $dash = Get-BirdEyeDashboard
    $results['Dashboard'] = 'PASS'
    Write-Verbose "  PASS — Avg rating: $($dash.allTime.avgRating.rating)"
}
catch {
    $results['Dashboard'] = "FAIL: $_"
    Write-Verbose "  FAIL — $_"
}

# --- Test 2: Locations ---
Write-Verbose ""
Write-Verbose "Test 2: Locations (Get-BirdEyeLocations)..."
try {
    $locations = Get-BirdEyeLocations
    $results['Locations'] = 'PASS'
    Write-Verbose "  PASS — $($locations.Count) locations found"
}
catch {
    $results['Locations'] = "FAIL: $_"
    Write-Verbose "  FAIL — $_"
}

# --- Test 3: Reviews (last 7 days) ---
Write-Verbose ""
Write-Verbose "Test 3: Reviews (Get-BirdEyeReviews, last 7 days)..."
try {
    $reviews = Get-BirdEyeReviews -FromDate (Get-Date).AddDays(-7).ToString('MM/dd/yyyy')
    $results['Reviews'] = 'PASS'
    Write-Verbose "  PASS — $(@($reviews).Count) review(s) in last 7 days"
}
catch {
    $results['Reviews'] = "FAIL: $_"
    Write-Verbose "  FAIL — $_"
}

# --- Summary ---
Write-Verbose ""
Write-Verbose "==============================="
Write-Verbose "  Test Results"
Write-Verbose "==============================="
foreach ($test in $results.Keys) {
    Write-Verbose "  $($test.PadRight(12)) $($results[$test])"
}

return $results
