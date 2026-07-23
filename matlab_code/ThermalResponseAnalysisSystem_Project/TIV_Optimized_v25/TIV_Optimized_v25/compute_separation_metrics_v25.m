function sep = compute_separation_metrics_v25(tip_disp, quasi_static, t, Boley_number, options)
%COMPUTE_SEPARATION_METRICS Robust quasi-static/dynamic separation metrics.
%
%   sep = compute_separation_metrics(tip_disp, quasi_static, t, Boley_number)
%   sep = compute_separation_metrics(..., options)
%
% INPUTS
%   tip_disp      Total tip displacement history, m.
%   quasi_static  Quasi-static tip displacement history, m.
%   t             Time vector, s.
%   Boley_number  Boley number used only for the analytical DAF reference.
%   options       Optional structure. Supported fields:
%       .f1                       Structural first frequency, Hz.
%       .heat_flux_start_time     Heat-flux start time, s.
%       .heat_flux_rise_time      Heat-flux rise time, s.
%       .transient_cycles         Cycles retained after the rise stage.
%       .steady_cycles            Cycles used at the end of the record.
%       .primary_window           'transient' | 'steady' | 'overall'.
%       .ratio_thresholds         [quasiStaticUpper, mixedUpper].
%       .reference_floor_abs      Absolute displacement floor, m.
%       .reference_floor_rel      Relative floor multiplied by signal scale.
%       .minimum_window_points    Minimum number of points in each window.
%
% OUTPUT
%   sep.overall, sep.transient, sep.steady contain the full metrics.
%   Legacy fields such as RMS_static, RMS_dynamic, RMS_ratio,
%   DAF_extracted, energy_dynamic and energy_static are retained for GUI
%   compatibility. The fields called "energy_*" are deprecated aliases of
%   displacement mean-square shares; they are NOT mechanical energy.
%
% IMPORTANT
%   This function never converts an invalid metric to 0% dynamic and 100%
%   static. Invalid quantities are returned as NaN and metric_valid=false.
%
% Version: v22 separation-fix

    if nargin < 5 || isempty(options)
        options = struct();
    end

    % ---------- Input validation ----------
    validateattributes(tip_disp, {'numeric'}, {'vector','real','nonempty'}, mfilename, 'tip_disp', 1);
    validateattributes(quasi_static, {'numeric'}, {'vector','real','nonempty'}, mfilename, 'quasi_static', 2);
    validateattributes(t, {'numeric'}, {'vector','real','nonempty'}, mfilename, 't', 3);
    validateattributes(Boley_number, {'numeric'}, {'scalar','real'}, mfilename, 'Boley_number', 4);

    tip_disp = double(tip_disp(:));
    quasi_static = double(quasi_static(:));
    t = double(t(:));

    n = numel(t);
    if numel(tip_disp) ~= n || numel(quasi_static) ~= n
        error('TIV:Separation:LengthMismatch', ...
            'tip_disp, quasi_static and t must have identical lengths.');
    end
    if n < 8
        error('TIV:Separation:TooFewSamples', ...
            'At least 8 samples are required; received %d.', n);
    end
    if any(~isfinite(tip_disp)) || any(~isfinite(quasi_static)) || any(~isfinite(t))
        error('TIV:Separation:NonFiniteInput', ...
            'Inputs contain NaN or Inf. Fix the upstream solver before computing separation metrics.');
    end
    if any(diff(t) <= 0)
        error('TIV:Separation:NonMonotonicTime', ...
            'Time vector must be strictly increasing.');
    end

    % ---------- Options ----------
    opts = localDefaultOptions(t, options);
    dt = median(diff(t));
    duration = t(end) - t(1);

    dynamic = tip_disp - quasi_static;

    % Estimate f1 only when it is not supplied.
    f1 = opts.f1;
    f1_source = 'user';
    if ~(isfinite(f1) && f1 > 0)
        [f1, f1_quality] = localEstimateFrequency(dynamic, t);
        f1_source = f1_quality;
    end

    if isfinite(f1) && f1 > 0
        T1 = 1 / f1;
    else
        T1 = max(duration / 10, 10 * dt);
        f1_source = 'fallback_window_scale';
    end

    % ---------- Windows ----------
    load_start = max(t(1), opts.heat_flux_start_time);
    rise_end = load_start + max(opts.heat_flux_rise_time, 0);

    transient_end = min(t(end), rise_end + opts.transient_cycles * T1);
    idx_transient = find(t >= load_start & t <= transient_end);
    idx_transient = localEnsureWindow(idx_transient, n, opts.minimum_window_points, 'front');

    steady_duration = max(opts.steady_cycles * T1, 0.20 * duration);
    steady_duration = min(steady_duration, 0.50 * duration);
    steady_start = max(load_start, t(end) - steady_duration);
    idx_steady = find(t >= steady_start);
    idx_steady = localEnsureWindow(idx_steady, n, opts.minimum_window_points, 'back');

    idx_overall = (1:n).';

    % ---------- Metrics ----------
    overall = localWindowMetrics(tip_disp, quasi_static, dynamic, t, idx_overall, opts);
    transient = localWindowMetrics(tip_disp, quasi_static, dynamic, t, idx_transient, opts);
    steady = localWindowMetrics(tip_disp, quasi_static, dynamic, t, idx_steady, opts);

    DAF_theory = NaN;
    if isfinite(Boley_number) && Boley_number >= 0
        DAF_theory = 1 + 1 / sqrt(1 + Boley_number^2);
    end

    switch lower(opts.primary_window)
        case 'transient'
            primary = transient;
            primary_name = 'transient';
        case 'steady'
            primary = steady;
            primary_name = 'steady';
        case 'overall'
            primary = overall;
            primary_name = 'overall';
        otherwise
            error('TIV:Separation:BadPrimaryWindow', ...
                'options.primary_window must be transient, steady or overall.');
    end

    % ---------- Classification ----------
    [class_name, alert_flag] = localClassify(primary.RMS_ratio, primary.metric_valid, opts.ratio_thresholds);

    % ---------- Output ----------
    sep = struct();
    sep.version = 'v22-separation-fix';
    sep.method = 'FEM quasi-static subtraction + RMS/mean-square metrics';
    sep.method_note = [ ...
        'The so-called energy percentages are displacement component mean-square shares. ', ...
        'They are not kinetic or strain energy.'];

    sep.Boley_number = Boley_number;
    sep.DAF_theory = DAF_theory;
    sep.primary_window = primary_name;
    sep.f1_used = f1;
    sep.f1_source = f1_source;
    sep.structural_period = T1;
    sep.dt = dt;

    sep.window_info = struct( ...
        'load_start', load_start, ...
        'rise_end', rise_end, ...
        'transient_start', t(idx_transient(1)), ...
        'transient_end', t(idx_transient(end)), ...
        'steady_start', t(idx_steady(1)), ...
        'steady_end', t(idx_steady(end)), ...
        'transient_indices', idx_transient, ...
        'steady_indices', idx_steady);

    sep.overall = overall;
    sep.transient = transient;
    sep.steady = steady;

    % Backward-compatible fields: mapped to the selected primary window.
    sep.metric_valid = primary.metric_valid;
    sep.RMS_static = primary.RMS_static;
    sep.RMS_dynamic = primary.RMS_dynamic;
    sep.RMS_total = primary.RMS_total;
    sep.RMS_ratio = primary.RMS_ratio;
    sep.DAF_extracted = primary.DAF_extracted;
    sep.separation_class = class_name;
    sep.TIV_alert = alert_flag;

    sep.disp_sq_static_fraction = primary.disp_sq_static_fraction;
    sep.disp_sq_dynamic_fraction = primary.disp_sq_dynamic_fraction;
    sep.disp_sq_cross_fraction = primary.disp_sq_cross_fraction;

    % Deprecated GUI aliases. Keep NaN when invalid; never fabricate 0/100.
    sep.energy_static = 100 * primary.disp_sq_static_fraction;
    sep.energy_dynamic = 100 * primary.disp_sq_dynamic_fraction;

    sep.warning = primary.warning;
    sep.warnings = unique([overall.warnings; transient.warnings; steady.warnings], 'stable');
end

function opts = localDefaultOptions(t, options)
    opts = struct();
    opts.f1 = NaN;
    opts.heat_flux_start_time = t(1);
    opts.heat_flux_rise_time = 0;
    opts.transient_cycles = 5;
    opts.steady_cycles = 5;
    opts.primary_window = 'transient';
    opts.ratio_thresholds = [0.1, 0.5];
    opts.reference_floor_abs = 1e-12;
    opts.reference_floor_rel = 1e-6;
    opts.minimum_window_points = 20;

    names = fieldnames(options);
    for k = 1:numel(names)
        opts.(names{k}) = options.(names{k});
    end

    validateattributes(opts.f1, {'numeric'}, {'scalar','real'}, mfilename, 'options.f1');
    validateattributes(opts.heat_flux_start_time, {'numeric'}, {'scalar','real','finite'}, mfilename, 'options.heat_flux_start_time');
    validateattributes(opts.heat_flux_rise_time, {'numeric'}, {'scalar','real','finite','nonnegative'}, mfilename, 'options.heat_flux_rise_time');
    validateattributes(opts.transient_cycles, {'numeric'}, {'scalar','real','finite','positive'}, mfilename, 'options.transient_cycles');
    validateattributes(opts.steady_cycles, {'numeric'}, {'scalar','real','finite','positive'}, mfilename, 'options.steady_cycles');
    validateattributes(opts.ratio_thresholds, {'numeric'}, {'vector','numel',2,'real','finite','nonnegative'}, mfilename, 'options.ratio_thresholds');
    validateattributes(opts.reference_floor_abs, {'numeric'}, {'scalar','real','finite','nonnegative'}, mfilename, 'options.reference_floor_abs');
    validateattributes(opts.reference_floor_rel, {'numeric'}, {'scalar','real','finite','nonnegative'}, mfilename, 'options.reference_floor_rel');
    validateattributes(opts.minimum_window_points, {'numeric'}, {'scalar','integer','>=',4}, mfilename, 'options.minimum_window_points');

    if opts.ratio_thresholds(2) <= opts.ratio_thresholds(1)
        error('TIV:Separation:BadThresholds', ...
            'ratio_thresholds(2) must be greater than ratio_thresholds(1).');
    end
end

function idx = localEnsureWindow(idx, n, minPoints, side)
    if numel(idx) >= minPoints
        idx = idx(:);
        return;
    end

    count = min(n, max(minPoints, round(0.20 * n)));
    switch lower(side)
        case 'front'
            idx = (1:count).';
        case 'back'
            idx = (n-count+1:n).';
        otherwise
            error('TIV:Separation:InternalWindowError', 'Unknown window side.');
    end
end

function m = localWindowMetrics(total, qs, dyn, t, idx, opts)
    total_w = total(idx);
    qs_w = qs(idx);
    dyn_w = dyn(idx);

    scale = max([max(abs(total_w)), max(abs(qs_w)), max(abs(dyn_w)), eps]);
    ref_floor = max(opts.reference_floor_abs, opts.reference_floor_rel * scale);

    rms_total = sqrt(mean(total_w.^2));
    rms_static = sqrt(mean(qs_w.^2));
    rms_dynamic = sqrt(mean(dyn_w.^2));

    ratio_valid = rms_static > ref_floor;
    if ratio_valid
        rms_ratio = rms_dynamic / rms_static;
    else
        rms_ratio = NaN;
    end

    peak_total = max(abs(total_w));
    peak_static = max(abs(qs_w));
    daf_valid = peak_static > ref_floor;
    if daf_valid
        daf_extracted = peak_total / peak_static;
    else
        daf_extracted = NaN;
    end

    ms_static = mean(qs_w.^2);
    ms_dynamic = mean(dyn_w.^2);
    ms_cross = 2 * mean(qs_w .* dyn_w);
    component_sum = ms_static + ms_dynamic;

    share_valid = component_sum > ref_floor^2 && ms_static > ref_floor^2;
    if share_valid
        static_fraction = ms_static / component_sum;
        dynamic_fraction = ms_dynamic / component_sum;
        cross_fraction = ms_cross / max(mean(total_w.^2), ref_floor^2);
    else
        static_fraction = NaN;
        dynamic_fraction = NaN;
        cross_fraction = NaN;
    end

    warnings = strings(0,1);
    if ~ratio_valid
        warnings(end+1,1) = "Quasi-static RMS is below the reference floor; RMS_ratio is invalid.";
    end
    if ~daf_valid
        warnings(end+1,1) = "Quasi-static peak is below the reference floor; DAF_extracted is invalid.";
    end
    if ~share_valid
        if ms_static <= ref_floor^2
            warnings(end+1,1) = "Static mean square is below reference floor; component shares are invalid.";
        else
            warnings(end+1,1) = "Both component mean squares are below the reference floor; component shares are invalid.";
        end
    end

    metric_valid = ratio_valid && share_valid;
    if isempty(warnings)
        warning_text = '';
    else
        warning_text = strjoin(cellstr(warnings), ' ');
    end

    m = struct();
    m.metric_valid = metric_valid;
    m.ratio_valid = ratio_valid;
    m.daf_valid = daf_valid;
    m.share_valid = share_valid;
    m.window_start = t(idx(1));
    m.window_end = t(idx(end));
    m.sample_count = numel(idx);
    m.reference_floor = ref_floor;

    m.RMS_total = rms_total;
    m.RMS_static = rms_static;
    m.RMS_dynamic = rms_dynamic;
    m.RMS_ratio = rms_ratio;
    m.DAF_extracted = daf_extracted;

    m.mean_square_static = ms_static;
    m.mean_square_dynamic = ms_dynamic;
    m.mean_square_cross = ms_cross;
    m.disp_sq_static_fraction = static_fraction;
    m.disp_sq_dynamic_fraction = dynamic_fraction;
    m.disp_sq_cross_fraction = cross_fraction;

    m.warning = warning_text;
    m.warnings = warnings;
end

function [class_name, alert_flag] = localClassify(ratio, valid, thresholds)
    if ~valid || ~isfinite(ratio)
        class_name = '指标无效';
        alert_flag = false;
    elseif ratio < thresholds(1)
        class_name = '准静态主导';
        alert_flag = false;
    elseif ratio < thresholds(2)
        class_name = '混合响应';
        alert_flag = false;
    else
        class_name = '动态分量显著';
        alert_flag = true;
    end
end

function [f1, quality] = localEstimateFrequency(dynamic, t)
    n = numel(t);
    dt = median(diff(t));
    fs = 1 / dt;

    x = dynamic(:);
    p = polyfit(t - t(1), x, 1);
    x = x - polyval(p, t - t(1));
    x = x - mean(x);

    signal_rms = sqrt(mean(x.^2));
    signal_scale = max(abs(x));
    if signal_rms <= max(1e-15, 1e-10 * max(signal_scale, 1))
        f1 = NaN;
        quality = 'insufficient_dynamic_signal';
        return;
    end

    nfft = 2^nextpow2(max(n, 256));
    Y = fft(x, nfft);
    P = abs(Y(1:floor(nfft/2)+1));
    f = fs * (0:floor(nfft/2))' / nfft;

    duration = t(end) - t(1);
    fmin = max(1 / max(duration, eps), f(2));
    fmax = 0.45 * fs;
    valid = f >= fmin & f <= fmax;
    P(~valid) = 0;

    [peak, idx] = max(P);
    if peak <= 0 || idx <= 1
        f1 = NaN;
        quality = 'frequency_estimation_failed';
    else
        f1 = f(idx);
        quality = 'fft_estimate';
    end
end
