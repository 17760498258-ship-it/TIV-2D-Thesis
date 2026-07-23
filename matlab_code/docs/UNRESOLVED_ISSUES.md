# Unresolved Issues — v22_verified

**Date**: 2026-07-17
**Status**: Documented — requires MATLAB execution or additional data to resolve

---

## Issue 1: CFRP Transverse Properties (E2, G12, alpha2, k2)
- **Module**: 材料属性, 复合材料CLT
- **Problem**: E2=15GPa, G12=5GPa, alpha2=25e-6/K, k2=1.0 W/(m·K) are engineering estimates
- **Source needed**: Wu Jianchen (2021) or Pandey & Pradyumna (2017) for verified values
- **Current status**: Marked `data_quality='estimated'`, `publication_ready=false`
- **Resolution**: Find verified M60J/Epoxy transverse properties from literature or manufacturer datasheet

## Issue 2: Al Honeycomb Properties
- **Module**: 复合材料CLT
- **Problem**: Most honeycomb properties are estimates (E1,E2,G12,G23 from Li & Yan 2014 interpretation)
- **Source needed**: Li & Yan (2014) Table 3 exact values or equivalent honeycomb datasheet
- **Current status**: Marked `data_quality='estimated'`

## Issue 3: ANCF Thick Plate Escape Time
- **Module**: 增长率与事件时间
- **Problem**: Escape time concept from Zhang Shuo (2022) ANCF Mindlin plate — current model is Euler-Bernoulli beam
- **Resolution needed**: Implement ANCF plate element with geometric nonlinearity
- **Current status**: `model_supports_nonlinear_escape = false`

## Issue 4: Open Thin-Walled Beam Flutter (Yuan & Xiang 2018)
- **Module**: Boley, 稳定性
- **Problem**: Full coupled bending-torsion eigenvalue analysis NOT implemented
- **Need**: Fourier FEM perturbation temperature → thermal bimoment → coupled [v,w,θ_x] state-space
- **Current status**: Placeholder in `compute_linear_stability_v24.m`

## Issue 5: Time-Domain Composite TIV
- **Module**: 复合材料CLT
- **Problem**: Only ΔT=1K CLT screening. No orbital heat flux → anisotropic temperature → NT(t),MT(t) → dynamics
- **Current status**: `mode='CLT_SCREENING'`, `CLT_THERMO_DYNAMIC` reserved

## Issue 6: Hub-Beam Time-Domain Attitude Response
- **Module**: Hub-Beam耦合
- **Problem**: No orbital TIV coupled dynamics → satellite angular velocity, SADA torque, attitude perturbation
- **Current status**: Modal screening only. DAF_actual = NaN.

## Issue 7: Jiang 2025 Full Reproduction
- **Module**: Hub-Beam耦合
- **Problem**: Cannot reproduce rigid SADA vs measured SADA comparison, single vs dual wing without full Craig-Bampton constraint modes and time-domain solver
- **Current status**: `CURRENT_STRUCTURE_METHOD_APPLICATION` mode only

## Issue 8: Global Sensitivity Analysis (Morris/Sobol)
- **Module**: 参数灵敏度
- **Problem**: No Global Sensitivity Analysis Toolbox. Current implementation is Local OAT only.
- **Current status**: Marked NOT_AVAILABLE

## Issue 9: Gravity Correction Factor Generalization
- **Module**: 重力修正
- **Problem**: Cf=2.24 is specific to Fan (2020) 2.05m specimen. Not validated for other geometries.
- **Current status**: Warning added. Physics-based geometric stiffness required for generalization.

## Issue 10: SADA Joint Nonlinearity
- **Module**: Hub-Beam耦合
- **Problem**: Jiang 2025 SADA stiffness is linear 6×6. Real SADA has nonlinear stiffness, friction, backlash.
- **Current status**: Not modeled. Linear K_sada_local only.

## Issue 11: MATLAB Execution Required
- **Problem**: All v24 code requires actual MATLAB execution with:
  - `ThermalResponseAnalysisSystem_v22_verified` GUI launch
  - All 10 module callbacks triggered
  - Unit tests: `test_CLT_core_v24`, `test_hub_beam_core_v24`, `test_growth_rate_v24`, `test_cycle_amplitude_v24`
  - Literature validation cases run
  - Convergence tests: dt/2, dt/4, 2Ne, 4Ne
  - SCI figure export: PDF vector + TIFF 600dpi
- **Current status**: Code ready. Execution pending.

## Issue 12: Incomplete Literature PDF Access
- **Problem**: Some literature (Jin et al. 2022, Daneshjou et al. 2025) only available as text extracts — parameters may be incomplete
- **Current status**: All used parameters sourced from available literature
