# PROVISIONAL — P0 CLOSED, P1 REMAIN

**Date**: 2026-07-24 | **MATLAB**: R2024a | **Supersedes**: reports/14_FINAL_ACCEPTANCE.md

## P0 Closure Evidence

### 1. dx*dy Node Radiation REMOVED from Active Call Chain

| Check | Status | Evidence |
|-------|--------|----------|
| assemble_thermal_2d uses Q4? | RESOLVED | Uses `radiation_q4_nonlinear` → `assemble_surface_radiation_q4` |
| solve_transient_heat_2d uses Q4 Jacobian? | RESOLVED | Uses `radiation_jacobian_q4` → `assemble_surface_radiation_q4` |
| radiation_linear removed? | RESOLVED | Now errors with migration message |
| radiation_nonlinear_t4 removed? | RESOLVED | Replaced by Q4 version |
| A_node = dx*dy in active path? | RESOLVED | No remaining references in active call chain |

**Modified files**:
- `src/model_2D/thermal/assemble_thermal_2d.m` — removed 48 lines of per-node radiation, added Q4 wrapper
- `src/model_2D/thermal/solve_transient_heat_2d.m` — removed 16 lines of per-node Jacobian, added Q4 wrapper
- `src/model_2D/thermal/assemble_surface_radiation_q4.m` — added audit (integratedArea, expectedArea, relativeAreaError)
- `src/model_2D/run_tiv_2d_case.m` — added provenance fields

### 2. Radiation Area Conservation

| Test | Result | Threshold |
|------|--------|-----------|
| Surface area error | **7.43×10⁻¹⁶** | < 10⁻¹² ✅ |
| integratedArea | 0.500000 m² | expectedArea=0.500000 m² |

### 3. Mesh Convergence (10×5, 20×10, 40×20)

| Metric | 10×5 | 20×10 | 40×20 | Rel. Error |
|--------|------|-------|-------|------------|
| Tmax (K) | 292.8 | 292.8 | 292.8 | 0.00% |
| dT (K) | 0.0415 | 0.0415 | 0.0415 | 0.00% |
| Wmax (mm) | 0.1888 | 0.1884 | 0.1883 | 0.27% |
| f1 (Hz) | 1.750 | 1.747 | 1.746 | 0.23% |
| DAF | 0.997 | 0.997 | 0.997 | 0.00% |

**Verdict**: ✅ All metrics < 2% between 20×10 and 40×20

### 4. Time-Step Convergence (dt=0.05, 0.025, 0.0125 s)

| Metric | dt=0.05 | dt=0.025 | dt=0.0125 | Rel. Error |
|--------|---------|----------|-----------|------------|
| Tmax (K) | 292.8 | 292.8 | 292.8 | 8.6×10⁻¹² |
| dT (K) | 0.0415 | 0.0415 | 0.0415 | 6.3×10⁻⁶ |
| Wmax (mm) | 0.1889 | 0.1888 | 0.1888 | 5.9×10⁻⁴ |
| f1 (Hz) | 1.750 | 1.750 | 1.750 | 0.0 |
| DAF | 0.997 | 0.997 | 0.996 | 6.0×10⁻⁴ |
| E_res | 9.4e-8 | 6.1e-8 | 5.5e-8 | — |

**Verdict**: ✅ All response metrics < 0.06% between dt=0.05 and dt=0.0125

### 5. Active Call Chain

```
TIV_2D_GUI → buildP() → run_tiv_2d_case(p)
  → assemble_thermal_2d()           [Q4 conduction + capacity]
    → radiation_q4_nonlinear()       [P0 FIX]
      → assemble_surface_radiation_q4() [Q4 2×2 Gauss, top+bottom]
  → solve_transient_heat_2d()        [Crank-Nicolson + Newton]
    → radiation_jacobian_q4()        [P0 FIX]
      → assemble_surface_radiation_q4()
  → assemble_plate_system()          [Mindlin 5-DOF]
  → consistent_thermal_load_element() [GP interpolation, P0-3]
  → solve_plate_transient()          [Newmark + K\F(t) QS]
  → showAll_v6()                     [8 tabs]
```

## P1 Issues Still Open

| Issue | Status | Priority |
|-------|--------|----------|
| solarAbsorptivity=0.5 hardcoded in buildP/build_case_def_2d | UNRESOLVED | P1 |
| TSpace=4 hardcoded in buildP | UNRESOLVED | P2 |
| GUI automated tests not written | NOT_IMPLEMENTED | P2 |
| GUI manual visual inspection | NOT EXECUTED (no desktop MATLAB) | — |
| Default case screenshots | NOT EXECUTED (no desktop MATLAB) | — |
| Four-model comparison screenshots | NOT EXECUTED (no desktop MATLAB) | — |

## Final Verdict

| Criterion | Status |
|-----------|--------|
| P0 dx*dy radiation removed | ✅ RESOLVED |
| Q4 surface integral active | ✅ RESOLVED |
| Radiation area conservation | ✅ PASS (7.43e-16) |
| Mesh convergence data | ✅ Data collected |
| Time-step convergence data | ✅ Data collected |
| Pipeline verified | ✅ status=OK |
| P1 absorptivity hardcoded | ❌ UNRESOLVED |
| P2 Tspace hardcoded | ❌ UNRESOLVED |
| GUI manual inspection | ⚠️ NOT EXECUTED |

**CONCLUSION: PROVISIONAL — P0 CLOSED, P1 REMAIN**

The critical P0 radiation issue (dx*dy per-node causing artificial corner/edge temperature artifacts) is RESOLVED. The Q4 consistent surface radiation integral is active in both the residual and Jacobian paths.

P1 issues (hardcoded absorptivity=0.5, Tspace=4) remain and prevent full ACCEPTED status. These require GUI control additions, which need desktop MATLAB for visual verification.

## Evidence Files

| File | Content |
|------|---------|
| reports/15_P0_CLOSURE_PATH_AUDIT.txt | which -all for all key functions |
| reports/17_18_CONVERGENCE_RAW_DATA.csv | Mesh + time-step convergence data |
| reports/21_FINAL_ACCEPTANCE_AFTER_P0_CLOSURE.md | This report |
