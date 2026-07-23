function result = unified_result_structure(module_name)
% unified_result_structure — Standard result container for all 10 modules (v24)
% All values in SI units. Display conversions done only at GUI/export layer.
% No module may define its own conflicting field names.

if nargin < 1, module_name = 'unknown'; end

result = struct();

%% ── Metadata ───────────────────────────────────────────────────────────
result.meta = struct();
result.meta.module = module_name;
result.meta.analysis_level = 'SCREENING_ONLY';  % SCREENING_ONLY | LITERATURE_REPLAY | FEM_VERIFIED
result.meta.model_type = '1D_Euler_Bernoulli_beam';  % +closed/open, +composite_CLT, +hub_beam
result.meta.reference = '';
result.meta.assumptions = {};
result.meta.validation_status = 'UNVERIFIED';  % UNVERIFIED | PARTIALLY_VERIFIED | VERIFIED | INVALID
result.meta.is_screening = true;
result.meta.is_literature_replay = false;
result.meta.is_fem = false;
result.meta.data_quality = 'PRELIMINARY';  % PRELIMINARY | SCREENING | ESTIMATED | LITERATURE_VERIFIED
result.meta.warnings = {};
result.meta.errors = {};

%% ── Units (all SI) ─────────────────────────────────────────────────────
result.units = struct();
result.units.length = 'm';
result.units.mass = 'kg';
result.units.time = 's';
result.units.temperature = 'K';
result.units.force = 'N';
result.units.pressure = 'Pa';
result.units.frequency = 'Hz';
result.units.angle = 'rad';
result.units.heat_flux = 'W/m^2';
result.units.thermal_conductivity = 'W/(m*K)';
result.units.CTE = '1/K';
result.units.damping_ratio = 'dimensionless';

%% ── Input parameters (as-recorded from user/GUI) ───────────────────────
result.input = struct();
result.input.geometry = struct('L', NaN, 'D', NaN, 't', NaN, 'ne', NaN, ...
    'A', NaN, 'Iy', NaN, 'cross_section_type', 'closed');
result.input.material = struct('E', NaN, 'rho', NaN, 'nu', NaN, ...
    'k', NaN, 'c', NaN, 'alpha', NaN, 'epsilon', NaN, ...
    'material_name', 'UNSPECIFIED', 'material_source', 'UNSPECIFIED');
result.input.thermal = struct('heat_flux_max', NaN, 'heat_flux_mode', 'constant', ...
    'heat_flux_rise_time', NaN, 'heat_flux_start_time', NaN, ...
    'T0', NaN);
result.input.structural = struct('Mtip', NaN, 'Jtip', NaN, 'zeta', NaN, ...
    'damping_type', 'modal');
result.input.orbit = struct('orbit_preset', 'manual', 'orbit_period', NaN, ...
    'shadow_ratio', NaN, 'penumbra_s', NaN, ...
    'vsun', [NaN; NaN; NaN]);
result.input.solver = struct('dt', NaN, 't_end', NaN, 'use_adaptive_dt', false);
result.input.coupling = struct('is_coupled', false, 'include_gravity', false, ...
    'I_hub', NaN, 'k_sada_6x6', NaN(6));

%% ── Thermal results ────────────────────────────────────────────────────
result.thermal = struct();
result.thermal.t = [];
result.thermal.T_field = [];
result.thermal.DeltaT_cross_section = [];
result.thermal.thermal_moment = [];
result.thermal.tau_T = NaN;  % thermal characteristic time [s]
result.thermal.tau_eff = NaN;
result.thermal.Q_incident = [];
result.thermal.Q_absorbed = [];
result.thermal.Q_net = [];
result.thermal.T_steady_state = NaN;

%% ── Structural results ─────────────────────────────────────────────────
result.structural = struct();
result.structural.frequencies = [];
result.structural.omega = [];
result.structural.modes = [];
result.structural.f1 = NaN;
result.structural.T1 = NaN;
result.structural.K = [];
result.structural.M = [];
result.structural.C = [];

%% ── Quasi-static response ──────────────────────────────────────────────
result.quasi_static = struct();
result.quasi_static.t = [];
result.quasi_static.u_qs = [];  % physical quasi-static separation [m]
result.quasi_static.RMS_qs = NaN;
result.quasi_static.peak_qs = NaN;
result.quasi_static.method = 'PHYSICAL_QUASISTATIC';

%% ── Dynamic response ───────────────────────────────────────────────────
result.dynamic = struct();
result.dynamic.t = [];
result.dynamic.u_total = [];
result.dynamic.u_dyn = [];
result.dynamic.RMS_dyn = NaN;
result.dynamic.peak_to_peak_dyn = NaN;
result.dynamic.cycle_amplitude = [];
result.dynamic.cycle_time = [];
result.dynamic.reconstruction_error = NaN;
result.dynamic.separation_method = 'PHYSICAL_QUASISTATIC';

%% ── Metrics ────────────────────────────────────────────────────────────
result.metrics = struct();
result.metrics.Boley = NaN;
result.metrics.Boley_definition = 'omega1 * tau_eff (ENGINEERING_RSS_SCREENING)';
result.metrics.DAF_analytic = NaN;
result.metrics.DAF_FEM = NaN;
result.metrics.eta = NaN;  % RMS_dyn / RMS_qs
result.metrics.gamma = NaN;  % growth rate [1/s]
result.metrics.gamma_CI_low = NaN;
result.metrics.gamma_CI_high = NaN;
result.metrics.gamma_R2 = NaN;
result.metrics.gamma10_pct = NaN;
result.metrics.t_event = NaN;
result.metrics.event_observed = false;
result.metrics.censored = true;

%% ── Validation ─────────────────────────────────────────────────────────
result.validation = struct();
result.validation.literature_case = '';
result.validation.paper_value = NaN;
result.validation.code_value = NaN;
result.validation.relative_error = NaN;
result.validation.pass_tolerance = NaN;
result.validation.status = 'NOT_VALIDATED';
result.validation.note = '';

%% ── Diagnostics ────────────────────────────────────────────────────────
result.diagnostics = struct();
result.diagnostics.convergence = struct('dt_converged', false, 'ne_converged', false);
result.diagnostics.mass_matrix_rank = NaN;
result.diagnostics.mass_positive_definite = false;
result.diagnostics.energy_drift = NaN;
result.diagnostics.MAC = NaN;
result.diagnostics.silent_fallback_used = false;
result.diagnostics.runtime_s = NaN;
end
