# ================================
# LOXER Physics Backend Module
# loxer.physics.psm1
# ================================

# 1) P_trap ≈ 1 - [1 - (P_geom · P_fill · P_flash)]^(N_eng · N_pump · N_tv)
function Get-PTrap {
    param(
        [double]$P_geom,   # geometric probability of trapped volume
        [double]$P_fill,   # probability of unstable fill condition
        [double]$P_flash,  # probability of flash/phase change
        [int]$N_eng,       # number of engines
        [int]$N_pump,      # number of pumps per engine
        [int]$N_tv         # number of trapped-volume sites per pump
    )

    $pLocal = $P_geom * $P_fill * $P_flash
    $nTotal = $N_eng * $N_pump * $N_tv

    $P_trap = 1.0 - [math]::Pow((1.0 - $pLocal), $nTotal)
    return $P_trap
}

# 2) P_spike ≈ P_b + (ρ_l / ρ_g - 1) · (Δm / V_c) · R · T_sat
function Get-PSpike {
    param(
        [double]$P_b,      # base pressure (Pa)
        [double]$rho_l,    # liquid density (kg/m^3)
        [double]$rho_g,    # gas density (kg/m^3)
        [double]$Delta_m,  # flashed mass (kg)
        [double]$V_c,      # control volume (m^3)
        [double]$R,        # specific gas constant (J/(kg·K))
        [double]$T_sat     # saturation temperature (K)
    )

    $ratio = $rho_l / $rho_g - 1.0
    $term  = ($Delta_m / $V_c) * $R * $T_sat
    $P_spike = $P_b + $ratio * $term
    return $P_spike
}

# 3) σ_hoop ≈ (P_spike · r) / t
function Get-HoopStress {
    param(
        [double]$P_spike,  # spike pressure (Pa)
        [double]$r,        # radius (m)
        [double]$t         # wall thickness (m)
    )

    $sigma_hoop = ($P_spike * $r) / $t
    return $sigma_hoop
}

# 4) σ_hoop ≥ σ_allow   ⇒   P_spike ≥ (σ_allow · t) / r
function Get-AllowablePSpike {
    param(
        [double]$sigma_allow, # allowable hoop stress (Pa)
        [double]$t,           # wall thickness (m)
        [double]$r            # radius (m)
    )

    $P_spike_allow = ($sigma_allow * $t) / $r
    return $P_spike_allow
}

function Test-SpikeAgainstAllowable {
    param(
        [double]$P_spike,
        [double]$sigma_allow,
        [double]$t,
        [double]$r
    )

    $P_spike_allow = Get-AllowablePSpike -sigma_allow $sigma_allow -t $t -r $r
    $sigma_hoop    = Get-HoopStress -P_spike $P_spike -r $r -t $t

    [pscustomobject]@{
        P_spike_input      = $P_spike
        P_spike_allowable  = $P_spike_allow
        Sigma_hoop         = $sigma_hoop
        Sigma_allow        = $sigma_allow
        ExceedsAllowable   = ($sigma_hoop -ge $sigma_allow)
    }
}

function Invoke-Probability {
    param([double]$p)

    $r = Get-Random -Minimum 0 -Maximum 1
    return ($r -lt $p)
}
