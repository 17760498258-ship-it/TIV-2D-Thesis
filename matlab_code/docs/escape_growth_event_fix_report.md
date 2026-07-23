# Escape/Growth Module — Structure Field Mismatch Fix Report

**Date**: 2026-07-18
**Root Cause**: `sweep.flux_sweep = struct()` created empty struct → iteration 1 set fields → iteration 2+ must match exactly → any field difference crashes

---

## 1. Root Cause

| Item | Detail |
|------|--------|
| Failing line | `sweep.flux_sweep(i) = fs;` (old line 85) |
| Why | `sweep.flux_sweep = struct()` had NO pre-defined fields. First iteration populated via `fs`, but subsequent iterations with different `compute_escape_analysis_v24` return values could produce different field sets |
| Field mismatch source | Catch-block returns different fields than try-block if simulation fails; success/fail cases create different structs |
| First failure | Iteration 2 (500→1000 W/m²) if field set differs from iteration 1 |
| Same fix for damping | `sweep.damping_sweep = struct()` had identical issue (old line 101) |

## 2. Files Modified

| File | Change |
|------|--------|
| `src/escape/run_escape_parameter_sweep_v24.m` | Complete rewrite: template pre-allocation, `repmat`, `orderfields`, try/catch with fallback, critical value interpolation logic, recursion prevention |
| `ThermalResponseAnalysisSystem_v22.m` | No changes (already has `isfield` guards) |
| `tests/test_escape_sweep_structures_v24.m` | **New** — 8 unit tests |

## 3. Fix Details

### 3.1 Template pre-allocation
```matlab
flux_template = struct('flux',NaN,'gamma',NaN,'gamma_CI_low',NaN,...,'status','');
sweep.flux_sweep = repmat(flux_template, nF, 1);
```
All N elements start with identical 14-field structures.

### 3.2 Each iteration starts from template
```matlab
fs = flux_template;  % guaranteed same field set
fs.flux = qi;
% ... populate from res_i or leave NaN on failure
sweep.flux_sweep(i) = orderfields(fs, flux_template);
```

### 3.3 Recursion prevention
```matlab
case_opts = struct('run_sweeps', false, 'run_stability', false, ...);
res_i = compute_escape_analysis_v24(p_test, modal, case_opts);
```

### 3.4 Critical value interpolation
Uses linear interpolation between adjacent sign-crossing points only. Requires both points to have `status='success'` and finite gamma. Returns `'not_bracketed'` if no sign change.

## 4. Data Interface — Flux Sweep Fields

| Field | Type | Unit | Meaning | Default |
|-------|------|------|---------|---------|
| flux | double | W/m² | Heat flux value | NaN |
| unit | char | — | Unit string | 'W/m2' |
| gamma | double | s⁻¹ | Growth rate | NaN |
| gamma_CI_low | double | s⁻¹ | 95% CI lower | NaN |
| gamma_CI_high | double | s⁻¹ | 95% CI upper | NaN |
| gamma10_pct | double | % | 10-cycle % change | NaN |
| event_observed | logical | — | Event detected | false |
| t_event | double | s | Event time | NaN |
| t_end | double | s | Observation end | NaN |
| censored | logical | — | Right-censored | true |
| regime | char | — | Response regime | '' |
| is_stress_test | logical | — | q ≥ 2500 W/m² | false |
| warning | char | — | Warning/error text | '' |
| status | char | — | 'success'/'failed' | '' |

## 5. Data Interface — Damping Sweep Fields

| Field | Type | Unit | Meaning | Default |
|-------|------|------|---------|---------|
| zeta | double | — | Modal damping ratio | NaN |
| unit | char | — | Unit string | 'modal_damping_ratio' |
| gamma | double | s⁻¹ | Growth rate | NaN |
| gamma_CI_low | double | s⁻¹ | 95% CI lower | NaN |
| gamma_CI_high | double | s⁻¹ | 95% CI upper | NaN |
| gamma10_pct | double | % | 10-cycle % change | NaN |
| event_observed | logical | — | Event detected | false |
| t_event | double | s | Event time | NaN |
| t_end | double | s | Observation end | NaN |
| censored | logical | — | Right-censored | true |
| regime | char | — | Response regime | '' |
| status | char | — | 'success'/'failed' | '' |

## 6. Verification Results

| Test | Result |
|------|--------|
| Flux sweep field consistency | 3 points, 14 fields all identical — PASS |
| Damping sweep field consistency | 2 points, 12 fields all identical — PASS |
| Censored logical type | PASS |
| Failed case = NaN | PASS |
| Status field present | PASS |
| is_stress_test in flux | PASS |
| Censored count | PASS |
| No sweep recursion | PASS |
| **8/8 unit tests PASS** | |

4-module integration test: **4/4 PASS**

## 7. Unresolved

1. DAF_FEM not connected — all sweep records rely on RSS screening only
2. Short t_end (60s) may produce NaN gamma due to insufficient cycles
3. SIMULATION_FATAL errors from performThermalAnalysis_Enhanced for certain param combos are caught and reported as `status='failed'`
