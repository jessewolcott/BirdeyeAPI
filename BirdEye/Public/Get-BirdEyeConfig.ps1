function Get-BirdEyeConfig {
<#
.SYNOPSIS
    Loads the BirdEye API configuration from a JSON file.

.DESCRIPTION
    Resolution order for the config file path:
      1. -Path parameter (explicit)
      2. BIRDEYE_CONFIG_PATH environment variable
      3. <module-root>/../config/birdeye.config.json  (default)

.PARAMETER Path
    Explicit path to a birdeye.config.json file.

.EXAMPLE
    $cfg = Get-BirdEyeConfig

.EXAMPLE
    $cfg = Get-BirdEyeConfig -Path "C:\secrets\birdeye.config.json"
#>
    [CmdletBinding()]
    param(
        [Parameter(Mandatory = $false)]
        [string]$Path
    )

    if (-not $Path) {
        if ($env:BIRDEYE_CONFIG_PATH) {
            $Path = $env:BIRDEYE_CONFIG_PATH
        }
        else {
            $Path = Join-Path $script:BirdEyeModuleRoot '../config/birdeye.config.json'
        }
    }

    $resolved = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($Path)

    if (-not (Test-Path $resolved)) {
        throw @"
BirdEye config file not found at: $resolved

Run Set-BirdEyeConfig to create one, set the BIRDEYE_CONFIG_PATH environment
variable, or pass -Path explicitly to each command.
"@
    }

    $config = Get-Content -Path $resolved -Raw | ConvertFrom-Json

    foreach ($required in @('ApiKey', 'BusinessId')) {
        if (-not $config.$required) {
            throw "BirdEye config is missing required field '$required' in: $resolved"
        }
    }

    return $config
}
