# ============================================
# LOXER Engine Database Module
# loxer.engines.psm1
# ============================================

# Engine object constructor
function New-Engine {
    param(
        [string]$Name,
        [string]$Manufacturer,
        [string]$Cycle,
        [double]$Thrust,          # kN
        [double]$ChamberPressure, # MPa
        [int]$Turbopumps,         # count
        [string]$Fuel,
        [string]$Oxidizer
    )

    return [pscustomobject]@{
        Name            = $Name
        Manufacturer    = $Manufacturer
        Cycle           = $Cycle
        Thrust_kN       = $Thrust
        ChamberPressure = $ChamberPressure
        Turbopumps      = $Turbopumps
        Fuel            = $Fuel
        Oxidizer        = $Oxidizer
    }
}

# ============================================
# ENGINE REGISTRY
# ============================================

$Global:EngineRegistry = @{}

# RS-25 (SLS)
$Global:EngineRegistry["RS-25"] = New-Engine `
    -Name "RS-25" `
    -Manufacturer "Aerojet Rocketdyne" `
    -Cycle "Staged Combustion" `
    -Thrust 1860 `
    -ChamberPressure 20.7 `
    -Turbopumps 2 `
    -Fuel "LH2" `
    -Oxidizer "LOX"

# BE-4 (New Glenn, Vulcan)
$Global:EngineRegistry["BE-4"] = New-Engine `
    -Name "BE-4" `
    -Manufacturer "Blue Origin" `
    -Cycle "Ox-rich Staged Combustion" `
    -Thrust 2400 `
    -ChamberPressure 13.4 `
    -Turbopumps 2 `
    -Fuel "LNG" `
    -Oxidizer "LOX"

# Merlin 1D (Falcon 9 / Heavy)
$Global:EngineRegistry["Merlin 1D"] = New-Engine `
    -Name "Merlin 1D" `
    -Manufacturer "SpaceX" `
    -Cycle "Gas Generator" `
    -Thrust 845 `
    -ChamberPressure 9.7 `
    -Turbopumps 1 `
    -Fuel "RP-1" `
    -Oxidizer "LOX"

# Raptor 2 (Starship)
$Global:EngineRegistry["Raptor 2"] = New-Engine `
    -Name "Raptor 2" `
    -Manufacturer "SpaceX" `
    -Cycle "Full-flow Staged Combustion" `
    -Thrust 2300 `
    -ChamberPressure 30 `
    -Turbopumps 2 `
    -Fuel "LCH4" `
    -Oxidizer "LOX"

# Vulcain 2.1 (Ariane 6)
$Global:EngineRegistry["Vulcain 2.1"] = New-Engine `
    -Name "Vulcain 2.1" `
    -Manufacturer "Arianespace" `
    -Cycle "Gas Generator" `
    -Thrust 1350 `
    -ChamberPressure 11.7 `
    -Turbopumps 1 `
    -Fuel "LH2" `
    -Oxidizer "LOX"

# ============================================
# FUNCTIONS
# ============================================

function Get-EngineList {
    return $Global:EngineRegistry.Keys
}

function Get-Engine {
    param([string]$Name)

    if ($Global:EngineRegistry.ContainsKey($Name)) {
        return $Global:EngineRegistry[$Name]
    } else {
        Write-Host "Engine '$Name' not found in registry."
        return $null
    }
}

function Select-EngineInteractive {
    Write-Host ""
    Write-Host "Available Engines:"
    $i = 1
    $map = @{}

    foreach ($key in $Global:EngineRegistry.Keys) {
        Write-Host "  $i. $key"
        $map[$i] = $key
        $i++
    }

    $choice = Read-Host "Select engine by number"
    if ($map.ContainsKey([int]$choice)) {
        return $Global:EngineRegistry[$map[[int]$choice]]
    } else {
        Write-Host "Invalid selection."
        return $null
    }
}

# ============================================
# EXPORTS
# ============================================

Export-ModuleMember -Function `
    New-Engine, `
    Get-EngineList, `
    Get-Engine, `
    Select-EngineInteractive
