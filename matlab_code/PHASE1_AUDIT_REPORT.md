# Phase 1 Audit Report — v21 Project Scan

**Date**: 2026-07-12
**Project**: `D:\CC——matlab\TIV_manuscript_Code\matlab_code`
**Backup**: `backup_before_v21_verified/` (76 files)

---

## 1. File Inventory

| Metric | Count |
|--------|-------|
| Total .m files in code dir | 77 |
| Backup files created | 76 |
| Subdirectories (with potential conflicts) | 10 |
| v20-era files still present | 7 |
| v21-era files | 17 |
| Test files | 15+ |

## 2. Critical Issues (P0 — Must Fix Before Proceeding)

### P0-1: Filename vs Internal Function Name Mismatch
- **File**: `ThermalResponseAnalysisSystem_v21_verified.m`
- **Internal name**: `ThermalResponseAnalysisSystem_v20` (line 1)
- **Impact**: `which` returns correct path, but `help` and `doc` are misleading
- **Fix**: Change line 1 to `function ThermalResponseAnalysisSystem_v21_verified()`

### P0-2: Backup .m Files in Active MATLAB Path
- 10 files in `backup_v21_refactor_20260711_122402/` are `.m` files that `genpath` adds to the search path
- `which -all` shows 2 copies for: `ThermalResponseAnalysisSystem_v20`, `performThermalAnalysis_Enhanced`, `compute_effective_boley_analytical`, `gravity_correction_factor`, `compute_sensitivity_tornado`, `detect_escape_time`, `compute_hub_beam_frequency`, `compute_separation_metrics`, `compute_heat_flux_profile`, `laminate_effective_props`, `material_database`, `orbit_presets`, `compute_theoretical_f1`
- **Impact**: MATLAB may load the backup copy instead of the active one — silent version mismatch
- **Fix**: Rename all backup `.m` → `.m.bak` OR remove backup dirs from path via `rmpath`

### P0-3: 16+ Silent Empty Catch Blocks in Main Files
- `ThermalResponseAnalysisSystem_v21_verified.m`: lines 1592, 1605, 3061, 3100, 5367, 5789, 5953, 5977, 5985
- `performThermalAnalysis_Enhanced.m`: lines 150, 460
- **Impact**: Errors silently swallowed; users see stale/zero/NaN results without warning
- **Fix**: Replace with `catch ME; warning('%s',ME.message); end`

## 3. High Priority Issues (P1)

### P1-1: Orphan v21 Function
- `adapt_time_step_v21.m` — defined but NEVER called by any file
- **Fix**: Either wire into solver OR move to legacy

### P1-2: v21 Functions Only Used by Tests (Not GUI)
- `radiation_orbit_model_v21` — only called by test files
- `build_rayleigh_damping` — only called by test files
- `solve_thermal_transient_v21` — only called by test files
- **Impact**: GUI callbacks use old radiation/damping/thermal code

### P1-3: Delegate Chain Complexity
- `compute_theoretical_f1` → `solve_structural_modes` (delegate)
- `compute_effective_boley_analytical` → `evaluate_boley` (delegate)
- `gravity_correction_factor` → `gravity_correction_factor_v21` (delegate)
- Multiple wrapper layers add complexity; some wrappers have incomplete field mapping
- **Risk**: Field name mismatches between old and new output structs (e.g., `names` vs `param_names`)

## 4. Medium Priority (P2)

### P2-1: Version String Inconsistencies
- GUI title: "一维杆件结构热致响应分析系统 v20"
- statusText: "系统就绪 v20"
- Should be: "v21 verified" throughout

### P2-2: Both v20 and v21_verified in Active Path
- `ThermalResponseAnalysisSystem_v20.m` and `ThermalResponseAnalysisSystem_v21_verified.m` coexist
- Users may accidentally run v20

## 5. Function Call Chain Analysis

```
GUI (v21_verified.m)
 └─ callbacks → OLD wrappers → v21 functions
     ├─ compute_theoretical_f1 → solve_structural_modes ✅
     ├─ compute_effective_boley_analytical → evaluate_boley ✅
     ├─ gravity_correction_factor → gravity_correction_factor_v21 ✅
     ├─ compute_hub_beam_frequency → compute_hub_beam_frequency_v21 ✅
     ├─ laminate_effective_props → laminate_CLT_v21 ✅
     ├─ compute_sensitivity_tornado → compute_sensitivity_v21 ✅
     ├─ detect_escape_time → detect_escape_time_v21 ✅
     ├─ performThermalAnalysis_Enhanced → (no v21 replacement yet) ❌
     ├─ radiation (inline in callback) → (no delegation) ❌
     └─ damping (inline) → (no delegation) ❌
```

## 6. Proposed Phase 1 Fixes (Execution Order)

| # | Fix | File(s) | Priority |
|---|-----|---------|----------|
| 1 | Rename backup .m → .m.bak | `backup_v21_refactor_20260711_122402/*.m` | P0 |
| 2 | Fix internal function name | `v21_verified.m:1` | P0 |
| 3 | Fix version strings v20→v21 | `v21_verified.m` (title, statusText, comments) | P0 |
| 4 | Replace silent `catch; end` | `v21_verified.m` (8 sites), `performThermalAnalysis_Enhanced.m` (2 sites) | P0 |
| 5 | Create `legacy_v20/` and move v20-only files | Multiple | P1 |
| 6 | Create `run_TIV_v21_verified.m` entry point | New file | P1 |
| 7 | Remove backup dirs from `addpath(genpath(...))` | `v21_verified.m` startup | P1 |
