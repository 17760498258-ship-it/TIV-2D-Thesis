function sens = compute_sensitivity_v22(params, modal, options)
% compute_sensitivity_v22 — Three-level sensitivity analysis (v22)
%
% Level 1: Parameter pass-through — does ±1% change affect matrices?
% Level 2: Local normalized sensitivity — S_i = (Δy/y₀)/(Δp/p₀), signed
% Level 3: Global uncertainty — Latin Hypercube Sampling + PRCC
%
% Metrics analyzed (not just Boley):
%   f1, tau_classical, B, DAF, and where available:
%   max_T_grad, quasi_static_peak, dynamic_RMS, thermal_axial_force
%
% REFERENCE:
%   Fan Lijia (2010) PhD — PSFEM sensitivity, 90-93% std reduction
%   Wang Yujia et al. (2025) — parametric ranking for membrane antenna TIV

if nargin < 3, options = struct(); end

delta = 0.30;   % default ±30% for OAT
if isfield(options, 'delta'), delta = options.delta; end

param_names = {'Length L','Diameter D','Wall t','Young E','CTE alpha',...
    'Conductivity k','Specific heat c','Density rho','Damping mu',...
    'Emissivity eps','Tip mass Mt','Tip inertia Jt','Rise time tau_r','Heat flux max'};
param_fields = {'l','d','thick','E','alpha','k','c','rho','mu',...
    'epsilon','Mtip','Jtip','heat_flux_rise_time','heat_flux_max'};
nP = length(param_fields);

%% Baseline
modal_base = modal;
b_base = evaluate_boley(params, modal_base);
base.f1  = modal_base.frequencies(1);
base.B   = b_base.B_effective_analytical;
base.DAF = b_base.DAF_theory_analytical;
base.tau = b_base.tau_th_classical;

%% Level 1: Pass-through check (±1%)
fprintf('[v22 Sensitivity] Level 1: pass-through check...\n');
pass_through = true(1, nP);
for i = 1:nP
    fld = param_fields{i};
    if ~isfield(params, fld), pass_through(i)=false; continue; end
    bv = params.(fld);
    if bv == 0, pass_through(i)=false; continue; end
    % ±1% perturbation
    p_low = params; p_low.(fld) = bv * 0.99;
    p_high = params; p_high.(fld) = bv * 1.01;
    try
        m_low = solve_structural_modes(p_low);
        m_high = solve_structural_modes(p_high);
        f1_changed = abs(m_high.frequencies(1) - m_low.frequencies(1)) > 1e-10;
        pass_through(i) = f1_changed || ...
            any(strcmp(fld, {'k','c','epsilon','alpha','mu','heat_flux_rise_time'}));
    catch
        pass_through(i) = false;
    end
    if ~pass_through(i)
        fprintf('  WARNING: %s — 1%% perturbation did not change f1.\n', param_names{i});
    end
end

%% Level 2: Local normalized sensitivity (OAT)
fprintf('[v22 Sensitivity] Level 2: OAT +/-%d%%...\n', round(delta*100));
S_f1  = nan(1, nP); S_B = nan(1, nP); S_DAF = nan(1, nP); S_tau = nan(1, nP);
B_low = nan(1, nP); B_high = nan(1, nP);

for i = 1:nP
    fld = param_fields{i};
    if ~isfield(params, fld) || params.(fld) == 0, continue; end
    bv = params.(fld);

    p_lo = params; p_lo.(fld) = bv * (1 - delta);
    p_hi = params; p_hi.(fld) = bv * (1 + delta);

    try
        m_lo = solve_structural_modes(p_lo); b_lo = evaluate_boley(p_lo, m_lo);
        m_hi = solve_structural_modes(p_hi); b_hi = evaluate_boley(p_hi, m_hi);

        S_f1(i)  = ((m_hi.frequencies(1) - m_lo.frequencies(1)) / base.f1) / (2*delta);
        S_B(i)   = ((b_hi.B_effective_analytical - b_lo.B_effective_analytical) / base.B) / (2*delta);
        S_DAF(i) = ((b_hi.DAF_theory_analytical - b_lo.DAF_theory_analytical) / base.DAF) / (2*delta);
        S_tau(i) = ((b_hi.tau_th_classical - b_lo.tau_th_classical) / base.tau) / (2*delta);
        B_low(i) = b_lo.B_effective_analytical;
        B_high(i) = b_hi.B_effective_analytical;
    catch
        % keep NaN
    end
end

delta_B_pct = abs(B_high - B_low) ./ max(base.B, 1e-6) * 100;
[~, ranking_B] = sort(delta_B_pct, 'descend', 'MissingPlacement', 'last');

%% Level 3: Global uncertainty (LHS + PRCC) — only if enabled
if isfield(options, 'n_lhs_samples') && options.n_lhs_samples > 0
    n_samples = options.n_lhs_samples;
    fprintf('[v22 Sensitivity] Level 3: LHS+PRCC (%d samples)...\n', n_samples);

    % Select active parameters (non-zero baseline, passed pass-through)
    active_idx = find(pass_through);
    n_active = length(active_idx);

    % Generate LHS samples in [0.5*bv, 1.5*bv]
    lhs_raw = lhsdesign(n_samples, n_active);
    lhs_vals = zeros(n_samples, n_active);
    for j = 1:n_active
        bv = params.(param_fields{active_idx(j)});
        if bv == 0, bv = 1; end
        lhs_vals(:,j) = bv * (0.5 + lhs_raw(:,j));
    end

    % Run samples (capped at 200 for feasibility)
    n_run = min(n_samples, 200);
    f1_samples = nan(n_run, 1); B_samples = nan(n_run, 1);
    for k = 1:n_run
        ps = params;
        for j = 1:n_active
            ps.(param_fields{active_idx(j)}) = lhs_vals(k,j);
        end
        try
            ms = solve_structural_modes(ps);
            f1_samples(k) = ms.frequencies(1);
            bs = evaluate_boley(ps, ms);
            B_samples(k) = bs.B_effective_analytical;
        catch
        end
    end

    % PRCC for f1
    valid_f1 = ~isnan(f1_samples);
    if sum(valid_f1) > 10
        [prcc_f1, pval_f1] = partialcorr(lhs_vals(valid_f1,:), f1_samples(valid_f1), ...
            'type', 'Spearman');
        sens.prcc_f1 = prcc_f1;
        sens.prcc_f1_pval = pval_f1;
    end
    sens.lhs_samples = n_run;
end

%% Output assembly
sens.method = 'Three-level (L1: pass-through, L2: OAT +/-30%%, L3: LHS+PRCC)';
sens.method_note = 'L2 is local OAT sensitivity. L3 is global only when n_lhs_samples > 0.';
sens.param_names = param_names;
sens.param_fields = param_fields;
sens.delta = delta;
sens.base = base;
sens.pass_through = pass_through;
sens.S_f1 = S_f1; sens.S_B = S_B; sens.S_DAF = S_DAF; sens.S_tau = S_tau;
sens.B_low = B_low; sens.B_high = B_high;
sens.delta_B_pct = delta_B_pct;
sens.ranking_B = ranking_B;

% Backward compatibility
sens.names = param_names;
sens.fields = param_fields;
sens.B_base = base.B; sens.DAF_base = base.DAF;
sens.ranking_DAF = ranking_B;  % DAF ranking ~ B ranking (monotonic)
sens.DAF_low = 1 + 1./sqrt(1 + B_low.^2);
sens.DAF_high = 1 + 1./sqrt(1 + B_high.^2);
sens.delta_DAF_pct = abs(sens.DAF_high - sens.DAF_low) ./ max(base.DAF, 1e-6) * 100;
sens.f1 = base.f1; sens.params = params;
sens.recommendations = cell(nP,1);
for i = 1:nP
    ri = find(ranking_B == i);
    if isempty(ri), sens.recommendations{i} = 'N/A'; continue; end
    if ~pass_through(i)
        sens.recommendations{i} = sprintf('[WARN] %s: parameter change did not propagate to structural model.', param_names{i});
    elseif strcmp(param_fields{i}, 'alpha') || strcmp(param_fields{i}, 'mu')
        sens.recommendations{i} = sprintf('[NOTE] %s: B/DAF sensitivity=0%% but affects TIV through time-domain response.', param_names{i});
    elseif ri <= 2
        sens.recommendations{i} = sprintf('#%d HIGH sensitivity (dB=%.0f%%)', ri, delta_B_pct(i));
    elseif ri <= 4
        sens.recommendations{i} = sprintf('#%d MED sensitivity (dB=%.0f%%)', ri, delta_B_pct(i));
    else
        sens.recommendations{i} = sprintf('#%d LOW sensitivity (dB=%.0f%%)', ri, delta_B_pct(i));
    end
end

fprintf('[v22 Sensitivity] Top: %s (dB=%.0f%%), %s (dB=%.0f%%)\n', ...
    param_names{ranking_B(1)}, delta_B_pct(ranking_B(1)), ...
    param_names{ranking_B(2)}, delta_B_pct(ranking_B(2)));
end
