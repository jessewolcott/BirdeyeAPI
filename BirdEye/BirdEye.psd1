@{
    ModuleVersion     = '1.0.0'
    GUID              = '3f5d8a12-9c47-4e6b-b3f1-2a7e8d0c4591'
    Author            = 'Royal Farms'
    CompanyName       = 'Royal Farms'
    Description       = 'PowerShell module for the BirdEye Reputation Management API.'
    PowerShellVersion = '5.1'
    RootModule        = 'BirdEye.psm1'

    FunctionsToExport = @(
        'Get-BirdEyeConfig'
        'Set-BirdEyeConfig'
        'Get-BirdEyeLocations'
        'Get-BirdEyeReviews'
        'Get-BirdEyeRatings'
        'Get-BirdEyeDashboard'
        'Get-BirdEyeKeywordInsights'
    )

    CmdletsToExport   = @()
    VariablesToExport = @()
    AliasesToExport   = @()

    PrivateData = @{
        PSData = @{
            Tags       = @('BirdEye', 'Reviews', 'Reputation', 'API', 'RoyalFarms')
            ProjectUri = ''
        }
    }
}
