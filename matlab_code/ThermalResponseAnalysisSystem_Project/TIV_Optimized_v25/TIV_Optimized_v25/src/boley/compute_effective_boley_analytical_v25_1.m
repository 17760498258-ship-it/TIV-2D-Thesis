function eb = compute_effective_boley_analytical_v25_1(params, f1)
%COMPUTE_EFFECTIVE_BOLEY_ANALYTICAL_V25_1 Effective Boley parameter computation.
%
% Migrated from legacy compute_effective_boley_analytical_legacy_v21.m.
% Delegates to evaluate_boley_v25 (the canonical v25 Boley evaluator)
% and maps fields to the legacy interface for backward compatibility.
%
% This is an adapter layer. New code should call evaluate_boley_v25 directly.
%
% Inputs:
%   params - standard parameter struct
%   f1     - first natural frequency (Hz), used only for fallback path
%
% Output:
%   eb - struct with fields:
%       .tau_th        - thermal characteristic time (s)
%       .tau_r         - heat flux rise time (s)
%       .tau_eff       - effective TCT via RSS (s)
%       .B_classical   - Boley number (classical)
%       .B_effective   - Boley number (effective, RSS)
%       .DAF_classical - dynamic amplification factor (classical)
%       .DAF_effective - dynamic amplification factor (effective, RSS)
%       .f1, .omega1   - frequency info
%       .T_ss          - steady-state temperature (K)
%       .response_type - 'quasi-static' | 'transitional' | 'strong-dynamic'
%       .valid         - computation validity flag
%       .status        - 'VALID' | 'FALLBACK' | 'FAILED'
%       .source        - computation source description
%       .method        - method description
%       .assumptions   - key assumptions

eb = struct();
eb.valid = false;
eb.status = 'FAILED';
eb.source = 'v25.1 compute_effective_boley_analytical_v25_1';
eb.method = '';
eb.assumptions = '';

try
    modal = solve_structural_modes_v25(params);
    b = evaluate_boley_v25(params, modal);

    % Map to legacy field names
    eb.tau_th          = b.tau_th_classical;
    eb.tau_th_theory   = b.tau_th_classical;
    eb.tau_r           = b.tau_r;
    eb.tau_eff         = b.tau_eff_analytical;
    eb.B_classical     = b.B_classical;
    eb.B_effective     = b.B_effective_analytical;
    eb.DAF_classical   = b.DAF_theory_classical;
    eb.DAF_effective   = b.DAF_theory_analytical;
    eb.f1              = b.f1;
    eb.omega1          = b.omega1;
    eb.T_ss            = b.T_ss;
    eb.response_type   = b.response_type;
    eb.ratio_Beff_Bcla = b.B_effective_analytical / max(b.B_classical, 1e-6);
    eb.is_calibrated   = b.is_calibrated;
    eb.calib_factor    = b.calib_factor;
    eb.material_name   = b.material_name;
    eb.use_temp_dep    = b.use_temp_dep;
    eb.T_eval          = b.T_eval;
    eb.valid           = true;
    eb.status          = 'VALID';
    eb.method          = 'Delegated to evaluate_boley_v25 (canonical v25 evaluator)';
    eb.source          = 'evaluate_boley_v25 → compute_effective_boley_analytical_v25_1 adapter';
    eb.assumptions     = b.validity;

catch ME
    % Fallback: direct analytical computation (retained for robustness)
    eb = compute_effective_boley_analytical_fallback_v25_1(params, f1);
    eb.status = 'FALLBACK';
    eb.method = sprintf('FALLBACK (direct analytical). Primary method failed: %s', ME.message);
    eb.warning_message = ME.message;
end
end

function eb = compute_effective_boley_analytical_fallback_v25_1(params, f1)
%COMPUTE_EFFECTIVE_BOLEY_ANALYTICAL_FALLBACK_V25_1 Direct analytical fallback.
% Used when the primary evaluate_boley_v25 path fails.
% Results are marked as SCREENING_FALLBACK, not VALIDATED.

eb = struct();
eb.valid = true;
eb.status = 'SCREENING_FALLBACK';
eb.source = 'v25.1 fallback (direct analytical, not validated)';
eb.method = 'Direct analytical: tau_th from R^2/k, tau_eff via RSS, DAF = 1+1/sqrt(1+B^2)';
eb.assumptions = ['Conduction-only TCT. RSS approximation for effective TCT. ', ...
    'DAF formula from Boley (1972) with RSS time constant. ', ...
    'Fallback path — results are SCREENING only.'];

r   = params.rho;
cp  = params.c;
k   = params.k;
d   = params.d;
t   = params.thick;
eps_val = 0.13;
if isfield(params, 'epsilon'), eps_val = params.epsilon; end
T0  = params.T0;
R   = d / 2;
sig = 5.670374419e-8;
omega1 = 2 * pi * f1;

% Classical conductive TCT
tc = r * cp * R^2 / k;

% Radiation-linearized TCT (engineering correction)
alpha_s = 0.5;
if isfield(params, 'alpha_solar'), alpha_s = params.alpha_solar; end
I_sun = params.heat_flux_max;

% Estimate steady-state temperature
T_rad4 = alpha_s * I_sun * 0.866025403784 / (pi * max(eps_val, 0.01) * sig);
T_ss = max((T_rad4 + max(T0, 2.7)^4)^0.25, T0 + 1);

rc = 4 * sig * eps_val * T_ss^3 / (r * cp * t);

% Parallel combination
if rc < 1 / tc * 0.1
    tau_th = tc;
else
    tau_th = 1 / (1/tc + rc);
end

% Rise time
tau_r = 100;
if isfield(params, 'heat_flux_rise_time')
    tau_r = max(0, double(params.heat_flux_rise_time));
end
if isfield(params, 'heat_flux_mode') && any(strcmpi(params.heat_flux_mode, {'step', 'constant'}))
    tau_r = 0;
end

tau_eff = hypot(tau_th, tau_r);

eb.tau_th        = tau_th;
eb.tau_th_theory = tau_th;
eb.tau_r         = tau_r;
eb.tau_eff       = tau_eff;
eb.B_classical   = omega1 * tau_th;
eb.B_effective   = omega1 * tau_eff;
eb.DAF_classical = 1 + 1 / sqrt(1 + eb.B_classical^2);
eb.DAF_effective = 1 + 1 / sqrt(1 + eb.B_effective^2);
eb.f1            = f1;
eb.omega1        = omega1;
eb.T_ss          = T_ss;
eb.ratio_Beff_Bcla = eb.B_effective / max(eb.B_classical, 1e-6);
eb.is_calibrated = false;
eb.calib_factor  = 1;
eb.material_name = 'User';
eb.use_temp_dep  = false;
eb.T_eval        = 293;

if eb.B_effective > 10
    eb.response_type = 'quasi-static';
elseif eb.B_effective > 1
    eb.response_type = 'transitional';
else
    eb.response_type = 'strong-dynamic';
end
end
