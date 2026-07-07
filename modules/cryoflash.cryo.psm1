# ============================================
# LOXER Cryogenic Pump Module
# loxer.cryo.psm1
# ============================================

# Cryopump object constructor
function New-Cryopump {
    param(
        [string]$Name,
        [string]$Manufacturer,
        [string]$CompatibleFuel,
        [string]$CompatibleOxidizer,
        [double]$FlowRate,        # kg/s
        [double]$InletPressure,   # MPa
        [double]$OutletPressure,  # MPa
        [int]$TrappedVolumeSites  # N_tv contribution
    )

    return [pscustomobject]@{
        Name               = $Name
        Manufacturer       = $Manufacturer
        CompatibleFuel     = $CompatibleFuel
        CompatibleOxidizer = $CompatibleOxidizer
        FlowRate_kg_s      = $FlowRate
        InletPressure_MPa  = $InletPressure
        OutletPressure_MPa = $OutletPressure
        N_tv               = $TrappedVolumeSites
    }
}

# Cryopump layout constructor
function New-CryoLayout {
    param(
        [string]$Name,
        [string]$Description,
        [int]$PumpCount,
        [int]$ManifoldCount,
        [int]$DistributionNodes
    )

    return [pscustomobject]@{
        Name              = $Name
        Description       = $Description
        PumpCount         = $PumpCount
        ManifoldCount     = $ManifoldCount
        DistributionNodes = $DistributionNodes
    }
}

# ============================================
# CRYOPUMP REGISTRY
# ============================================

$Global:CryopumpRegistry = @{}

# LOX Turbopump (generic high-flow)
$Global:CryopumpRegistry["LOX HighFlow"] = New-Cryopump `
    -Name "LOX HighFlow Turbopump" `
    -Manufacturer "Generic" `
    -CompatibleFuel "None" `
    -CompatibleOxidizer "LOX" `
    -FlowRate 180 `
    -InletPressure 0.4 `
    -OutletPressure 13 `
    -TrappedVolumeSites 4

# LH2 Pump (SLS / Vulcain class)
$Global:CryopumpRegistry["LH2 Pump"] = New-Cryopump `
    -Name "LH2 Cryogenic Pump" `
    -Manufacturer "Aerojet / Arianespace" `
    -CompatibleFuel "LH2" `
    -CompatibleOxidizer "LOX" `
    -FlowRate 120 `
    -InletPressure 0.25 `
    -OutletPressure 18 `
    -TrappedVolumeSites 3

# Methalox Pump (BE-4 / Raptor class)
$Global:CryopumpRegistry["Methalox Pump"] = New-Cryopump `
    -Name "Methalox Cryopump" `
    -Manufacturer "Blue Origin / SpaceX" `
    -CompatibleFuel "LCH4" `
    -CompatibleOxidizer "LOX" `
    -FlowRate 200 `
    -InletPressure 0.5 `
    -OutletPressure 16 `
    -TrappedVolumeSites 5

# RP-1 Pump (Merlin class)
$Global:CryopumpRegistry["RP1 Pump"] = New-Cryopump `
    -Name "RP-1 Pump" `
    -Manufacturer "SpaceX" `
    -CompatibleFuel "RP-1" `
    -CompatibleOxidizer "LOX" `
    -FlowRate 250 `
    -InletPressure 0.6 `
    -OutletPressure 10 `
    -TrappedVolumeSites 2

# ============================================
# CRYOPUMP LAYOUT REGISTRY
# ============================================

$Global:CryoLayoutRegistry = @{}

$Global:CryoLayoutRegistry["Single Pump"] = New-CryoLayout `
    -Name "Single Pump" `
    -Description "One pump feeding one engine" `
    -PumpCount 1 `
    -ManifoldCount 0 `
    -DistributionNodes 1

$Global:CryoLayoutRegistry["Dual Parallel"] = New-CryoLayout `
    -Name "Dual Parallel" `
    -Description "Two pumps feeding a shared manifold" `
    -PumpCount 2 `
    -ManifoldCount 1 `
    -DistributionNodes 2

$Global:CryoLayoutRegistry["Distributed"] = New-CryoLayout `
    -Name "Distributed" `
    -Description "Multiple pumps feeding multiple nodes" `
    -PumpCount 4 `
    -ManifoldCount 2 `
    -DistributionNodes 4

$Global:CryoLayoutRegistry["Hex Manifold"] = New-CryoLayout `
    -Name "Hex Manifold" `
    -Description "Hexagonal manifold feeding cluster engines" `
    -PumpCount 6 `
    -ManifoldCount 1 `
    -DistributionNodes 6

# ============================================
# FUNCTIONS
# ============================================

function Get-CryopumpList {
    return $Global:CryopumpRegistry.Keys
}

function Get-Cryopump {
    param([string]$Name)

    if ($Global:CryopumpRegistry.ContainsKey($Name)) {
        return $Global:CryopumpRegistry[$Name]
    } else {
        Write-Host "Cryopump '$Name' not found."
        return $null
    }
}

function Select-CryopumpInteractive {
    Write-Host ""
    Write-Host "Available Cryopumps:"
    $i = 1
    $map = @{}

    foreach ($key in $Global:CryopumpRegistry.Keys) {
        Write-Host "  $i. $key"
        $map[$i] = $key
        $i++
    }

    $choice = Read-Host "Select cryopump by number"
    if ($map.ContainsKey([int]$choice)) {
        return $Global:CryopumpRegistry[$map[[int]$choice]]
    } else {
        Write-Host "Invalid selection."
        return $null
    }
}

function Get-CryoLayoutList {
    return $Global:CryoLayoutRegistry.Keys
}

function Get-CryoLayout {
    param([string]$Name)

    if ($Global:CryoLayoutRegistry.ContainsKey($Name)) {
        return $Global:CryoLayoutRegistry[$Name]
    } else {
        Write-Host "Cryo layout '$Name' not found."
        return $null
    }
}

function Select-CryoLayoutInteractive {
    Write-Host ""
    Write-Host "Available Cryopump Layouts:"
    $i = 1
    $map = @{}

    foreach ($key in $Global:CryoLayoutRegistry.Keys) {
        Write-Host "  $i. $key"
        $map[$i] = $key
        $i++
    }

    $choice = Read-Host "Select layout by number"
    if ($map.ContainsKey([int]$choice)) {
        return $Global:CryoLayoutRegistry[$map[[int]$choice]]
    } else {
        Write-Host "Invalid selection."
        return $null
    }
}

# ============================================
# EXPORTS
# ============================================

Export-ModuleMember -Function `
    New-Cryopump, `
    New-CryoLayout, `
    Get-CryopumpList, `
    Get-Cryopump, `
    Select-CryopumpInteractive, `
    Get-CryoLayoutList, `
    Get-CryoLayout, `
    Select-CryoLayoutInteractive
