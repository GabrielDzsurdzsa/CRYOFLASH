# ============================================
# LOXER Visualization Module
# loxer.visual.psm1
# ============================================

function Draw-Header {
    param([string]$Title)
    Write-Host ""
    Write-Host "==============================================="
    Write-Host " $Title"
    Write-Host "==============================================="
}

# ============================================
# ASCII ENGINE CLUSTER VISUALIZATION
# ============================================

function Show-ClusterASCII {
    param([string]$ClusterShape)

    Draw-Header "Engine Cluster Visualization"

    switch ($ClusterShape) {

        "Hexagonal + Center" {
            Write-Host "       OOO       "
            Write-Host "      O O O      "
            Write-Host "       OOO       "
        }

        "Ring + Center" {
            Write-Host "     O O O O     "
            Write-Host "    O   O   O    "
            Write-Host "     O O O O     "
        }

        "Rectangular" {
            Write-Host "   O O O O   "
            Write-Host "   O O O O   "
        }

        "Tri-core grid" {
            Write-Host "   OOO   OOO   OOO   "
        }

        "Twin" {
            Write-Host "   O     O   "
        }

        "Single" {
            Write-Host "       O       "
        }

        default {
            Write-Host "Cluster shape not recognized."
        }
    }

    Write-Host ""
}

# ============================================
# ASCII PROBABILITY HEATMAP
# ============================================

function Show-ProbabilityHeatmap {
    param([double]$P_trap)

    Draw-Header "LOX Pocket Probability Heatmap"

    $blocks = 20
    $filled = [math]::Floor($P_trap * $blocks)

    $bar = ("#" * $filled) + ("-" * ($blocks - $filled))

    Write-Host "P_trap: $([math]::Round($P_trap,4))"
    Write-Host "[$bar]"
    Write-Host ""
}

# ============================================
# ASCII PRESSURE SPIKE BAR
# ============================================

function Show-PressureSpike {
    param(
        [double]$P_spike,
        [double]$P_spike_allow
    )

    Draw-Header "Pressure Spike Visualization"

    $ratio = $P_spike / $P_spike_allow
    if ($ratio -gt 1) { $ratio = 1 }

    $blocks = 30
    $filled = [math]::Floor($ratio * $blocks)

    $bar = ("#" * $filled) + ("-" * ($blocks - $filled))

    Write-Host "P_spike: $([math]::Round($P_spike,2)) Pa"
    Write-Host "Allowable: $([math]::Round($P_spike_allow,2)) Pa"
    Write-Host "[$bar]"
    Write-Host ""
}

# ============================================
# FULL SIMULATION VISUALIZATION
# ============================================

function Visualize-Simulation {
    param($Result, $ClusterShape)

    if ($Result -eq $null) {
        Write-Host "No simulation results available."
        return
    }

    Draw-Header "LOXER Simulation Visualization"

    Show-ClusterASCII -ClusterShape $ClusterShape
    Show-ProbabilityHeatmap -P_trap $Result.P_trap
    Show-PressureSpike -P_spike $Result.P_spike -P_spike_allow $Result.P_spike_allow

    Write-Host "Result: $($Result.Message)"
    Write-Host ""
}

# ============================================
# EXPORTS
# ============================================

Export-ModuleMember -Function `
    Show-ClusterASCII, `
    Show-ProbabilityHeatmap, `
    Show-PressureSpike, `
    Visualize-Simulation
