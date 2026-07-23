function eb = evaluate_boley_from_frequency_v22(params, frequency, tau_override, options)
% evaluate_boley_from_frequency_v22 — Boley from EXPLICIT frequency (v22)
%
% [v22 CRITICAL FIX] Does NOT call solve_structural_modes internally.
% Uses the EXACT frequency passed in. This fixes the bug where
% compute_effective_boley_analytical(params, f_ground) and
% compute_effective_boley_analytical(params, f_orbit) both returned
% the same B because the function recomputed modal.frequencies(1).
%
% INPUT:
%   params        — standard parameter struct
%   frequency     — EXPLICIT frequency [Hz] (MUST be used directly)
%   tau_override  — (optional) override thermal characteristic time [s]
%   options       — (optional) .use_RSS (default: true)
%
% OUTPUT:
%   eb.frequency_used       — the frequency actually used [Hz]
%   eb.frequency_source     — 'user-specified'
%   eb.omega1               — angular frequency [rad/s]
%   eb.tau_classical        — classical tau_th [s]
%   eb.tau_RSS              — RSS effective tau [s]
%   eb.B_classical          — omega1 * tau_classical
%   eb.B_RSS                — omega1 * tau_RSS
%   eb.DAF_classical        — 1 + 1/sqrt(1+B_classical^2)
%   eb.DAF_RSS              — 1 + 1/sqrt(1+B_RSS^2)
%   eb.valid                — logical flag
%   eb.warning              — warning string (if any)

if nargin < 3, tau_override = []; end
if nargin < 4, options = struct(); end

eb = struct();
eb.valid = true;
eb.warning = '';
eb.frequency_used = frequency;
eb.frequency_source = 'user-specified';
eb.omega1 = 2 * pi * frequency;

%% Compute thermal characteristic time (same as evaluate_boley logic)
rho   = params.rho;
c_val = params.c;
k_val = params.k;
D     = params.d;
t     = params.thick;
eps   = params.epsilon;
T0    = params.T0;
R     = D / 2;
sigma_SB = 5.67e-8;

% Conduction time scale
tau_cond = rho * c_val * R^2 / k_val;

% Radiative correction
a_sr = 0.5;
I_sun = params.heat_flux_max;
sin_theta_val = 0.866;
if isfield(params, 'vsun')
    ex = [1;0;0];
    vsun_n = params.vsun(:) / norm(params.vsun(:));
    sin_theta_val = max(sin(acos(min(max(dot(ex,vsun_n),-1),1))), 0.01);
end
T_solar = a_sr * I_sun * sin_theta_val / (pi * eps * sigma_SB);
T_ss = max((T_solar + max(T0,2.7)^4)^0.25, T0+1);
rad_coeff = 4 * sigma_SB * eps * T_ss^3 / (rho * c_val * t);

if rad_coeff < 1/tau_cond * 0.1
    tau_classical = tau_cond;
else
    tau_classical = 1 / (1/tau_cond + rad_coeff);
end

% Override tau if specified (for gravity-corrected cases)
if ~isempty(tau_override)
    tau_classical = tau_override;
    eb.tau_source = 'user-override';
else
    eb.tau_source = 'computed-from-params';
end

%% Effective tau (RSS)
tau_r = params.heat_flux_rise_time;
if (strcmp(params.heat_flux_mode,'step') || strcmp(params.heat_flux_mode,'constant')) ...
        && params.heat_flux_rise_time <= 0.01
    tau_r = 1e-6;
end
tau_RSS = sqrt(tau_classical^2 + tau_r^2);

%% Boley numbers
eb.tau_classical = tau_classical;
eb.tau_RSS = tau_RSS;
eb.B_classical = eb.omega1 * tau_classical;
eb.B_RSS = eb.omega1 * tau_RSS;
eb.DAF_classical = 1 + 1 / sqrt(1 + eb.B_classical^2);
eb.DAF_RSS = 1 + 1 / sqrt(1 + eb.B_RSS^2);

% Validity
if eb.omega1 <= 0
    eb.valid = false;
    eb.warning = 'Non-positive angular frequency.';
end
end
