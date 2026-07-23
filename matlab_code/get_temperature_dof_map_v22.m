function map = get_temperature_dof_map_v22(thermal, modal, params)
% get_temperature_dof_map_v22 — Temperature DOF → physical mapping (v22)
%
% Maps FEM temperature degrees of freedom to physical quantities.
% For thin-walled tubes with Fourier expansion (Ding & Xue 2002):
%   Each node has: T_mean, T_1c (cosθ), T_1s (sinθ)
%   Cross-section temperature: T(θ) = T_mean + T_1c*cos(θ) + T_1s*sin(θ)
%   Section temperature DIFFERENCE: ΔT_cs = 2*sqrt(T_1c² + T_1s²)
%
% This is the temperature that drives thermal bending moment:
%   M_thermal = E*Iy*alpha*ΔT_cs / R
%
% REFERENCE:
%   Ding Y, Xue M (2002). Fourier-FEM for transient temperature
%   field of space thin-walled tube structures.
%
% INPUT:
%   thermal — from solve_thermal_transient_v21 or performThermalAnalysis_Enhanced
%   modal   — from solve_structural_modes
%   params  — standard parameter struct
%
% OUTPUT:
%   map — struct:
%     .n_nodes        — number of spatial nodes
%     .n_t            — number of time steps
%     .has_harmonics  — whether Fourier harmonics are available
%     .T_mean(node, t) — mean cross-section temperature [K]
%     .T_1c(node, t)  — first cosine harmonic [K] (NaN if unavailable)
%     .T_1s(node, t)  — first sine harmonic [K] (NaN if unavailable)
%     .delta_T_cs(node, t) — cross-section temperature difference [K]
%     .T_tip(t)       — tip temperature [K]
%     .T_root(t)      — root temperature [K]
%     .delta_T_axial(t) — tip-root mean temp difference [K]
%     .tau_63         — 63.2%% rise time from bending thermal moment [s]
%     .tau_63_valid   — whether 63.2%% extraction was valid

map = struct();
map.n_nodes = 0; map.n_t = 0; map.has_harmonics = false;
map.tau_63 = NaN; map.tau_63_valid = false;

%% Extract temperature data
if ~isfield(thermal, 'T') || isempty(thermal.T)
    map.warning = 'No temperature field available.';
    return;
end

T_all = thermal.T;  % [n_dof x n_t]
t_vec = thermal.t(:);
n_t = length(t_vec);
n_dof = size(T_all, 1);

% Determine node count: 1D thermal → n_nodes = n_dof (1 DOF per node)
% OR Fourier: 3 DOF per node (T_mean, T_1c, T_1s)
% Heuristic: if n_dof is divisible by 3, assume Fourier expansion
ne = modal.ne;
n_nodes_1d = ne + 1;
n_nodes_3dof = n_dof / 3;

if abs(n_nodes_3dof - round(n_nodes_3dof)) < 1e-10 && n_nodes_3dof == n_nodes_1d
    % Fourier expansion: 3 DOF per node
    map.has_harmonics = true;
    map.n_nodes = n_nodes_1d;
    map.n_t = n_t;

    % Extract by DOF group
    T_mean = T_all(1:3:end, :);   % DOF 1,4,7,... = mean temp
    T_1c   = T_all(2:3:end, :);   % DOF 2,5,8,... = cos harmonic
    T_1s   = T_all(3:3:end, :);   % DOF 3,6,9,... = sin harmonic

    map.T_mean = T_mean;
    map.T_1c   = T_1c;
    map.T_1s   = T_1s;

    % Cross-section temperature difference (bending-driving)
    delta_T_cs = 2 * sqrt(T_1c.^2 + T_1s.^2);
    map.delta_T_cs = delta_T_cs;

    % Tip and root (node 1 = root, node n_nodes = tip)
    map.T_tip  = T_mean(end, :)';
    map.T_root = T_mean(1, :)';
    map.delta_T_axial = map.T_tip - map.T_root;
    map.delta_T_cs_tip = delta_T_cs(end, :)';  % tip section TD

else
    % 1D thermal: 1 DOF per node (mean temperature only)
    map.has_harmonics = false;
    map.n_nodes = n_dof;
    map.n_t = n_t;
    map.T_mean = T_all;

    map.T_tip  = T_all(end, :)';
    map.T_root = T_all(1, :)';
    map.delta_T_axial = map.T_tip - map.T_root;

    % No harmonics available — cannot compute bending TD
    map.T_1c = nan(size(T_all));
    map.T_1s = nan(size(T_all));
    map.delta_T_cs = nan(size(T_all));
    map.delta_T_cs_tip = nan(n_t, 1);
    map.warning = '1D thermal only (no Fourier harmonics). Cross-section TD unavailable.';
end

%% 63.2%% effective thermal time (from bending thermal moment proxy)
% τ_63 = time to reach 63.2%% of steady-state ΔT_cs at the tip
% Only valid for monotonically increasing, non-periodic heating
if map.has_harmonics
    TD_tip = map.delta_T_cs_tip;
    TD_ss = TD_tip(end);  % steady-state value (last time point)

    if TD_ss > 1e-6  % meaningful steady state
        target = 0.632 * TD_ss;
        idx_63 = find(TD_tip >= target, 1, 'first');

        if ~isempty(idx_63) && idx_63 > 1 && idx_63 < n_t
            t_start = params.heat_flux_start_time;
            map.tau_63 = t_vec(idx_63) - t_start;
            map.tau_63_valid = true;
        elseif TD_tip(end) > 1.1 * TD_tip(1)
            % Still rising — 63.2%% not reached within simulation
            map.tau_63 = NaN;
            map.tau_63_valid = false;
            map.tau_63_warning = '63.2%% not reached within simulation time. Extend t_end.';
        end
    end
end
end
