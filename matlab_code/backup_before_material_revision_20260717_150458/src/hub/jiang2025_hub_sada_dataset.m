function data = jiang2025_hub_sada_dataset()
% jiang2025_hub_sada_dataset — Jiang et al. (2025) satellite & SADA parameters
%
% SOURCE: Jiang et al. (2025) "Thermally Induced Satellite Vibrations:
%   Rigid-Flexible-Thermal Coupling in LEO, GEO, and DRO" (AST)
%
% All values from the paper. Missing values marked explicitly.
% DO NOT automatically fill missing values with defaults.

data = struct();
data.source = 'Jiang et al. (2025) AST';
data.version = 'v24 — literature values only, no fabricated data';
data.date_extracted = '2026-07-17';

%% ── Satellite (Hub) ────────────────────────────────────────────────────
data.satellite = struct();
data.satellite.mass = 300;  % kg
data.satellite.mass_source = 'Jiang 2025, Section 2.1';

% Center of mass in satellite body frame [m]
data.satellite.center = [-1.123, 0.0042, 0.0013];
data.satellite.center_source = 'Jiang 2025 — relative to geometric center';

% Inertia tensor [kg·m²] in satellite body frame
% NOTE: Jiang 2025 reports [130, 0.7, 0.8; 0.7, 72, 0.5; 0.8, 0.5, 122]
% Sign convention: positive products per standard spacecraft dynamics (verify)
data.satellite.inertia = [130, 0.7, 0.8;
                           0.7, 72,  0.5;
                           0.8, 0.5, 122];
data.satellite.inertia_source = 'Jiang 2025, Section 2.1';
data.satellite.inertia_sign_note = 'Product signs follow Jiang paper. Positive convention assumed: I_xy = -∫xy dm (verify against spacecraft dynamics standard).';

%% ── Single Solar Array Wing ────────────────────────────────────────────
data.singleWing = struct();
data.singleWing.mass = 10.14;  % kg
data.singleWing.mass_source = 'Jiang 2025, Section 2.2';

data.singleWing.center = [0.019, 2.6372, 0.0005];  % [m]
data.singleWing.center_source = 'Jiang 2025, Section 2.2';

data.singleWing.inertia = [83.33, 0.104, 0.0131;
                            0.104, 0.522, 0.0038;
                            0.0131, 0.0038, 82.81];  % [kg·m²]
data.singleWing.inertia_source = 'Jiang 2025, Section 2.2';

data.singleWing.target_f1 = 0.2;  % [Hz]
data.singleWing.number_of_constraint_modes = 5;
data.singleWing.design_goal = 'Fundamental bending mode at 0.2 Hz';

%% ── SADA (Solar Array Drive Assembly) ──────────────────────────────────
data.SADA = struct();
% Local stiffness: [Kx, Ky, Kz, K_rx, K_ry, K_rz]
% Units: [N/m, N/m, N/m, N·m/rad, N·m/rad, N·m/rad]
data.SADA.K_local = diag([1e7, 1e7, 1e7, 5000, 50, 5000]);
data.SADA.K_local_source = 'Jiang 2025 — SADA local stiffness matrix';
data.SADA.K_local_note = ['Rx=5000 Nm/rad (bending about x-axis). ', ...
    'Ry=50 Nm/rad (torsion about SADA rotation axis — SOFTEST direction). ', ...
    'Rz=5000 Nm/rad (bending about z-axis). ', ...
    'Tx,Ty,Tz=1e7 N/m (translational — very stiff).'];

data.SADA.Rx = 5000;  % N·m/rad
data.SADA.Ry = 50;    % N·m/rad — THIS IS THE KEY SOFT DIRECTION
data.SADA.Rz = 5000;  % N·m/rad

%% ── Orbit ──────────────────────────────────────────────────────────────
data.orbit = struct();
data.orbit.LEO_height_km = 508;
data.orbit.LEO_period_s = 5687;
data.orbit.LEO_umbra_s = 2146;
data.orbit.LEO_penumbra_s = 9;
data.orbit.solar_flux_Wm2 = 964.4;  % NOT 1372 — this is the effective LEO value from Jiang
data.orbit.earth_IR_Wm2 = 165.2;
data.orbit.albedo_Wm2 = 280.7;
data.orbit.source = 'Jiang 2025, Table 1';

%% ── Materials (from Jiang 2025 references) ─────────────────────────────
data.materials = struct();
data.materials.note = 'Jiang 2025 uses typical spacecraft materials. Exact values from cited references.';
% The paper references specific material databases — these would be in the paper's references
data.materials.solar_array_face_sheet = 'CFRP composite (M60J or equivalent)';
data.materials.hub_structure = 'Aluminum alloy';

%% ── Missing Data (explicitly stated) ────────────────────────────────────
data.missing = struct();
data.missing.damping_matrix = 'Not provided in Jiang 2025. Modal damping must be assumed or calibrated.';
data.missing.constraint_mode_shapes = 'Not provided. Must be computed from solar array FEM.';
data.missing.modal_mass_normalization = 'Not provided. Assume mass-normalized per standard FEM.';
data.missing.joint_nonlinearity = 'SADA joint may have nonlinear stiffness. Jiang only provides linear 6x6.';
data.missing.temperature_data = 'Not provided. Must be solved from transient thermal FEM.';

data.warning = ['This dataset contains ONLY literature values from Jiang et al. (2025). ', ...
    'Missing fields are explicitly marked. DO NOT fabricate values. ', ...
    'For the CURRENT_STRUCTURE_METHOD_APPLICATION mode, use the active GUI beam parameters instead.'];
end
