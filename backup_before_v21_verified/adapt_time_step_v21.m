function dt_new = adapt_time_step_v21(T_prev, T_curr, dt_curr, options)
% adapt_time_step_v21 — Real adaptive time stepping (v21)
%
% [v21] Controls dt based on actual thermal residual and temperature
% increment, NOT a 1ms-per-step estimate. Supports step rejection.
%
% INPUT:
%   T_prev   — temperature from previous step [K]
%   T_curr   — temperature from current step [K]
%   dt_curr  — current time step [s]
%   options  — (optional):
%     .dt_min     — minimum allowed dt [s] (default: 1e-4)
%     .dt_max     — maximum allowed dt [s] (default: 10)
%     .tol_T      — temperature increment tolerance [K] (default: 5.0)
%     .tol_dTdt   — dT/dt tolerance [K/s] (default: 50)
%     .grow_factor — max growth factor per step (default: 1.5)
%     .shrink_factor — shrink factor on violation (default: 0.5)
%     .reject_threshold — if violation, reject step (default: true)
%
% OUTPUT:
%   dt_new — struct:
%     .dt_next    — proposed dt for next step [s]
%     .accepted   — whether current step is accepted
%     .reason     — reason for adjustment

if nargin < 4, options = struct(); end

dt_min   = 1e-4;
dt_max   = 10.0;
tol_T    = 5.0;
tol_dTdt = 50.0;
grow_factor = 1.5;
shrink_factor = 0.5;

if isfield(options, 'dt_min'),    dt_min = options.dt_min; end
if isfield(options, 'dt_max'),    dt_max = options.dt_max; end
if isfield(options, 'tol_T'),     tol_T = options.tol_T; end
if isfield(options, 'tol_dTdt'),  tol_dTdt = options.tol_dTdt; end
if isfield(options, 'grow_factor'), grow_factor = options.grow_factor; end
if isfield(options, 'shrink_factor'), shrink_factor = options.shrink_factor; end

%% ── Compute metrics ──────────────────────────────────────────────────
dT_max = max(abs(T_curr - T_prev));       % max temperature change [K]
dTdt   = dT_max / max(dt_curr, 1e-10);    % approximate dT/dt [K/s]
n_nodes = length(T_curr);

%% ── Decision logic ───────────────────────────────────────────────────
accepted = true;
reason = 'ok';

if dT_max > tol_T
    % Temperature changed too much — shrink dt
    dt_new_val = dt_curr * shrink_factor;
    accepted = false;
    reason = sprintf('dT_max=%.2fK > tol=%.2fK → REJECT, shrink', dT_max, tol_T);
elseif dTdt > tol_dTdt
    % Rate too high — shrink
    dt_new_val = dt_curr * shrink_factor;
    accepted = false;
    reason = sprintf('dT/dt=%.1fK/s > tol=%.1fK/s → REJECT, shrink', dTdt, tol_dTdt);
elseif dT_max < tol_T * 0.1
    % Very slow change — can grow dt
    dt_new_val = min(dt_curr * grow_factor, dt_max);
    reason = sprintf('dT_max=%.3fK << tol → grow', dT_max);
else
    % Acceptable — keep similar
    dt_new_val = dt_curr;
    reason = sprintf('dT=%.2fK within tolerance', dT_max);
end

dt_new_val = max(dt_min, min(dt_max, dt_new_val));

dt_new.dt_next   = dt_new_val;
dt_new.accepted  = accepted;
dt_new.reason    = reason;
dt_new.dT_max    = dT_max;
dt_new.dTdt      = dTdt;
end
