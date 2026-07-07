# ============================================
# LOXER Fuel & Oxidizer Module
# loxer.fuels.psm1
# ============================================

# Fuel object constructor
function New-Fuel {
    param(
        [string]$Name,
        [double]$DensityLiquid,     # kg/m^3
        [double]$DensityGas,        # kg/m^3
        [double]$T_sat,             # K
        [double]$GasConstant,       # J/(kg·K)
        [double]$FlashMassFactor    # Δm sensitivity coefficient
    )

    return [pscustomobject]@{
        Name            = $Name
        rho_l           = $DensityLiquid
        rho_g           = $DensityGas
        T_sat           = $T_sat
        R               = $GasConstant
        FlashMassFactor = $FlashMassFactor
    }
}

# Oxidizer object constructor
function New-Oxidizer {
    param(
        [string]$Name,
        [double]$DensityLiquid,     # kg/m^3
        [double]$DensityGas,        # kg/m^3
        [double]$T_sat,             # K
        [double]$GasConstant,       # J/(kg·K)
        [double]$FlashMassFactor
    )

    return [pscustomobject]@{
        Name            = $Name
        rho_l           = $DensityLiquid
        rho_g           = $DensityGas
        T_sat           = $T_sat
        R               = $GasConstant
        FlashMassFactor = $FlashMassFactor
    }
}

# ============================================
# FUEL REGISTRY
# ============================================

$Global:FuelRegistry = @{}

# Liquid Hydrogen (LH2)
$Global:FuelRegistry["LH2"] = New-Fuel `
    -Name "LH2" `
    -DensityLiquid 70 `
    -DensityGas 0.089 `
    -T_sat 20 `
    -GasConstant 4124 `
    -FlashMassFactor 0.9

# RP-1 (Kerosene)
$Global:FuelRegistry["RP-1"] = New-Fuel `
    -Name "RP-1" `
    -DensityLiquid 810 `
    -DensityGas 0.8 `
    -T_sat 530 `
    -GasConstant 287 `
    -FlashMassFactor 0.4

# Liquid Methane (CH4)
$Global:FuelRegistry["LCH4"] = New-Fuel `
    -Name "LCH4" `
    -DensityLiquid 422 `
    -DensityGas 1.8 `
    -T_sat 111 `
    -GasConstant 518 `
    -FlashMassFactor 0.7

# Jet-A (Merlin alternate)
$Global:FuelRegistry["Jet-A"] = New-Fuel `
    -Name "Jet-A" `
    -DensityLiquid 804 `
    -DensityGas 0.8 `
    -T_sat 500 `
    -GasConstant 287 `
    -FlashMassFactor 0.35

# ============================================
# OXIDIZER REGISTRY
# ============================================

$Global:OxidizerRegistry = @{}

# Liquid Oxygen (LOX)
$Global:OxidizerRegistry["LOX"] = New-Oxidizer `
    -Name "LOX" `
    -DensityLiquid 1140 `
    -DensityGas 1.14 `
    -T_sat 90 `
    -GasConstant 259 `
    -FlashMassFactor 1.0

# Nitrogen Tetroxide (N2O4)
$Global:OxidizerRegistry["N2O4"] = New-Oxidizer `
    -Name "N2O4" `
    -DensityLiquid 1440 `
    -DensityGas 3.0 `
    -T_sat 294 `
    -GasConstant 188 `
    -FlashMassFactor 0.6

# High-Test Peroxide (HTP)
$Global:OxidizerRegistry["HTP"] = New-Oxidizer `
    -Name "HTP" `
    -DensityLiquid 1450 `
    -DensityGas 1.4 `
    -T_sat 420 `
    -GasConstant 360 `
    -FlashMassFactor 0.5

# ============================================
# FUNCTIONS
# ============================================

function Get-FuelList {
    return $Global:FuelRegistry.Keys
}

function Get-Fuel {
    param([string]$Name)

    if ($Global:FuelRegistry.ContainsKey($Name)) {
        return $Global:FuelRegistry[$Name]
    } else {
        Write-Host "Fuel '$Name' not found."
        return $null
    }
}

function Select-FuelInteractive {
    Write-Host ""
    Write-Host "Available Fuels:"
    $i = 1
    $map = @{}

    foreach ($key in $Global:FuelRegistry.Keys) {
        Write-Host "  $i. $key"
        $map[$i] = $key
        $i++
    }

    $choice = Read-Host "Select fuel by number"
    if ($map.ContainsKey([int]$choice)) {
        return $Global:FuelRegistry[$map[[int]$choice]]
    } else {
        Write-Host "Invalid selection."
        return $null
    }
}

function Get-OxidizerList {
    return $Global:OxidizerRegistry.Keys
}

function Get-Oxidizer {
    param([string]$Name)

    if ($Global:OxidizerRegistry.ContainsKey($Name)) {
        return $Global:OxidizerRegistry[$Name]
    } else {
        Write-Host "Oxidizer '$Name' not found."
        return $null
    }
}

function Select-OxidizerInteractive {
    Write-Host ""
    Write-Host "Available Oxidizers:"
    $i = 1
    $map = @{}

    foreach ($key in $Global:OxidizerRegistry.Keys) {
        Write-Host "  $i. $key"
        $map[$i] = $key
        $i++
    }

    $choice = Read-Host "Select oxidizer by number"
    if ($map.ContainsKey([int]$choice)) {
        return $Global:OxidizerRegistry[$map[[int]$choice]]
    } else {
        Write-Host "Invalid selection."
        return $null
    }
}

# ============================================
# EXPORTS
# ============================================

Export-ModuleMember -Function `
    New-Fuel, `
    New-Oxidizer, `
    Get-FuelList, `
    Get-Fuel, `
    Select-FuelInteractive, `
    Get-OxidizerList, `
    Get-Oxidizer, `
    Select-OxidizerInteractive
