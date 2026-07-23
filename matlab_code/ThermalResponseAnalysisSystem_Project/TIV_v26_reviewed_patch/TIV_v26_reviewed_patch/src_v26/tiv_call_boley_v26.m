function b = tiv_call_boley_v26(params, modal, thermalResult, options)
%TIV_CALL_BOLEY_V26 Resolve the unified Boley evaluator.

if nargin < 3
    thermalResult = [];
end
if nargin < 4
    options = struct();
end

if exist('evaluate_boley_v25','file') == 2
    b = evaluate_boley_v25(params, modal, thermalResult, options);
elseif exist('evaluate_boley','file') == 2
    b = evaluate_boley(params, modal, thermalResult, options);
else
    b = local_fallback(params, modal);
end

b = normalize_fields(b, params, modal);
end

function b = local_fallback(params, modal)
% Conservative fallback using the conductive circular-section time scale.
required = {'rho','c','k','d'};
for i = 1:numel(required)
    if ~isfield(params,required{i}) || ~isfinite(params.(required{i}))
        error('TIV:v26:MissingBoleyInput', ...
            'Missing Boley input: %s.', required{i});
    end
end

radius = params.d/2;
tau = params.rho*params.c*radius^2/params.k;
omega = 2*pi*modal.frequencies(1);
tauR = 0;
if isfield(params,'heat_flux_rise_time') && isfinite(params.heat_flux_rise_time)
    tauR = max(params.heat_flux_rise_time,0);
end
tauEff = hypot(tau,tauR);

b = struct();
b.definition = 'B = omega1*tau';
b.f1 = modal.frequencies(1);
b.omega1 = omega;
b.tau_th_classical = tau;
b.tau_eff_analytical = tauEff;
b.B_classical = omega*tau;
b.B_effective_analytical = omega*tauEff;
b.DAF_theory_classical = 1 + 1/sqrt(1+b.B_classical^2);
b.DAF_theory_analytical = 1 + 1/sqrt(1+b.B_effective_analytical^2);
b.DAF_fem_extracted = NaN;
b.validity = 'Conductive circular-section fallback; screening only.';
end

function b = normalize_fields(b, params, modal)
f1 = modal.frequencies(1);
omega = 2*pi*f1;

if ~isfield(b,'f1') || ~isfinite(b.f1), b.f1 = f1; end
if ~isfield(b,'omega1') || ~isfinite(b.omega1), b.omega1 = omega; end

if isfield(b,'tau_th_classical')
    tau = b.tau_th_classical;
elseif isfield(b,'tau_th_cond')
    tau = b.tau_th_cond;
elseif isfield(b,'tau_th')
    tau = b.tau_th;
else
    radius = params.d/2;
    tau = params.rho*params.c*radius^2/params.k;
end

if ~isscalar(tau) || ~isfinite(tau) || tau <= 0
    error('TIV:v26:InvalidThermalTime', ...
        'The Boley evaluator returned an invalid thermal time.');
end
b.tau_th_classical = tau;

if isfield(params,'heat_flux_rise_time') && isfinite(params.heat_flux_rise_time)
    tauR = max(params.heat_flux_rise_time,0);
else
    tauR = 0;
end

if ~isfield(b,'tau_eff_analytical') || ~isfinite(b.tau_eff_analytical)
    b.tau_eff_analytical = hypot(tau,tauR);
end
if ~isfield(b,'B_classical') || ~isfinite(b.B_classical)
    b.B_classical = omega*tau;
end
if ~isfield(b,'B_effective_analytical') || ~isfinite(b.B_effective_analytical)
    b.B_effective_analytical = omega*b.tau_eff_analytical;
end
if ~isfield(b,'DAF_theory_classical') || ~isfinite(b.DAF_theory_classical)
    b.DAF_theory_classical = 1 + 1/sqrt(1+b.B_classical^2);
end
if ~isfield(b,'DAF_theory_analytical') || ~isfinite(b.DAF_theory_analytical)
    b.DAF_theory_analytical = 1 + 1/sqrt(1+b.B_effective_analytical^2);
end
if ~isfield(b,'DAF_fem_extracted')
    b.DAF_fem_extracted = NaN;
end
end
