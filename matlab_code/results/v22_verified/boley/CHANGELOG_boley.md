# Boley Module — CHANGELOG (v23 → v24)

**Date**: 2026-07-17

## Files Modified

| File | Change |
|------|--------|
| `ThermalResponseAnalysisSystem_v22.m` | Boley tab: table header (9→12 cols), callback v24, summary textarea, auto ylim, dense+marker curves |
| (new) `src/boley/compute_boley_scan_v24.m` | Dense scan (100pts) + markers (11pts) + alpha + critical tau_r + 12-col table |
| (new) `src/boley/plot_boley_sci_v24.m` | 4 SCI figures with region shading, auto-export PNG/TIFF/PDF |

## Fixes Applied

| # | Issue (v23) | Fix (v24) |
|---|------------|-----------|
| 1 | Table 9 headers, 8 data columns — complete mismatch | 12 headers, 12 data columns — aligned |
| 2 | B_FEM, DAF_FEM columns with no data | Columns retained but filled with NaN, Status=SCREENING_ONLY |
| 3 | DAF ylim hardcoded [0.995, 1.125] | Auto-scaled based on actual DAF range |
| 4 | Only 6 discrete marker points | 100-point dense curve + 11 marker points |
| 5 | No alpha = tau_r/tau_th dimension | alpha computed for both dense and marker arrays |
| 6 | No critical tau_r (B_eff=10) | Interpolated from dense scan via pchip |
| 7 | No SCI export | `plot_boley_sci_v24.m`: 4 figures, PNG 600dpi + TIFF 600dpi + PDF vector |
| 8 | Summary text written to dataTab (wrong) | Dedicated `boleySummaryText` textarea on Boley tab |
| 9 | No region shading | Dynamic/Transition/Quasi-static regions shaded |
| 10 | Hardcoded tau_r = [1,5,10,50,100,500] | Dense: logspace(0.5,1000,100); Marker: [1,5,10,12,13,15,20,30,50,100,500] |

## What Remains

| Item | Status |
|------|--------|
| FEM DAF extraction | NOT CONNECTED — `DAF_FEM = NaN`, `Error_DAF_pct = NaN` |
| FEM validation of tau_eff | NOT CONNECTED — RSS is engineering screening only |
| CSV export | Pending MATLAB run (`csvwrite` of result.table) |
| MAT export | Pending MATLAB run (`save` of result struct) |
| GUI screenshot | Pending MATLAB run |
| Full validation status | SCREENING_ONLY |
