# Changelog v25

## Core architecture

- Added deterministic startup, dependency audit, default parameters, model manifest, and test suite.
- Standardized v25 entry points and compatibility wrappers.
- Added an analysis suite that exports MAT, CSV, PDF, TIFF, PNG, and FIG outputs.

## Physics and numerical changes

- Unified exact annular section properties.
- Added mass-normalized planar modal solver with eigen-residual reporting.
- Separated classical, RSS-screening, and FEM-extracted Boley quantities.
- Removed attribution of the RSS time to the Wang effective-TCT method.
- Rebuilt orbit presets with explicit source/geometry/flux semantics.
- Replaced empirical gravity frequency scaling with a variable-axial-force geometric-stiffness model.
- Disabled moving-average quasi-static fallback.
- Reframed escape analysis as growth rate plus user-defined threshold event.
- Separated applied boundary flux from incident irradiance and emitted radiation.
- Rebuilt CLT with explicit Qbar and full ABD thermal solution.
- Rebuilt Hub–Beam as a planar finite-element root-compliance/SADA modal model with MAC tracking.
- Replaced zero damping in non-coupled response with user-defined modal damping converted to Rayleigh damping.
- Removed silent Newmark state-freezing after non-finite steps.

## Data-quality changes

- Be–Cu incomplete data return missing values instead of a guessed modulus.
- CFRP estimates are excluded from isotropic material rankings.
- SSO/MEO heat-flux values are not fabricated when only geometry is available.
- Horizontal and suspension gravity results return `NOT_MODELED` without required inputs.

## Visualization

- Times New Roman journal styling.
- Vector PDF and 600-dpi TIFF/PNG.
- Raw CSV export.
- Curves/markers replace unnecessary columns for continuous parameter scans.
