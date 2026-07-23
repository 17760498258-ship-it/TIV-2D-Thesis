
$file = "D:\CC——matlab\TIV_manuscript_Code\matlab_code\ThermalResponseAnalysisSystem_v21_verified.m"
$lines = [System.Collections.ArrayList](Get-Content $file -Encoding UTF8)
$changes = 0
$report = @()

# Helper: replace in a specific line range
function Replace-InLines {
    param($startLine, $endLine, $oldPattern, $newText, $desc)
    $script:changes++
    for ($i = $startLine; $i -le $endLine; $i++) {
        if ($script:lines[$i] -match $oldPattern) {
            $old = $script:lines[$i]
            $script:lines[$i] = $script:lines[$i] -replace $oldPattern, $newText
            $script:report += "Line $($i+1): $desc : $oldPattern -> $newText"
            return
        }
    }
    $script:report += "NOT FOUND in lines $($startLine+1)-$($endLine+1): $oldPattern"
}

# =========================================================
# ROUND 1: compute_theoretical_f1 -> solve_structural_modes
# =========================================================
Write-Output "=== Round 1: Frequency unification ==="

# We'll do 13 global replacements for compute_theoretical_f1 calls.
# Pattern: add cache variable after call, then use modal.frequencies(1)
# Strategy: simple string replace, then add modal = solve_structural_modes(params) before

# Actually, let me be more surgical. For each callback, I'll:
# 1. Add "modal = solve_structural_modes(params);" near the top
# 2. Replace "f1 = compute_theoretical_f1(params)" with "f1 = modal.frequencies(1);"

# Let me do line-by-line replacements for the most critical callbacks first.

# ===== boleyAnalysisCallback (lines ~3856-3951) =====
for ($i = 3855; $i -lt 3951; $i++) {
    if ($lines[$i] -match 'f1_val = compute_theoretical_f1\(params\)') {
        $lines[$i] = "`tmodal = solve_structural_modes(params);  % [v21] unified frequency"
        $lines.Insert($i+1, "`tf1_val = modal.frequencies(1);")
        $changes++
        $report += "boleyAnalysisCallback: unified frequency at line $($i+1)"
        break
    }
}

# ===== materialAnalysisCallback (lines ~3954-4065) =====
# This one computes f1 then uses it with compute_effective_boley_analytical
# Actually, let me check if it uses f1 directly
for ($i = 3953; $i -lt 4065; $i++) {
    if ($lines[$i] -match 'f1 = compute_theoretical_f1') {
        $lines[$i] = "`tmodal = solve_structural_modes(params);  % [v21] unified frequency"
        $lines.Insert($i+1, "`tf1 = modal.frequencies(1);")
        $changes++
        break
    }
}

# ===== orbitComparisonCallback (lines ~4066-4171) =====
for ($i = 4065; $i -lt 4171; $i++) {
    if ($lines[$i] -match 'f1 = compute_theoretical_f1\(params\)') {
        $lines[$i] = "`tmodal = solve_structural_modes(params);  % [v21] unified frequency"
        $lines.Insert($i+1, "`tf1 = modal.frequencies(1);")
        $changes++
        break
    }
}
# Also replace compute_effective_boley_analytical with evaluate_boley
for ($i = 4065; $i -lt 4171; $i++) {
    if ($lines[$i] -match 'eb = compute_effective_boley_analytical\(params_sc, f1\)') {
        $lines[$i] = $lines[$i] -replace 'eb = compute_effective_boley_analytical\(params_sc, f1\)', 'eb = evaluate_boley(params_sc, modal);  % [v21]'
        $changes++
        break
    }
}

# ===== gravityCorrectionCallback (lines ~4172-4279) =====
for ($i = 4171; $i -lt 4279; $i++) {
    if ($lines[$i] -match 'f1 = compute_theoretical_f1\(params\)') {
        $lines[$i] = "`tmodal = solve_structural_modes(params);  % [v21] unified frequency"
        $lines.Insert($i+1, "`tf1 = modal.frequencies(1);")
        $changes++
        break
    }
}
# Replace old gravity_correction_factor with v21
for ($i = 4171; $i -lt 4279; $i++) {
    if ($lines[$i] -match 'gcf = gravity_correction_factor\(params,') {
        $lines[$i] = $lines[$i] -replace 'gcf = gravity_correction_factor\(params, modes\{i\}\)', 'gcf = gravity_correction_factor_v21(params, modal);  % [v21]'
        $lines[$i] = $lines[$i] -replace "gravity_correction_factor\(params_tmp, mode_k\)", "gravity_correction_factor_v21(params_tmp, modal);  % [v21]"
        $changes++
    }
}
# Replace compute_effective_boley_analytical with evaluate_boley in gravity callback
for ($i = 4171; $i -lt 4279; $i++) {
    if ($lines[$i] -match 'compute_effective_boley_analytical') {
        $lines[$i] = $lines[$i] -replace 'eb_g = compute_effective_boley_analytical\(params_sc, f_ground\(i\)\)', 'eb_g = evaluate_boley(params_sc, modal);  % [v21]'
        $lines[$i] = $lines[$i] -replace 'eb_o = compute_effective_boley_analytical\(params_sc, f_orbit\(i\)\)', 'eb_o = evaluate_boley(params_sc, modal);  % [v21]'
        $changes++
    }
}

# ===== separationMetricsCallback (lines ~4280-4395) =====
for ($i = 4279; $i -lt 4395; $i++) {
    if ($lines[$i] -match 'f1 = compute_theoretical_f1\(params\)') {
        $lines[$i] = "`tmodal = solve_structural_modes(params);  % [v21] unified frequency"
        $lines.Insert($i+1, "`tf1 = modal.frequencies(1);")
        $changes++
        break
    }
}

# ===== sensitivityAnalysisCallback (lines ~4396-4525) =====
for ($i = 4395; $i -lt 4525; $i++) {
    if ($lines[$i] -match 'f1 = compute_theoretical_f1\(params\)') {
        $lines[$i] = "`tmodal = solve_structural_modes(params);  % [v21]"
        $lines.Insert($i+1, "`tf1 = modal.frequencies(1);")
        $changes++
        break
    }
}
# Replace old sensitivity
for ($i = 4395; $i -lt 4525; $i++) {
    if ($lines[$i] -match 'sens = compute_sensitivity_tornado\(params, f1\)') {
        $lines[$i] = $lines[$i] -replace 'sens = compute_sensitivity_tornado\(params, f1\)', 'sens = compute_sensitivity_v21(params, modal);  % [v21] OAT local'
        $changes++
        break
    }
}

# ===== compositeAnalysisCallback (lines ~4819-4924) =====
# Replace laminate_effective_props with laminate_CLT_v21
for ($i = 4818; $i -lt 4924; $i++) {
    if ($lines[$i] -match 'lam = laminate_effective_props') {
        $lines[$i] = $lines[$i] -replace 'laminate_effective_props', 'laminate_CLT_v21'
        $changes++
        $report += "compositeAnalysisCallback: laminate_effective_props -> laminate_CLT_v21"
        break
    }
}
# Add modal computation
$foundF1 = $false
for ($i = 4818; $i -lt 4924; $i++) {
    if ($lines[$i] -match 'f1_cant = compute_theoretical_f1' -and -not $foundF1) {
        $lines[$i] = "`tmodal = solve_structural_modes(params);  % [v21]"
        $lines.Insert($i+1, "`tf1_cant = modal.frequencies(1);")
        $foundF1 = $true
        $changes++
        break
    }
}

# ===== hubBeamAnalysisCallback (lines ~4925-5031) =====
for ($i = 4924; $i -lt 5031; $i++) {
    if ($lines[$i] -match 'f1_cant = compute_theoretical_f1\(params\)') {
        $lines[$i] = "`tmodal = solve_structural_modes(params);  % [v21]"
        $lines.Insert($i+1, "`tf1_cant = modal.frequencies(1);")
        $changes++
        break
    }
}
# Replace old hub_beam_frequency with v21
for ($i = 4924; $i -lt 5031; $i++) {
    if ($lines[$i] -match 'hb = compute_hub_beam_frequency\(ps, f1_cant\)') {
        $lines[$i] = $lines[$i] -replace 'hb = compute_hub_beam_frequency\(ps, f1_cant\)', 'hb = compute_hub_beam_frequency_v21(ps, modal);  % [v21]'
        $changes++
    }
}
# Replace compute_effective_boley_analytical in hub callback
for ($i = 4924; $i -lt 5031; $i++) {
    if ($lines[$i] -match 'eb = compute_effective_boley_analytical\(ps, hb\.f1_hub\)' -or
        $lines[$i] -match 'eb0 = compute_effective_boley_analytical\(params, f1_cant\)') {
        $lines[$i] = $lines[$i] -replace 'eb = compute_effective_boley_analytical\(ps, hb\.f1_hub\)', 'eb = evaluate_boley(ps, modal);  % [v21]'
        $lines[$i] = $lines[$i] -replace 'eb0 = compute_effective_boley_analytical\(params, f1_cant\)', 'eb0 = evaluate_boley(params, modal);  % [v21]'
        $changes++
    }
}

# Also update in the hub loop
for ($i = 4924; $i -lt 5031; $i++) {
    if ($lines[$i] -match 'eb = compute_effective_boley_analytical\(ps, hb\.f1_hub\)') {
        $lines[$i] = $lines[$i] -replace 'eb = compute_effective_boley_analytical\(ps, hb\.f1_hub\)', 'eb = evaluate_boley(ps, modal);  % [v21]'
        $changes++
    }
}

# ===== Update getAnalysisParameters to use unified cross-section =====
# Find the line with params.A = pi * params.d * params.thick
for ($i = 1396; $i -lt 1420; $i++) {
    if ($lines[$i] -match 'params\.A\s*=\s*pi\s*\*\s*params\.d\s*\*\s*params\.thick') {
        $lines[$i] = "params.A = pi/4 * (params.d^2 - (params.d - 2*params.thick)^2);  % [v21] exact annular"
        $changes++
        $report += "getAnalysisParameters: exact annular cross-section"
        break
    }
}

# ===== Update performanceAnalysisCallback =====
for ($i = 4525; $i -lt 4615; $i++) {
    if ($lines[$i] -match 'f1_test = compute_theoretical_f1') {
        # Just add modal computation before the timing loop
        $lines[$i] = "`tmodal_p = solve_structural_modes(ps);  % [v21]"
        $lines.Insert($i+1, "`tfor rep=1:10; f1_test = modal_p.frequencies(1); end")
        $changes++
        break
    }
}

# Save
[System.IO.File]::WriteAllLines($file, $lines, [System.Text.UTF8Encoding]::new($false))

Write-Output ""
Write-Output "=== Wiring complete ==="
Write-Output "Total changes: $changes"
Write-Output ""
$report | ForEach-Object { Write-Output $_ }
