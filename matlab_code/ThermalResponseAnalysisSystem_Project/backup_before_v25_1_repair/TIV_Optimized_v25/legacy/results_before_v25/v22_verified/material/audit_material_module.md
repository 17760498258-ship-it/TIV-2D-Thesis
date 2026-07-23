# Material Module Audit — Pre-Fix (v24 callback + material_database_v24)

**Date**: 2026-07-17

## Issues Found

### 1. Table Column Mismatch (CRITICAL)
| GUI Header (6 cols) | Callback Data (10 cols) |
|---------------------|------------------------|
| 材料 | display_names |
| T(K) | mat_ids (source ID!) |
| E(GPa) | rho |
| k(W/mK) | E |
| α(10⁻⁶/K) | k |
| α/k | diffusivity |
| — | f1 |
| — | B_RSS |
| — | validation_status |
| — | warning |

### 2. Axis Title Mismatch
| Axis | GUI Title | Actual Plot |
|------|-----------|-------------|
| ax_mat_k | "k vs 温度" | Thermal diffusivity bars at T_ref |
| ax_mat_alpha | "α vs 温度" | CTE bars at T_ref |
| ax_mat_ratio | "α/k vs T" | Specific modulus bars at T_ref |

### 3. 304SS Extrapolation
Wang 2022 valid range: 348-398 K. T_ref=293 K is OUTSIDE. Must mark EXTRAPOLATED.

### 4. Hardcoded Optical Parameters
- emissivity = 0.13 (hardcoded)
- sin(theta) = 0.866 (hardcoded 60°)
- absorptivity = 0.5 (hardcoded)

### 5. Thermal Time: R² Formula Only
No eigenvalue-based thermal time from C_T, K_T matrices.

### 6. No FEM TIV Comparison
Only property screening. No thermal-structural time-domain runs.

### 7. No Temperature-Dependent Curves
Only single-point bars at T_ref=293K. No E(T), k(T), cp(T), alpha(T) continuous curves.
