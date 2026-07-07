# ============================================
# LOXER Rocket Database Module
# loxer.rockets.psm1
# ============================================

# Rocket object constructor
function New-Rocket {
    param(
        [string]$Name,
        [string]$Manufacturer,
        [string]$StageConfig,
        [int]$EngineCount,
        [string]$EngineModel,
        [string]$ClusterShape,
        [double]$Radius,        # m
        [double]$WallThickness  # m
    )

    return [pscustomobject]@{
        Name          = $Name
        Manufacturer  = $Manufacturer
        StageConfig   = $StageConfig
        EngineCount   = $EngineCount
        EngineModel   = $EngineModel
        ClusterShape  = $ClusterShape
        Radius        = $Radius
        WallThickness = $WallThickness
    }
}

# ============================================
# ROCKET REGISTRY
# ============================================

$Global:RocketRegistry = @{}

# SLS Block 1
$Global:RocketRegistry["SLS"] = New-Rocket `
    -Name "Space Launch System Block 1" `
    -Manufacturer "NASA / Boeing" `
    -StageConfig "Core + ICPS" `
    -EngineCount 4 `
    -EngineModel "RS-25" `
    -ClusterShape "Rectangular" `
    -Radius 4.25 `
    -WallThickness 0.032

# New Glenn
$Global:RocketRegistry["New Glenn"] = New-Rocket `
    -Name "New Glenn" `
    -Manufacturer "Blue Origin" `
    -StageConfig "Booster + Second Stage" `
    -EngineCount 7 `
    -EngineModel "BE-4" `
    -ClusterShape "Hexagonal + Center" `
    -Radius 3.7 `
    -WallThickness 0.030

# Falcon Heavy
$Global:RocketRegistry["Falcon Heavy"] = New-Rocket `
    -Name "Falcon Heavy" `
    -Manufacturer "SpaceX" `
    -StageConfig "Triple-Core + Upper Stage" `
    -EngineCount 27 `
    -EngineModel "Merlin 1D" `
    -ClusterShape "Tri-core grid" `
    -Radius 1.83 `
    -WallThickness 0.025

# Starship Booster
$Global:RocketRegistry["Starship Booster"] = New-Rocket `
    -Name "Super Heavy Booster" `
    -Manufacturer "SpaceX" `
    -StageConfig "Booster" `
    -EngineCount 33 `
    -EngineModel "Raptor 2" `
    -ClusterShape "Ring + Center" `
    -Radius 4.5 `
    -WallThickness 0.040

# Vulcan Centaur
$Global:RocketRegistry["Vulcan"] = New-Rocket `
    -Name "Vulcan Centaur" `
    -Manufacturer "ULA" `
    -StageConfig "Booster + Centaur V" `
    -EngineCount 2 `
    -EngineModel "BE-4" `
    -ClusterShape "Twin" `
    -Radius 3.8 `
    -WallThickness 0.028

# Ariane 6
$Global:RocketRegistry["Ariane 6"] = New-Rocket `
    -Name "Ariane 6" `
    -Manufacturer "Arianespace" `
    -StageConfig "Core + Upper Stage" `
    -EngineCount 1 `
    -EngineModel "Vulcain 2.1" `
    -ClusterShape "Single" `
    -Radius 2.6 `
    -WallThickness 0.026

# ============================================
# FUNCTIONS
# ============================================

function Get-RocketList {
    return $Global:RocketRegistry.Keys
}

function Get-Rocket {
    param([string]$Name)

    if ($Global:RocketRegistry.ContainsKey($Name)) {
        return $Global:RocketRegistry[$Name]
    } else {
        Write-Host "Rocket '$Name' not found in registry."
        return $null
    }
}

function Select-RocketInteractive {
    Write-Host ""
    Write-Host "Available Rockets:"
    $i = 1
    $map = @{}

    foreach ($key in $Global:RocketRegistry.Keys) {
        Write-Host "  $i. $key"
        $map[$i] = $key
        $i++
    }

    $choice = Read-Host "Select rocket by number"
    if ($map.ContainsKey([int]$choice)) {
        return $Global:RocketRegistry[$map[[int]$choice]]
    } else {
        Write-Host "Invalid selection."
        return $null
    }
}

# ============================================
# EXPORTS
# ============================================

Export-ModuleMember -Function `
    New-Rocket, `
    Get-RocketList, `
    Get-Rocket, `
    Select-RocketInteractive
