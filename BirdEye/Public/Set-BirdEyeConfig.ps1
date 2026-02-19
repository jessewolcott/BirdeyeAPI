function Set-BirdEyeConfig {
<#
.SYNOPSIS
    Creates or updates the BirdEye API configuration file.

.DESCRIPTION
    Writes a birdeye.config.json to the default location
    (<module-root>/../config/birdeye.config.json) or a custom path.
    The config file is excluded by .gitignore — never commit it.

.PARAMETER ApiKey
    Your BirdEye API key.

.PARAMETER BusinessId
    Your parent BirdEye business ID (12-15 digit number).

.PARAMETER DefaultSources
    Default review sources to use when -Sources is not specified.
    Default: @('google')

.PARAMETER DefaultPageSize
    Default page size for paginated requests. Max 100. Default: 100.

.PARAMETER Path
    Where to write the config file. Defaults to the module's config folder.

.EXAMPLE
    Set-BirdEyeConfig -ApiKey "abc123" -BusinessId "175132079741026"

.EXAMPLE
    Set-BirdEyeConfig -ApiKey "abc123" -BusinessId "175132079741026" `
        -DefaultSources @("google","facebook") -DefaultPageSize 50
#>
    [CmdletBinding()]
    param(
        [Parameter(Mandatory = $true)]
        [string]$ApiKey,

        [Parameter(Mandatory = $true)]
        [string]$BusinessId,

        [Parameter(Mandatory = $false)]
        [string[]]$DefaultSources = @('google'),

        [Parameter(Mandatory = $false)]
        [ValidateRange(1, 100)]
        [int]$DefaultPageSize = 100,

        [Parameter(Mandatory = $false)]
        [string]$Path
    )

    if (-not $Path) {
        $Path = Join-Path $script:BirdEyeModuleRoot '../config/birdeye.config.json'
    }

    $dir = Split-Path $Path -Parent
    if (-not (Test-Path $dir)) {
        New-Item -ItemType Directory -Path $dir -Force | Out-Null
    }

    [PSCustomObject]@{
        ApiKey          = $ApiKey
        BusinessId      = $BusinessId
        DefaultSources  = $DefaultSources
        DefaultPageSize = $DefaultPageSize
    } | ConvertTo-Json -Depth 5 | Out-File -FilePath $Path -Encoding UTF8

    Write-Verbose "BirdEye config written to: $Path"
}
