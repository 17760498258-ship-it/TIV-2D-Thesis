# Theory–Equation–Code Mapping — v22_verified

## 1. Boley Parameter

| Concept | Equation | Source | Code Location | Status |
|---------|----------|--------|---------------|--------|
| Classical Boley | B = ω₁·τ_th | Boley (1956) | `evaluate_boley.m:181` | ✅ |
| DAF (step) | DAF = 1+1/√(1+B²) | Boley (1956) | `evaluate_boley.m:189-190` | ✅ |
| Effective Boley (RSS) | τ_eff = √(τ_th²+τ_r²), B_eff = ω₁·τ_eff | ENGINEERING APPROX | `evaluate_boley.m:146` | ⚠️ Marked ENGINEERING_RSS_SCREENING |
| Effective Boley (FEM) | T_eff from TD 63.2% rise | Wang (2022) Eq.12 | `evaluate_boley.m:149-178` | ✅ |
| Thermal time (conduction) | τ_cond = ρcR²/k | Boley (1956) | `evaluate_boley.m:100` | ✅ |
| Thermal time (radiation) | τ_rad = ρct/(4εσT³) | Boley (1972) | `evaluate_boley.m:115` | ✅ |

## 2. Fourier FEM Temperature

| Concept | Equation | Source | Code Location | Status |
|---------|----------|--------|---------------|--------|
| Average temp | ∂T_a/∂t + εσT_a⁴/(ρch) = α_s·S₀/(πρch) | Ding Yong, Xue Mingde | `solve_thermal_transient_v21.m` | ✅ |
| Perturbation temp | ∂T_pi/∂t + [(i/2)²k/(ρcR²)+4εσT_a³/(ρch)]T_pi = α_s·S₀·f_i(a₀)/(πρch) | Ding Yong, Xue Mingde | `solve_thermal_transient_v21.m` | ✅ |
| Thermal moment | M_T = ∫Eα(T−T₀)y dA | Standard thermoelasticity | `performThermalAnalysis_Enhanced.m:2184` | ✅ |

## 3. Classical Laminate Theory

| Concept | Equation | Source | Code Location | Status |
|---------|----------|--------|---------------|--------|
| Reduced stiffness | Q₁₁=E₁/(1-ν₁₂ν₂₁), Q₂₂=E₂/(1-ν₁₂ν₂₁), Q₁₂=ν₁₂E₂/(1-ν₁₂ν₂₁), Q₆₆=G₁₂ | Jones (1999) | `laminate_CLT_v24.m:~167` | ✅ |
| Qbar transform | Q̄ = T_ε⁻¹·Q·T_ε⁻ᵀ | Jones (1999) | `laminate_CLT_v24.m:~175` | ✅ |
| ABD integration | A=ΣQ̄_k·(z_{k+1}−z_k), B=½ΣQ̄_k·(z²_{k+1}−z²_k), D=⅓ΣQ̄_k·(z³_{k+1}−z³_k) | Jones (1999) | `laminate_CLT_v24.m:~186-190` | ✅ |
| Thermal resultants | Nᵀ=ΣQ̄_k·α_k·ΔT·t_k, Mᵀ=½ΣQ̄_k·α_k·ΔT·t_k·(z_k+z_{k+1}) | Jones (1999) | `laminate_CLT_v24.m:~196-198` | ✅ |
| CTE transform | α_lam = T_ε⁻¹·α_mat, α_xy = 2(α₁−α₂)mn | Standard CLT | `laminate_CLT_v24.m:~193-195` | ✅ factor 2 verified |
| Coupling indices | χ_A = √(A₁₆²+A₂₆²)/‖A‖, χ_B = ‖B‖/√(‖A‖·‖D‖), χ_D = √(D₁₆²+D₂₆²)/‖D‖ | v24 definition | `laminate_CLT_v24.m:~206-212` | ✅ |

## 4. Graham Criterion (Closed Beam)

| Concept | Equation | Source | Code Location | Status |
|---------|----------|--------|---------------|--------|
| Incident angle | β_eff = β − θ_tip | Graham (1970) | `performThermalAnalysis_Enhanced.m` | ✅ |
| Flutter condition | β_eff < 90° → energy added, β_eff > 90° → energy removed | Graham (1970) | `performThermalAnalysis_Enhanced.m` | ✅ Closed beam only |

## 5. Yuan & Xiang Open Beam Flutter

| Concept | Equation | Source | Code Location | Status |
|---------|----------|--------|---------------|--------|
| Coupled bending-torsion | Eqs. (14-19) — v,w,θ_x with thermal bimoment B_T | Yuan & Xiang (2018) CJA | `compute_linear_stability_v24.m` | ⚠️ PLACEHOLDER |
| Fourier perturbation | Eqs. (6-7) — T_a, T_pi with f_i(a₀) functions | Yuan & Xiang (2018) | `compute_linear_stability_v24.m` | ⚠️ PLACEHOLDER |
| Stability criterion | First Lyapunov method: max(Re(λ))>0 with Im(λ)≠0 | Yuan & Xiang (2018) | Not implemented | ❌ |

## 6. Jiang 2025 Hub-Beam

| Concept | Equation | Source | Code Location | Status |
|---------|----------|--------|---------------|--------|
| SADA local stiffness | K_sada = diag([1e7,1e7,1e7,5000,50,5000]) | Jiang (2025) Sec 2.3 | `jiang2025_hub_sada_dataset.m` | ✅ |
| Satellite inertia | I_s = [130,0.7,0.8; 0.7,72,0.5; 0.8,0.5,122] | Jiang (2025) Sec 2.1 | `jiang2025_hub_sada_dataset.m` | ✅ |
| Solar array target f1 | 0.2 Hz, 5 constraint modes | Jiang (2025) Sec 2.2 | `jiang2025_hub_sada_dataset.m` | ✅ |
| Craig-Bampton modal reduction | Φ_c constraint modes + Φ_n normal modes | Jiang (2025) Eq.(4-5) | `compute_hub_beam_v24.m:~110-130` | ✅ modal reduction |
| MAC tracking | MAC = |φ_ref'·M·φ_i|²/((φ_ref'·M·φ_ref)(φ_i'·M·φ_i)) | Standard | `compute_hub_beam_v24.m:~187-197` | ✅ |

## 7. Growth Rate & Event Time

| Concept | Equation | Source | Code Location | Status |
|---------|----------|--------|---------------|--------|
| Cycle amplitude | A_i = (u_max,i − u_min,i)/2 | Standard | `extract_cycle_amplitude_v24.m` | ✅ zero-crossing aligned |
| Robust growth rate | log A = b₀ + γ·t, robustfit | Standard | `estimate_growth_rate_robust_v24.m` | ✅ 95% CI, R², DW |
| Change-point | BIC single vs two-segment, bootstrap CI | Bai & Perron (2003) | `detect_change_point_v24.m` | ✅ |
| gamma10 | 100·(e^(γ·10·T₁) − 1) | v24 definition | `estimate_growth_rate_robust_v24.m` | ✅ |
| Regime classification | 8 types: stable_decay through numerically_unresolved | v24 | `classify_amplitude_regime_v24.m` | ✅ |
| Engineering event | A(t) > A_crit sustained | v24 | `detect_engineering_event_v24.m` | ✅ separate from A_floor |

## 8. Orbit Thermal Environment

| Concept | Equation | Source | Code Location | Status |
|---------|----------|--------|---------------|--------|
| Solar flux | Q_s = α_s·S·cos(θ)·shadow | Standard | `radiation_orbit_model_v21.m` | ✅ |
| Earth IR | Q_e = α_IR·E_earth·X_e | Standard | `radiation_orbit_model_v21.m` | ✅ |
| Albedo | Q_a = α_s·a·S·X_a | Standard | `radiation_orbit_model_v21.m` | ✅ |
| Radiation cooling | Q_rad = ε·σ·(T⁴−T_env⁴) | Stefan-Boltzmann | `radiation_orbit_model_v21.m` | ✅ |
