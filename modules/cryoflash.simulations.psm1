# ============================================
# LOXER Simulation Module
# loxer.simulations.psm1
# ============================================

# Import physics backend
Import-Module "$PSScriptRoot/loxer.physics.psm1"

# ============================================
# Simulation Result Object
# ============================================

function New-SimulationResult {
    param(
        [Parameter(Mandatory=$true)]
        [string]$Type,

        [Parameter(Mandatory=$true)]
        [double]$P_trap,

        [Parameter()]
        [double]$P_spike = 0.0,

        [Parameter()]
        [double]$Sigma_hoop = 0.0,

        [Parameter(Mandatory=$true)]
        [double]$Sigma_allow,

        [Parameter()]
        [double]$P_spike_allow = 0.0,

        [Parameter(Mandatory=$true)]
        [bool]$Failure,

        [Parameter(Mandatory=$true)]
        [string]$Message,

        [Parameter(Mandatory=$true)]
        [datetime]$Timestamp
    )

    # Create object
    $obj = [PSCustomObject]@{
        Type           = $Type
        P_trap         = [double]$P_trap
        P_spike        = [double]$P_spike
        Sigma_hoop     = [double]$Sigma_hoop
        Sigma_allow    = [double]$Sigma_allow
        P_spike_allow  = [double]$P_spike_allow
        Failure        = $Failure
        Message        = $Message
        Timestamp      = $Timestamp
    }

    return $obj
}


# ============================================
# Helper: Compute Spike + Hoop Stress
# ============================================

function Compute-SpikeAndStress {
    param(
        $fuel,
        $oxidizer,
        $rocket,
        $engine,
        $cryopump,
        $layout,
        [double]$Delta_m,
        [double]$V_c,
        [double]$P_b,
        [double]$Sigma_allow
    )

    # P_spike
    $P_spike = Get-PSpike `
        -P_b $P_b `
        -rho_l $oxidizer.rho_l `
        -rho_g $oxidizer.rho_g `
        -Delta_m $Delta_m `
        -V_c $V_c `
        -R $oxidizer.R `
        -T_sat $oxidizer.T_sat

    # Hoop stress
    $sigma_hoop = Get-HoopStress `
        -P_spike $P_spike `
        -r $rocket.Radius `
        -t $rocket.WallThickness

    # Allowable spike
    $P_spike_allow = Get-AllowablePSpike `
        -sigma_allow $Sigma_allow `
        -t $rocket.WallThickness `
        -r $rocket.Radius

    return @{
        P_spike        = $P_spike
        Sigma_hoop     = $sigma_hoop
        P_spike_allow  = $P_spike_allow
    }
}

# ============================================
# STATIC FIRE SIMULATION
# ============================================

function Run-StaticFireSimulation {
    param(
        $rocket,
        $engine,
        $cryopump,
        $layout,
        $fuel,
        $oxidizer,
        [double]$P_geom,
        [double]$P_fill,
        [double]$P_flash,
        [int]$N_tv,
        [double]$Delta_m,
        [double]$V_c,
        [double]$P_b,
        [double]$Sigma_allow
    )

    # P_trap
    $P_trap = Get-PTrap `
        -P_geom $P_geom `
        -P_fill $P_fill `
        -P_flash $P_flash `
        -N_eng $rocket.EngineCount `
        -N_pump $layout.PumpCount `
        -N_tv $N_tv

    $trapEvent = Invoke-Probability -p $P_trap

    if ($trapEvent) {
        # Spike + stress
        $calc = Compute-SpikeAndStress `
            -fuel $fuel `
            -oxidizer $oxidizer `
            -rocket $rocket `
            -engine $engine `
            -cryopump $cryopump `
            -layout $layout `
            -Delta_m $Delta_m `
            -V_c $V_c `
            -P_b $P_b `
            -Sigma_allow $Sigma_allow

        $failure = $calc["Sigma_hoop"] -ge $Sigma_allow
        $P_spike = $calc["P_spike"]
        $Sigma_hoop = $calc["Sigma_hoop"]
        $P_spike_allow = $calc["P_spike_allow"]
    } else {
        # no trapped volume → no spike → no stress → no failure
        $failure = $false
        $P_spike = [double]0
        $Sigma_hoop = [double]0
        $P_spike_allow = [double]0
    }    

    $msg = if ($failure) {
        "STATIC FIRE FAILURE: Overpressure event exceeded allowable hoop stress."
    } else {
        "STATIC FIRE SUCCESSFUL: No structural failure predicted."
    }

    return New-SimulationResult `
        -Type "Static Fire" `
        -P_trap $P_trap `
        -P_spike $P_spike `
        -Sigma_hoop $Sigma_hoop `
        -Sigma_allow $Sigma_allow `
        -P_spike_allow $P_spike_allow `
        -Failure $failure `
        -Message $msg `
        -Timestamp (Get-Date)
}

# ============================================
# TAKEOFF SIMULATION
# ============================================

function Run-TakeoffSimulation {
    param(
        $rocket,
        $engine,
        $cryopump,
        $layout,
        $fuel,
        $oxidizer,
        [double]$P_geom,
        [double]$P_fill,
        [double]$P_flash,
        [int]$N_tv,
        [double]$Delta_m,
        [double]$V_c,
        [double]$P_b,
        [double]$Sigma_allow
    )

    # Takeoff adds dynamic pressure + vibration + throttle ramp
    $P_geom_takeoff = $P_geom * 1.15
    $P_fill_takeoff = $P_fill * 1.10
    $P_flash_takeoff = $P_flash * 1.20

    $P_trap = Get-PTrap `
        -P_geom $P_geom_takeoff `
        -P_fill $P_fill_takeoff `
        -P_flash $P_flash_takeoff `
        -N_eng $rocket.EngineCount `
        -N_pump $layout.PumpCount `
        -N_tv $N_tv

    # Spike + stress
    $trapEvent = Invoke-Probability -p $P_trap

    if ($trapEvent) {
        $calc = Compute-SpikeAndStress `
            -fuel $fuel `
            -oxidizer $oxidizer `
            -rocket $rocket `
            -engine $engine `
            -cryopump $cryopump `
            -layout $layout `
            -Delta_m ($Delta_m * 1.25) `
            -V_c $V_c `
            -P_b ($P_b * 1.10) `
            -Sigma_allow $Sigma_allow

        $failure = $calc["Sigma_hoop"] -ge $Sigma_allow
        $P_spike = $calc["P_spike"]
        $Sigma_hoop = $calc["Sigma_hoop"]
        $P_spike_allow = $calc["P_spike_allow"]
    } else {
        # no trapped volume → no spike → no stress → no failure
        $failure = $false
        $P_spike = [double]0
        $Sigma_hoop = [double]0
        $P_spike_allow = [double]0
    }

    $msg = if ($failure) {
        "TAKEOFF FAILURE: Overpressure event exceeded allowable hoop stress."
    } else {
        "TAKEOFF SUCCESSFUL: No structural failure predicted."
    }

    return New-SimulationResult `
        -Type "Takeoff" `
        -P_trap $P_trap `
        -P_spike $P_spike `
        -Sigma_hoop $Sigma_hoop `
        -Sigma_allow $Sigma_allow `
        -P_spike_allow $P_spike_allow `
        -Failure $failure `
        -Message $msg `
        -Timestamp (Get-Date)
}

# ============================================
# EXPORTS
# ============================================

Export-ModuleMember -Function `
    Run-StaticFireSimulation, `
    Run-TakeoffSimulation
