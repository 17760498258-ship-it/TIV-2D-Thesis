# ThermalResponseAnalysisSystem v25 Optimization Report

## 1. Scope and evidence boundary

The v25 package was reconstructed from the supplied GUI, ten analysis modules, the transient solver, structural/Boley utilities, material/orbit databases, and the user's literature library. The goal is not to make every curve look plausible. The goal is to preserve a traceable chain:

```
source/assumption -> parameter semantics -> governing equations -> numerical method
-> validity check -> result level -> table/figure/summary
```

Three verification levels are distinguished:

1. **Static code and dependency review** — completed for the v25 project.
2. **Independent numerical recomputation of selected equations** — completed and stored in `results_v25/`.
3. **MATLAB runtime/transient/literature-case validation** — test scripts prepared, but must be executed in MATLAB before publication use.

## 2. Governing model hierarchy

### 2.1 Structural screening model

`solve_structural_modes_v25.m` implements a planar Euler–Bernoulli cantilever beam with exact annular section properties, consistent element mass, tip mass, and tip rotary inertia. Modes are mass-normalized and residuals are reported.

This model supplies a consistent screening frequency for Boley, material, orbit, gravity, sensitivity, and hub-beam modules. It is not represented as a full 3-D thin-walled beam or spacecraft model.

### 2.2 Transient thermo-structural model

`performThermalAnalysis_Enhanced_v25.m` retains the project's Fourier cross-section thermal representation and multi-DOF structural formulation. The following changes were made:

- stable linear solves now fail explicitly on non-finite solutions or excessive residuals;
- exact annular section properties are used;
- heat flux is routed through the v25 semantic model;
- no generic gravity frequency multiplier is injected into the transient solver;
- incidence angle no longer predetermines stability;
- non-coupled analysis keeps physical structural damping instead of forcing zero damping;
- the damping input is interpreted as a modal damping ratio and converted to a two-mode Rayleigh matrix;
- failed Newmark steps raise errors rather than freezing the preceding state.

The transient model still requires MATLAB execution, convergence checks, and case-by-case verification.

## 3. Module-by-module optimization

### 3.1 Boley parameter analysis

Implemented fields are separated into:

- conductive/classical thermal characteristic time;
- optional engineering radiation-corrected time;
- code-defined RSS screening time;
- FEM-extracted effective time from the circumferential temperature-difference history;
- theoretical DAF and actual displacement-history DAF.

The RSS relation is explicitly labelled an engineering screening approximation. It is no longer attributed to Wang et al. as their exact method. `B=1` and `B=10` are response-region indicators, not flutter or failure thresholds.

### 3.2 Material-property analysis

A traceable v25 database distinguishes source-supported values, extrapolated values, handbook/reference values, directional estimates, and missing values. Be–Cu with an unverified Young's modulus is no longer assigned a plausible-looking value. Generic CFRP is excluded from isotropic bulk-material ranking and routed to the CLT module.

The module reports thermal diffusivity, CTE, specific modulus, frequency, thermal time, and Boley screening separately. It no longer converts a single property into a final material TIV ranking.

### 3.3 Orbit comparison

Orbit geometry and heat-flux replay are separated:

- LEO/GEO/DRO are named literature-replay cases from the supplied Jiang paper;
- SSO/MEO are representative circular beta=0 geometry cases;
- MEO eclipse times are computed rather than retaining the inconsistent 75-minute umbra preset;
- DRO's 70,000 km value is labelled as a source-defined Earth–Moon CR3BP scale, not an Earth altitude;
- standard Earth-orbit geometry can be recomputed with a finite-Sun eclipse model.

The module remains a penumbra-time/Boley screening. It does not rank final orbital TIV risk without full heat-flux and transient response histories.

### 3.4 Gravity correction

The former square-root frequency multiplier was replaced by an Euler–Bernoulli geometric-stiffness assembly with self-weight axial force varying along the beam. Compression cases are invalidated when the tangent stiffness is non-positive or the Euler load is exceeded.

Horizontal cantilever and suspension-string correction are returned as `NOT_MODELED` when nonlinear equilibrium or string parameters are absent. The frequency ratio `Cf=f_orbit/f_ground` is explicitly prohibited from being used as a displacement-amplitude correction.

### 3.5 Quasi-static/dynamic separation

All comparisons use solver-provided quasi-static equilibrium histories. Moving-average substitution is disabled. The strict identity is retained:

```
MS_total = MS_qs + MS_dyn + MS_cross,
MS_cross = 2 <u_qs u_dyn>.
```

The reported percentages are displacement mean-square terms, not mechanical energy. Invalid low-reference cases remain `NaN/FAIL` rather than being converted to 100% static.

### 3.6 Parameter sensitivity

The module uses dimensionless logarithmic central sensitivities and checks 5%, 10%, 20%, and 30% perturbations. It reports:

```
S_B approximately equals S_omega + S_tau.
```

Parameters absent from the Boley definition are marked `B-invariant`, not `TIV-invariant`. The module remains local screening and is not represented as a Sobol/Morris global sensitivity result.

### 3.7 Growth rate and event time

The former “escape time” output is renamed and restricted to:

- cycle-amplitude extraction;
- robust exponential growth/decay fitting;
- confidence intervals and fit diagnostics;
- change-point analysis;
- user-defined engineering threshold crossing;
- right censoring.

A positive growth-rate confidence interval maps to `unstable_growth`; an interval containing zero maps only to a marginal/limit-cycle candidate. The current linear beam has no nonlinear attraction basin, so it does not claim nonlinear escape.

### 3.8 Multi-source radiation

The model distinguishes applied surface boundary flux from incident irradiance. Literature-replay surface heat fluxes are not multiplied by absorptivity again. Solar, Earth IR, and albedo are stored separately; albedo follows illumination and is zero in umbra. Orbit-integrated fractions are obtained by integrating the piecewise histories including penumbra.

The plotted total is external applied/absorbed heat input. Temperature-dependent emitted radiation remains in the thermal boundary operator, so the result is not mislabelled as net heat flux.

### 3.9 Composite laminate analysis

The v25 CLT implementation uses explicit transformed reduced stiffness matrices, engineering shear convention, exact through-ply integration of linear temperature fields, and the full ABD solution. It reports:

- effective in-plane stiffness and CTE;
- A/B/D coupling indices;
- free thermal curvature;
- anisotropic effective conductivity;
- ABD conditioning;
- symmetry, balance, and quasi-isotropy flags.

The default M60J transverse and thermal data contain estimates, so all default laminate results are marked `PublicationReady=NO`. The module is static CLT screening, not transient composite TIV.

### 3.10 Hub–beam/SADA coupling

The v25 model is a planar free-hub/beam/SADA modal screening model. It retains a hub rotation DOF and beam-root rotation DOF connected by a rotational spring, retains then excludes the rigid rotation mode, and tracks the cantilever first bending mode with mass-weighted MAC. Kinetic participation is calculated from the exact block-diagonal mass matrix and must close to 100%.

Positive hub inertia and SADA stiffness must be supplied. No zero-inertia fallback is allowed. This module does not claim a full reproduction of Jiang et al.; full reproduction requires 6-DOF rigid-body motion, the full SADA matrix, translational coupling, spacecraft geometry, orbital thermal input, and time-domain attitude response.

### 3.11 Linear stability baseline

`compute_linear_stability_v25.m` supplies only the damped mechanical baseline of the current linear model. It evaluates the generalized eigenvalues of the structural system and reports decay rates/frequencies produced by the assembled mass, damping, and stiffness matrices. It deliberately does **not** fabricate a thermal-stiffness Jacobian, a nonlinear basin boundary, or a thermal-flutter threshold. Consequently, the growth/event module may report measured envelope growth or decay from a transient simulation, but a positive fitted growth rate is not promoted to “thermal flutter” unless a separately implemented and validated thermoelastic stability model supports that conclusion.

## 4. Independent numerical audit of the baseline equations

The following values were recomputed independently from the MATLAB source equations. They are not a MATLAB runtime test.

| Quantity | Audited value |
|---|---:|
| Exact annular area | 1.5950415681e-5 m^2 |
| Exact second moment Iy | 9.3076906130e-10 m^4 |
| Beam mass | 0.6608113663 kg |
| First screening frequency | 0.0557474341 Hz |
| Second screening frequency | 0.2497906522 Hz |
| Conductive thermal time | 25.2637246555 s |
| Classical Boley number | 8.8491616883 |
| Classical DAF | 1.1122903473 |
| Euler cantilever load | 12.6900706579 N |
| Gravity root axial load | 55.5325595033 N |
| Root load / Euler load | 4.3760638534 |
| Vertical-tension frequency | 0.1054415978 Hz |
| Orbit/ground frequency ratio | 0.5287043754 |
| Compression screening | unstable |
| Default hub/SADA tracked frequency | 0.0774871055 Hz |
| Hub/cantilever frequency ratio | 1.3899672123 |
| Hub-mode MAC | 0.9094129773 |
| Hub kinetic participation | 66.61631949% |
| Beam kinetic participation | 33.38368051% |

Finite-Sun, circular beta=0 eclipse audit:

| Case | Period (s) | Umbra (s) | Single penumbra (s) |
|---|---:|---:|---:|
| LEO 508 km | 5686.885 | 2135.359 | 8.418 |
| SSO 600 km | 5801.232 | 2120.675 | 8.588 |
| MEO 20200 km | 43121.890 | 3262.583 | 63.833 |
| Standard GEO 35786 km | 86163.990 | 4037.279 | 127.548 |

The CSV files and full audit statement are under `results_v25/`.

## 5. SCI output standard

All v25 exporters use:

- Times New Roman;
- white background and inward ticks;
- compact panel labels;
- vector PDF;
- 600-dpi TIFF and PNG;
- raw CSV data next to every figure;
- curves/markers for parameter scans and bars only when discrete decomposition is clearer.

Exporters are supplied for Boley, material, orbit, gravity, separation, sensitivity, multi-radiation, composite CLT, hub–beam, and growth/event analyses.

## 6. What is not yet a validated result

The following must not be used as a publication claim until MATLAB tests and source-case reproduction pass:

- transient temperature/displacement amplitudes generated by the v25 solver;
- FEM-extracted effective TCT and actual DAF;
- separation values for the four heat-flux models;
- fitted growth rates and critical parameter crossings;
- full material TIV ranking;
- full composite TIV response;
- full spacecraft attitude disturbance under Hub–Beam coupling;
- horizontal/suspension gravity correction.

## 7. Recommended acceptance sequence

1. Run dependency and static tests.
2. Run baseline transient validation.
3. Perform time-step and mesh convergence.
4. Reproduce the Wang 2022 specimens and effective-TCT table using exact source parameters.
5. Reproduce the independent gravity specimen before applying the model to the current 5.91 m structure.
6. Only describe Jiang LEO/GEO/DRO cases as a full reproduction after implementing the complete rigid-flexible-thermal spacecraft model.
7. Replace estimated CFRP lamina properties with traceable data before publication use.
