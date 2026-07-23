# Material Module — CHANGELOG (v23/v24-callback → v24-refactored)

**Date**: 2026-07-17

## Files Modified
| File | Change |
|------|--------|
| `ThermalResponseAnalysisSystem_v22.m` | Table header 6→15 cols, axis titles fixed, callback→v24 PROPERTY_AUDIT |
| (new) `src/material/compute_material_analysis_v24.m` | PROPERTY_AUDIT + TIV_RESPONSE_COMPARISON modes, T-dependent curves |
| (new) `src/material/plot_material_sci_v24.m` | 2 SCI figures: T-dependent properties + derived indicators |

## Fixes Applied
| # | Issue | Fix |
|---|-------|-----|
| 1 | Table 6 headers, 10 data cols | 15 headers, 15 data cols — aligned |
| 2 | Axis titles "k vs T" but showing diffusivity | Titles match actual plots |
| 3 | xlabel "温度 T (K)" on bar charts | Changed to "Material" |
| 4 | 304SS at 293K — outside 348-398K range | Marked EXTRAPOLATED_OUTSIDE_SOURCE_RANGE |
| 5 | Hardcoded emissivity=0.13, absorptivity=0.5, sin=0.866 | Read from params when available, documented as COMMON_COATING_ASSUMPTION |
| 6 | Be-Cu showing blank bar | Marked MISSING_DATA, grey bar |
| 7 | CFRP ranked with metals | Excluded from ranking, grey bar, labeled ESTIMATED |
| 8 | No T-dependent curves | 50-point T-grid with valid/extrapolated range distinction |
| 9 | No SCI export | 2 figures: properties + derived indicators, PNG/TIFF/PDF |
| 10 | No extrapolation warning | Dashed lines for extrapolated, solid for valid range |

## Material Status Summary
| Material | Status | Publication Ready |
|----------|--------|-------------------|
| 304SS (Wang 2022) | EXTRAPOLATED at 293K | No (outside source range) |
| SS (Li & Yan 2014) | Verified | Yes |
| Al-6061-T6 | PARTIALLY_VERIFIED (ASM Handbook) | Yes |
| CFRP axial* | ESTIMATED | No |
| Be-Cu | MISSING_DATA | No |
