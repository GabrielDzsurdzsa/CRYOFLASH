# ============================================
# LOXER Report Generator Module
# loxer.report.psm1
# ============================================

# Auto-export flag (default: off)
$Global:LOXER_AutoExport = $false

function Set-AutoExport {
    param([bool]$Enabled)

    $Global:LOXER_AutoExport = $Enabled

    if ($Enabled) {
        Write-Host "Auto-export ENABLED. Reports will be saved automatically."
    } else {
        Write-Host "Auto-export DISABLED."
    }
}

# Ensure exports folder exists
function Ensure-ExportFolder {
    $folder = "$PSScriptRoot/../exports"
    if (-not (Test-Path $folder)) {
        New-Item -ItemType Directory -Path $folder | Out-Null
    }
    return $folder
}

# Filename convention:
# LOXER_Report_<Type>_<YYYYMMDD_HHMMSS>.txt
function Get-ReportFilename {
    param([string]$Type)

    $timestamp = (Get-Date).ToString("yyyyMMdd_HHmmss")
    return "CRYOFLASH_Report_${Type}_$timestamp.txt"
}

# Build the report text
function Build-ReportText {
    param(
        $Result,
        $Config
    )

    $sb = New-Object System.Text.StringBuilder

    $sb.AppendLine("===============================================") | Out-Null
    $sb.AppendLine(" CRYOFLASH SIMULATION REPORT") | Out-Null
    $sb.AppendLine("===============================================") | Out-Null
    $sb.AppendLine("") | Out-Null

    $sb.AppendLine("Timestamp: $($Result.Timestamp)") | Out-Null
    $sb.AppendLine("Simulation Type: $($Result.SimulationType)") | Out-Null
    $sb.AppendLine("") | Out-Null

    $sb.AppendLine("CONFIGURATION PROFILE:") | Out-Null
    foreach ($key in $Config.Keys) {
        $sb.AppendLine("  $key : $($Config[$key])") | Out-Null
    }
    $sb.AppendLine("") | Out-Null

    $sb.AppendLine("RESULTS:") | Out-Null
    $sb.AppendLine("  P_trap           : $([math]::Round($Result.P_trap,6))") | Out-Null
    $sb.AppendLine("  P_spike          : $([math]::Round($Result.P_spike,2)) Pa") | Out-Null
    $sb.AppendLine("  Hoop Stress      : $([math]::Round($Result.Sigma_hoop,2)) Pa") | Out-Null
    $sb.AppendLine("  Allowable Stress : $([math]::Round($Result.Sigma_allow,2)) Pa") | Out-Null
    $sb.AppendLine("  Spike Allowable  : $([math]::Round($Result.P_spike_allow,2)) Pa") | Out-Null
    $sb.AppendLine("") | Out-Null

    $sb.AppendLine("OUTCOME:") | Out-Null
    $sb.AppendLine("  $($Result.Message)") | Out-Null
    $sb.AppendLine("") | Out-Null

    $sb.AppendLine("===============================================") | Out-Null
    $sb.AppendLine(" END OF REPORT") | Out-Null
    $sb.AppendLine("===============================================") | Out-Null

    return $sb.ToString()
}

function Export-BatchSummary {
    param(
        [array]$Results,
        $Config,
        [string]$Type
    )

    if ($Results.Count -eq 0) {
        Write-Host "No batch results to summarize."
        return
    }

    $folder = Ensure-ExportFolder
    $timestamp = (Get-Date).ToString("yyyyMMdd_HHmmss")
    $filename = "CRYOFLASH_BatchSummary_${Type}_$timestamp.txt"
    $path = Join-Path $folder $filename

    # Compute averages
    $avgPtrap = ($Results | Measure-Object -Property P_trap -Average).Average
    $avgPspike = ($Results | Measure-Object -Property P_spike -Average).Average
    $avgHoop = ($Results | Measure-Object -Property Sigma_hoop -Average).Average
    $avgAllow = ($Results | Measure-Object -Property Sigma_allow -Average).Average
    $avgSpikeAllow = ($Results | Measure-Object -Property P_spike_allow -Average).Average

    $failCount = ($Results | Where-Object { $_.Failure }).Count
    $successCount = $Results.Count - $failCount
    $failRate = $failCount / $Results.Count
    $successRate = $successCount / $Results.Count

    # Build summary text
    $sb = New-Object System.Text.StringBuilder
    $sb.AppendLine("===============================================") | Out-Null
    $sb.AppendLine(" CRYOFLASH BATCH SUMMARY REPORT") | Out-Null
    $sb.AppendLine("===============================================") | Out-Null
    $sb.AppendLine("") | Out-Null

    $sb.AppendLine("Batch Type: $Type") | Out-Null
    $sb.AppendLine("Runs: $($Results.Count)") | Out-Null
    $sb.AppendLine("") | Out-Null

    $sb.AppendLine("AVERAGES:") | Out-Null
    $sb.AppendLine("  P_trap           : $([math]::Round($avgPtrap,6))") | Out-Null
    $sb.AppendLine("  P_spike          : $([math]::Round($avgPspike,2)) Pa") | Out-Null
    $sb.AppendLine("  Hoop Stress      : $([math]::Round($avgHoop,2)) Pa") | Out-Null
    $sb.AppendLine("  Allowable Stress : $([math]::Round($avgAllow,2)) Pa") | Out-Null
    $sb.AppendLine("  Spike Allowable  : $([math]::Round($avgSpikeAllow,2)) Pa") | Out-Null
    $sb.AppendLine("") | Out-Null

    $sb.AppendLine("FAILURE STATISTICS:") | Out-Null
    $sb.AppendLine("  Failures     : $failCount") | Out-Null
    $sb.AppendLine("  Successes    : $successCount") | Out-Null
    $sb.AppendLine("  Failure Rate : $([math]::Round($failRate * 100,2))%") | Out-Null
    $sb.AppendLine("  Success Rate : $([math]::Round($successRate * 100,2))%") | Out-Null
    $sb.AppendLine("") | Out-Null

    $sb.AppendLine("===============================================") | Out-Null
    $sb.AppendLine(" END OF SUMMARY") | Out-Null
    $sb.AppendLine("===============================================") | Out-Null

    $sb.ToString() | Out-File -FilePath $path -Encoding UTF8

    Write-Host "Batch summary exported to:"
    Write-Host "  $path"
}

# Export report to file
function Export-Report {
    param(
        $Result,
        $Config
    )

    if ($Result -eq $null) {
        Write-Host "No simulation result available to export."
        return
    }

    $folder = Ensure-ExportFolder
    $filename = Get-ReportFilename -Type $Result.SimulationType
    $path = Join-Path $folder $filename

    $text = Build-ReportText -Result $Result -Config $Config
    $text | Out-File -FilePath $path -Encoding UTF8

    Write-Host "Report exported to:"
    Write-Host "  $path"
}

# Auto-export hook
function AutoExport-IfEnabled {
    param(
        $Result,
        $Config
    )

    if ($Global:LOXER_AutoExport) {
        Export-Report -Result $Result -Config $Config
    }
}

# ============================================
# EXPORTS
# ============================================
Export-ModuleMember -Function `
    Set-AutoExport, `
    Export-Report, `
    AutoExport-IfEnabled, `
    Export-BatchSummary
