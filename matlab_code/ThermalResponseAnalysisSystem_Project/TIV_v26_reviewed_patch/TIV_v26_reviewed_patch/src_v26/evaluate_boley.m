function b = evaluate_boley(params, modal, thermalResult, options)
%EVALUATE_BOLEY Backward-compatible, traceable Boley screening evaluator.
% The analytical RSS field is a screening approximation. A FEM-derived DAF
% remains NaN unless a valid transient result explicitly supplies it.
if nargin < 2 || isempty(modal), modal = solve_structural_modes_v26(params); end
if nargin < 3, thermalResult = []; end
if nargin < 4, options = struct(); end %#ok<NASGU>
required = {'rho','c','k','d'};
for i = 1:numel(required)
    if ~isfield(params,required{i}) || ~isscalar(params.(required{i})) || ...
            ~isfinite(params.(required{i})) || params.(required{i}) <= 0
        error('TIV:v26:BoleyInput','Missing/invalid Boley input: %s.',required{i});
    end
end
f1 = modal.frequencies(1);
omega1 = 2*pi*f1;
R = params.d/2;
tauTh = params.rho*params.c*R^2/params.k;
tauR = 0;
if isfield(params,'heat_flux_rise_time') && isfinite(params.heat_flux_rise_time)
    tauR = max(params.heat_flux_rise_time,0);
end
tauRSS = hypot(tauTh,tauR);
Bcla = omega1*tauTh;
Brss = omega1*tauRSS;
b = struct();
b.definition = 'B = omega_1 tau_th';
b.f1 = f1;
b.omega1 = omega1;
b.tau_th_classical = tauTh;
b.tau_th_cond = tauTh;
b.tau_r = tauR;
b.tau_eff_analytical = tauRSS;
b.B_classical = Bcla;
b.B_effective_analytical = Brss;
b.DAF_theory_classical = 1 + 1/sqrt(1+Bcla^2);
b.DAF_theory_analytical = 1 + 1/sqrt(1+Brss^2);
b.DAF_fem_extracted = NaN;
b.analysis_level = 'RSS_SCREENING_ONLY';
b.validity = ['Classical conductive circular-section time scale plus ', ...
    'explicit RSS rise-time screening; not a transient FEM result.'];
if isstruct(thermalResult) && isfield(thermalResult,'DAF_fem_extracted') && ...
        isscalar(thermalResult.DAF_fem_extracted) && isfinite(thermalResult.DAF_fem_extracted)
    b.DAF_fem_extracted = thermalResult.DAF_fem_extracted;
end
end
