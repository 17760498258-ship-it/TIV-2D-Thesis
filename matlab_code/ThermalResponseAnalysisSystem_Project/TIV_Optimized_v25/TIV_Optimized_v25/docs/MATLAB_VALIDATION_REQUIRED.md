# MATLAB Validation Required Before Publication

The current environment did not contain MATLAB or GNU Octave. The package therefore includes prepared tests, but no claim is made that the complete transient code has executed successfully in MATLAB.

## 1. Run in a clean MATLAB session

```matlab
restoredefaultpath
rehash toolboxcache
cd('<path-to>/TIV_Optimized_v25')
tiv_startup_v25

which ThermalResponseAnalysisSystem_v25 -all
which performThermalAnalysis_Enhanced_v25 -all
which solve_structural_modes_v25 -all
which evaluate_boley_v25 -all

Rstatic = run_v25('static-tests');
Rall = run_v25('all-tests');
```

No older v21–v24 function should appear before the v25 project path.

## 2. MATLAB Code Analyzer

```matlab
files = dir(fullfile(pwd,'**','*.m'));
for k = 1:numel(files)
    f = fullfile(files(k).folder,files(k).name);
    msg = checkcode(f,'-id');
    if ~isempty(msg)
        fprintf('\n%s\n',f);
        disp(struct2table(msg));
    end
end
```

Resolve syntax errors, undefined functions, and array-size warnings before numerical interpretation.

## 3. Minimum numerical acceptance criteria

### Modal analysis

- relative eigen-residual below 1e-8;
- mass-orthogonality off-diagonal norm below 1e-8 after normalization;
- no-tip-mass analytical first-frequency difference below 1% after mesh refinement.

### Time integration

Run `dt = 0.1, 0.05, 0.025 s`. Between the final two levels require approximately:

- peak total displacement change below 2%;
- quasi-static displacement change below 1%;
- dynamic RMS change below 2%;
- dominant frequency change below 1%;
- fitted growth rate confidence intervals to overlap.

### Mesh convergence

Run at least `ne = 10, 20, 40`. Between the final two levels require:

- first frequency change below 1%;
- peak temperature-difference change below 2%;
- peak displacement and dynamic RMS change below 2%.

### Separation identity

For every valid case:

```matlab
norm(u_total-u_qs-u_dyn)/norm(u_total) < 1e-10
```

and the mean-square reconstruction error must be near machine precision.

### Hub–beam

- positive-definite mass matrix;
- eigen-residual below 1e-8;
- MAC above 0.8 for reported tracked curves;
- kinetic-participation closure error below 1e-6%;
- no discontinuous mode switching without explicit branch identification.

## 4. Literature validation gates

### Wang et al. 2022

Use the exact 1.5 m and 2.0 m specimen geometry, 304SS properties, suspension conditions, measured heat-flux histories, and temperature-difference definition. Compare:

- average temperature;
- quasi-static displacement;
- first frequency;
- vibration amplitude;
- classical TCT/Boley/DAF;
- statistically extracted effective TCT/Boley/DAF;
- actual peak-to-quasi-static displacement ratio.

The RSS curve is not a substitute for this reproduction.

### Gravity study

Reproduce the independent 2.05 m specimen before transferring conclusions to the 5.91 m current structure. Frequency ratio and amplitude ratio are separate outputs.

### Jiang et al. 2025

A full reproduction requires the source spacecraft geometry, mass/inertia, panel properties, complete SADA matrix, translational coupling, orbit-dependent view factors, thermal solution, and time-domain attitude equations. The supplied planar Hub–Beam module is only a screening model.

## 5. Publication sign-off table

Do not mark a module “publication-ready” until all applicable cells are complete:

| Module | Code analyzer | Unit test | Mesh/dt convergence | Literature/experiment | Traceable data | Sign-off |
|---|---|---|---|---|---|---|
| Boley | | | | | | |
| Materials | | | | | | |
| Orbit | | | | | | |
| Gravity | | | | | | |
| Separation | | | | | | |
| Sensitivity | | | | | | |
| Growth/event | | | | | | |
| Radiation | | | | | | |
| Composite | | | | | | |
| Hub–Beam | | | | | | |
