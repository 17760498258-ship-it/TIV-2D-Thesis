# Separation Module Audit (v23 → v24)

## A. Related Files & Versions

| File | Status |
|------|--------|
| `ThermalResponseAnalysisSystem_v22.m` | Active main program |
| `compute_separation_metrics.m` | 5-input wrapper → delegate to v21/v22 |
| `compute_separation_metrics_v21.m` | v21 implementation (backup) |
| `compute_separation_comparison_v23.m` | **Active v23** — calls `performThermalAnalysis_Enhanced` + computes metrics |
| `new_sep_cb_v23.txt` | v23 callback (installed in v22) |

## B. Path Conflicts

- `compute_separation_metrics.m` — 1 copy (OK)
- `compute_separation_metrics_v21.m` — exists in code dir (should be in legacy/)
- `compute_separation_comparison_v23.m` — 1 copy (OK)

## C. Current Call Chain

```
separationMetricsCallback (v23)
  → getAnalysisParameters()
  → compute_separation_comparison_v23(params)
       → performThermalAnalysis_Enhanced(ps) × 4
       → compute_separation_metrics (delegate)
  → Plot from result.cases{i}
```

## D. GUI Table Column Misalignment

**Current code** (v23 callback, line ~4180):
```
T{i,1}=c.name; T{i,2}=c.rise_def; T{i,3}=RMS_qs; T{i,4}=RMS_dyn;
T{i,5}=eta; T{i,6}=resp_class; T{i,7}=DAF_theory; T{i,8}=DAF_ext;
T{i,9}=P_dyn_comp; T{i,10}=C_dyn*100; T{i,11}=valid; T{i,12}=rec_error
```

**Actual data matching** (user's screenshot):
- Col 1: "Step" ✓
- Col 2: "step (0s)" — rise_def ✓
- Col 3: 177.7204 — **RMS_qs** (correctly mapped)
- Col 4: 19.1380 — **RMS_dyn** ✓
- Col 5: 0.1077 — **eta** ✓
- Col 6: "Mixed" — **resp_class** ✓
- Col 7: 1.0277 — **DAF_theory** (Boley)
- Col 8: 1.1174 — **DAF_ext** (FEM ratio)

**Verdict**: The v23 table mapping appears CORRECT. The 12-column mapping matches the data. The old column names in `sepResultTable` (defined in the GUI creation code) use "RMS_st(mm)" and "RMS_dyn(mm)" but the actual data matches the callback code.

## E. Figure (c) MS Decomposition Issue

The v23 callback uses `C_qs`, `C_dyn`, `C_cross` = strict MS decomposition with MS_total denominator. This should be correct. The "NaN" issue was from the old `energy_dynamic` field which is no longer used in v23.

## F. Statistical Windows

Current v23 code:
- Transient: `[t0, t0 + rise_t + 5*T1]` — varies by model!
- Steady: `[t_end - 5*T1, t_end]` — same length but not verified as steady

**Issue**: Transient window length varies by model (different rise_t). Step has rise_t=0, so gets ~5*T1; Exp has rise_t=4*tau_r, so gets ~4*tau_r+5*T1. NOT fair for comparison.

## G. eta Definition

Current: `eta = RMS_dyn / max(RMS_qs, 1e-15)` with `RMS = sqrt(mean(x.^2))`. This is eta_level using RMS0 definition. Correct per v23 spec.

## H. 0.1/0.5 Threshold Source

**NOT VERIFIED** against original literature. The Han 2022 paper is not available in uploaded literature for formula verification. Should mark as provisional.

## I. Files to Modify

1. `compute_separation_comparison_v23.m` — unify post-transition window, fix window naming
2. `ThermalResponseAnalysisSystem_v22.m` — update callback with window labels, provisional thresholds
3. NEW: `test_compute_separation_metrics_v24.m`

## J. Test Plan

1. Pure static → eta=0, P_dyn=0
2. Pure dynamic → eta=NaN, ratio_valid=false
3. Mixed known → verify RMS formulas
4. Cross term ± verification
5. MS closure < 1e-12
6. Reconstruction closure < 1e-12

## K. First Function to Modify

`compute_separation_comparison_v23.m` — add unified post-transition window (W_post) with same duration across all models, rename "steady" to "late".
