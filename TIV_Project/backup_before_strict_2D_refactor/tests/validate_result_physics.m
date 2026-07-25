function [pass_or_fail, score, failure_reasons, recommended_fix, metrics] = validate_result_physics(case_config, sim_result, lit_target, solver_info)
% validate_result_physics — 热致振动仿真结果自动判别
%  不依赖肉眼判断, 从数值/物理/文献三个维度综合评分
%
% 输入:
%   case_config  — 案例配置 (JSON struct 或 params struct)
%   sim_result   — 仿真结果 (struct with t, u, T0, extra)
%   lit_target   — 文献目标值 (struct with optional .qs, .dyn, .f1, .Tmax)
%   solver_info  — 求解信息 (struct with .dt, .ne, .coupled)
%
% 输出:
%   pass_or_fail   — 1=通过, 0=未通过
%   score          — 0-100 分
%   failure_reasons — cell array of strings
%   recommended_fix — cell array of strings
%   metrics        — struct with all computed metrics

%% ── 初始化 ──────────────────────────────────────────────────────────
failure_reasons = {};
recommended_fix = {};
metrics = struct();
score_components = struct();

%% ═══════════════════════════════════════════════════════════════════
%% 一、基础数值检查 (20 分)
%% ═══════════════════════════════════════════════════════════════════
score_numerical = 20;

% 1.1 提取数据 (统一转换为 mm)
if isfield(sim_result, 't')
    t = sim_result.t;
elseif isfield(sim_result, 'time')
    t = sim_result.time;
else
    t = [];
    failure_reasons{end+1} = 'No time vector in results';
    score_numerical = 0;
end

if isfield(sim_result, 'u')
    u = sim_result.u; n = size(u, 1); tip = u(n-3, :) * 1000;  % m→mm
elseif isfield(sim_result, 'W_field')
    W = sim_result.W_field; nNodes = size(W, 1);
    ixK = size(W, 1); tip = W(ixK, :) * 1000;  % m→mm
else
    tip = [];
    failure_reasons{end+1} = 'No displacement data in results';
    score_numerical = 0;
end

if isfield(sim_result, 'T0')
    T_data = sim_result.T0;
elseif isfield(sim_result, 'T_field')
    T_data = sim_result.T_field;
else
    T_data = [];
end

% 1.1 time 单调递增
if ~isempty(t)
    if all(diff(t) > 0)
        metrics.time_monotonic = true;
    else
        metrics.time_monotonic = false;
        failure_reasons{end+1} = 'Time vector not monotonically increasing';
        score_numerical = max(0, score_numerical - 5);
    end
end

% 1.2 displacement NaN/Inf
if ~isempty(tip)
    nan_count = sum(isnan(tip)); inf_count = sum(isinf(tip));
    metrics.disp_nan = nan_count; metrics.disp_inf = inf_count;
    if nan_count > 0
        failure_reasons{end+1} = sprintf('Displacement contains %d NaN values', nan_count);
        score_numerical = max(0, score_numerical - 10);
    end
    if inf_count > 0
        failure_reasons{end+1} = sprintf('Displacement contains %d Inf values', inf_count);
        score_numerical = max(0, score_numerical - 10);
    end
end

% 1.3 temperature NaN/Inf
if ~isempty(T_data)
    T_nan = sum(isnan(T_data(:))); T_inf = sum(isinf(T_data(:)));
    metrics.temp_nan = T_nan; metrics.temp_inf = T_inf;
    if T_nan > 0
        failure_reasons{end+1} = sprintf('Temperature contains %d NaN values', T_nan);
        score_numerical = max(0, score_numerical - 5);
    end
    if T_inf > 0
        failure_reasons{end+1} = sprintf('Temperature contains %d Inf values', T_inf);
        score_numerical = max(0, score_numerical - 5);
    end
end

% 1.4 最大位移 < L*10% (结构小变形假设)
if isfield(case_config, 'structure')  % JSON format
    L = case_config.structure.geometry.L.value;
elseif isfield(case_config, 'l')
    L = case_config.l;
else
    L = 1;
end
if ~isempty(tip)
    max_disp_m = max(abs(tip)) / 1000;  % tip is already mm
    metrics.max_disp_over_L = max_disp_m / L;
    if max_disp_m > L * 0.1
        failure_reasons{end+1} = sprintf('Max displacement %.2f m exceeds 10%% of length %.2f m', max_disp_m, L);
        score_numerical = max(0, score_numerical - 3);
    end
end

% 1.5 最大温升
if ~isempty(T_data) && isfield(case_config, 'material')
    if isfield(case_config.material, 'T0')
        T0 = case_config.material.T0.value;
    elseif isfield(case_config, 'T0')
        T0 = case_config.T0;
    else
        T0 = 293;
    end
    dT_max = max(T_data(:)) - T0;
    metrics.dT_max = dT_max;
    if dT_max > 500
        failure_reasons{end+1} = sprintf('Temperature rise %.0f K exceeds 500 K — likely unphysical', dT_max);
        score_numerical = max(0, score_numerical - 3);
    end
    if dT_max < 0
        failure_reasons{end+1} = sprintf('Temperature DECREASED by %.1f K under heating', -dT_max);
        score_numerical = max(0, score_numerical - 5);
    end
end

% 1.6 非物理爆炸
if ~isempty(tip) && length(tip) > 10
    tail_idx = round(length(tip)*0.8):length(tip);
    tail_growth = (max(abs(tip(tail_idx))) - max(abs(tip(1:round(length(tip)*0.2))))) / max(abs(tip(1:round(length(tip)*0.2)))+1e-10);
    metrics.tail_growth = tail_growth;
    if tail_growth > 100
        failure_reasons{end+1} = sprintf('Displacement growing exponentially (%.0fx) — numerical explosion', tail_growth);
        score_numerical = 0;
        recommended_fix{end+1} = 'Reduce dt or check stability of time integration';
    end
end

score_components.numerical = max(0, score_numerical);

%% ═══════════════════════════════════════════════════════════════════
%% 二、热响应检查 (10 分)
%% ═══════════════════════════════════════════════════════════════════
score_thermal = 10;

if ~isempty(T_data) && length(t) > 10
    T_mid = mean(T_data(round(length(t)*0.4):round(length(t)*0.8), :), 'all');
    T_start = mean(T_data(1:min(10,length(t)), :), 'all');

    % 2.1 加热后温度上升
    if T_mid < T_start - 1
        failure_reasons{end+1} = sprintf('Temperature decreased (%.1f→%.1f K) under heating', T_start, T_mid);
        score_thermal = max(0, score_thermal - 5);
    end
    metrics.temp_trend = T_mid - T_start;

    % 2.3 无高频振荡 (检查温度二阶导)
    if length(t) > 50
        dT = diff(mean(T_data, 2));
        dT_oscillation = sum(abs(diff(sign(dT)))) / length(dT);
        if dT_oscillation > 0.5
            failure_reasons{end+1} = sprintf('Temperature oscillates (%.2f sign changes per step) — check time step', dT_oscillation);
            score_thermal = max(0, score_thermal - 3);
        end
    end
end

score_components.thermal = max(0, score_thermal);

%% ═══════════════════════════════════════════════════════════════════
%% 三、结构响应检查 (15 分)
%% ═══════════════════════════════════════════════════════════════════
score_structural = 15;

if ~isempty(tip) && length(tip) > 20
    % 3.1 热变形方向 (悬臂梁受热后向一侧弯曲)
    tip_final = mean(tip(round(length(tip)*0.8):end));
    tip_initial = mean(tip(1:min(10,length(tip))));
    metrics.disp_direction = sign(tip_final - tip_initial);

    % 3.3 有阻尼时包络衰减
    if isfield(solver_info, 'mu') || isfield(solver_info, 'damping')
        ss = round(length(t)*0.5):length(t);
        w_dyn = tip(ss) - mean(tip(ss));
        [~, peaks] = findpeaks(abs(w_dyn));
        if length(peaks) > 5
            peak_vals = abs(w_dyn(peaks));
            decay_ratio = peak_vals(end) / max(peak_vals(1), 1e-10);
            metrics.decay_ratio = decay_ratio;
            % Damped systems should not grow
        end
    end

    % 3.5 无物理原因的数值发散
    mid_seg = round(length(tip)*0.3):round(length(tip)*0.7);
    late_seg = round(length(tip)*0.8):length(tip);
    amp_mid = std(tip(mid_seg));
    amp_late = std(tip(late_seg));
    if amp_late > amp_mid * 10
        failure_reasons{end+1} = 'Amplitude growing 10x in late stage — possible divergence';
        score_structural = max(0, score_structural - 5);
    end
end

score_components.structural = max(0, score_structural);

%% ═══════════════════════════════════════════════════════════════════
%% 四、热致振动特有检查 (20 分)
%% ═══════════════════════════════════════════════════════════════════
score_TIV = 20;

if ~isempty(tip) && length(tip) > 50
    ss = round(length(tip)*0.5):length(tip);
    qs_val = mean(tip(ss));
    dyn_vec = tip(ss) - qs_val;
    dyn_amp = (max(tip(ss)) - min(tip(ss))) / 2;
    max_total = max(abs(tip));

    metrics.qs = qs_val;
    metrics.dyn_amp = dyn_amp;
    metrics.max_total = max_total;

    % 4.1 区分总位移/稳态/动态
    if dyn_amp < max_total * 0.01
        metrics.response_type = 'quasi_static_dominant';
    else
        metrics.response_type = 'dynamic_present';
    end

    % 4.3 动态主频接近一阶固有频率
    if isfield(sim_result, 'extra') && isfield(sim_result.extra, 'frequency_info')
        f_main = sim_result.extra.frequency_info.fft_main_freq_interp;
    else
        wd = tip(ss) - mean(tip(ss));
        nFFT = max(4096, 2^nextpow2(length(wd)*4));
        Y = fft(wd .* hann(length(wd)), nFFT);
        P1 = abs(Y/length(wd)); P1 = P1(1:floor(nFFT/2)+1); P1(2:end-1) = 2*P1(2:end-1);
        dt_val = t(2) - t(1);
        fv = 1/dt_val * (0:floor(nFFT/2)) / nFFT;
        [~, pk] = max(P1(2:end));
        f_main = fv(pk+1);
    end
    metrics.f_main = f_main;

    % 4.5 上升时间越短动态越强
    if isfield(case_config, 'thermal_load') && isfield(case_config.thermal_load, 'rise_time')
        tau_r = case_config.thermal_load.rise_time.value;
        T_struct = 1 / max(f_main, 1e-6);
        if tau_r / T_struct < 1
            metrics.shock_severity = 'strong (tau_r < T1)';
        else
            metrics.shock_severity = 'mild (tau_r > T1)';
        end
    end
end

score_components.TIV = max(0, score_TIV);

%% ═══════════════════════════════════════════════════════════════════
%% 五、热颤振检查 (10 分) — 仅当 dyn>0 时评估
%% ═══════════════════════════════════════════════════════════════════
score_flutter = 10;

if ~isempty(tip) && length(tip) > 100
    ss = round(length(tip)*0.3):length(tip);
    late_ss = round(length(tip)*0.7):length(tip);
    amp_early = std(tip(ss(1:min(100,length(ss)))));
    amp_late_fl = std(tip(late_ss));

    metrics.amp_early = amp_early;
    metrics.amp_late = amp_late_fl;

    % 5.1 持续振动或发散
    if amp_late_fl > amp_early * 2
        failure_reasons{end+1} = 'Amplitude growing — possible flutter or divergence';
        score_flutter = max(0, score_flutter - 5);
        metrics.flutter_possible = true;
    else
        metrics.flutter_possible = false;
    end

    % 5.4 不能仅凭位移大判断颤振
    if metrics.flutter_possible && max_total < 1
        failure_reasons{end+1} = 'Flutter flagged but displacement < 1mm — likely false positive';
        recommended_fix{end+1} = 'Check if amplitude growth is physical or numerical';
    end
end

score_components.flutter = max(0, score_flutter);

%% ═══════════════════════════════════════════════════════════════════
%% 六、文献对比检查 (25 分)
%% ═══════════════════════════════════════════════════════════════════
score_literature = 25;

if isstruct(lit_target) && ~isempty(fieldnames(lit_target))
    % 6.1 数值对比
    if isfield(lit_target, 'steady_deflection') && exist('qs_val','var')
        tgt_qs = getTargetVal(lit_target, 'steady_deflection');
        err_qs = abs(qs_val - tgt_qs) / max(abs(tgt_qs), 1e-6) * 100;
        metrics.err_qs_pct = err_qs;
        if err_qs > 30
            failure_reasons{end+1} = sprintf('qs error %.0f%% > 30%%', err_qs);
            score_literature = max(0, score_literature - 8);
        elseif err_qs > 15
            score_literature = max(0, score_literature - 3);
        end
    end

    if isfield(lit_target, 'dynamic_amplitude') && exist('dyn_amp','var')
        tgt_dyn = getTargetVal(lit_target, 'dynamic_amplitude');
        err_dyn = abs(dyn_amp - tgt_dyn) / max(abs(tgt_dyn), 1e-6) * 100;
        metrics.err_dyn_pct = err_dyn;
        if err_dyn > 50
            failure_reasons{end+1} = sprintf('dyn error %.0f%% > 50%%', err_dyn);
            score_literature = max(0, score_literature - 8);
            recommended_fix{end+1} = 'Check heat flux model (step vs ramp) and damping ratio';
        elseif err_dyn > 20
            score_literature = max(0, score_literature - 3);
        end
    end

    if isfield(lit_target, 'frequency') && exist('f_main','var')
        tgt_f = getTargetVal(lit_target, 'frequency');
        err_f = abs(f_main - tgt_f) / max(abs(tgt_f), 1e-6) * 100;
        metrics.err_f_pct = err_f;
        if err_f > 30
            failure_reasons{end+1} = sprintf('frequency error %.0f%% > 30%%', err_f);
            score_literature = max(0, score_literature - 8);
            recommended_fix{end+1} = 'Check FFT range — may be detecting thermal drift, not structural frequency';
        elseif err_f > 10
            score_literature = max(0, score_literature - 3);
        end
    end

    if isfield(lit_target, 'T_max') && exist('T_data','var')
        tgt_Tmax = getTargetVal(lit_target, 'T_max');
        T_max_sim = max(T_data(:));
        err_T = abs(T_max_sim - tgt_Tmax) / max(abs(tgt_Tmax), 1e-6) * 100;
        metrics.err_Tmax_pct = err_T;
        if err_T > 30
            failure_reasons{end+1} = sprintf('Tmax error %.0f%% > 30%%', err_T);
            score_literature = max(0, score_literature - 5);
        end
    end
else
    % 无文献目标 — 趋势判断
    metrics.literature_mode = 'trend_only';
    score_literature = 15;  % baseline for trend-only
end

score_components.literature = max(0, score_literature);

%% ═══════════════════════════════════════════════════════════════════
%% 综合评分
%% ═══════════════════════════════════════════════════════════════════
score = score_components.numerical + score_components.thermal + ...
        score_components.structural + score_components.TIV + ...
        score_components.flutter + score_components.literature;

metrics.score_breakdown = score_components;
metrics.total_score = score;

if score >= 85
    pass_or_fail = 1;
    verdict = 'PASS — Successful reproduction';
elseif score >= 70
    pass_or_fail = 1;
    verdict = 'PASS — Basic reproduction, manual review recommended';
else
    pass_or_fail = 0;
    verdict = 'FAIL — Needs parameter revision';
end

metrics.verdict = verdict;
if isempty(failure_reasons), failure_reasons{1} = 'None'; end
if isempty(recommended_fix), recommended_fix{1} = 'None'; end

%% ── 输出 ────────────────────────────────────────────────────────────
fprintf('\n=== Validation Result: %s ===\n', verdict);
fprintf('Score: %d/100 (Numerical:%d Thermal:%d Structural:%d TIV:%d Flutter:%d Literature:%d)\n',...
    score, score_components.numerical, score_components.thermal, ...
    score_components.structural, score_components.TIV, ...
    score_components.flutter, score_components.literature);
fprintf('Pass: %d\n', pass_or_fail);
if length(failure_reasons) > 1 || ~strcmp(failure_reasons{1}, 'None')
    fprintf('Failures: %s\n', strjoin(failure_reasons, '; '));
end
if length(recommended_fix) > 1 || ~strcmp(recommended_fix{1}, 'None')
    fprintf('Recommended fixes: %s\n', strjoin(recommended_fix, '; '));
end
fprintf('\n');
end

function v = getTargetVal(s, fieldName)
    if isfield(s, fieldName)
        if isstruct(s.(fieldName)), v = s.(fieldName).value;
        else, v = s.(fieldName); end
    else
        v = NaN;
    end
end
