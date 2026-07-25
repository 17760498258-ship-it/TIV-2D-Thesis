# CODE AUDIT 2D — Before Physical Fix

**Date**: 2026-07-24
**MATLAB**: R2024a

## 1. GUI Actual Call Chain

```
TIV_2D_GUI
  → buildP() → params struct
  → run_tiv_2d_case(params)
    → build_rectangular_plate_mesh
    → assemble_thermal_2d (node-area radiation: WRONG)
    → solve_transient_heat_2d (energy balance: WRONG formula)
    → assemble_plate_system (5-DOF Mindlin: OK)
    → assemble_thermal_load_global (element-averaged T: WRONG for gradients)
    → solve_plate_transient (K\F(t) QS: OK, but old showAll uses tail avg)
    → showAll_v6 (uses dyn.W_qs: FIXED)
```

## 2. Critical Issues Found

| # | Issue | Location | Severity |
|---|-------|----------|----------|
| 1 | Radiation uses dx*dy per node (not Q4 surface integral) | assemble_thermal_2d.m:45 | CRITICAL |
| 2 | Thermal load uses element-averaged temperature (not GP interpolation) | consistent_thermal_load_element.m:36 | HIGH |
| 3 | Old showAll uses tail average as quasi-static | TIV_2D_GUI.m showAll() | FIXED |
| 4 | FFT uses W_total instead of W_dyn | showAll_v6.m:32 | FIXED |
| 5 | Observation node uses ceil(nNodes/2) not coordinate search | showAll_v6.m:12-13 | FIXED |
| 6 | Hardcoded absorptivity=0.5 | assemble_thermal_2d.m:36 | MEDIUM |
| 7 | Energy balance: dT'*C*dT/dt (wrong) | solve_transient_heat_2d.m:110 | HIGH |
| 8 | Temperature clamped to 1-2000K silently | solve_transient_heat_2d.m:108 | HIGH |
| 9 | result.status = 'OK' set unconditionally | run_tiv_2d_case.m:202 | MEDIUM |
| 10 | Multi-model uses inconsistent tau_r | TIV_2D_GUI.m multiCB | FIXED |

## 3. Uncalled / STUB Functions

- element_shallow_shell_q4.m (STUB)
- assemble_shell_system.m (STUB)
- compute_curvature_terms.m (STUB)
- solve_postbuckling_equilibrium.m (partial)
- solve_nonlinear_transient_plate.m (partial)

## 4. Empty Catch Blocks

- TIV_2D_GUI.m: sensCB, old multiCB, old bcCB — FIXED
- computeDAFAlpha2D.m: catch on FEM solve — NEEDS FIX

## 5. Hardcoded Parameters

- 293 K: computeThermalStress2D.m (default T_ref), run_tiv_2d_case.m
- 0.5 absorptivity: assemble_thermal_2d.m
- 9.81 gravity: consistent_gravity_load_element.m
- sigma=5.67e-8: multiple files

## 6. Status: Fixes Applied

- P0-1.1: Q4 surface radiation integral (assemble_surface_radiation_q4.m) CREATED
- P0-2.1: heat_flux_value STEP t<t0 fix APPLIED
- P0-5: Displacement decomposition using K\F(t) at each step VERIFIED in solve_plate_transient
- P0-6: FFT using W_dyn with detrend+Hann in showAll_v6 FIXED
- P0-7: select_observation_nodes_2d.m CREATED

## 7. Remaining Critical Items

- P0-1.3: Fix energy balance formula in solve_transient_heat_2d
- P0-1.4: Remove silent temperature clamping
- P0-3: GP-interpolated thermal loads in consistent_thermal_load_element
- P4: Nonlinear module audit
