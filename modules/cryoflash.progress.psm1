# ============================================
# LOXER Progress Bar Module
# loxer.progress.psm1
# ============================================

function Show-ProgressBar {
    param(
        [int]$Current,
        [int]$Total,
        [string]$Label = "Progress"
    )

    if ($Total -le 0) { return }

    $percent = [math]::Floor(($Current / $Total) * 100)
    $barLength = 40
    $filled = [math]::Floor(($percent / 100) * $barLength)

    $bar = ("#" * $filled) + ("-" * ($barLength - $filled))

    Write-Host -NoNewline "`r$Label [$bar] $percent%"
}
Export-ModuleMember -Function Show-ProgressBar
