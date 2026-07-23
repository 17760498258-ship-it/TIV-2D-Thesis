# ThermalResponseAnalysisSystem v25 — Literature-Aware Reviewed Candidate

This package is a reviewed and reorganized candidate for one-dimensional thermally induced vibration (TIV) analysis of a thin-walled circular beam. It separates:

- literature equations and literature-replay cases;
- code-defined engineering screening approximations;
- solver-derived quantities;
- unimplemented or insufficiently parameterized models.

It does **not** silently replace failed calculations with zeros, moving averages, pseudoinverse solutions, or undocumented default material/orbit data.

## Quick start in MATLAB

```matlab
cd('<path-to>/TIV_Optimized_v25')
tiv_startup_v25

% Static/core tests
Rstatic = run_v25('static-tests');

% Static analysis suite + SCI exports
S = run_v25('suite');

% MATLAB transient validation
Rall = run_v25('all-tests');

% GUI
run_v25('gui');
```

For the complete transient suite:

```matlab
S = run_v25('suite-transient');
```

## Main entries

- `ThermalResponseAnalysisSystem_v25.m` — reviewed GUI.
- `run_v25.m` — deterministic entry point.
- `run_v25_analysis_suite.m` — reproducible computations and SCI exports.
- `tiv_startup_v25.m` — dependency audit and path setup.
- `tests_v25/run_all_tests_v25.m` — static and transient validation.

## SCI figure output

The v25 exporters use Times New Roman, white backgrounds, inward ticks, vector PDF, and 600-dpi TIFF/PNG. Raw CSV data are exported alongside figures.

## Evidence levels

- `LITERATURE_REPLAY`: the values reproduce a named source case without claiming generality.
- `REPRESENTATIVE_GEOMETRY`: geometry-only engineering example.
- `SCREENING_ONLY`: time-scale/property/modal screening, not final TIV response.
- `METHOD_IMPLEMENTED_NOT_EXPERIMENTALLY_VALIDATED`: equations implemented but not yet validated for the current structure.
- `NOT_MODELED`: the required physical inputs/model are absent; no surrogate result is fabricated.

Read `docs/OPTIMIZATION_REPORT_v25.md` and `docs/MATLAB_VALIDATION_REQUIRED.md` before using any result in a paper.
