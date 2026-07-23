# Boley Module Audit — Pre-Fix (v22 GUI + compute_boley_scan_v23)

**Date**: 2026-07-17

## 1. Callback
`boleyAnalysisCallback` (line 3864 of v22 GUI)

## 2. Variables Used
| Variable | Source | Type |
|----------|--------|------|
| `tau_r_list` | Hardcoded: [1,5,10,50,100,500] | 1×6 double |
| `result.B_classical` | `omega1 * tau_th_classical` | scalar |
| `result.B_RSS` | `omega1 * tau_RSS` per tau_r | 1×6 |
| `result.DAF_classical` | `1+1/sqrt(1+B_classical^2)` | scalar |
| `result.DAF_RSS` | `1+1/sqrt(1+B_RSS^2)` per tau_r | 1×6 |
| `result.tau_classical` | from `evaluate_boley` | scalar |
| `result.tau_RSS` | `hypot(tau_th, tau_r)` | 1×6 |

## 3. GUI Table Headers (line 877)
`{'tau_r(s)', 'B_Classical', 'B_RSS', 'B_FEM', 'DAF_RSS', 'DAF_FEM', 'Error_B%', 'Region', 'tau(s)'}` — **9 columns**

## 4. Actual Table Data (compute_boley_scan_v23 lines 48-57)
Column order: `{tau_r, tau_th, tau_RSS, B_classical, B_RSS, DAF_classical, DAF_RSS, region}` — **8 columns**

## 5. Column Mismatch Detail
| GUI Header (col) | Actual Data (col) | Mismatch |
|------------------|-------------------|----------|
| 1: tau_r(s) | 1: tau_r | ✅ OK |
| 2: B_Classical | 2: tau_th | ❌ **tau_th shown as B** |
| 3: B_RSS | 3: tau_RSS | ❌ **tau_RSS shown as B_RSS** |
| 4: B_FEM | 4: B_classical | ❌ **B_classical shown as B_FEM** |
| 5: DAF_RSS | 5: B_RSS | ❌ **B_RSS shown as DAF** |
| 6: DAF_FEM | 6: DAF_classical | ❌ **DAF_classical shown as DAF_FEM** |
| 7: Error_B% | 7: DAF_RSS | ❌ **DAF shown as error** |
| 8: Region | 8: region | ✅ OK |
| 9: tau(s) | — | ❌ **NO data** |

## 6. Figure (a) Variables
- `repmat(result.B_classical)` → B_classical (scalar, as horizontal line)
- `result.B_RSS` → B_RSS (1×6, red markers)  
- `yline(1)` and `yline(10)` → reference lines

## 7. Figure (b) Variables
- `repmat(result.DAF_classical)` → DAF_classical
- `result.DAF_RSS` → DAF_RSS
- **ylim = [0.995, 1.125] — HARDCODED, hides DAF range for small tau_r**

## 8. Figure (c) Variables
- `repmat(result.tau_classical)` → tau_th
- `result.tau_RSS` → tau_RSS
- `tau_r` → identity line

## 9. B_FEM / DAF_FEM Present But Not Computed
`result.B_FEM = nan(1,n)` and `result.DAF_FEM = nan(1,n)` — always NaN, but header columns exist.

## 10. Unit Consistency: omega1 vs f1
`evaluate_boley.m` line 181: `B_classical = omega1 * tau_th_calibrated` — uses **omega1 [rad/s]** ✅
`compute_boley_scan_v23` line 20: `B_RSS(i) = omega1 * tau_RSS(i)` — uses **omega1 [rad/s]** ✅
No ω/f mixing found in B computation itself.

## 11. Hardcoded tau_r
Line 3869: `tau_r_list = [1, 5, 10, 50, 100, 500]` — only 6 discrete values.

## 12. Figure vs Table Inconsistency
Figure (b) shows DAF_RSS markers. Figure (a) shows B_RSS markers. Table shows B_classical in column 4 as "B_FEM". Multiple inconsistencies.

## 13. Missing Summary Text Area
Line 3918 writes to `boleyAnalysisText.Value` — this is the textarea in **dataTab** (Tab 15), NOT in boleyTab. The Boley tab has no visible summary text area.

## 14. No SCI Export
No PNG/TIFF/PDF export functions. No CSV export. No MAT export.

## 15. No alpha Dimension
tau_r/tau_th ratio not computed anywhere.
