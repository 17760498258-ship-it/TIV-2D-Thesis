# TIV v25 Delivery Manifest

## Entry points

- `run_v25.m` — deterministic command entry.
- `ThermalResponseAnalysisSystem_v25.m` — GUI.
- `run_v25_analysis_suite.m` — analysis and SCI export suite.
- `tiv_startup_v25.m` — path/dependency audit.

## Core physics

- `performThermalAnalysis_Enhanced_v25.m`
- `solve_structural_modes_v25.m`
- `evaluate_boley_v25.m`
- `compute_heat_flux_profile_v25.m`
- `material_database_v25.m`
- `orbit_presets_v25.m`
- `compute_eclipse_circular_v25.m`
- `laminate_CLT_v25.m`
- `compute_hub_beam_v25.m`
- `compute_linear_stability_v25.m`

## Analysis modules

- Boley, material, orbit, gravity, separation, sensitivity, growth/event,
  multi-radiation, composite CLT, and hub–beam/SADA v25 functions.

## Validation and evidence

- `tests_v25/`
- `results_v25/STATIC_CODE_AUDIT.md`
- `results_v25/STATIC_NUMERICAL_AUDIT.md`
- `results_v25/*.csv`
- `docs/MATLAB_VALIDATION_REQUIRED.md`
- `SHA256SUMS.txt`

## Status

The package is a static-reviewed, literature-aware MATLAB candidate. MATLAB transient execution is required before publication use.
