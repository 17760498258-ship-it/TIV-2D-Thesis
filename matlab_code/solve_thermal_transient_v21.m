function thermal = solve_thermal_transient_v21(params, modal, options)
% solve_thermal_transient_v21 — 1D transient thermal solver (v21)
%
% [v21] Complete rewrite: backward Euler (implicit), Newton iteration
% for T⁴ radiation term, proper convergence criteria.
%
% GOVERNING EQUATION (1D beam, lumped-capacitance per cross-section):
%   ρ·c·A · ∂T/∂t = k·A · ∂²T/∂x² + Q_solar(x,t) - Q_rad(x,T)
%   Q_rad = ε·σ·P · (T⁴ - T_space⁴)      ← radiation to deep space
%
% where:
%   A  = cross-sectional area [m²]
%   P  = perimeter = π·D [m]
%   Q_solar = α_s·I(t)·sin(θ)·P/π       ← absorbed solar (projected area)
%
% DISCRETIZATION: Backward Euler (θ=1.0) with Newton iteration
%   [M/Δt + θ·K + θ·K_rad(Tⁿ⁺¹)] · Tⁿ⁺¹ =
%   [M/Δt - (1-θ)·K - (1-θ)·K_rad(Tⁿ)] · Tⁿ + Qⁿ⁺¹
%
% INPUT:
%   params  — standard parameter struct
%   modal   — from solve_structural_modes()
%   options — (optional):
%     .dt            — time step [s] (default: params.dt)
%     .t_end         — simulation end time [s] (default: params.t_end)
%     .theta         — time integration: 1.0=backward Euler, 0.5=Crank-Nicolson
%     .max_iter      — max Newton iterations per step (default: 20)
%     .rtol          — relative tolerance (default: 1e-6)
%     .atol          — absolute tolerance [K] (default: 1e-4)
%     .heat_flux_fcn — function handle Q(t) [W/m²] (default: from heatFluxModel)
%     .verbose       — print convergence info (default: false)
%
% OUTPUT:
%   thermal — struct:
%     .t         — time vector [s] (Nt × 1)
%     .T         — temperature field [K] (Nx × Nt)
%     .T_mean    — mean temperature [K] (Nt × 1)
%     .T_grad    — tip-to-root temperature difference [K] (Nt × 1)
%     .Q_abs     — absorbed heat flux history [W/m²] (Nt × 1)
%     .residuals — max residual per step [K]
%     .iterations — Newton iterations per step
%     .converged — whether all steps converged
%     .energy_balance — total energy balance residual [J]

if nargin < 3, options = struct(); end

%% ── Options ──────────────────────────────────────────────────────────
dt      = params.dt;
t_end   = params.t_end;
theta   = 1.0;  % backward Euler (stable for any dt)
max_iter = 20;
rtol    = 1e-6;
atol    = 1e-4;
verbose = false;

if isfield(options, 'dt'),      dt = options.dt; end
if isfield(options, 't_end'),   t_end = options.t_end; end
if isfield(options, 'theta'),   theta = options.theta; end
if isfield(options, 'max_iter'), max_iter = options.max_iter; end
if isfield(options, 'rtol'),    rtol = options.rtol; end
if isfield(options, 'atol'),    atol = options.atol; end
if isfield(options, 'verbose'), verbose = options.verbose; end

%% ── Geometry and material ────────────────────────────────────────────
L   = modal.L;
A   = modal.A;
D   = modal.D;
P   = pi * D;  % perimeter [m]
ne  = modal.ne;
rho = modal.rho;
c_val = params.c;
k_val = params.k;
eps  = params.epsilon;    % emissivity
T0   = params.T0;         % initial temperature [K]
T_space = 2.7;            % deep space background [K]

% ── Absorptivities [v21] ─────────────────────────────────────────────
alpha_solar  = 0.5;   % solar absorptivity (default)
alpha_IR     = 0.5;   % Earth IR absorptivity
alpha_albedo = 0.5;   % albedo absorptivity

% Temperature-dependent material
use_temp_dep = false;
if isfield(params, 'use_temp_dependent') && params.use_temp_dependent
    use_temp_dep = true;
end
mat_name = 'User';
if isfield(params, 'material_name'), mat_name = params.material_name; end

%% ── Spatial discretization ───────────────────────────────────────────
% 1D: n_nodes = ne + 1, node spacing Le = L/ne
n_nodes = ne + 1;
Le = L / ne;
x_nodes = linspace(0, L, n_nodes)';

% FEM: 1D linear heat conduction element
% Element matrices: K_local = (kA/Le)*[1 -1; -1 1], M_local = (ρcALe/6)*[2 1; 1 2]
K_cond_global = zeros(n_nodes);
M_global = zeros(n_nodes);

for i = 1:ne
    idx = [i, i+1];
    K_cond_global(idx, idx) = K_cond_global(idx, idx) + (k_val * A / Le) * [1, -1; -1, 1];
    M_global(idx, idx) = M_global(idx, idx) + (rho * c_val * A * Le / 6) * [2, 1; 1, 2];
end

% ── Boundary condition: insulated at root (x=0), radiation at tip and surface
% Root: ∂T/∂x = 0 (already satisfied by FEM assembly)
% Surface: radiation loss distributed along beam
% The radiation boundary condition enters via the RHS (not K matrix directly)

%% ── Heat flux model ─────────────────────────────────────────────────
heat_flux_mode = 'constant';
if isfield(params, 'heat_flux_mode'), heat_flux_mode = params.heat_flux_mode; end

I_max   = params.heat_flux_max;
tau_r   = params.heat_flux_rise_time;
t_start = 0;
if isfield(params, 'heat_flux_start_time'), t_start = params.heat_flux_start_time; end

% ── Solar incidence angle ─────────────────────────────────────────────
sin_theta_val = 0.866;  % ~60° default
if isfield(params, 'vsun')
    ex = [1; 0; 0];
    vsun = params.vsun(:) / norm(params.vsun(:));
    sin_theta_val = max(sin(acos(min(max(dot(ex, vsun), -1), 1))), 0.01);
end

% Absorbed solar flux [W/m] along beam
q_absorbed_per_length = @(t) alpha_solar * I_max * heat_flux_profile(t, heat_flux_mode, tau_r, t_start) ...
    * sin_theta_val * D;  % D = projected width [m]

sigma_SB = 5.67e-8;

%% ── Time integration ─────────────────────────────────────────────────
Nt = floor(t_end / dt) + 1;
t = (0:Nt-1)' * dt;

T = zeros(n_nodes, Nt);
T(:, 1) = T0;

residuals = zeros(Nt-1, 1);
iterations = zeros(Nt-1, 1);
Q_abs_hist = zeros(Nt, 1);
Q_abs_hist(1) = q_absorbed_per_length(0);

converged_all = true;

for n = 1:Nt-1
    t_n   = t(n);
    t_np1 = t(n+1);
    T_n   = T(:, n);

    % ── Heat flux at t_{n+1} ──────────────────────────────────────────
    q_abs = q_absorbed_per_length(t_np1);
    Q_abs_hist(n+1) = q_abs;
    Q_vec = q_abs * ones(n_nodes, 1);  % [W/m] distributed

    % ── Update material properties with temperature ────────────────────
    if use_temp_dep
        T_avg = mean(T_n);
        mt = material_database(mat_name, max(T_avg, 4));
        k_eff = mt.k;
        c_eff = mt.c;
        rho_eff = mt.rho;
        % Rebuild K_cond and M with updated properties
        K_cond_global = zeros(n_nodes);
        M_global = zeros(n_nodes);
        for i = 1:ne
            idx = [i, i+1];
            K_cond_global(idx, idx) = K_cond_global(idx, idx) + (k_eff * A / Le) * [1, -1; -1, 1];
            M_global(idx, idx) = M_global(idx, idx) + (rho_eff * c_eff * A * Le / 6) * [2, 1; 1, 2];
        end
    end

    % ── Predictor: explicit step for initial guess ────────────────────
    T_guess = T_n;  % start from previous step

    % ── Newton iteration for T⁴ radiation term ────────────────────────
    converged = false;
    for iter = 1:max_iter
        % Radiation term at current guess: q_rad = εσP(T⁴ - T_space⁴)
        % For each node, the radiation heat loss is: εσP·(T_i⁴ - T_space⁴) [W/m]
        % Linearized: q_rad(T) ≈ q_rad(T_guess) + ∂q_rad/∂T · (T - T_guess)
        % ∂q_rad/∂T = 4εσP·T_guess³

        T_cube = T_guess.^3;
        T_quad = T_guess.^4;
        rad_flux   = eps * sigma_SB * P * (T_quad - T_space^4);  % [W/m] per node
        rad_jacob  = 4 * eps * sigma_SB * P .* T_cube;           % [W/(m·K)] per node
        K_rad_diag = diag(rad_jacob);                              % diagonal radiation Jacobian

        % ── Assemble LHS and RHS ──────────────────────────────────────
        % Backward Euler: (M/Δt + θ·K_cond + θ·K_rad)·T^{k+1} =
        %   (M/Δt - (1-θ)·K_cond)·T^n + Q + K_rad·T_guess - rad_flux(T_guess) + θ·K_rad·T_guess
        LHS = M_global/dt + theta * K_cond_global + theta * K_rad_diag;
        RHS = (M_global/dt - (1-theta)*K_cond_global) * T_n ...
            + Q_vec ...
            - rad_flux ...
            + K_rad_diag * T_guess;  % Newton linearization contribution

        % ── Boundary condition: insulated at root ─────────────────────
        % (already satisfied — no flux BC needed for homogeneous Neumann)

        % ── Solve ─────────────────────────────────────────────────────
        T_new = LHS \ RHS;

        % ── Convergence check ─────────────────────────────────────────
        delta_T = norm(T_new - T_guess);
        rel_change = delta_T / max(norm(T_new), 1e-10);
        if delta_T < atol || rel_change < rtol
            converged = true;
            break;
        end

        T_guess = T_new;
    end

    % ── Check for non-convergence ─────────────────────────────────────
    if ~converged
        converged_all = false;
        if verbose
            warning('[v21 Thermal] Newton did not converge at t=%.2fs after %d iterations. delta_T=%.2e', ...
                t_np1, max_iter, delta_T);
        end
    end

    % ── Temperature clipping safety ────────────────────────────────────
    % [v21] Only clip to absolute physical minimum (CMB temperature)
    T_new = max(T_new, 2.7);
    if any(T_new > 1e4)
        warning('[v21 Thermal] Temperature exceeds 10000K at t=%.2fs — likely numerical instability.', t_np1);
    end

    T(:, n+1) = T_new;
    residuals(n) = norm(LHS * T_new - RHS);
    iterations(n) = iter;
end

%% ── Derived quantities ───────────────────────────────────────────────
T_mean = mean(T, 1)';
T_grad = T(end, :)' - T(1, :)';  % tip minus root temperature difference

% ── Energy balance check ──────────────────────────────────────────────
% Total absorbed = ∫Q_abs dt
% Total radiated = ∫εσP(T⁴ - T_space⁴) dt
% Change in internal energy = ρcA∫(T_final - T_initial) dx
Q_absorbed_total = sum(Q_abs_hist) * dt * L;  % [J]
E_internal_change = rho * c_val * A * sum(T(:,end) - T(:,1)) * Le;  % [J]
Q_radiated_total = 0;
for n = 1:Nt
    T_quad = T(:,n).^4;
    Q_radiated_total = Q_radiated_total + sum(eps * sigma_SB * P * (T_quad - T_space^4)) * Le * dt;
end
energy_balance = Q_absorbed_total - Q_radiated_total - E_internal_change;

%% ── Output assembly ──────────────────────────────────────────────────
thermal.t       = t;
thermal.T       = T;
thermal.T_mean  = T_mean;
thermal.T_grad  = T_grad;
thermal.Q_abs   = Q_abs_hist;
thermal.residuals = residuals;
thermal.iterations = iterations;
thermal.converged = converged_all;
thermal.energy_balance = energy_balance;
thermal.n_nodes  = n_nodes;
thermal.ne       = ne;
thermal.dt       = dt;
thermal.theta    = theta;
thermal.T_space  = T_space;
thermal.alpha_solar = alpha_solar;

fprintf('[v21 Thermal] Steps=%d, converged=%d, max_iter=%d, energy_bal=%.2e J\n', ...
    Nt-1, converged_all, max(iterations), energy_balance);
end

%% ── Local: heat flux temporal profile ────────────────────────────────
function q_frac = heat_flux_profile(t, mode, tau_r, t_start)
% Returns fraction of max heat flux [0, 1] at time t
if t < t_start
    q_frac = 0;
    return;
end
t_rel = t - t_start;
switch lower(mode)
    case {'step', 'constant'}
        q_frac = 1.0;
    case {'ramp', 'linear'}
        if t_rel < tau_r
            q_frac = t_rel / tau_r;
        else
            q_frac = 1.0;
        end
    case 'sinusoidal'
        if t_rel < tau_r
            q_frac = sin(pi/2 * t_rel / tau_r);
        else
            q_frac = 1.0;
        end
    case 'exponential'
        tauC = -tau_r / log(1 - 0.982);
        if t_rel < tau_r
            q_frac = 1 - exp(-t_rel / tauC);
        else
            q_frac = 1.0;
        end
    otherwise
        q_frac = 1.0;
end
end
