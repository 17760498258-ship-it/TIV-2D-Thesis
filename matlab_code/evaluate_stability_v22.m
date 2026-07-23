function stab = evaluate_stability_v22(dynamic, modal, params, options)
% evaluate_stability_v22 — Stability/instability assessment (v22)
%
% Distinguishes three instability types per literature:
%   A. Static divergence: f1(t) → 0, displacement drifts monotonically
%      (thermal buckling / axial force exceeding critical load)
%   B. Growing oscillation: envelope growth_rate > 0 sustained
%      (potential thermal flutter if coupled bending-torsion)
%   C. Stable/decaying: envelope growth_rate ≤ 0
%
% METHOD:
%   Sliding-window FFT for instantaneous frequency tracking.
%   Log-envelope linear fit for growth rate.
%   Thermal axial force comparison with Euler critical load.
%
% REFERENCE:
%   Li Wei et al. (2007) — Lyapunov linearized stability for TIV
%   Yuan & Xiang (2018) — flutter sub-criteria A and B
%   Boley (1972) — approximate TIV analysis
%
% INPUT:
%   dynamic — struct with .t, .tip_total, .tip_dynamic
%   modal   — from solve_structural_modes
%   params  — standard parameter struct
%   options — (optional)
%
% OUTPUT:
%   stab — struct: .type, .growth_rate, .is_stable, .f1_track, .warning

if nargin < 4, options = struct(); end

stab = struct();
stab.type = 'unknown';
stab.is_stable = true;
stab.growth_rate = 0;
stab.warning = '';

if ~isfield(dynamic, 't') || isempty(dynamic.t)
    stab.warning = 'No dynamic data available.';
    return;
end

t = dynamic.t(:);
if isfield(dynamic, 'tip_dynamic')
    u_dyn = dynamic.tip_dynamic(:);
elseif isfield(dynamic, 'tip_total')
    u_dyn = dynamic.tip_total(:) - mean(dynamic.tip_total(:));
else
    stab.warning = 'No tip displacement data.';
    return;
end

N = length(t);
dt = median(diff(t));
f1_ref = modal.frequencies(1);
T1 = 1 / f1_ref;

if N < 4*round(T1/dt)
    stab.warning = 'Simulation too short for stability assessment.';
    return;
end

%% 1. Amplitude envelope and growth rate
ws = max(3, round(2 * T1 / dt));
amp_env = zeros(N, 1);
for i = 1:N
    s = max(1, i-ws); e = min(N, i+ws);
    amp_env(i) = std(u_dyn(s:e));
end

% Fit log-envelope in second half of simulation
n_half = round(N/2):N;
if length(n_half) > 10
    p_growth = polyfit(t(n_half), log(max(amp_env(n_half), 1e-20)), 1);
    stab.growth_rate = p_growth(1);  % [1/s] — positive = growing
else
    stab.growth_rate = 0;
end

%% 2. Instantaneous frequency tracking (sliding FFT)
win_len = max(4*round(T1/dt), 32);
n_wins = floor((N - win_len) / round(win_len/2)) + 1;
f1_track = nan(n_wins, 1);
t_track = nan(n_wins, 1);

for k = 1:n_wins
    idx_start = (k-1)*round(win_len/2) + 1;
    idx_end = min(idx_start + win_len - 1, N);
    if idx_end - idx_start < 16, continue; end
    seg = u_dyn(idx_start:idx_end);
    seg = seg - mean(seg);
    nfft = 2^nextpow2(length(seg));
    Y = fft(seg, nfft);
    f_axis = (0:nfft/2-1)' / (nfft*dt);
    P = abs(Y(1:nfft/2));
    [~, idx_peak] = max(P(2:end));
    f1_track(k) = f_axis(idx_peak + 1);
    t_track(k) = t(round((idx_start+idx_end)/2));
end

valid_f1 = ~isnan(f1_track) & f1_track > 0;
stab.f1_track_t = t_track(valid_f1);
stab.f1_track_f = f1_track(valid_f1);

%% 3. Thermal axial force estimate
E = params.E; A = modal.A; alpha = params.alpha;
Iy = modal.Iy; L = modal.L;
P_cr = pi^2 * E * Iy / (4 * L^2);  % Euler critical load

if isfield(dynamic, 'thermal_force')
    P_thermal = max(abs(dynamic.thermal_force));
else
    P_thermal = 0;
end
stab.P_critical = P_cr;
stab.P_thermal_est = P_thermal;
stab.force_ratio = P_thermal / max(P_cr, 1e-6);

%% 4. Classification
growth_threshold = 0.001;  % [1/s] — minimal growth to flag
freq_drop_threshold = 0.3; % 30% frequency drop → potential divergence

f1_late = nan;
if ~isempty(stab.f1_track_f) && length(stab.f1_track_f) > 3
    f1_late = mean(stab.f1_track_f(max(1,end-3):end));
end
freq_drop = ~isnan(f1_late) && (f1_late < f1_ref * (1 - freq_drop_threshold));

if stab.growth_rate > growth_threshold
    stab.type = 'growing_oscillation';
    stab.is_stable = false;
    stab.warning = sprintf('Growing oscillation detected (gamma=%.4f 1/s). Check for thermal flutter or parametric resonance.', stab.growth_rate);
elseif freq_drop && P_thermal > 0.5 * P_cr
    stab.type = 'static_divergence_risk';
    stab.is_stable = false;
    stab.warning = sprintf('Frequency drop (%.4f -> %.4f Hz) + high thermal force (%.0f%% P_cr). Possible static divergence.', f1_ref, f1_late, stab.force_ratio*100);
elseif stab.growth_rate < -growth_threshold
    stab.type = 'decaying_oscillation';
    stab.is_stable = true;
else
    stab.type = 'stable_bounded';
    stab.is_stable = true;
end

stab.f1_ref = f1_ref;
stab.f1_late = f1_late;
stab.amp_envelope = amp_env;
stab.method = 'Lyapunov-inspired: envelope growth + frequency tracking + axial force check (Li Wei 2007, Yuan 2018 methodology)';
stab.note = 'Simplified state-space. Full flutter criterion requires coupled bending-torsion eigenvalue analysis (Yuan & Xiang 2018 Sub-criteria A,B).';
end
