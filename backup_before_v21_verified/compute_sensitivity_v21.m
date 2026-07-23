function sens = compute_sensitivity_v21(params, modal, options)
% compute_sensitivity_v21 — Local sensitivity analysis (v21)
%
% [v21] Properly named: OAT (One-At-A-Time) local sensitivity.
% Each parameter perturbation triggers full recomputation of:
%   A, Iy, J, G, K, M, f1, tau, B, DAF
%
% Sensitivity: Sx = (Δy/y) / (Δx/x)  — dimensionless, signed.
%
% INPUT:
%   params  — baseline parameter struct
%   modal   — from solve_structural_modes()
%   options — (optional):
%     .delta    — perturbation fraction (default: 0.30, i.e. ±30%)
%     .metrics  — cell array of metric names (default: {'f1','B','DAF'})
%
% OUTPUT:
%   sens — struct with fields for each metric (vectors per parameter)

if nargin < 3, options = struct(); end

delta = 0.30;
if isfield(options, 'delta'), delta = options.delta; end

param_names = {'Length L', 'Diameter D', 'Wall thickness t', 'Young modulus E', ...
    'CTE alpha', 'Conductivity k', 'Damping mu', 'Rise time tau_r'};
param_fields = {'l', 'd', 'thick', 'E', 'alpha', 'k', 'mu', 'heat_flux_rise_time'};
nP = length(param_fields);

% ── Baseline ──────────────────────────────────────────────────────────
modal_base = modal;
b_base = evaluate_boley(params, modal_base);
base.f1  = modal_base.frequencies(1);
base.B   = b_base.B_effective_analytical;
base.DAF = b_base.DAF_theory_analytical;
base.tau = b_base.tau_th_classical;

% ── Scan ──────────────────────────────────────────────────────────────
S_f1  = zeros(1, nP);
S_B   = zeros(1, nP);
S_DAF = zeros(1, nP);
S_tau = zeros(1, nP);
B_low  = zeros(1, nP);
B_high = zeros(1, nP);

for i = 1:nP
    fld = param_fields{i};
    if ~isfield(params, fld), continue; end
    base_val = params.(fld);
    if base_val == 0, continue; end

    % ── Lower bound ───────────────────────────────────────────────────
    p_low = params;
    p_low.(fld) = base_val * (1 - delta);
    % [v21] Recompute ALL dependent quantities
    if strcmp(fld, 'd') || strcmp(fld, 'thick')
        p_low.A = [];  % let solve_structural_modes recompute
    end
    m_low = solve_structural_modes(p_low);
    b_low = evaluate_boley(p_low, m_low);
    B_low(i) = b_low.B_effective_analytical;

    % ── Upper bound ───────────────────────────────────────────────────
    p_high = params;
    p_high.(fld) = base_val * (1 + delta);
    if strcmp(fld, 'd') || strcmp(fld, 'thick')
        p_high.A = [];
    end
    m_high = solve_structural_modes(p_high);
    b_high = evaluate_boley(p_high, m_high);
    B_high(i) = b_high.B_effective_analytical;

    % ── Signed sensitivity (normalized) ───────────────────────────────
    S_f1(i)  = ((m_high.frequencies(1) - m_low.frequencies(1)) / base.f1) / (2*delta);
    S_B(i)   = ((b_high.B_effective_analytical - b_low.B_effective_analytical) / base.B) / (2*delta);
    S_DAF(i) = ((b_high.DAF_theory_analytical - b_low.DAF_theory_analytical) / base.DAF) / (2*delta);
    S_tau(i) = ((b_high.tau_th_classical - b_low.tau_th_classical) / base.tau) / (2*delta);
end

%% ── Output ────────────────────────────────────────────────────────────
sens.method = 'OAT local sensitivity (One-At-A-Time, ±30%%)';
sens.method_warning = 'NOT Sobol/Morris/global sensitivity. Valid only near baseline.';
sens.param_names = param_names;
sens.param_fields = param_fields;
sens.delta = delta;
sens.base = base;
sens.S_f1  = S_f1;
sens.S_B   = S_B;
sens.S_DAF = S_DAF;
sens.S_tau = S_tau;
sens.B_low  = B_low;
sens.B_high = B_high;

% Ranking by |S_B| (absolute sensitivity for Boley)
[~, rank_B] = sort(abs(S_B), 'descend');
sens.rank_B = rank_B;
sens.ranked_names_B = param_names(rank_B);
fprintf('[v21 Sensitivity] OAT ±%d%%. Top: %s (S_B=%.2f), %s (S_B=%.2f)\n', ...
    round(delta*100), param_names{rank_B(1)}, S_B(rank_B(1)), ...
    param_names{rank_B(2)}, S_B(rank_B(2)));
end
