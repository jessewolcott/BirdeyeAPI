# BirdEye.psm1 — Module entry point
# Dot-sources all Private then Public function files.

$script:BirdEyeModuleRoot = $PSScriptRoot

$private = Get-ChildItem -Path "$PSScriptRoot/Private/*.ps1" -ErrorAction SilentlyContinue
$public  = Get-ChildItem -Path "$PSScriptRoot/Public/*.ps1"  -ErrorAction SilentlyContinue

foreach ($file in @($private) + @($public)) {
    try   { . $file.FullName }
    catch { Write-Error "Failed to import $($file.FullName): $_" }
}

Export-ModuleMember -Function $public.BaseName
