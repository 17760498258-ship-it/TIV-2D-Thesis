# Composite Module Active Function Audit — v24 Pre-Refactor

**Date**: 2026-07-17
**Scope**: ThermalResponseAnalysisSystem_v22.m composite tab + compute_composite_clt_v23 + laminate_CLT_v22 + dependencies

---

## 1. Button → Callback → CLT Function Chain

```
GUI Button "执行铺层对比分析" (@compositeAnalysisCallback, line 1167)
  → compositeAnalysisCallback(~,~) (line 4709)
    → result = compute_composite_clt_v23() (line 4711, NO PARAMS — hardcoded)
      → lam = laminate_CLT_v22(layup_data{i,1}) (line 31)
        → mt = bulk_material_database_v22(mats{i}, 293) (line 44)
        → CLT: Qbar = Tinv * Q * Tinv' (line 82)
        → ABD integration (lines 90-103)
        → alpha_eff = A\NT (line 112, uses inv(A) NOT A\NT)
```

**Issues**:
- `compute_composite_clt_v23()` takes NO parameters — all layups hardcoded
- Button text is "执行铺层对比分析" (OK) but the user says it shows "执行分离度量对比分析" — **check actual file**
- No user input possible — 6 layups hardcoded, same thickness hardcoded
- Material props hardcoded in laminate_CLT_v21/v22 for CFRP

## 2. GUI Table Column Mismatch

**Header** (line 1191): 8 columns
```
{铺层方案, 层数, t(mm), E(GPa), α(10^{-6}/K), k(W/mK), α/k, TIV评估}
```

**Data** (compute_composite_clt_v23 lines 48-55): 12 columns
```
{Layup, Nplies, TotalThickness, Ex, Ey, Gxy, alpha_x, alpha_y, Symmetric, Balanced, chi_B, Valid}
```

**MISMATCH**: 8 headers for 12 data columns. Column 4 shows "E(GPa)" but data column 4 is `Ex`. Column 8 shows "TIV评估" but data column 8 is `alpha_y`.

## 3. Hardcoded CFRP Properties

laminate_CLT_v21 lines 85-89:
```
E1=230e9, E2=15e9, G12=5e9, nu12=0.30, alpha1=-1.0e-6, alpha2=25e-6
```
Only E1 is literature-derived (M60J fiber). E2, G12, alpha2 are ESTIMATES.

## 4. Silent Fallback

laminate_effective_props.m line 6:
```matlab
catch ME; ... lam.E_eff=193e9; lam.alpha_eff=1.6e-5; lam.k_eff=16; lam.rho_eff=7010; ...
```
Falls back to Be-Cu properties on ANY error. **CRITICAL BUG.**

## 5. Scalar k Only

Both v21 and v22 use `k_eff = sum(k_p.*t_ply)/t_total` — rule-of-mixtures scalar. No anisotropic kx, ky, kz.

## 6. A\NT Not Used

v22 line 112 uses `A_inv = inv(A)` then `A_inv * NT`. Should use `A \ NT`.

## 7. No Li2014 Replay

No literature replay mode exists. No graphite-epoxy, stainless steel, or honeycomb data from Li & Yan 2014.

## 8. No Transient Composite TIV

Only ΔT=1K CLT screening. No orbital heat flux → anisotropic temperature → NT(t),MT(t) → structural dynamics.

## 9. chi_A and chi_D Missing

Only chi_B computed. chi_A (extension-shear) and chi_D (bending-twist) are missing.

## 10. coupling_note Misleading

v21 line 208: "No coupling (B ≈ 0) — symmetric layup" — should be "No extension-bending coupling" specifically.
