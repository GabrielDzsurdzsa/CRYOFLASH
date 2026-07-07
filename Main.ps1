# ============================================
# CRYOFLASH - Cryogenic Flash Probability Model
# Main.ps1 - Integrated Menu System
# ============================================

Set-ExecutionPolicy -ExecutionPolicy Bypass -Scope LocalMachine -Force

Import-Module "$PSScriptRoot/modules/cryoflash.physics.psm1"
Import-Module "$PSScriptRoot/modules/cryoflash.rockets.psm1"
Import-Module "$PSScriptRoot/modules/cryoflash.engines.psm1"
Import-Module "$PSScriptRoot/modules/cryoflash.cryo.psm1"
Import-Module "$PSScriptRoot/modules/cryoflash.fuels.psm1"
Import-Module "$PSScriptRoot/modules/cryoflash.simulations.psm1"
Import-Module "$PSScriptRoot/modules/cryoflash.visual.psm1"
Import-Module "$PSScriptRoot/modules/cryoflash.report.psm1"
Import-Module "$PSScriptRoot/modules/cryoflash.progress.psm1"

# Global configuration profile
$Config = [ordered]@{
    "Timestamp"              = (Get-Date)
    "N_tv"                   = "Not Set"
    "P_geom"                 = "Not Set"
    "P_fill"                 = "Not Set"
    "P_flash"                = "Not Set"
    "Rocket Body"            = "None Selected"
    "Engine Model"           = "None Selected"
    "Engine Cluster Shape"   = "None Selected"
    "Cryopump Model"         = "None Selected"
    "Cryopump Layout"        = "None Selected"
    "Fuel"                   = "None Selected"
    "Oxidizer"               = "None Selected"
    "Last Simulation"        = "None Run"
}

$Global:LastResult = $null
$Global:BatchResults = @()

function Update-Config($field, $value) {
    $Config[$field] = $value
    $Config["Timestamp"] = (Get-Date)
}

function Show-ConfigProfile {
    Write-Host ""
    Write-Host "==============================================="
    Write-Host " CURRENT CRYOFLASH CONFIGURATION PROFILE"
    Write-Host "==============================================="
    foreach ($key in $Config.Keys) {
        Write-Host ("{0,-22}: {1}" -f $key, $Config[$key])
    }
    Write-Host "==============================================="
    Write-Host ""
}

function Show-Menu {
    Clear-Host
    Write-Host ""
    Write-Host "==============================================================="
    Write-Host " CRYOFLASH - Cryogenic Flash Probability Model "
    Write-Host "==============================================================="
    Write-Host ""
    Show-ConfigProfile

    Write-Host "PHYSICS"
    Write-Host "  1. Set N_tv, P_geom, P_fill, P_flash averages"
    Write-Host ""
    Write-Host "ROCKET"
    Write-Host "  2. Select rocket body"
    Write-Host ""
    Write-Host "ENGINE"
    Write-Host "  3. Select engine model"
    Write-Host "  4. Select engine cluster shape"
    Write-Host ""
    Write-Host "CRYO"
    Write-Host "  5. Select cryopump model"
    Write-Host "  6. Select cryopump layout"
    Write-Host ""
    Write-Host "FUEL"
    Write-Host "  7. Select fuel"
    Write-Host "  8. Select oxidizer"
    Write-Host ""
    Write-Host "SINGLETON SIMULATIONS"
    Write-Host "  9. Run static fire test"
    Write-Host " 10. Run takeoff test"
    Write-Host ""
    Write-Host "BATCH SIMULATIONS"
    Write-Host " 11. Run static fire test # times"
    Write-Host " 12. Run takeoff test # times"
    Write-Host ""   
    Write-Host "DATA"
    Write-Host " 13. Export last simulation test data"
    Write-Host " 14. Visualize last simulation results"
    Write-Host " 15. Toggle Auto-export"
    Write-Host ""
    Write-Host "KNOWLEDGEBASE"
    Write-Host " 16. FAQ"
    Write-Host " 17. Model equations"
    Write-Host " 18. Component inspector"
    Write-Host ""
    Write-Host "  0. Exit CRYOFLASH"
    Write-Host ""
}

# ============================================
# MENU OPTION IMPLEMENTATIONS
# ============================================

function Set-PhysicsParams {
    $Config["N_tv"]   = Read-Host "Enter N_tv (trapped volume sites)"
    $Config["P_geom"] = Read-Host "Enter P_geom (geometric probability)"
    $Config["P_fill"] = Read-Host "Enter P_fill (fill instability probability)"
    $Config["P_flash"] = Read-Host "Enter P_flash (flash probability)"
}

function Select-RocketBody {
    $rocket = Select-RocketInteractive
    if ($rocket) {
        Update-Config "Rocket Body" $rocket.Name
        Update-Config "Engine Cluster Shape" $rocket.ClusterShape
        $Global:SelectedRocket = $rocket
    }
}

function Select-EngineModel {
    $engine = Select-EngineInteractive
    if ($engine) {
        Update-Config "Engine Model" $engine.Name
        Update-Config "Fuel" $engine.Fuel
        Update-Config "Oxidizer" $engine.Oxidizer
        $Global:SelectedEngine = $engine
    }
}

function Select-ClusterShape {
    Write-Host "Cluster shape is defined by rocket selection."
    Start-Sleep -Milliseconds 800
}

function Select-CryopumpModel {
    $pump = Select-CryopumpInteractive
    if ($pump) {
        Update-Config "Cryopump Model" $pump.Name
        $Global:SelectedCryopump = $pump
    }
}

function Select-CryopumpLayout {
    $layout = Select-CryoLayoutInteractive
    if ($layout) {
        Update-Config "Cryopump Layout" $layout.Name
        $Global:SelectedCryoLayout = $layout
    }
}

function Select-Fuel {
    $fuel = Select-FuelInteractive
    if ($fuel) {
        Update-Config "Fuel" $fuel.Name
        $Global:SelectedFuel = $fuel
    }
}

function Select-Oxidizer {
    $ox = Select-OxidizerInteractive
    if ($ox) {
        Update-Config "Oxidizer" $ox.Name
        $Global:SelectedOxidizer = $ox
    }
}

# ============================================
# SIMULATION CALLS
# ============================================

function Run-StaticFire {
    $Global:LastResult = Run-StaticFireSimulation `
        -rocket $Global:SelectedRocket `
        -engine $Global:SelectedEngine `
        -cryopump $Global:SelectedCryopump `
        -layout $Global:SelectedCryoLayout `
        -fuel $Global:SelectedFuel `
        -oxidizer $Global:SelectedOxidizer `
        -P_geom $Config["P_geom"] `
        -P_fill $Config["P_fill"] `
        -P_flash $Config["P_flash"] `
        -N_tv $Config["N_tv"] `
        -Delta_m 0.5 `
        -V_c 0.02 `
        -P_b 2e6 `
        -Sigma_allow 3e8

    Update-Config "Last Simulation" $LastResult.Message
    Write-Host $LastResult.Message

    AutoExport-IfEnabled -Result $Global:LastResult -Config $Config

    Write-Host ""
    Read-Host "Press ENTER to return to menu"    
}

function Run-StaticFireBatch {
    if (-not (Validate-CRYOFLASHConfig)) { return }

    $count = Read-Host "How many times do you want to run the static fire simulation?"

    if (-not ($count -as [int])) {
        Write-Host "Invalid number."
        Read-Host "Press ENTER to return to menu"
        return
    }

    $count = [int]$count

    Write-Host "Running $count static fire simulations..."
    Start-Sleep -Milliseconds 500

    for ($i = 1; $i -le $count; $i++) {

        $Global:LastResult = Run-StaticFireSimulation `
            -rocket $Global:SelectedRocket `
            -engine $Global:SelectedEngine `
            -cryopump $Global:SelectedCryopump `
            -layout $Global:SelectedCryoLayout `
            -fuel $Global:SelectedFuel `
            -oxidizer $Global:SelectedOxidizer `
            -P_geom $Config["P_geom"] `
            -P_fill $Config["P_fill"] `
            -P_flash $Config["P_flash"] `
            -N_tv $Config["N_tv"] `
            -Delta_m 0.5 `
            -V_c 0.02 `
            -P_b 2e6 `
            -Sigma_allow 3e8

        $Global:BatchResults += $Global:LastResult
        AutoExport-IfEnabled -Result $Global:LastResult -Config $Config
        Show-ProgressBar -Current $i -Total $count -Label "Static Fire Batch"
        Start-Sleep -Milliseconds 50
    }

    Export-BatchSummary -Results $Global:BatchResults -Config $Config -Type "StaticFire"

    Write-Host ""
    Write-Host "Batch complete. Last result stored."
    Read-Host "Press ENTER to return to menu"
}

function Run-TakeoffTest {
    $Global:LastResult = Run-TakeoffSimulation `
        -rocket $Global:SelectedRocket `
        -engine $Global:SelectedEngine `
        -cryopump $Global:SelectedCryopump `
        -layout $Global:SelectedCryoLayout `
        -fuel $Global:SelectedFuel `
        -oxidizer $Global:SelectedOxidizer `
        -P_geom $Config["P_geom"] `
        -P_fill $Config["P_fill"] `
        -P_flash $Config["P_flash"] `
        -N_tv $Config["N_tv"] `
        -Delta_m 0.5 `
        -V_c 0.02 `
        -P_b 2e6 `
        -Sigma_allow 3e8

    Update-Config "Last Simulation" $LastResult.Message
    Write-Host $LastResult.Message

    AutoExport-IfEnabled -Result $Global:LastResult -Config $Config

    Write-Host ""
    Read-Host "Press ENTER to return to menu"
}

function Run-TakeoffBatch {
    if (-not (Validate-CRYOFLASHConfig)) { return }

    $count = Read-Host "How many times do you want to run the takeoff simulation?"

    if (-not ($count -as [int])) {
        Write-Host "Invalid number."
        Read-Host "Press ENTER to return to menu"
        return
    }

    $count = [int]$count

    Write-Host "Running $count takeoff simulations..."
    Start-Sleep -Milliseconds 500

    for ($i = 1; $i -le $count; $i++) {

        $Global:LastResult = Run-TakeoffSimulation `
            -rocket $Global:SelectedRocket `
            -engine $Global:SelectedEngine `
            -cryopump $Global:SelectedCryopump `
            -layout $Global:SelectedCryoLayout `
            -fuel $Global:SelectedFuel `
            -oxidizer $Global:SelectedOxidizer `
            -P_geom $Config["P_geom"] `
            -P_fill $Config["P_fill"] `
            -P_flash $Config["P_flash"] `
            -N_tv $Config["N_tv"] `
            -Delta_m 0.5 `
            -V_c 0.02 `
            -P_b 2e6 `
            -Sigma_allow 3e8

        $Global:BatchResults += $Global:LastResult
        AutoExport-IfEnabled -Result $Global:LastResult -Config $Config

        Show-ProgressBar -Current $i -Total $count -Label "Takeoff Batch"
        Start-Sleep -Milliseconds 50
    }

    Export-BatchSummary -Results $Global:BatchResults -Config $Config -Type "Takeoff"

    Write-Host ""
    Write-Host "Batch complete. Last result stored."
    Read-Host "Press ENTER to return to menu"
}

function Export-Data {
    if ($Global:LastResult -eq $null) {
        Write-Host "No simulation data available."
    } else {
        Export-Report -Result $Global:LastResult -Config $Config
    }

    Write-Host ""
    Read-Host "Press ENTER to return to menu"  
}

function Toggle-AutoExport {
    $current = $Global:LOXER_AutoExport
    $new = -not $current
    Set-AutoExport -Enabled $new
    Write-Host ""
    Read-Host "Press ENTER to return to menu"      
}


function Visualize-Results {
    if ($Global:LastResult -eq $null) {
        Write-Host "No simulation results to visualize."
        return
    }

    Write-Host "P_trap: $($Global:LastResult.P_trap)"
    Write-Host "P_spike: $($Global:LastResult.P_spike)"
    Write-Host "Hoop Stress: $($Global:LastResult.Sigma_hoop)"
    Write-Host "Allowable Stress: $($Global:LastResult.Sigma_allow)"

    Visualize-Simulation -Result $Global:LastResult -ClusterShape $Config["Engine Cluster Shape"]

    Write-Host ""
    Read-Host "Press ENTER to return to menu"    

}

function Validate-CRYOFLASHConfig {
    $missing = @()

    if ($Config["N_tv"] -eq "Not Set") { $missing += "N_tv" }
    if ($Config["P_geom"] -eq "Not Set") { $missing += "P_geom" }
    if ($Config["P_fill"] -eq "Not Set") { $missing += "P_fill" }
    if ($Config["P_flash"] -eq "Not Set") { $missing += "P_flash" }

    if ($Config["Rocket Body"] -eq "None Selected") { $missing += "Rocket Body" }
    if ($Config["Engine Model"] -eq "None Selected") { $missing += "Engine Model" }
    if ($Config["Cryopump Model"] -eq "None Selected") { $missing += "Cryopump Model" }
    if ($Config["Cryopump Layout"] -eq "None Selected") { $missing += "Cryopump Layout" }
    if ($Config["Fuel"] -eq "None Selected") { $missing += "Fuel" }
    if ($Config["Oxidizer"] -eq "None Selected") { $missing += "Oxidizer" }

    if ($missing.Count -gt 0) {
        Write-Host ""
        Write-Host "Cannot run simulation. Missing configuration:"
        foreach ($m in $missing) {
            Write-Host "  - $m"
        }
        Write-Host ""
        Read-Host "Press ENTER to return to menu"
        return $false
    }

    return $true
}

# ============================================
# MAIN LOOP
# ============================================

do {
    Show-Menu
    $choice = Read-Host "Select an option"

    switch ($choice) {
        "1" { Set-PhysicsParams }
        "2" { Select-RocketBody }
        "3" { Select-EngineModel }
        "4" { Select-ClusterShape }
        "5" { Select-CryopumpModel }
        "6" { Select-CryopumpLayout }
        "7" { Select-Fuel }
        "8" { Select-Oxidizer }
        "9" { Run-StaticFire }
        "10" { Run-TakeoffTest }
        "11" { Run-StaticFireBatch }
        "12" { Run-TakeoffBatch }
        "13" { Export-Data }
        "14" { Visualize-Results }
        "15" { Toggle-AutoExport }
        "16" { Show-FAQ }
        "17" { Show-Equations }
        "18" { Component-Inspector }
        "0" { Write-Host "Exiting CRYOFLASH..."; break }
        default { Write-Host "Invalid selection." }
    }

    Start-Sleep -Milliseconds 600

} while ($true)

