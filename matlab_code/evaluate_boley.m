function boley = evaluate_boley(params, modal, thermalResult, options)
% evaluate_boley — Unified Boley number, DAF, and thermal time evaluation (v21)
%
% Single entry point for ALL Boley-related computations. Replaces the
% scattered inline calculations across the codebase.
%
% INPUT:
%   params        — standard parameter struct (from getAnalysisParameters)
%   modal         — from solve_structural_modes() (uses modal.frequencies(1))
%   thermalResult — (optional) from performThermalAnalysis_Enhanced()
%   options       — (optional) struct with fields:
%     .use_exp_tau      — use experimental tau calibration (default: false)
%     .tau_exp          — experimental thermal time [s] (default: 23.5)
%     .use_fem_tau      — extract tau from FEM TD data (default: false if no thermalResult)
%
% OUTPUT:
%   boley — struct with fields:
%     .definition        — 'B = omega1 * tau' (always this definition)
%     .source            — primary literature reference
%     .f1                — first natural frequency [Hz]
%     .omega1            — first angular frequency [rad/s]
%     .tau_th_cond       — conductive TCT [s] (ρcR²/k)
%     .tau_th_rad        — radiative correction term [1/s]
%     .tau_th_classical  — classical TCT [s] (conduction + radiation)
%     .tau_r             — heat flux rise time [s]
%     .tau_eff_analytical— analytical effective TCT [s] (RSS approx)
%     .tau_eff_fem       — FEM-extracted effective TCT [s] (from TD data, NaN if unavailable)
%     .B_classical       — classical Boley: omega1 * tau_th_classical
%     .B_effective_analytical — analytical effective Boley: omega1 * tau_eff_analytical
%     .B_effective_fem   — FEM-extracted effective Boley: omega1 * tau_eff_fem
%     .DAF_theory_classical  — theoretical DAF from classical B
%     .DAF_theory_analytical — theoretical DAF from analytical effective B
%     .DAF_fem_extracted — DAF extracted from FEM time history (NaN if unavailable)
%     .T_ss              — estimated steady-state temperature [K]
%     .response_type     — classification: 'strong-dynamic' | 'transitional' | 'quasi-static'
%     .validity          — validity notes
%
% REFERENCE:
%   Boley (1972): Approximate analyses of thermally induced vibrations
%   Wang et al. (2022) Acta Astronautica 192:341-350:
%     B=omega1*TCT and an FEM temperature-difference-based effective time
%     are used. Source is confirmed; the exact equation number must be
%     checked against the rendered local PDF before paper citation.
%
% ENGINEERING APPROXIMATION (code-defined, not from Wang 2022):
%   tau_eff_analytical = √(τ_th² + τ_r²)  — RSS combination
%   This is a reasonable engineering estimate but differs from Wang 2022's
%   statistical Teff extraction method. Use B_effective_fem for accurate
%   comparison with Wang 2022 methodology.
%
% THRESHOLDS (Boley 1956, 1972):
%   B < 1:    strong dynamic effects (inertia-dominated)
%   1 < B < 10: transitional region
%   B > 10:   quasi-static dominated
%   NOTE: B=1 is a TRANSITION indicator, NOT a flutter threshold.

if nargin < 3, thermalResult = []; end
if nargin < 4, options = struct(); end

%% ── Default options ──────────────────────────────────────────────────
if ~isfield(options, 'use_exp_tau'),    options.use_exp_tau = false; end
if ~isfield(options, 'tau_exp'),        options.tau_exp = 23.5; end
if ~isfield(options, 'use_fem_tau'),    options.use_fem_tau = false; end
if ~isfield(options, 'use_linearized_radiation')
    options.use_linearized_radiation = false;
end

%% ── Extract parameters ───────────────────────────────────────────────
rho   = params.rho;
c_val = params.c;
k_val = params.k;
D     = params.d;
t     = params.thick;
eps   = params.epsilon;
T0    = params.T0;

% Use unified modal frequencies
f1    = modal.frequencies(1);
omega1 = modal.omega(1);

% Use unified cross-section
R = modal.D / 2;
sigma_SB = 5.67e-8;

%% ── Material with temperature dependence ─────────────────────────────
mat_name = 'User';
use_temp_dep = false;
T_eval = 293;
if isfield(params, 'material_name'), mat_name = params.material_name; end
if isfield(params, 'use_temp_dependent') && params.use_temp_dependent
    use_temp_dep = true;
    T_eval = max(T0, 100);
end
if use_temp_dep
    mt = material_database(mat_name, T_eval);
    rho = mt.rho; c_val = mt.c; k_val = mt.k; eps = mt.epsilon;
end

%% ── Classical thermal characteristic time ────────────────────────────
% Conduction time scale: ρcR²/k  (Boley 1956)
tau_cond = rho * c_val * R^2 / k_val;

% Radiative linearization at a source-aware screening temperature.
a_sr = 0.5;
if isfield(params,'solar_absorptivity'), a_sr=params.solar_absorptivity;
elseif isfield(params,'alpha_solar'), a_sr=params.alpha_solar;
elseif isfield(params,'absorptivity'), a_sr=params.absorptivity;
end
I_sun = params.heat_flux_max;
if isfield(params, 'vsun')
    ex = [1; 0; 0];
    vsun = params.vsun / norm(params.vsun);
    sin_theta = max(sin(acos(min(max(dot(ex, vsun), -1), 1))), 0.01);
else
    sin_theta = 0.866;  % ~60°
end
flux_semantics = 'applied_boundary_flux';
if isfield(params,'flux_semantics')
    flux_semantics = lower(char(string(params.flux_semantics)));
end
if contains(flux_semantics,'incident')
    q_boundary = a_sr*I_sun;
else
    q_boundary = I_sun;
end
T_solar = q_boundary * sin_theta / (pi * eps * sigma_SB);
T_ss = max((T_solar + max(T0, 2.7)^4)^0.25, T0 + 1);

rad_coeff = 4 * sigma_SB * eps * T_ss^3 / (rho * c_val * t);

% Keep the classical conductive scale distinct from the optional
% code-defined linearized-radiation correction.
tau_th_classical = tau_cond;
tau_th_combined = 1/(1/tau_cond+rad_coeff);

%% ── Experimental calibration (Fan et al. 2020) ───────────────────────
tau_th_calibrated = tau_th_classical;
tau_source = 'CLASSICAL_CONDUCTION';
if options.use_exp_tau && options.tau_exp > 0
    tau_th_calibrated = options.tau_exp;
    tau_source = 'EXPERIMENTAL_CALIBRATION';
elseif isfield(params, 'use_exp_tau') && params.use_exp_tau
    if isfield(params, 'tau_exp') && params.tau_exp > 0
        tau_th_calibrated = params.tau_exp;
        tau_source = 'EXPERIMENTAL_CALIBRATION';
    end
elseif options.use_linearized_radiation
    tau_th_calibrated = tau_th_combined;
    tau_source = 'CONDUCTION_PLUS_LINEARIZED_RADIATION';
end

%% ── Rise time ────────────────────────────────────────────────────────
if isfield(params, 'heat_flux_rise_time')
    tau_r = params.heat_flux_rise_time;
else
    tau_r = 100;
end

%% ── Analytical effective TCT (ENGINEERING APPROXIMATION) ─────────────
% RSS combination: τ_eff ≈ √(τ_th² + τ_r²)
% NOTE: This is NOT the Wang 2022 method. Wang 2022 extracts Teff from
% FEM temperature difference statistics. This RSS formula is a reasonable
% engineering estimate for cases without FEM thermal data.
tau_eff_analytical = sqrt(tau_th_calibrated^2 + tau_r^2);

%% ── FEM-extracted effective TCT ──────────────────────────────────────
tau_eff_fem = NaN;
if ~isempty(thermalResult) && options.use_fem_tau
    % Wang 2022 method: extract effective TCT from temperature difference
    % time history by statistical analysis (fitting exponential/rise time)
    [Tcs_hist,time_hist] = localThermalHistory(thermalResult,params);
    if ~isempty(Tcs_hist) && mod(size(Tcs_hist,2),4)==0
        tip_section = Tcs_hist(:,end-3:end);
        TD = max(tip_section,[],2)-min(tip_section,[],2);
        start_time = localField(params,'heat_flux_start_time',time_hist(1));
        pre = time_hist <= start_time;
        if any(pre), TD0=median(TD(pre)); else, TD0=TD(1); end
        nTail=max(3,round(0.1*numel(TD)));
        TDfinal=median(TD(end-nTail+1:end));
        delta=TDfinal-TD0;
        if abs(delta)>1e-6
            idx_63=find(time_hist>=start_time & ...
                sign(delta).*(TD-TD0)>=0.632*abs(delta),1,'first');
            if ~isempty(idx_63)
                tau_eff_fem=max(time_hist(idx_63)-start_time,0);
            end
        end
    end
end

%% ── Boley numbers ────────────────────────────────────────────────────
B_classical            = omega1 * tau_th_classical;
B_reference            = omega1 * tau_th_calibrated;
B_effective_analytical = omega1 * tau_eff_analytical;
B_effective_fem        = omega1 * tau_eff_fem;  % NaN if unavailable

%% ── Dynamic Amplification Factors ────────────────────────────────────
% Theoretical DAF from Boley (1956): DAF = 1 + 1/√(1+B²)
% Valid for: step/rapid heat flux, linear Euler-Bernoulli beam
% Boley (1972) extends to approximate non-step fluxes
DAF_theory_classical    = 1 + 1 / sqrt(1 + B_classical^2);
DAF_theory_reference    = 1 + 1 / sqrt(1 + B_reference^2);
DAF_theory_analytical   = 1 + 1 / sqrt(1 + B_effective_analytical^2);

% FEM-extracted DAF (if thermal result available)
DAF_fem_extracted = NaN;
if ~isempty(thermalResult)
    if isfield(thermalResult,'displacement_info') && ...
            isfield(thermalResult.displacement_info,'amplification_factor')
        DAF_fem_extracted = thermalResult.displacement_info.amplification_factor;
    elseif isfield(thermalResult,'u_fem') && isfield(thermalResult,'u_quasi_static')
        tip_disp=thermalResult.u_fem(end-3,:);
        tip_qs=thermalResult.u_quasi_static(:).';
        if numel(tip_disp)==numel(tip_qs) && max(abs(tip_qs))>1e-12
            DAF_fem_extracted=max(abs(tip_disp))/max(abs(tip_qs));
        end
    end
end

%% ── Response type classification ─────────────────────────────────────
% Use analytical effective Boley (most conservative without FEM data)
B_for_classification = B_effective_analytical;
if ~isnan(B_effective_fem)
    B_for_classification = B_effective_fem;
end

if B_for_classification < 1
    resp_type = 'strong-dynamic';
elseif B_for_classification < 10
    resp_type = 'transitional';
else
    resp_type = 'quasi-static';
end

%% ── Output assembly ──────────────────────────────────────────────────
boley.definition              = 'B = omega1 * tau';
boley.source_primary          = 'Boley (1956, 1972); Wang et al. (2022) Acta Astronautica 192:341-350';
boley.f1                      = f1;
boley.omega1                  = omega1;
boley.tau_th_cond             = tau_cond;
boley.tau_th_rad              = rad_coeff;
boley.tau_th_classical        = tau_th_classical;
boley.tau_th_combined         = tau_th_combined;
boley.tau_th_calibrated       = tau_th_calibrated;
boley.tau_source              = tau_source;
boley.tau_r                   = tau_r;
boley.tau_eff_analytical      = tau_eff_analytical;
boley.tau_eff_fem             = tau_eff_fem;
boley.B_classical             = B_classical;
boley.B_reference             = B_reference;
boley.B_effective_analytical  = B_effective_analytical;
boley.B_effective_fem         = B_effective_fem;
boley.DAF_theory_classical    = DAF_theory_classical;
boley.DAF_theory_reference    = DAF_theory_reference;
boley.DAF_theory_analytical   = DAF_theory_analytical;
boley.DAF_fem_extracted       = DAF_fem_extracted;
boley.T_ss                    = T_ss;
boley.response_type           = resp_type;
boley.material_name           = mat_name;
boley.use_temp_dep            = use_temp_dep;
boley.T_eval                  = T_eval;
boley.flux_semantics          = flux_semantics;
boley.q_boundary_screening    = q_boundary;
boley.is_calibrated           = (options.use_exp_tau || ...
    (isfield(params,'use_exp_tau') && params.use_exp_tau));
boley.calib_factor            = tau_th_calibrated / max(tau_th_classical, 1e-6);

% Validity notes
boley.validity = sprintf(['B=%s. ', ...
    'DAF formula valid for step/rapid heat flux on linear Euler-Bernoulli beam. ', ...
    'RSS tau_eff is engineering approx (not Wang 2022 exact method). ', ...
    'B=1 is transition indicator, not flutter threshold.'], ...
    boley.response_type);
boley.units = struct('f1','Hz','omega1','rad/s','time','s', ...
    'heat_flux','W/m^2','temperature','K','Boley','1','DAF','1');
boley.model_scope = ...
    'First-mode linear beam screening; RSS is code-defined and FEM validation is case-specific.';
end

function [Tcs,time] = localThermalHistory(s,params)
Tcs=[]; time=[];
if isfield(s,'T_cs'), Tcs=s.T_cs; end
if isfield(s,'t'), time=s.t(:); end
if isempty(Tcs) && isfield(s,'results') && isfield(s.results,'temperature') && ...
        isfield(s.results.temperature,'cross_section')
    Tcs=s.results.temperature.cross_section;
end
if isempty(time) && isfield(s,'results') && isfield(s.results,'time')
    time=s.results.time(:);
end
if ~isempty(Tcs) && isempty(time)
    time=(0:size(Tcs,1)-1)'*params.dt;
end
if ~isempty(Tcs) && size(Tcs,1)~=numel(time)
    Tcs=[]; time=[];
end
end

function v = localField(s,name,defaultValue)
if isfield(s,name) && ~isempty(s.(name)), v=s.(name); else, v=defaultValue; end
end
