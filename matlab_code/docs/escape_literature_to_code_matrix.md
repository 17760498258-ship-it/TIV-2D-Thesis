# Escape Module — Literature-to-Code Traceability Matrix

**Date**: 2026-07-16
**Version**: Pre-refactor baseline (v22/v23 code)

---

## Matrix Legend

| Column | Meaning |
|--------|---------|
| **Concept** | Physical/mathematical concept from literature |
| **Original definition** | As stated in the source paper |
| **Equation** | Key governing equation |
| **Source** | Paper author, year, journal |
| **Applicable structure** | What structure type the concept was derived for |
| **Current implementation** | How v23 code handles it |
| **Problem** | Gap between literature and code |
| **Modified implementation** | Planned v24 fix |
| **Evidence level** | A=directly implemented, B=modified/approximated, C=missing/incorrect |

---

## 1. Escape Time (逃逸时间)

| Field | Value |
|-------|-------|
| **Concept** | Escape time — time at which vibration amplitude departs from quasi-static equilibrium branch |
| **Original definition** | Time when the dynamic response suddenly departs from the slowly-varying quasi-static equilibrium, marking the onset of large-amplitude vibration (Zhang Shuo 2022, Ch.4) |
| **Equation** | Detected via change-point in log(cycle_amplitude) time series |
| **Source** | Zhang Shuo (2022) — 航天器大挠性附件的热致振动及振动控制分析, Ch.4; Li Boyang et al. (2025) — 逃逸时间影响因素分析 |
| **Applicable structure** | **ANCF thick plate (Mindlin theory)** — 48-DOF ANCF plate element with geometric nonlinearity |
| **Current implementation** | `compute_escape_analysis_v23.m`: 5 consecutive cycles above `A_min` (structural floor ~1e-7·L). Tab labeled "逃逸时间分析" but internally `model_supports_escape = false` |
| **Problem** | (1) Applies plate escape concept to linear beam; (2) Uses structural floor as event threshold, not true change-point; (3) No nonlinear equilibrium branch exists in beam model; (4) Tab name contradicts internal logic |
| **Modified implementation** | Rename tab to "增长率与事件时间". Only label "Nonlinear Escape Time" when: nonlinear model + detected change-point + dormant/growth segments + convergence verified + literature case reproduced |
| **Evidence level** | **C** — escape time concept from ANCF plate incorrectly applied to Euler-Bernoulli beam |

---

## 2. Thermal Flutter Criterion (热颤振判据)

| Field | Value |
|-------|-------|
| **Concept** | Thermal flutter — unstable TIV where bending-torsion coupling leads to positive real-part eigenvalues |
| **Original definition** | First Lyapunov method applied to coupled bending-torsion equations; flutter when max(Re(λ)) > 0 with Im(λ) ≠ 0 (Yuan & Xiang 2018, Section 3) |
| **Equation** | Linearized state-space: ẋ = A_th·x; stability from eigenvalues λ_i = σ_i + jω_i |
| **Source** | Yuan & Xiang (2018) — CJA; Jin et al. (2022) — experimental verification |
| **Applicable structure** | **Open thin-walled circular cantilever beam** — coupled bending-torsion with Fourier FEM temperature |
| **Current implementation** | NOT COMPUTED in escape analysis path. `evaluate_stability_v22.m` has simplified growth-rate-only check (not eigenvalue-based). No state-space matrix A_th constructed. |
| **Problem** | (1) No eigenvalue stability analysis; (2) Current model uses closed-section assumption; (3) Graham criterion used (incident angle only) — not Yuan & Xiang open-section criterion; (4) No coupled bending-torsion equations |
| **Modified implementation** | `compute_linear_stability_v24.m`: construct A_th, solve eig(A_th), compare σ_max with time-domain γ. For open sections: implement Yuan & Xiang sub-criteria A and B |
| **Evidence level** | **C** — eigenvalue-based flutter criterion entirely missing from escape path |

---

## 3. Growth Rate / Amplitude Growth (增长率)

| Field | Value |
|-------|-------|
| **Concept** | Amplitude growth rate from log-envelope linear fit |
| **Original definition** | γ = d(log A)/dt, fitted over physically meaningful window after thermal stabilization |
| **Equation** | log A(t) = log A₀ + γ·t |
| **Source** | General time-series analysis; applied in Zhang (2022), Li Boyang (2025), Yuan & Xiang (2018) |
| **Applicable structure** | Any vibrating structure with measurable cycle amplitude |
| **Current implementation** | `compute_escape_analysis_v23.m:49`: `polyfit(cyc_t(fit_idx), log(max(cyc_A(fit_idx),1e-20)), 1)` |
| **Problem** | (1) OLS polyfit — no robust regression; (2) No 95% CI; (3) No R²; (4) `max(A, 1e-20)` biases small amplitudes; (5) No autocorrelation check; (6) Window only uses timing heuristic, not thermal state check |
| **Modified implementation** | `estimate_growth_rate_robust_v24.m`: robustfit, 95% CI, R², Durbin-Watson, window stability test, thermal-state-gated fitting |
| **Evidence level** | **B** — concept correct but implementation lacks statistical rigor |

---

## 4. Boley Number / DAF

| Field | Value |
|-------|-------|
| **Concept** | Boley parameter — B = ω₁·τ, indicator of TIV severity |
| **Original definition** | B = ω₁·τ_th; DAF = 1 + 1/√(1+B²) for step heat flux (Boley 1956) |
| **Equation** | B_classical = ω₁·τ_th; B_eff = ω₁·T_eff (Wang 2022, Eq.12) |
| **Source** | Boley (1956, 1972); Wang et al. (2022) Acta Astronautica 192:341-350 |
| **Applicable structure** | Euler-Bernoulli cantilever beam under step/rapid heat flux |
| **Current implementation** | `evaluate_boley.m`: correct implementation with RSS τ_eff engineering approximation. NOT called by escape callback. |
| **Problem** | Boley number is a **TIV intensity indicator, NOT a flutter threshold**. B=1 is a TRANSITION indicator. Current code correctly documents this in `evaluate_boley.m:54-57` but Boley analysis tab is separate from escape tab. |
| **Modified implementation** | Display Boley number as auxiliary indicator in escape tab summary. Add explicit warning: "B=1 is transition indicator, not flutter threshold." |
| **Evidence level** | **A** — Boley computation correct; only usage context needs fixing |

---

## 5. Fourier FEM Temperature Solution

| Field | Value |
|-------|-------|
| **Concept** | Fourier FEM — decompose temperature into Fourier series in circumferential direction, solve average + perturbation equations |
| **Original definition** | T(x,u,t) ≈ T_a(x,t) + Σ T_pi(x,t)·cos(i·u/2), decoupled ODEs for T_a and T_pi (Ding Yong, Xue Mingde) |
| **Equation** | ∂T_a/∂t + εσT_a⁴/(ρch) = α_s·S₀·√(1-w²)/(π·ρch); ∂T_pi/∂t + [(i/2)²·k/(ρcR²) + 4εσT_a³/(ρch)]·T_pi = α_s·S₀·f_i(a₀)·√(1-w²)/(π·ρch) |
| **Source** | Ding Yong (丁勇) — 空间结构瞬态温度场的Fourier有限元分析; Xue Mingde (薛明德); Wang et al. (2022); Yuan & Xiang (2018) Eq.(6,7) |
| **Applicable structure** | Thin-walled beams (both open and closed sections) |
| **Current implementation** | `performThermalAnalysis_Enhanced.m`: implemented via `solve_thermal_transient_v21.m`. Temperature field T_cs available in output. Thermal moment computed via `compute_thermal_moment_z`. |
| **Problem** | Escape analysis does not check if T_a, T_pi, or thermal moment have reached steady state before fitting gamma. `t_fit_start` is purely timing-based (t₀ + rise_time + 3T₁). |
| **Modified implementation** | Check `t_flux_stable`, `t_DeltaT_stable`, `t_thermal_moment_stable` before fitting. If thermal moment still growing, classify as "forced-transient growth" not flutter. |
| **Evidence level** | **A** — Fourier FEM is correctly implemented; escape module just doesn't query its stability |

---

## 6. Cycle Amplitude Extraction (周期振幅提取)

| Field | Value |
|-------|-------|
| **Concept** | Extract per-cycle vibration amplitude from time history |
| **Original definition** | Peak-to-valley half-amplitude per structural period: A_i = (u_max,i − u_min,i)/2 |
| **Equation** | A_i = (max(u(t ∈ cycle_i)) − min(u(t ∈ cycle_i))) / 2 |
| **Source** | Standard signal processing |
| **Applicable structure** | Any periodic/quasi-periodic signal |
| **Current implementation** | `compute_escape_analysis_v23.m:41`: fixed window `ws_cyc = max(4, round(T1/dt))`. Windows NOT aligned to zero-crossings or peaks. |
| **Problem** | (1) Fixed-size windows drift relative to true cycles; (2) No Hilbert envelope cross-validation; (3) No instantaneous frequency output; (4) The window `max(4, round(T1/dt))` can be as small as 4 samples for coarse dt |
| **Modified implementation** | `extract_cycle_amplitude_v24.m`: zero-crossing-aligned cycles, peak-valley method, Hilbert method as cross-check, output envelope_method_difference warning if >5% |
| **Evidence level** | **B** — basic concept correct but implementation is fragile |

---

## 7. Damping Definition (阻尼定义)

| Field | Value |
|-------|-------|
| **Concept** | Structural damping for TIV analysis |
| **Original definition** | Modal damping ratio ζ (zeta), converted to Rayleigh coefficients aM, aK |
| **Equation** | C = aM·M + aK·K; [1/ω_i, ω_i; 1/ω_j, ω_j]·[aM; aK] = [2ζ_i; 2ζ_j] |
| **Source** | Rayleigh (1877); standard FEM |
| **Applicable structure** | Any FEM-discretized structure |
| **Current implementation** | GUI label "阻尼 μ" → `params.mu` → `build_rayleigh_damping.m` interprets as ζ (modal damping ratio) → computes aM, aK. Three names for the same quantity. |
| **Problem** | (1) Symbol μ is physically ambiguous (could mean viscous damping coefficient); (2) No distinction between ζ (modal), α_R (mass-proportional), β_R (stiffness-proportional); (3) Damping sweep in escape uses `mu` in [0.001, 0.005, 0.02, 0.05, 0.10] — this is ζ range |
| **Modified implementation** | Rename GUI label to "模态阻尼比 ζ". Document conversion chain. In escape result table, report zeta1 (actual first-mode damping ratio from Rayleigh formula). |
| **Evidence level** | **B** — physically correct but nomenclature confusing |

---

## 8. Right Censoring (右删失)

| Field | Value |
|-------|-------|
| **Concept** | Observation ends before event occurs — event time is only known to be > t_end |
| **Original definition** | Survival analysis: event time > observation window → right-censored |
| **Equation** | t_event > t_end (inequality, not equality) |
| **Source** | Standard survival/event-time analysis (Kaplan-Meier, Cox regression) |
| **Applicable structure** | Any time-to-event analysis |
| **Current implementation** | `compute_escape_analysis_v23.m:70,77`: censored = true/false. Flux/damping plots show right-censored as red triangles at t_end position with ">500" label. |
| **Problem** | (1) Flux sweep: 4/5 points censored but still plotted as if they are data points on an event-time curve; (2) Damping sweep: 5/5 censored — figure shows only red triangles; (3) Status message says "Escape delay: DISABLED" but doesn't say "all damping cases right-censored"; (4) Table header mismatch hides censoring info |
| **Modified implementation** | (1) Plot censored points as upward triangles (△) at observation end, NOT as event data; (2) Report: "X/Y cases right-censored"; (3) If all censored: "Current observation window insufficient to resolve damping influence." |
| **Evidence level** | **B** — censoring concept understood but visualization and interpretation incomplete |

---

## 9. Change-Point Detection (变化点检测)

| Field | Value |
|-------|-------|
| **Concept** | Detect statistically significant change in growth regime (dormant → post-dormant) |
| **Original definition** | Piecewise linear model with breakpoint at t_c; compare single-segment vs. two-segment model via BIC/AIC |
| **Equation** | log A(t) = b₀ + γ_d·t (t < t_c); log A(t) = b₀ + γ_d·t_c + γ_p·(t−t_c) (t ≥ t_c) |
| **Source** | Bai & Perron (2003) — structural change tests; applied in Li Boyang et al. (2025) for escape |
| **Applicable structure** | Any time series with regime change |
| **Current implementation** | `detect_escape_time_v21.m:29-33`: fits gamma before/after t_esc (std-envelope-based detection point). NOT called by GUI. |
| **Problem** | (1) v21 change-point is based on std-envelope threshold, not on amplitude regime; (2) No BIC/AIC model comparison; (3) No bootstrap confidence for t_c; (4) Not integrated into v23 compute path |
| **Modified implementation** | `detect_change_point_v24.m`: segmented log-linear regression, BIC comparison, bootstrap CI for t_c, minimum segment length requirement, exclude loading transient |
| **Evidence level** | **C** — change-point detection exists only in legacy code, not in active v23 path |

---

## 10. Critical Heat Flux / Damping (临界热流/阻尼)

| Field | Value |
|-------|-------|
| **Concept** | Heat flux q_cr where γ(q_cr) = 0; damping ζ_cr where γ(ζ_cr) = 0 |
| **Original definition** | Bifurcation point separating growing from decaying response |
| **Equation** | γ(q_cr) = 0; γ(ζ_cr) = 0 |
| **Source** | Yuan & Xiang (2018) — critical incident angle; Fan et al. (2020) — heat flux effects |
| **Applicable structure** | Stability boundary in parameter space |
| **Current implementation** | Flux sweep: [500, 1000, 1372, 2000, 3000] — hardcoded. Damping sweep: [0.001, 0.005, 0.02, 0.05, 0.10] — hardcoded. No binary search for critical values. |
| **Problem** | (1) Flux list hardcoded; (2) 3000 W/m² is 2.2× solar constant — not an orbital heat flux; (3) No binary search or adaptive refinement around critical region; (4) q_cr and q_event conflated |
| **Modified implementation** | `run_escape_parameter_sweep_v24.m`: user-definable range, binary search for γ=0 crossing, separate q_cr (γ=0) from q_event (A=A_crit), mark 3000 as "high-flux stress test" |
| **Evidence level** | **C** — critical value search entirely missing |

---

## Summary of Issues by Evidence Level

| Level | Count | Concepts |
|-------|-------|----------|
| **A** — Correctly implemented | 2 | Boley number, Fourier FEM temperature |
| **B** — Concept correct, implementation needs fixes | 5 | Growth rate, cycle amplitude, damping definition, right censoring, event detection |
| **C** — Missing, incorrect, or inapplicable | 3 | Escape time (plate→beam), thermal flutter criterion (eigenvalues), change-point detection |

---

## Key Literature Limitation

**The escape time concept in the current module is derived from ANCF thick plate literature (Zhang Shuo 2022, Li Boyang 2025) but applied to a linear Euler-Bernoulli beam model. This is a category error.** The ANCF plate escape phenomenon requires:
1. Geometric nonlinearity (large rotations, follower forces)
2. Thick plate kinematics (Mindlin theory, shear deformation)
3. Multiple equilibrium branches (quasi-static → dynamic departure)
4. Nonlinear stiffness (membrane-bending coupling under thermal load)

The current Euler-Bernoulli beam model has NONE of these features. The v23 code already acknowledges this internally (`model_supports_escape = false`) but the user-facing GUI (tab name, button text, plot titles) has not been updated to reflect this limitation.
