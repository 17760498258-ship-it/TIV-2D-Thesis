# v25.1 Pre-Repair Audit

**Date**: 2026-07-18
**Project**: TIV_Optimized_v25 → v25.1 repair
**Status**: AUDIT COMPLETE

---

## 1. P0 Runtime Errors (Will Cause Immediate Crash)

### 1.1 `myIif` — UNDEFINED (12 call sites in active code)
- **File**: `ThermalResponseAnalysisSystem_v25.m`
- **Lines**: 2351, 2625, 2626, 2749, 2866, 3368, 3376, 3384, 3389, 3390, 3457
- **Issue**: `myIif` is never defined in the v25 codebase. MATLAB will throw "Unrecognized function or variable" at first call.
- **Root cause**: `myIif` is a pattern from legacy v22 code that was copied into v25 without bringing the definition.
- **Fix**: Replace each call site with proper `if/else` or `isfield`-safe access patterns.

### 1.2 `compute_theoretical_f1` — UNDEFINED (5 call sites)
- **File**: `ThermalResponseAnalysisSystem_v25.m`
- **Lines**: 1748, 2043, 2704, 3394, 3545
- **Issue**: Function never defined in v25 codebase.
- **Fix**: Replace all calls with unified modal solver:
  ```matlab
  modal = solve_structural_modes_v25(params);
  f1 = modal.frequencies(1);
  ```

### 1.3 `daf_f_spectral` — UNDEFINED (1 call site)
- **File**: `ThermalResponseAnalysisSystem_v25.m`, line 3697
- **Issue**: Function never defined in v25 codebase.
- **Fix**: Create `evaluate_daf_model_v25_1` with proper DAF evaluation.

### 1.4 `detect_escape_time` — ONLY IN LEGACY
- **Called from**: `performThermalAnalysis_Enhanced_v25.m`, line 1534
- **Legacy source**: `legacy/results_before_v25/escape_before_fix_detect_escape_time.m`
- **Fix**: Migrate reviewed version to `src/thermal/detect_escape_time_v25_1.m`

### 1.5 `compute_effective_boley_analytical` — ONLY IN LEGACY
- **Called from**: `performThermalAnalysis_Enhanced_v25.m`, line 1525
- **Legacy source**: `legacy/source_snapshots/compute_effective_boley_analytical_legacy_v21.m`
- **Fix**: Migrate reviewed version to `src/boley/compute_effective_boley_analytical_v25_1.m`

### 1.6 `parse_numeric_vector3` — DUPLICATE DEFINITION
- **Defined in**: 
  - `ThermalResponseAnalysisSystem_v25.m` line 5019 (local function)
  - `src/common/parse_numeric_vector3.m` (standalone function)
- **Issue**: The `src/common` version supports `sqrt()` expressions; the local version only supports pure numbers. The default sun direction `[1;0;sqrt(3)]` can only be parsed by the `src/common` version.
- **Fix**: Create unified `parse_numeric_vector3_v25_1` supporting pure numeric formats only; change default sun direction to `[0.5, 0, 0.866025403784]`.

### 1.7 Default Sun Direction Uses `sqrt(3)`
- **File**: `tiv_default_params_v25.m`, line 8
- **Issue**: `vsun=[1;0;sqrt(3)]` — requires expression parser
- **Fix**: Change to `vsun=[0.5; 0; 0.866025403784]` (unit vector, 60° incidence)

---

## 2. P1 Issues (Silent Failures / Wrong Results)

### 2.1 Empty Catch Blocks
- `compute_material_analysis_v25.m:126` — silent try/catch
- `export_sci_figure_v25.m:10` — empty catch
- `performThermalAnalysis_Enhanced_v25.m:343,455` — bare catch blocks
- `plot_material_sci_v25.m:62` — empty catch
- `ThermalResponseAnalysisSystem_v25.m:1626-1627` — empty catch in `updateSunAngleFromVector`
- `ThermalResponseAnalysisSystem_v25.m:3393-3395` — catch with inline fallback FEM

### 2.2 `stable_solve` — Silent Regularization
- **File**: `performThermalAnalysis_Enhanced_v25.m`, line 109
- **Issue**: Adds regularization when `rcond < 1e-14` without returning diagnostics
- **Fix**: Return `rcond_original`, `regularized` flag, `lambda` in diagnostics struct

### 2.3 Gravity Direction Sign Convention
- `tiv_default_params_v25.m:9`: `gravity_direction=[0;-1;0]`
- Hardcoded `abs(gravity_direction(2))` in some computations eliminates sign

### 2.4 Hardcoded Old Version Strings
- v22, v24, v22_verified references in output paths and comments
- Results directory should be `results\v25_1\`

### 2.5 Missing GUI Callbacks
- `clearCallback` — needs verification
- `dafAlphaScanCallback` — needs verification
- `fourModeCompareCallback` — needs verification
- `fourFreqCompareCallback` — needs verification
- `transientModeCompareCallback` — needs verification

---

## 3. Physics Core Issues

### 3.1 No Unified Parameter Validation
- Each module independently validates (or fails to validate) parameters
- Need: `validate_and_normalize_params_v25_1.m`

### 3.2 Material Properties Not Unified
- GUI and solver may use different temperature-dependent property lookups
- Need: `resolve_material_properties_v25_1.m`

### 3.3 Multiple DAF Definitions
- Boley, separation metrics, three-zone, sensitivity each compute DAF differently
- Need: `evaluate_daf_model_v25_1.m`

### 3.4 Displacement Decomposition Inconsistent
- Static/dynamic separation varies across modules
- Need: `decompose_displacement_v25_1.m`

---

## 4. Module-Specific Issues

### 4.1 Three-Zone FEM: Step model repeated for different zones
### 4.2 CFRP treated as isotropic in some paths
### 4.3 Orbit comparison uses uniform penumbra time
### 4.4 Hub-Beam fields accessed without `isfield` checks
### 4.5 Separation metrics may reuse same array across models

---

## 5. Files Modified in v25.1

| File | Change |
|------|--------|
| `ThermalResponseAnalysisSystem_v25.m` → `_v25_1.m` | myIif removal, f1 calls, version, callbacks |
| `tiv_default_params_v25.m` → `_v25_1.m` | Sun direction, gravity, version |
| `src/common/parse_numeric_vector3_v25_1.m` | NEW unified parser |
| `src/common/validate_and_normalize_params_v25_1.m` | NEW param validation |
| `src/boley/evaluate_daf_model_v25_1.m` | NEW unified DAF |
| `src/thermal/detect_escape_time_v25_1.m` | NEW migrated from legacy |
| `src/boley/compute_effective_boley_analytical_v25_1.m` | NEW migrated from legacy |
| `src/materials/resolve_material_properties_v25_1.m` | NEW unified material |
| `src/structural/decompose_displacement_v25_1.m` | NEW unified decomposition |
| `src/structural/build_gravity_correction_v25_1.m` | NEW unified gravity |
| `performThermalAnalysis_Enhanced_v25.m` → `_v25_1.m` | stable_solve diagnostics, legacy deps |
| All compute_*.m modules | Version/interface updates |
| `tests_v25/` → `tests_v25_1/` | New comprehensive tests |
