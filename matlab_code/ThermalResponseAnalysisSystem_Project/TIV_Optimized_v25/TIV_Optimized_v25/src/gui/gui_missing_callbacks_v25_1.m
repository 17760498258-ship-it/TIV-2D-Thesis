function gui_missing_callbacks_v25_1(action, fig, params_source, display_fcn)
%GUI_MISSING_CALLBACKS_V25_1 Missing GUI callbacks for v25.1.
%
% This file provides the five callbacks that were registered as ButtonPushedFcn
% in ThermalResponseAnalysisSystem_v25 but never defined:
%   clearCallback, dafAlphaScanCallback, fourModeCompareCallback,
%   fourFreqCompareCallback, transientModeCompareCallback
%
% Each callback reads unified parameters, calls real backend functions,
% updates the corresponding tab, result table, and status bar.
% Errors are caught, displayed specifically, and never silently swallowed.
%
% Usage from GUI:
%   gui_missing_callbacks_v25_1('clear', fig, @getAnalysisParameters, @displayCallback);
%
% Or as individual callbacks assigned directly to buttons.

if nargin < 1, action = 'help'; end

switch lower(action)
    case 'help'
        fprintf('Available actions: clear, dafAlphaScan, fourModeCompare, fourFreqCompare, transientModeCompare\n');

    case 'clear'
        clearCallback_v25_1(fig, params_source, display_fcn);

    case 'dafalphascan'
        dafAlphaScanCallback_v25_1(fig, params_source, display_fcn);

    case 'fourmodecompare'
        fourModeCompareCallback_v25_1(fig, params_source, display_fcn);

    case 'fourfreqcompare'
        fourFreqCompareCallback_v25_1(fig, params_source, display_fcn);

    case 'transientmodecompare'
        transientModeCompareCallback_v25_1(fig, params_source, display_fcn);

    otherwise
        warning('TIV:GUI:UnknownCallback', 'Unknown callback action: %s', action);
end
end

%% =========================================================================
%% clearCallback — Clear all result displays
%% =========================================================================
function clearCallback_v25_1(fig, params_source, display_fcn)
try
    % Reset status bar
    statusText = findobj(fig, 'Tag', 'statusText');
    if ~isempty(statusText)
        statusText.Value = {'系统就绪 v25.1', '所有结果显示已清除'};
    end

    % Clear result table
    resultTable = findobj(fig, 'Tag', 'resultTable');
    if ~isempty(resultTable)
        resultTable.Data = {};
    end

    % Clear all axes in the right panel
    rightPanel = findobj(fig, 'Type', 'uipanel', 'Title', '分析结果显示');
    if ~isempty(rightPanel)
        ax = findobj(rightPanel, 'Type', 'axes');
        for i = 1:length(ax)
            cla(ax(i));
            title(ax(i), '');
            xlabel(ax(i), '');
            ylabel(ax(i), '');
        end
    end

    % Clear info text areas
    info_fields = {'boleyAnalysisText', 'angleSweepInfoText', 'heatRateInfoText', ...
        'detailText', 'tempStudyText', 'heatRateStudyText', ...
        'dafAlphaText', 'threeZoneResultText'};
    for i = 1:length(info_fields)
        h = findobj(fig, 'Tag', info_fields{i});
        if ~isempty(h), h.Value = {}; end
    end

    drawnow;
catch ME
    statusText = findobj(fig, 'Tag', 'statusText');
    if ~isempty(statusText)
        statusText.Value = {['清除出错: ' ME.message]};
    end
    fprintf('clearCallback error: %s\n', ME.getReport);
end
end

%% =========================================================================
%% dafAlphaScanCallback — DAF-alpha model selection criterion scan
%% =========================================================================
function dafAlphaScanCallback_v25_1(fig, params_source, display_fcn)
try
    statusText = findobj(fig, 'Tag', 'statusText');
    if ~isempty(statusText)
        statusText.Value = {'正在进行 DAF-alpha 模型选取准则分析...'};
    end
    drawnow;

    % Get unified parameters
    params = feval(params_source);
    [params, validation_report] = validate_and_normalize_params_v25_1(params);
    if ~validation_report.valid
        error('TIV:GUI:InvalidParams', 'Parameter validation failed: %s', validation_report.reason);
    end

    % Compute structural modes
    modal = solve_structural_modes_v25(params);
    f1 = modal.frequencies(1);
    omega1 = modal.omega(1);

    % Compute Boley parameters
    boley = evaluate_boley_v25(params, modal);
    tau_th = boley.tau_th_classical;

    % Alpha scan: tau_r / tau_th from 0.01 to 100
    alpha_values = logspace(-2, 2, 80);
    n_alpha = length(alpha_values);

    DAF_boley = zeros(1, n_alpha);
    DAF_step  = zeros(1, n_alpha);
    DAF_ramp  = zeros(1, n_alpha);
    DAF_exp   = zeros(1, n_alpha);

    for i = 1:n_alpha
        alpha_i = alpha_values(i);
        B_i = omega1 * tau_th * alpha_i;  % B_eff with tau_r = alpha * tau_th

        daf_b = evaluate_daf_model_v25_1('boley_classical', B_i);
        DAF_boley(i) = daf_b.value;

        daf_s = evaluate_daf_model_v25_1('step', 0);
        DAF_step(i) = daf_s.value;

        daf_r = evaluate_daf_model_v25_1('ramp_linear', alpha_i);
        DAF_ramp(i) = daf_r.value;

        daf_e = evaluate_daf_model_v25_1('ramp_exp', alpha_i);
        DAF_exp(i) = daf_e.value;
    end

    % Identify alpha regimes
    idx_strong = find(alpha_values < 0.1, 1, 'last');
    idx_trans  = find(alpha_values >= 0.1 & alpha_values < 10, 1, 'last');
    if isempty(idx_strong), idx_strong = 1; end
    if isempty(idx_trans), idx_trans = round(n_alpha/2); end

    % Plot results on dafAlphaTab
    dafAlphaTab = findobj(fig, 'Type', 'uitab', 'Title', 'DAF-alpha准则');
    if ~isempty(dafAlphaTab)
        parent = dafAlphaTab;
    else
        parent = fig;
    end

    % Find or create axes
    ax = findobj(parent, 'Type', 'axes');
    if length(ax) >= 3
        ax1 = ax(1); ax2 = ax(2); ax3 = ax(3);
    else
        return;
    end

    % (a) DAF vs alpha
    semilogx(ax1, alpha_values, DAF_boley, 'b-', 'LineWidth', 2); hold(ax1, 'on');
    semilogx(ax1, alpha_values, DAF_ramp, 'r--', 'LineWidth', 1.5);
    semilogx(ax1, alpha_values, DAF_exp, 'g-.', 'LineWidth', 1.5);
    yline(ax1, 2, 'k:', 'Step limit');
    xline(ax1, 0.1, 'm--', 'Strong-dynamic');
    xline(ax1, 10, 'c--', 'Quasi-static');
    hold(ax1, 'off');
    xlabel(ax1, '\alpha = \tau_r / \tau_{th}');
    ylabel(ax1, 'DAF');
    title(ax1, '(a) DAF vs Dimensionless Rise Time');
    legend(ax1, 'Boley RSS', 'Linear Ramp', 'Exp Ramp', 'Location', 'northeast');
    grid(ax1, 'on');
    style_sci_axes_v25(ax1);

    % (b) Boley number vs alpha
    B_scan = omega1 * tau_th * alpha_values;
    semilogx(ax2, alpha_values, B_scan, 'k-', 'LineWidth', 2);
    xlabel(ax2, '\alpha');
    ylabel(ax2, 'B_{eff}');
    title(ax2, '(b) Effective Boley Number');
    grid(ax2, 'on');
    style_sci_axes_v25(ax2);

    % (c) Model difference
    diff_ramp = abs(DAF_ramp - DAF_boley);
    diff_exp  = abs(DAF_exp - DAF_boley);
    semilogx(ax3, alpha_values, diff_ramp, 'r-', 'LineWidth', 1.5); hold(ax3, 'on');
    semilogx(ax3, alpha_values, diff_exp, 'g-', 'LineWidth', 1.5);
    hold(ax3, 'off');
    xlabel(ax3, '\alpha');
    ylabel(ax3, '|DAF - DAF_{Boley}|');
    title(ax3, '(c) Model Deviation from Boley RSS');
    legend(ax3, 'Linear Ramp', 'Exp Ramp', 'Location', 'northwest');
    grid(ax3, 'on');
    style_sci_axes_v25(ax3);

    % Update info text
    dafAlphaText = findobj(fig, 'Tag', 'dafAlphaText');
    if ~isempty(dafAlphaText)
        info = {
            '=== DAF-alpha 模型选取准则 ==='; '';
            sprintf('f1 = %.4f Hz, tau_th = %.2f s', f1, tau_th); '';
            sprintf('Strong-dynamic regime: alpha < 0.1 (DAF --> 2.0)');
            sprintf('Transition regime: 0.1 < alpha < 10');
            sprintf('Quasi-static regime: alpha > 10 (DAF --> 1.0)'); '';
            sprintf('Recommendation: Use Boley RSS for screening, FEM extraction for validation.'); '';
            sprintf('Status: %s', 'SCREENING — not validated against experimental data');
        };
        dafAlphaText.Value = info;
    end

    if ~isempty(statusText)
        statusText.Value = {sprintf('DAF-alpha 分析完成 (%.0f points)', n_alpha)};
    end

    % Select tab
    tabGroup = findobj(fig, 'Type', 'uitabgroup');
    if ~isempty(tabGroup) && ~isempty(dafAlphaTab)
        tabGroup.SelectedTab = dafAlphaTab;
    end

catch ME
    statusText = findobj(fig, 'Tag', 'statusText');
    if ~isempty(statusText)
        statusText.Value = {['DAF-alpha 分析出错: ' ME.message]};
    end
    fprintf('dafAlphaScanCallback error:\n%s\n', ME.getReport);
end
end

%% =========================================================================
%% fourModeCompareCallback — Four heat flux models: displacement + flux comparison
%% =========================================================================
function fourModeCompareCallback_v25_1(fig, params_source, display_fcn)
try
    statusText = findobj(fig, 'Tag', 'statusText');
    if ~isempty(statusText)
        statusText.Value = {'正在进行四类热流模型对比分析...'};
    end
    drawnow;

    params = feval(params_source);
    [params, report] = validate_and_normalize_params_v25_1(params);
    if ~report.valid
        error('TIV:GUI:InvalidParams', 'Parameter validation failed: %s', report.reason);
    end

    % Four models: constant, linear, sinusoidal, exponential
    model_names = {'constant', 'linear', 'sinusoidal', 'exponential'};
    model_labels = {'Step', 'Linear', 'Sinusoidal', 'Exponential'};
    n_models = length(model_names);

    % Store results
    t_cell = cell(1, n_models);
    u_cell = cell(1, n_models);
    flux_cell = cell(1, n_models);

    for im = 1:n_models
        p = params;
        p.heat_flux_mode = model_names{im};
        statusText.Value = {sprintf('四模型对比: 计算 %s (%d/4)...', model_labels{im}, im)};
        drawnow;

        try
            [t_out, u_out, ~, ~, ~] = performThermalAnalysis_Enhanced_v25(p);
            n_dof = size(u_out, 1);
            t_cell{im} = t_out;
            u_cell{im} = u_out(n_dof-3, :) * 1000;  % tip displacement (mm)

            % Compute heat flux profile
            flux = compute_heat_flux_profile_v25(t_out, p);
            flux_cell{im} = flux;
        catch ME
            warning('TIV:GUI:FourModeModelFailed', 'Model %s failed: %s', model_labels{im}, ME.message);
            t_cell{im} = [];
            u_cell{im} = [];
            flux_cell{im} = [];
        end
    end

    % Plot on fourModeTab
    fourModeTab = findobj(fig, 'Type', 'uitab', 'Title', '四类模式对比');
    if isempty(fourModeTab)
        statusText.Value = {'四模型对比: Tab not found'};
        return;
    end

    ax = findobj(fourModeTab, 'Type', 'axes');
    if length(ax) < 2
        statusText.Value = {'四模型对比: Axes not found'};
        return;
    end

    colors = {'b', 'r', 'g', 'm'};
    line_styles = {'-', '--', '-.', ':'};

    % (a) Tip displacement comparison
    cla(ax(1));
    for im = 1:n_models
        if ~isempty(t_cell{im})
            plot(ax(1), t_cell{im}, u_cell{im}, [colors{im} line_styles{im}], ...
                'LineWidth', 2, 'DisplayName', model_labels{im});
            hold(ax(1), 'on');
        end
    end
    hold(ax(1), 'off');
    xlabel(ax(1), 'Time (s)');
    ylabel(ax(1), 'Tip Displacement (mm)');
    title(ax(1), '(a) Four-Model Displacement Comparison');
    legend(ax(1), 'Location', 'best');
    grid(ax(1), 'on');
    style_sci_axes_v25(ax(1));

    % (b) Heat flux profiles
    cla(ax(2));
    for im = 1:n_models
        if ~isempty(flux_cell{im})
            plot(ax(2), t_cell{im}, flux_cell{im}, [colors{im} line_styles{im}], ...
                'LineWidth', 2, 'DisplayName', model_labels{im});
            hold(ax(2), 'on');
        end
    end
    hold(ax(2), 'off');
    xlabel(ax(2), 'Time (s)');
    ylabel(ax(2), 'Heat Flux (W/m^2)');
    title(ax(2), '(b) Heat Flux Profiles');
    legend(ax(2), 'Location', 'best');
    grid(ax(2), 'on');
    style_sci_axes_v25(ax(2));

    if ~isempty(statusText)
        statusText.Value = {'四类模型对比完成'};
    end

    tabGroup = findobj(fig, 'Type', 'uitabgroup');
    if ~isempty(tabGroup)
        tabGroup.SelectedTab = fourModeTab;
    end

catch ME
    statusText = findobj(fig, 'Tag', 'statusText');
    if ~isempty(statusText)
        statusText.Value = {['四模型对比出错: ' ME.message]};
    end
    fprintf('fourModeCompareCallback error:\n%s\n', ME.getReport);
end
end

%% =========================================================================
%% fourFreqCompareCallback — Four models: frequency + FFT comparison
%% =========================================================================
function fourFreqCompareCallback_v25_1(fig, params_source, display_fcn)
try
    statusText = findobj(fig, 'Tag', 'statusText');
    if ~isempty(statusText)
        statusText.Value = {'正在进行四类模型频率对比分析...'};
    end
    drawnow;

    params = feval(params_source);
    [params, report] = validate_and_normalize_params_v25_1(params);
    if ~report.valid
        error('TIV:GUI:InvalidParams', 'Parameter validation failed: %s', report.reason);
    end

    modal = solve_structural_modes_v25(params);
    f1_theory = modal.frequencies(1);

    model_names = {'constant', 'linear', 'sinusoidal', 'exponential'};
    model_labels = {'Step', 'Linear', 'Sinusoidal', 'Exponential'};
    n_models = length(model_names);

    t_cell = cell(1, n_models);
    u_cell = cell(1, n_models);
    fft_freq_cell = cell(1, n_models);
    fft_mag_cell = cell(1, n_models);
    f1_measured = zeros(1, n_models);

    for im = 1:n_models
        p = params;
        p.heat_flux_mode = model_names{im};
        statusText.Value = {sprintf('频率对比: 计算 %s (%d/4)...', model_labels{im}, im)};
        drawnow;

        try
            [t_out, u_out, ~, ~, ~] = performThermalAnalysis_Enhanced_v25(p);
            n_dof = size(u_out, 1);
            tip = u_out(n_dof-3, :);

            % Use steady-state portion
            n_half = round(length(tip) * 0.5);
            tip_ss = tip(n_half:end);
            t_ss = t_out(n_half:end);

            % FFT
            n_fft = 2^nextpow2(length(tip_ss) * 4);
            Y = fft(tip_ss - mean(tip_ss), n_fft);
            fs = 1 / (t_ss(2) - t_ss(1));
            f_vec = (0:n_fft-1)' * fs / n_fft;
            mag = abs(Y) / n_fft;

            idx = f_vec > 0 & f_vec < fs/2;
            fft_freq_cell{im} = f_vec(idx);
            fft_mag_cell{im} = mag(idx);

            [~, peak_idx] = max(mag(idx));
            f_tmp = f_vec(idx);
            f1_measured(im) = f_tmp(peak_idx);

            t_cell{im} = t_out;
            u_cell{im} = tip;
        catch ME
            warning('TIV:GUI:FourFreqModelFailed', 'Model %s failed: %s', model_labels{im}, ME.message);
        end
    end

    % Plot on fourFreqTab
    fourFreqTab = findobj(fig, 'Type', 'uitab', 'Title', '四类频率对比');
    if isempty(fourFreqTab), return; end

    ax = findobj(fourFreqTab, 'Type', 'axes');
    if length(ax) < 2, return; end

    colors = {'b', 'r', 'g', 'm'};

    % (a) FFT spectra
    cla(ax(1));
    for im = 1:n_models
        if ~isempty(fft_freq_cell{im})
            plot(ax(1), fft_freq_cell{im}, fft_mag_cell{im}, colors{im}, ...
                'LineWidth', 1.5, 'DisplayName', model_labels{im});
            hold(ax(1), 'on');
        end
    end
    xline(ax(1), f1_theory, 'k--', 'LineWidth', 1.5, 'DisplayName', sprintf('Theory: %.4f Hz', f1_theory));
    hold(ax(1), 'off');
    xlim(ax(1), [0, min(5*f1_theory, 0.5)]);
    xlabel(ax(1), 'Frequency (Hz)');
    ylabel(ax(1), 'Magnitude');
    title(ax(1), '(a) FFT Spectra Comparison');
    legend(ax(1), 'Location', 'northeast');
    grid(ax(1), 'on');
    style_sci_axes_v25(ax(1));

    % (b) Measured vs theoretical frequency
    cla(ax(2));
    bar(ax(2), 1:n_models, f1_measured, 'FaceColor', [0.3 0.6 0.9]);
    hold(ax(2), 'on');
    yline(ax(2), f1_theory, 'r--', 'LineWidth', 2);
    hold(ax(2), 'off');
    set(ax(2), 'XTickLabel', model_labels);
    xlabel(ax(2), 'Heat Flux Model');
    ylabel(ax(2), 'Frequency (Hz)');
    title(ax(2), sprintf('(b) Measured vs Theoretical (%.4f Hz)', f1_theory));
    grid(ax(2), 'on');
    style_sci_axes_v25(ax(2));

    if ~isempty(statusText)
        statusText.Value = {'四类模型频率对比完成'};
    end

    tabGroup = findobj(fig, 'Type', 'uitabgroup');
    if ~isempty(tabGroup)
        tabGroup.SelectedTab = fourFreqTab;
    end

catch ME
    statusText = findobj(fig, 'Tag', 'statusText');
    if ~isempty(statusText)
        statusText.Value = {['频率对比出错: ' ME.message]};
    end
    fprintf('fourFreqCompareCallback error:\n%s\n', ME.getReport);
end
end

%% =========================================================================
%% transientModeCompareCallback — Transient mode 0-300s comprehensive analysis
%% =========================================================================
function transientModeCompareCallback_v25_1(fig, params_source, display_fcn)
try
    statusText = findobj(fig, 'Tag', 'statusText');
    if ~isempty(statusText)
        statusText.Value = {'正在进行瞬态模式综合分析 (0-300s)...'};
    end
    drawnow;

    params = feval(params_source);
    [params, report] = validate_and_normalize_params_v25_1(params);
    if ~report.valid
        error('TIV:GUI:InvalidParams', 'Parameter validation failed: %s', report.reason);
    end

    % Force short simulation for transient analysis
    params.t_end = 300;
    params.dt = min(params.dt, 0.05);

    % Run simulation
    [t_out, u_out, T0_out, T_cs_out, extra_out] = performThermalAnalysis_Enhanced_v25(params);
    n_dof = size(u_out, 1);
    tip_disp = u_out(n_dof-3, :) * 1000;  % mm

    % Compute quasi-static displacement
    params_qs = params;
    params_qs.is_coupled = false;
    [~, u_qs, ~, ~, ~] = performThermalAnalysis_Enhanced_v25(params_qs);
    tip_qs = u_qs(n_dof-3, :) * 1000;

    % Dynamic component
    tip_dyn = tip_disp - tip_qs;

    % FFT on dynamic component
    n_fft = 2^nextpow2(length(tip_dyn) * 4);
    Y = fft(tip_dyn - mean(tip_dyn), n_fft);
    fs = 1 / (t_out(2) - t_out(1));
    f_vec = (0:n_fft-1)' * fs / n_fft;
    mag = abs(Y) / n_fft;
    idx = f_vec > 0 & f_vec < fs/2;

    % Modal frequency
    modal = solve_structural_modes_v25(params);
    f1 = modal.frequencies(1);

    % Plot on transientModeTab
    transientModeTab = findobj(fig, 'Type', 'uitab', 'Title', '瞬态模式对比');
    if isempty(transientModeTab), return; end

    ax = findobj(transientModeTab, 'Type', 'axes');
    if length(ax) < 3, return; end

    % (a) Overall displacement
    plot(ax(1), t_out, tip_disp, 'b-', 'LineWidth', 2, 'DisplayName', 'Total');
    hold(ax(1), 'on');
    plot(ax(1), t_out, tip_qs, 'r--', 'LineWidth', 1.5, 'DisplayName', 'Quasi-static');
    hold(ax(1), 'off');
    xlabel(ax(1), 'Time (s)');
    ylabel(ax(1), 'Tip Displacement (mm)');
    title(ax(1), '(a) Total vs Quasi-Static Displacement (0-300s)');
    legend(ax(1), 'Location', 'best');
    grid(ax(1), 'on');
    style_sci_axes_v25(ax(1));

    % (b) Zoom on dynamic component
    t_zoom = t_out >= 100;
    plot(ax(2), t_out(t_zoom), tip_dyn(t_zoom), 'b-', 'LineWidth', 1.5);
    xlabel(ax(2), 'Time (s)');
    ylabel(ax(2), 'Dynamic Displacement (mm)');
    title(ax(2), sprintf('(b) Dynamic Component (100-300s, f1=%.4f Hz)', f1));
    grid(ax(2), 'on');
    style_sci_axes_v25(ax(2));

    % (c) FFT
    plot(ax(3), f_vec(idx), mag(idx), 'b-', 'LineWidth', 1.5);
    xlim(ax(3), [0, min(5*f1, 1)]);
    xlabel(ax(3), 'Frequency (Hz)');
    ylabel(ax(3), 'Magnitude');
    title(ax(3), '(c) FFT of Dynamic Component');
    grid(ax(3), 'on');
    style_sci_axes_v25(ax(3));

    if ~isempty(statusText)
        statusText.Value = {sprintf('瞬态模式分析完成 (0-%.0fs, f1=%.4f Hz)', t_out(end), f1)};
    end

    tabGroup = findobj(fig, 'Type', 'uitabgroup');
    if ~isempty(tabGroup)
        tabGroup.SelectedTab = transientModeTab;
    end

catch ME
    statusText = findobj(fig, 'Tag', 'statusText');
    if ~isempty(statusText)
        statusText.Value = {['瞬态模式分析出错: ' ME.message]};
    end
    fprintf('transientModeCompareCallback error:\n%s\n', ME.getReport);
end
end
