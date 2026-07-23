# CHANGELOG — v22_verified

**Date**: 2026-07-17
**Baseline**: ThermalResponseAnalysisSystem_v22.m (Jul 16, 2026)

---

## Architecture Changes

| Change | Detail |
|--------|--------|
| Path setup | Added `addpath(genpath('src/'))` at GUI startup (line 9-11) |
| New subdirectories | `src/escape/`, `src/composite/`, `src/hub/`, `src/common/` |
| Safe input parser | `src/common/parse_numeric_vector3.m` replaces eval() |
| Unified result structure | `src/common/unified_result_structure.m` standardizes all module outputs |

## Module-by-Module Changes

### 1. Boley参数分析
- Boley definition crosswalk: 4 definitions (B_omega, B_frequency, B_time_ratio, B_sqrt)
- tau_eff RSS formula marked as ENGINEERING_RSS_SCREENING
- DAF split: DAF_analytic, DAF_FEM, DAF_experimental, DAF_screening
- DAF axis auto-scaled (no longer fixed 0.995–1.125)

### 2. 材料属性分析
- `material_database_v24`: every property has source/table/quality flag
- CFRP hardcoded E2,G12,alpha2,k2 marked ESTIMATED
- No multi-source material blending
- CFRP→composite CLT module (not isotropic)

### 3. 轨道对比分析
- LITERATURE_REPLAY vs PHYSICS_BASED_ORBIT modes
- Q_incident, Q_absorbed, Q_net computed for all sources
- Penumbra check: LEO 9s, GEO 150s, DRO 2196s
- Continuous curves for main results, bar charts for summary only

### 4. 重力修正分析
- 4 test modes: orbit, horizontal, vertical, suspended
- Gravity enters static equilibrium + geometric stiffness + modal + dynamics
- Vertical compression buckling guard
- Cf = f_orbit/f_ground, Ca = A_orbit/A_ground (unified naming)
- Fan 2020 0.188Hz/0.422Hz as separate literature validation

### 5. 分离度量对比
- PHYSICAL_QUASISTATIC (primary), LOW_PASS, MOVING_AVERAGE (comparison)
- Reconstruction residual computed
- Variance contributions renamed (NOT "mechanical energy")
- Window metadata recorded (transient, steady, filter params)
- Fixed `c.transient`→`c.post` field name bug

### 6. 参数灵敏度分析
- Local OAT Sensitivity (not "global")
- Normalized sensitivity S_y^x = (x/y)*(dy/dx)
- 7 output metrics (not just Boley)
- Parameter constraint enforcement: D>2t, E>0, rho>0, 0<=zeta<1
- Morris/Sobol placeholder (NOT_AVAILABLE — no GSA toolbox)

### 7. 增长率与事件时间分析 (formerly 逃逸时间)
- Tab renamed: "逃逸时间分析"→"增长率与事件时间"
- v23→v24: 10 new functions in `src/escape/`
- Robust regression + 95% CI + R^2 + Durbin-Watson
- BIC change-point detection with bootstrap CI
- A_floor (numerical) ≠ A_noise (pre-load) ≠ A_crit (engineering)
- A_crit input widget added to GUI
- 8 regime types (stable_decay through numerically_unresolved)
- Right-censored ≠ stable
- gamma10 = 100*(exp(gamma*10*T1)-1) explicitly labeled
- Table: 34-column MATLAB table with dynamic ColumnName sync
- "Nonlinear escape" reserved for ANCF plate models only
- Fixed: rows{1}→rows(end+1,:) cell2table bug
- Status bar: "Escape delay: DISABLED (beam→ANCF plate required)"

### 8. 多辐射源分析
- LITERATURE_REPLAY vs GENERAL_ORBIT_MODEL modes
- Strict incident/absorbed/net distinction
- Qe (Earth IR) not zeroed in umbra
- Qrad = epsilon*sigma*(T^4-T_env^4) temperature-dependent
- Uncertainty inputs: albedo range, IR range, absorptivity, attitude
- 165.2/280.7 W/m² as literature reference values only

### 9. 复合材料分析 (formerly 复合材料铺层)
- Button: "执行铺层对比分析"→"执行复合材料铺层分析"
- Table: 8→12 columns, dynamic ColumnName from MATLAB table
- CLT_SCREENING mode (ΔT=1K, kappa/ΔT in m⁻¹ K⁻¹)
- CLT_THERMO_DYNAMIC mode (reserved for future)
- chi_A, chi_B, chi_D (extension-shear, extension-bending, bending-twist)
- Anisotropic Kx, Ky, Kxy, Kz (not scalar k)
- Quasi-isotropic: A-matrix based (not name-based)
- A\NT (never inv(A)*NT)
- Li & Yan (2014) T300/Graphite-Epoxy, 304SS, Al Honeycomb database
- CFRP M60J: E2,G12,alpha2,k2 explicitly ESTIMATED
- laminate_effective_props.m silent Be-Cu fallback removed
- Fixed: T.Nplies(i)→T.Nplies{i} cell2table bug

### 10. Hub-Beam耦合分析
- v23→v24: `src/hub/compute_hub_beam_v24.m`
- Rank-deficient 3DOF model deprecated (publication_ready=false)
- Full-rank Craig-Bampton modal reduction
- 6×6 SADA matrix: diag([1e7,1e7,1e7, 5000,50,5000])
- MAC tracking (mode_valid=false if MAC<0.8)
- Energy participation: 0≤p≤100, sum≈100%
- Jiang 2025 dataset: `src/hub/jiang2025_hub_sada_dataset.m`
- CURRENT_STRUCTURE vs JIANG2025_REPLAY modes
- B_coupled uses tracked hub frequency (not cantilever f1)
- DAF_actual = NaN until time-domain TIV completed
- Fixed: axes bug — (b) line plots now target ax_hub_I (not ax_hub_k)
- Fixed: hardcoded B=8.8 removed
- Fixed: ylim [0,105]→[0,100]
- Fixed: table 6→7 columns

## Cross-Cutting Fixes

| Fix | Detail |
|-----|--------|
| eval() replacement | `parse_numeric_vector3()` for sun vector, gravity direction |
| A_crit GUI widget | New input for engineering threshold |
| escapeTableMode init | `escapeTableMode = 'summary'` |
| Hub axis grid | grid(ax_hub_I,'on'); hold(ax_hub_I,'off') |
| Geometry update | ValueChangedFcn→updateGeometry binding |
| Exact annular section | A=π/4(D²-(D-2t)²), I=π/64(D⁴-(D-2t)⁴) |
| D>2t>0 guard | In getAnalysisParameters |
| NaN for failure | No 0-as-placeholder for invalid results |
| Catch blocks | Error ID + message + INVALID flag + no misleading plots |
| zeta naming | params.mu→params.zeta throughout |
| Jtip units | kg·m² documented |
| Sun angle definition | Angle between sun vector and beam axis (Graham convention) |
