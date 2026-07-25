# TIV_2D Refactor Report — M0+M1 Status

**Date**: 2026-07-22  
**MATLAB**: R2024a (24.1.0.2537033)  
**Branch**: refactor/2d-mindlin-core  
**Status**: M0+M1 complete; M2-M5 in progress

---

## Completed: M0 Project Cleanup

| Task | Status |
|------|--------|
| Backup created (backup_before_2D_refactor/) | ✅ |
| Git repo initialized, branch refactor/2d-mindlin-core | ✅ |
| ThermalResponseAnalysisSystem v22→v25 (function name, title, path) | ✅ |
| Path fix: `apps/src/` → `TIV_Project/src/` via projectRoot | ✅ |
| `eval()` → `parse_numeric_vector3()` in v25 (2 instances) | ✅ |
| `newmark_solver.m` split into `newmark_step.m`, `newmark_full.m`, `stable_linear_solve.m` | ✅ |
| All filename-function mismatches resolved (8 files fixed) | ✅ |
| Legacy grillage solver archived to `legacy/grillage_screening_solver.m` | ✅ |
| `function_shadowing_audit.txt` generated | ✅ |
| `parse_numeric_vector3.m` created (no eval, sqrt support) | ✅ |

**Files modified**: 12  
**Files created**: 7  
**Legacy files archived**: 5

---

## Completed: M1 Mindlin-Reissner Plate Element

### Element Implementation

**File**: `src/model_2D/plate/element_mindlin_q4.m`

- 5 DOF/node: [u, v, w, θx, θy], 20 DOF/element
- Displacement field: u(z)=u0+z·θx, v(z)=v0+z·θy, w(z)=w0
- Ke = Km (membrane, 2×2 Gauss) + Kb (bending, 2×2 Gauss) + Ks (shear, 1×1 SRI)
- Consistent mass matrix: translational ρh + rotational ρh³/12
- elementAudit: Jacobian min, symmetry error, positive semidefinite check
- Negative Jacobian → immediate error (not silently corrected)

**Reference**: Hughes (1987), Zienkiewicz & Taylor Vol.2 (2005), Bathe (1996)

### Verification Results

| Test | Reference | Result | Error |
|------|-----------|--------|-------|
| SSSS static (Navier) | w_center = q0·Lx⁴/D × 0.00406235 | ✅ PASS | 0.071% (24×24) |
| SSSS modal (Kirchhoff) | ω_mn = π²√(D/ρh)·[(m/Lx)²+(n/Ly)²] | ✅ PASS | 0.524% (24×24) |
| K matrix symmetry | ‖K-K'‖/‖K‖ < 1e-10 | ✅ PASS | 3.28e-17 |
| M matrix symmetry | ‖M-M'‖/‖M‖ < 1e-10 | ✅ PASS | 6.14e-18 |

### Convergence (SSSS static)

| Mesh | DOF | w_center (mm) | Error |
|------|-----|---------------|-------|
| 4×4 | 67 | 0.607670 | 2.08% |
| 8×8 | 295 | 0.618466 | 0.34% |
| 12×12 | 683 | 0.620110 | 0.07% |
| 16×16 | 1231 | 0.620645 | 0.01% |
| 24×24 | 2807 | 0.621006 | 0.07% |
| Navier | — | 0.620565 | — |

---

## NOT YET Implemented

### M2: 2.5D Thermal FEM
- `element_heat_q4.m` — STUB (2-node top/bottom thermal element)
- `assemble_thermal_2d.m` — STUB
- `solve_transient_heat_2d.m` — Uses old lumped-capacity model, needs FEM rewrite
- Crank-Nicolson / generalized-θ time integration not implemented
- Energy balance tracking not implemented

### M3: Consistent Thermal Loads
- `computeThermalStress2D.m` — Uses old grillage-based stress
- Consistent thermal membrane force N_T and moment M_T via B matrices not implemented
- `test_uniform_free_thermal_expansion.m` — not yet created
- `test_thermal_load_self_equilibrium.m` — not yet created

### M4: Structural Dynamics
- Newmark time integration: `newmark_step.m`/`newmark_full.m` functional (from M0 split)
- Time-varying quasi-static decomposition not implemented
- Re-defined DAF (point/field/modal) not implemented
- Rayleigh damping assembly not implemented

### M5: GUI Integration
- `apps/TIV_2D_GUI.m` — path fixed (v5.2), still uses old `performThermalAnalysis2D_Enhanced`
- Not yet connected to new `run_tiv_2d_case` entry point
- Capability flags not implemented
- Progress reporting not added

### Additional Tests Not Yet Created
- `test_mindlin_cantilever.m`
- `test_mindlin_mesh_convergence.m`
- `test_mindlin_shear_locking.m`
- `test_mass_matrix_symmetry.m`
- `test_stiffness_matrix_symmetry.m`
- All thermal, thermal load, dynamic, and GUI tests

---

## Capabilities Status

| Capability | Status |
|-----------|--------|
| linearMindlinPlate | ✅ Implemented & verified |
| spatialHeatFlux | 🔸 Time models only (STEP/LINEAR/SINUSOIDAL/EXPONENTIAL) |
| modalDAF | 🔸 Spectra computed, DAF uses old definition |
| laminate | ❌ Disabled (code exists in laminate/) |
| thermalBuckling | ❌ Disabled (screening only) |
| shell | ❌ Disabled (STUB) |
| nonlinear | ❌ Disabled (STUB) |
| twoWayCoupling | ❌ Disabled |

---

## References Used

1. Hughes T.J.R. "The Finite Element Method" (1987/2000) — Mindlin plate element formulation
2. Zienkiewicz O.C., Taylor R.L. "The Finite Element Method" Vol.2 (2005) — Ch.12 Plate bending
3. Bathe K.J. "Finite Element Procedures" (1996) — Selective reduced integration
4. Timoshenko S., Woinowsky-Krieger S. "Theory of Plates and Shells" (1959) — Navier solution
5. Leissa A.W. "The free vibration of rectangular plates" (1973) — SSSS frequency reference
6. Newmark N.M. "A method of computation for structural dynamics" (1959) — Time integration

## Current Limitations for Publication Use

1. **Thermal solver**: Still uses lumped-capacity model, not Q4 thermal FEM
2. **Thermal loads**: Still uses grillage-based empirical nodal forces, not consistent B-matrix loads
3. **DAF definition**: Uses old "max total / tail-average qs", not the point/field/modal definitions
4. **Quasi-static decomposition**: Uses tail averaging, not time-varying K⁻¹·F_T(t)
5. **No FGM, shell, post-buckling, or two-way coupling**
