# Escape Module Comprehensive Audit — Pre-Refactor (v22/v23)

**Date**: 2026-07-16
**Auditor**: Claude Code (systematic review)
**Scope**: ThermalResponseAnalysisSystem_v22.m + compute_escape_analysis_v23.m + dependencies

---

## A. All Escape-Analysis-Related Files Found

| File | Role | Status |
|------|------|--------|
| `compute_escape_analysis_v23.m` | Main computation engine | Active (called by GUI) |
| `detect_escape_time.m` | Thin delegate → detect_escape_time_v21 | Active (called by verify scripts) |
| `detect_escape_time_v21.m` | Old std-envelope escape detector | Active (called by delegate) |
| `detect_escape_time.m.old` | Even older version | Inactive backup |
| `verify_escape_time_detailed.m` | Validation script | Active (standalone) |
| `test_escape_callback.m` | Test script | Active (standalone) |
| `fix_escape_table.m` | One-shot table fix script | Historical |
| `new_esc_cb_v23.txt` | Callback source code (v23) | Reference text |
| `analyze_thermal_response_stability_v22.m` | Multi-type stability classifier | Active (standalone) |
| `evaluate_stability_v22.m` | Envelope+frequency+axial force stability | Active (standalone) |
| `ThermalResponseAnalysisSystem_v22.m` (lines 4420–4484) | GUI callback | Active |
| `solve_structural_modes.m` | Modal analysis (dependency) | Active |
| `performThermalAnalysis_Enhanced.m` | FEM solver (dependency) | Active |
| `build_rayleigh_damping.m` | Damping builder (dependency) | Active |
| `evaluate_boley.m` | Boley number (dependency) | Active |

## B. MATLAB Path Conflicts

- **Primary working directory**: `D:\CC——matlab\TIV_manuscript_Code\matlab_code`
- `detect_escape_time.m` and `detect_escape_time_v21.m` coexist in the same directory — the delegate calls the v21 version.
- Backup directory `backup_v21_refactor_20260711_122402/` contains .bak copies — NOT on active path.
- `legacy_v20/` contains `ThermalResponseAnalysisSystem_v20.m` — would shadow v22 if legacy_v20 were ahead on path, but test_escape_callback.m adds only `matlab_code` recursively.
- **No active shadowing conflict** for current workflow, but backup directories pose risk if `genpath` is used.

## C. Formal Call Chain

```
GUI button "执行逃逸时间检测"
  → escapeTimeAnalysisCallback(~,~)          [v22 GUI, line 4420]
    → params = getAnalysisParameters()        [v22 GUI, line 1406]
    → modal = solve_structural_modes(params)  [modal analysis]
    → result = compute_escape_analysis_v23(params, modal)
      → performThermalAnalysis_Enhanced(ps)   [for base case]
      → performThermalAnalysis_Enhanced(p2)   [for each flux sweep]
      → performThermalAnalysis_Enhanced(p3)   [for each damping sweep]
    → Plot on ax_esc_disp, ax_esc_env, ax_esc_flux, ax_esc_damp
    → escResultTable.Data = result.table
    → statusText update with "Escape delay: DISABLED (beam)"
```

**Key finding**: compute_escape_analysis_v23 is the ONLY computation engine used by the GUI. detect_escape_time/detect_escape_time_v21 are NOT called by the GUI — they are used only by standalone verification scripts.

## D. cyc_A — True Definition

**compute_escape_analysis_v23.m line 41:**
```matlab
cyc_A(ic) = (max(u_dyn(idx))-min(u_dyn(idx)))/2;
```
**Definition**: Peak-to-valley half-amplitude within a window of width `ws_cyc = max(4, round(T1/dt))` samples.

**Issues**:
1. Windows are fixed-length blocks, NOT cycle boundaries determined by zero-crossings or peaks.
2. No Hilbert envelope cross-validation.
3. `ws_cyc` is coupled to time step, not structural period per se.
4. For non-integer samples/period, windows drift relative to true cycles.

## E. gamma — True Fitting Formula and Window

**compute_escape_analysis_v23.m lines 45–50:**
```matlab
t_fit_start = t0 + ps.heat_flux_rise_time + 3*T1;
fit_idx = cyc_t > t_fit_start;
p = polyfit(cyc_t(fit_idx), log(max(cyc_A(fit_idx),1e-20)), 1);
gamma = p(1);
```

**Issues**:
1. Ordinary least-squares polyfit — NOT robust regression.
2. No 95% confidence interval computed.
3. No R² reported.
4. No autocorrelation (Durbin-Watson) check.
5. `max(cyc_A, 1e-20)` floor is applied to ALL amplitudes — biases small-amplitude cycles.
6. `t_fit_start` uses `heat_flux_rise_time` but does NOT check if thermal moment/cross-section ΔT has actually stabilized.
7. Single fixed window — no window stability test.

## F. gamma10 — True Definition

**compute_escape_analysis_v23.m line 51:**
```matlab
gamma10 = 100*(exp(gamma*10*T1)-1);
```
**Formula is correct**: 10-period percentage amplitude change = 100·(e^(γ·10·T₁) − 1).

**Issue**: GUI displays as `gamma10=2.0%` without labeling it as "10-cycle amplitude change (%)", making it ambiguous.

## G. A_floor — True Role

**compute_escape_analysis_v23.m line 69:**
```matlab
A_min = max(1e-7*L, ps.dt*1e-6);  % amplitude floor (NOT escape threshold)
```

**Conflated usage**: Despite the comment saying "NOT escape threshold", `A_min` is used for:
1. Preventing log(0) in polyfit (`max(cyc_A, 1e-20)`) — line 49
2. Event detection threshold — line 74: `if cyc_A(ic) > A_min`

So `A_min` serves as BOTH log-floor AND event threshold — critical conflation.

## H. t_event — True Threshold

**compute_escape_analysis_v23.m lines 70–81:**
```matlab
A_min = max(1e-7*L, ps.dt*1e-6);
% Event detection: 5 consecutive cycles above A_min after t_fit_start
if gamma > 0.0005 && gamma10 > 2
    for ic = 1:n_cyc
        if cyc_A(ic) > A_min && cyc_t(ic) > t_fit_start
            exceed = exceed + 1;
            if exceed >= 5 && isnan(t_event)
                t_event = cyc_t(ic-exceed+1); censored = false;
            end
        else; exceed = 0; end
    end
end
```

**Critical issues**:
1. Threshold is `A_min` (structural scale floor ~10⁻⁷·L), NOT a user-defined engineering limit.
2. No Acrit, displacement limit, or stress/strain limit is used.
3. Detection requires gamma > 0.0005 AND gamma10 > 2% — this hard-coded gate suppresses detection for weak growth.
4. The threshold has no physical meaning as an engineering event criterion.

## I. Base Row "20.37" — True Meaning

The value **20.37** is `result.base.RMS_dyn_mm` — dynamic RMS displacement in mm.
From compute_escape_analysis_v23.m line 92:
```matlab
result.base.RMS_dyn_mm = RMS_dyn*1000;
```
It appears in table column 6, but the GUI ColumnName says 'A_noise' — MISMATCH.

## J. result.table — True Columns

**compute_escape_analysis_v23.m lines 145–161:**
Cell array (nF2+nD+1 × 7):
| Col | Content (Base row) | Content (Sweep rows) |
|-----|-------------------|----------------------|
| 1 | 'Base' | 'Flux=XXX' or 'Damp=X.XXX' |
| 2 | resp_type string | 'censored' or 'observed' |
| 3 | gamma (sprintf %.2e) | (empty) |
| 4 | gamma10 (sprintf %.1f%%) | (empty) |
| 5 | t_event or '>XXX' | t_event or '>XXX' |
| 6 | RMS_dyn_mm (sprintf %.2f) | (empty) |
| 7 | 'YES' or 'NO' | (empty) |

## K. GUI Table Misalignment — Root Cause

**GUI header** (ThermalResponseAnalysisSystem_v22.m line 1123):
```
{'工况', 't_esc(s)', 'A_noise', 'γ_dormant', 'γ_post', '休眠比', '严重程度'}
```
This is the **v21-era header** from the old `detect_escape_time_v21` output.

**Data sent** (line 4479): `escResultTable.Data = result.table;` — v23 cell array with completely different columns.

**Result**: Column 2 of header says "t_esc(s)" but displays resp_type string. Column 3 says "A_noise" but displays gamma. Complete column misalignment.

## L. "Escape delay: DISABLED (beam)" — Code Cause

**compute_escape_analysis_v23.m line 9:**
```matlab
result.model_supports_escape = false;  % beam model — nonlinear plate required
```

**GUI line 4482:**
```matlab
'Escape delay: DISABLED (beam)'
```

**Cause**: The v23 author correctly recognized that escape delay is a nonlinear plate phenomenon from ANCF thick plate literature and hardcoded `false`. The status bar announces this honestly.

**Problem**: Despite the honest status bar, the tab is STILL named "逃逸时间分析" (Escape Time Analysis) and the callback computes t_event, making the UI contradictory.

## M. True Thermal-Structural Feedback

**YES**, the model has thermal-structural coupling when `params.is_coupled = true`:
- Heat flux effective angle depends on structural tip rotation (Graham criterion)
- This creates a feedback loop: displacement → incident angle → thermal moment → displacement

**But** the coupling is:
1. **Linear/quasi-linear**: small-angle approximation for incident angle
2. **No geometric nonlinearity**: no large rotation, no follower forces
3. **No temperature-dependent material tangent stiffness** (unless material DB is used)
4. **No thermal stress stiffening** in the structural matrices

This is a **1-way weak coupling with angle feedback**, NOT full 2-way thermomechanical coupling.

## N. Can Current Model Reproduce Zhang Shuo ANCF Thick Plate Escape?

**NO.** The current model is:
1. **Euler-Bernoulli beam** (1D, planar bending only) — not ANCF thick plate
2. **Linear kinematics** — small strains, small rotations
3. **No shear deformation** — Euler-Bernoulli, not Timoshenko or thick plate
4. **No cross-section warping** — closed thin-walled assumption

Zhang Shuo's escape phenomenon requires:
- ANCF absolute nodal coordinate formulation (large rotation, nonlinear strain)
- Thick plate kinematics (shear deformation included)
- Geometric nonlinearity enabling sudden departure from quasi-static equilibrium branch
- Multiple mode interactions

**The v23 code already acknowledges this** (`model_supports_escape = false`), but the tab name and UI still misleadingly suggest escape analysis.

## O. Files to Modify

**New files to create (under src/escape/):**
1. `compute_escape_analysis_v24.m`
2. `extract_cycle_amplitude_v24.m`
3. `estimate_growth_rate_robust_v24.m`
4. `detect_change_point_v24.m`
5. `detect_engineering_event_v24.m`
6. `compute_linear_stability_v24.m`
7. `classify_amplitude_regime_v24.m`
8. `run_escape_parameter_sweep_v24.m`
9. `build_escape_result_table_v24.m`
10. `validate_escape_numerics_v24.m`

**Files to modify:**
1. `ThermalResponseAnalysisSystem_v22.m` — escape tab GUI (rename tab, fix axes, fix table, fix callback)
2. Productionize as `ThermalResponseAnalysisSystem_v24.m` or modify v22 in-place

**New test files:**
1. `tests/test_cycle_amplitude_v24.m`
2. `tests/test_growth_rate_v24.m`
3. `tests/test_change_point_v24.m`
4. `tests/test_engineering_event_v24.m`
5. `tests/test_censoring_v24.m`
6. `tests/test_escape_gui_mapping_v24.m`
7. `tests/test_escape_convergence_v24.m`
8. `tests/test_linear_stability_v24.m`

**New documentation files:**
1. `docs/escape_literature_to_code_matrix.md`
2. `docs/escape_path_conflict_report.txt`
3. `docs/escape_numerical_convergence_report.md`

## P. Validation Cases and Unit Test Plan

**20 Unit Tests:**
1. A=A₀, γ=0 → neutral
2. A=A₀·exp(−0.001t) → stable_decay
3. A=A₀·exp(0.001t) → known gamma recovery
4. Noise added → gamma within CI
5. Dormant+growth segments → change point detection
6. Exponential growth then saturation → limit_cycle
7. Never reach Acrit → right-censored
8. Reach Acrit → interpolated t_event
9. A_floor doesn't affect t_event
10. Acrit change → t_event changes per theory
11. Peak-valley vs Hilbert agreement
12. gamma10 = 100·(e^(γ·10·T₁)−1)
13. Table headers match data columns
14. No "weak_growth" in t_esc column
15. All-damping-censored → doesn't output "no damping effect"
16. Censored flux points not in event-time regression
17. dt convergence
18. Ne convergence
19. Eigenvalue σ sign matches time-domain γ
20. Constant flux, no feedback → no spurious positive growth

**3 Literature Validation Cases:**
- **Case A**: Stable TIV (Fan/Wang beam experiment) → stable/decaying/bounded, NOT escape
- **Case B**: Open beam flutter (Yuan & Xiang 2018, Jin 2022) → critical angle, critical flux, growth rate, flutter frequency
- **Case C**: ANCF plate escape → marked "Literature trend only — not reproduced by current beam model"
