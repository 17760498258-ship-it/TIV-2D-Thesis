function cyc = extract_cycle_amplitude_v24(t, u_dyn, T1, options)
% extract_cycle_amplitude_v24 — Cycle-aligned amplitude extraction (v24)
%
% Extracts per-cycle amplitude using zero-crossing alignment and
% peak-to-valley half-amplitude. Hilbert envelope provided as cross-check.
%
% INPUT:
%   t       — time vector [s] (N×1)
%   u_dyn   — dynamic displacement [m] (N×1)
%   T1      — structural period [s] (1/f1)
%   options — (optional) struct:
%     .method            — 'peak_valley' (default) | 'hilbert' | 'both'
%     .envelope_tol      — max allowed diff between methods [%] (default: 5)
%     .min_cycles        — minimum cycles required (default: 3)
%     .zero_crossing_dir — 'both' | 'up' | 'down' (default: 'up')
%
% OUTPUT:
%   cyc — struct:
%     .cyc_t              — cycle center times [s] (n_cycles×1)
%     .cyc_A_peak         — peak-valley half-amplitude [m] (n_cycles×1)
%     .cyc_A_hilbert      — Hilbert median amplitude [m] (n_cycles×1)
%     .cycle_period       — actual period per cycle [s]
%     .instantaneous_freq — [Hz] per cycle
%     .envelope_method_diff — max relative difference [%]
%     .envelope_warning    — string if diff > tol
%     .n_cycles           — number of cycles extracted
%     .cycle_boundaries   — [start_idx, end_idx] per cycle

if nargin < 4, options = struct(); end
if ~isfield(options, 'method') || isempty(options.method)
    options.method = 'both';
end
if ~isfield(options, 'envelope_tol') || isempty(options.envelope_tol)
    options.envelope_tol = 5;  % percent
end
if ~isfield(options, 'min_cycles') || isempty(options.min_cycles)
    options.min_cycles = 3;
end
if ~isfield(options, 'zero_crossing_dir') || isempty(options.zero_crossing_dir)
    options.zero_crossing_dir = 'up';
end

t = t(:); u_dyn = u_dyn(:); N = length(t);
dt = median(diff(t));
cyc = struct();
cyc.envelope_warning = '';

%% ── Remove DC offset ──────────────────────────────────────────────────
u_centered = u_dyn - mean(u_dyn);

%% ── Method 1: Zero-crossing-aligned peak-valley ────────────────────────
% Find zero crossings
switch options.zero_crossing_dir
    case 'up'
        zc = find(u_centered(1:end-1) <= 0 & u_centered(2:end) > 0);
    case 'down'
        zc = find(u_centered(1:end-1) >= 0 & u_centered(2:end) < 0);
    case 'both'
        zc_up = find(u_centered(1:end-1) <= 0 & u_centered(2:end) > 0);
        zc_down = find(u_centered(1:end-1) >= 0 & u_centered(2:end) < 0);
        zc = sort([zc_up; zc_down]);
end

% Filter: require minimum samples between crossings (> T1/4 worth)
min_gap = max(2, round(T1/(4*dt)));
zc_valid = zc([true; diff(zc) > min_gap]);

if length(zc_valid) < options.min_cycles + 1
    % Fallback: fixed-width windows aligned to T1
    ws_cyc = max(4, round(T1/dt));
    n_cyc = floor(N/ws_cyc);
    cyc_t = zeros(n_cyc, 1);
    cyc_A = zeros(n_cyc, 1);
    cycle_period = zeros(n_cyc, 1);
    cyc.cycle_boundaries = zeros(n_cyc, 2);
    for ic = 1:n_cyc
        idx = (ic-1)*ws_cyc + 1 : min(ic*ws_cyc, N);
        cyc.cycle_boundaries(ic,:) = [idx(1), idx(end)];
        cyc_t(ic) = mean(t(idx));
        cyc_A(ic) = (max(u_dyn(idx)) - min(u_dyn(idx))) / 2;
        cycle_period(ic) = T1;
    end
    cyc.method_used = 'fixed_window_fallback';
    cyc.fallback_reason = sprintf('Only %d zero-crossings found, need %d.', ...
        length(zc_valid), options.min_cycles + 1);
else
    n_cyc = length(zc_valid) - 1;
    cyc_t = zeros(n_cyc, 1);
    cyc_A = zeros(n_cyc, 1);
    cycle_period = zeros(n_cyc, 1);
    cyc.cycle_boundaries = zeros(n_cyc, 2);

    for ic = 1:n_cyc
        i_start = zc_valid(ic);
        i_end = zc_valid(ic+1);
        cyc.cycle_boundaries(ic,:) = [i_start, i_end];
        idx = i_start:i_end;
        cyc_t(ic) = mean(t(idx));
        cyc_A(ic) = (max(u_dyn(idx)) - min(u_dyn(idx))) / 2;
        cycle_period(ic) = t(i_end) - t(i_start);
    end
    cyc.method_used = 'zero_crossing_aligned_peak_valley';
end

instantaneous_freq = 1 ./ max(cycle_period, eps);

%% ── Method 2: Hilbert envelope ─────────────────────────────────────────
if strcmp(options.method, 'hilbert') || strcmp(options.method, 'both')
    analytic_signal = hilbert(u_centered);
    hilbert_env = abs(analytic_signal);

    % Sample Hilbert envelope at cycle centers
    cyc_A_hilbert = zeros(n_cyc, 1);
    for ic = 1:n_cyc
        i_start = cyc.cycle_boundaries(ic, 1);
        i_end = cyc.cycle_boundaries(ic, 2);
        cyc_A_hilbert(ic) = median(hilbert_env(i_start:i_end));
    end

    % Cross-check
    if n_cyc > 2
        valid_both = cyc_A > 0 & cyc_A_hilbert > 0;
        if sum(valid_both) > 2
            diff_rel = abs(cyc_A(valid_both) - cyc_A_hilbert(valid_both)) ./ ...
                       max(cyc_A(valid_both), cyc_A_hilbert(valid_both)) * 100;
            cyc.envelope_method_diff = max(diff_rel);
            if cyc.envelope_method_diff > options.envelope_tol
                cyc.envelope_warning = sprintf(...
                    'WARNING: Peak-valley vs Hilbert envelope differ by %.1f%% (tol=%.1f%%). Check cycle alignment.', ...
                    cyc.envelope_method_diff, options.envelope_tol);
            end
        else
            cyc.envelope_method_diff = NaN;
            cyc.envelope_warning = 'Insufficient valid cycles for envelope cross-check.';
        end
    else
        cyc.envelope_method_diff = NaN;
    end
else
    cyc_A_hilbert = zeros(n_cyc, 1);
    cyc.envelope_method_diff = NaN;
end

%% ── Output assembly ────────────────────────────────────────────────────
cyc.cyc_t = cyc_t;
cyc.cyc_A_peak = cyc_A;
cyc.cyc_A_hilbert = cyc_A_hilbert;
cyc.cycle_period = cycle_period;
cyc.instantaneous_freq = instantaneous_freq;
cyc.n_cycles = n_cyc;
cyc.T1 = T1;
cyc.dt = dt;

% The primary amplitude for downstream use
if strcmp(options.method, 'hilbert')
    cyc.cyc_A = cyc_A_hilbert;
else
    cyc.cyc_A = cyc_A;  % peak-valley is the default
end
end
