# GUI 2D CHANGELOG — v5.1 Refactor

**Date**: 2026-07-24
**MATLAB**: R2024a

## Phase 1: Derived Parameters Fix (HIGH PRIORITY)

| File | Problem | Fix | Verified |
|------|---------|-----|----------|
| `apps/TIV_2D_GUI.m` geoInf label | Hardcoded "A=2.00 m² | AR=2.0 | elem=50 | DOF=198" | Dynamic `updateDerivedDisplay()` | Area=0.50, DOF=330 |
| `apps/TIV_2D_GUI.m` matInf label | Hardcoded "D=52.4 N·m | G=26.3 GPa" | Dynamic computation from current inputs | D=91.6, G=3.08 |
| NEW: `src/utils/compute_derived_parameters_2d.m` | No central derived params function | Single source of truth for all derived quantities | 14 output fields |

## Phase 2: caseDef Unification + Explicit Parameters

| File | Problem | Fix | Verified |
|------|---------|-----|----------|
| `src/utils/build_case_def_2d.m` | Hardcoded absorptivity=0.5, radiationModel='NONLINEAR_T4', a0=0.1, a1=1e-5 | Explicit fields from GUI, SI conversion documented | Builds complete caseDef |
| `apps/TIV_2D_GUI.m` buildP() | Missing T_ref, T_space, surface, damping, gravity fields | Added all explicit fields to params struct | Pipeline reads all fields |

## Previous Fixes (M0-M5, NL-0 through NL-5, P0-1 through P0-7)

See earlier commits for:
- M0: Project cleanup, naming, eval removal
- M1: Mindlin Q4 plate element (5-DOF)
- M2: 2.5D thermal FEM
- M3: Consistent thermal loads
- M4-M5: Dynamics + GUI integration
- NL-0: Linear foundations (T_ref, BC, shear, STEP)
- NL-1: von Karman element + tangent check
- NL-2: Thermal buckling framework
- P0-1: Surface radiation integral
- P0-3: GP-interpolated thermal loads
- P0-5: Displacement decomposition
- DAF-alpha fix: scan optimization + progress display

## GUI Call Chain (v5.1)

```
TIV_2D_GUI
  → buildP() → params struct (SI units)
  → run_tiv_2d_case(params)
    → normalize legacy fields (c→cp, k→kx/ky/kz, thermal→heatFlux)
    → build_rectangular_plate_mesh
    → assemble_thermal_2d
    → solve_transient_heat_2d (Crank-Nicolson + Newton)
    → assemble_plate_system (Mindlin 5-DOF)
    → assemble_thermal_load_global (GP-interpolated)
    → solve_plate_transient (Newmark + K\F(t) QS)
    → showAll_v6 (8 tabs)
  → Status display: DAF, f1, Tmax, elapsed
```

## Known Limitations

| Item | Status |
|------|--------|
| Solar absorptivity top | Hardcoded 0.5 (needs GUI control) |
| Solar absorptivity bottom | Hardcoded 0.0 |
| T_space | Hardcoded 4 K |
| Two-way coupling | NOT_IMPLEMENTED |
| Shell elements | NOT_IMPLEMENTED |
| FGM / Laminate | NOT_IMPLEMENTED |
| Thermal buckling (FEM) | Framework ready, needs verification |
| Postbuckling arc-length | NOT_IMPLEMENTED |
