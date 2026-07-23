# Boley Module — Numerical Consistency Check (v24)

**Date**: 2026-07-17

## 1. B_classical = omega1 * tau_th

| Parameter | Value | Source |
|-----------|-------|--------|
| f1 [Hz] | From `solve_structural_modes` — first bending mode of current structure | modal.frequencies(1) |
| omega1 [rad/s] | 2*pi*f1 | modal.omega(1) |
| tau_th [s] | ρ*c*R²/k with radiation correction | evaluate_boley.m:100-122 |
| B_classical | omega1 * tau_th | evaluate_boley.m:181 |
| DAF_classical | 1 + 1/sqrt(1 + B_classical²) | evaluate_boley.m:189 |

**Check**: If tau_th = 25.26 s and B_classical = 8.85 → omega1 = 8.85/25.26 = 0.350 rad/s → f1 = 0.0558 Hz.
This must match `modal.frequencies(1)`. If not, check:
- Different params structure used
- Material props differ between solve_structural_modes and evaluate_boley
- Modal includes tip mass while tau_th does not

## 2. B_eff vs B_classical (monotonicity)

For all tau_r > 0: B_eff = omega1 * sqrt(tau_th² + tau_r²) > omega1 * tau_th = B_classical. ✅

For tau_r increasing: tau_eff ↑ → B_eff ↑ → DAF_eff ↓. Verified by monotonicity assertions.

## 3. Marker Point Self-Consistency

| tau_r | tau_eff = hypot(tau_th, tau_r) | B_eff = omega1 * tau_eff | DAF_eff = 1+1/sqrt(1+B_eff²) | Check |
|-------|-------------------------------|--------------------------|-------------------------------|-------|
| 1 | sqrt(tau_th²+1) | omega1 * tau_eff(1) | 1+1/sqrt(1+B_eff(1)²) | Must be computable |
| 10 | sqrt(tau_th²+10²) | omega1 * tau_eff(10) | 1+1/sqrt(1+B_eff(10)²) | Must be computable |
| 100 | sqrt(tau_th²+10000) | omega1 * tau_eff(100) | 1+1/sqrt(1+B_eff(100)²) | Must be computable |
| 500 | sqrt(tau_th²+250000) | omega1 * tau_eff(500) | 1+1/sqrt(1+B_eff(500)²) | Must be computable |

Each row: table column 3 = tau_eff, column 6 = B_eff, column 8 = DAF_eff. All three must satisfy the defining equations.

## 4. Critical tau_r (B_eff = 10)

Computed by `interp1(B_eff_dense, tau_r_dense, 10, 'pchip')` over 100 dense points.

tau_r_crit must satisfy: B_eff(tau_r_crit) ≈ 10 (within interpolation tolerance ~0.5%).

## 5. omega1 vs f1

- `evaluate_boley.m:181` uses **omega1** for B = omega1*tau. ✅ Consistent.
- `compute_boley_scan_v24.m:52` uses **omega1** for B_eff. ✅ Consistent.
- DAF formula: DAF = 1 + 1/sqrt(1+B²) uses B (dimensionless). ✅ No ω/f ambiguity.

## 6. Table-Figure Consistency

| Data Point | Figure (a) B_eff | Figure (b) DAF_eff | Figure (c) tau_eff | Table col 6 B_eff | Table col 8 DAF_eff | Table col 3 tau_eff |
|------------|-----------------|-------------------|--------------------|--------------------|--------------------|--------------------|
| Each marker | ✅ Must match | ✅ Must match | ✅ Must match | ✅ Same value | ✅ Same value | ✅ Same value |

## 7. Region Classification

| B_eff range | Region | GUI label |
|-------------|--------|-----------|
| B_eff < 1 | Strong-dynamic | Strong-dynamic |
| 1 ≤ B_eff < 10 | Transition | Transition |
| B_eff ≥ 10 | Quasi-static | Quasi-static |

## 8. Previous Column Mismatch (Fixed)

| Old Column # | Old Header | Old Actual Data | New Header | Status |
|-------------|------------|-----------------|------------|--------|
| 1 | tau_r(s) | tau_r | tau_r(s) | ✅ |
| 2 | B_Classical | tau_th ❌ | tau_th(s) | ✅ Fixed |
| 3 | B_RSS | tau_RSS ❌ | tau_eff(s) | ✅ Fixed |
| 4 | B_FEM | B_classical ❌ | alpha | ✅ Fixed |
| 5 | DAF_RSS | B_RSS ❌ | B_classical | ✅ Fixed |
| 6 | DAF_FEM | DAF_classical ❌ | B_eff | ✅ Fixed |
| 7 | Error_B% | DAF_RSS ❌ | DAF_classical | ✅ Fixed |
| 8 | Region | region | DAF_eff | ✅ Fixed |
| 9 | tau(s) | — | DAF_FEM | ✅ Fixed (NaN) |
| 10 | — | — | Error_DAF% | ✅ Fixed (NaN) |
| 11 | — | — | Region | ✅ Fixed |
| 12 | — | — | Status | ✅ Fixed |
