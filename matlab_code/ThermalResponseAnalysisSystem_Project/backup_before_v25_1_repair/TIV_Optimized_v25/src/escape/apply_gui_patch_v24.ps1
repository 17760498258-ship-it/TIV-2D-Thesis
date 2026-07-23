# apply_gui_patch_v24.ps1 — Apply v24 escape tab changes to ThermalResponseAnalysisSystem_v22.m
$ErrorActionPreference = "Stop"
$file = 'D:\CC——matlab\TIV_manuscript_Code\matlab_code\ThermalResponseAnalysisSystem_v22.m'
$bak = $file + '.bak_escape_v24'
Copy-Item $file $bak -Force
Write-Output "Backup saved to: $bak"

$content = [System.IO.File]::ReadAllText($file, [System.Text.Encoding]::UTF8)

# === 1. Tab title ===
$content = $content.Replace("'Title', '逃逸时间分析'", "'Title', '增长率与事件时间'")

# === 2. Button text ===
$content = $content.Replace("'Text', '执行逃逸时间检测'", "'Text', '执行增长率与事件分析'")

# === 3. Tab comment ===
$content = $content.Replace("% Tab 26: 逃逸时间分析 (v21 新增)", "% Tab 26: 增长率与事件时间分析 (v24 refactored)")

# === 4. (a) axis title ===
$content = $content.Replace("'(a) Displacement + Escape Point'", "'(a) Dynamic Displacement & Envelope'")

# === 5. (b) axis title ===
$content = $content.Replace("'(b) Amplitude Envelope + Growth Rate'", "'(b) Cycle Amplitude & Robust Growth Fit'")

# === 6. (c) axis title ===
$content = $content.Replace("'(c) t_{esc} vs Heat Flux'", "'(c) Growth Rate & Event Time vs Heat Flux'")

# === 7. (d) axis title ===
$content = $content.Replace("'(d) t_{esc} vs Damping'", "'(d) Growth Rate & Event Time vs Damping'")

# === 8. xlabel damping ===
$content = $content.Replace("'Damping \mu'", "'Modal Damping Ratio \zeta'")

# === 9. ylabel for flux/damp from t_esc to gamma/event ===
$content = $content.Replace("'t_{esc} (s)'", "'\gamma (s^{-1}) / t_{event} (s)'")

# === 10. Table ColumnName ===
$oldCols = "{'工况', 't_esc(s)', 'A_noise', 'γ_dormant', 'γ_post', '休眠比', '严重程度'}"
$newCols = "{'Case', 'Regime', 'Gamma', 'Gamma10', 'Event', 'ObsEnd', 'Censor'}"
$content = $content.Replace($oldCols, $newCols)

# === 11. Table ColumnWidth ===
$content = $content.Replace("{75, 65, 65, 70, 70, 60, 95}", "{80, 70, 70, 60, 65, 55, 55}")

# === 12. Add A_crit input and toggle button (insert after button) ===
$oldBtnLine = "'FontWeight', 'bold', 'FontColor', 'white');"
$newBtnBlock = @"

'FontWeight', 'bold', 'FontColor', 'white');

% A_crit input
uilabel(escapeTab, 'Position', [180, 883, 100, 22], 'Text', '工程阈值 A_{crit} (mm):', ...
    'FontSize', 9, 'FontWeight', 'bold');
AcritEdit = uieditfield(escapeTab, 'numeric', 'Position', [290, 885, 70, 22], ...
    'Value', NaN, 'Limits', [0, 1000], 'Tooltip', 'Engineering amplitude limit. NaN = disabled.');
uilabel(escapeTab, 'Position', [370, 883, 200, 22], 'Text', '(NaN=仅报告增长率)', ...
    'FontSize', 8, 'FontColor', [0.5, 0.5, 0.5]);

% Table toggle button
escTableToggleBtn = uibutton(escapeTab, 'Position', [580, 435, 160, 22], ...
    'Text', '切换完整诊断表', 'ButtonPushedFcn', @(~,~) toggleEscapeTable(), ...
    'FontSize', 8, 'BackgroundColor', [0.9, 0.9, 0.9]);
escapeTableMode = 'summary';
"@
$content = $content.Replace($oldBtnLine, $newBtnBlock)

# === 13. Adjust axes positions for 2x2 layout ===
$content = $content.Replace("'Position', [30, 480, 520, 370]", "'Position', [30, 490, 530, 380]")
$content = $content.Replace("'Position', [580, 480, 520, 370]", "'Position', [580, 490, 530, 380]")
$content = $content.Replace("'Position', [30, 50, 250, 380]", "'Position', [30, 40, 370, 400]")
$content = $content.Replace("'Position', [300, 50, 250, 380]", "'Position', [420, 40, 370, 400]")
$content = $content.Replace("'Position', [580, 50, 520, 380]", "'Position', [810, 40, 340, 400]")

# === 14. Replace the callback function ===
# Find exact boundaries
$func_start = $content.IndexOf("function escapeTimeAnalysisCallback")
$rad_start = $content.IndexOf("function radiationAnalysisCallback")
if ($func_start -lt 0 -or $rad_start -lt 0) {
    Write-Error "Cannot find function boundaries"
    exit 1
}
# Find the 'end' that closes escapeTimeAnalysisCallback (the last 'end' before radiation callback)
$end_pos = $content.LastIndexOf("end", $rad_start)
if ($end_pos -lt 0) {
    Write-Error "Cannot find end of escape callback"
    exit 1
}
# Include "end" + newline (3 chars for end + 2 for \r\n)
$old_len = $end_pos + 5 - $func_start
Write-Output "Replacing old callback ($old_len bytes) with v24 callback..."

$newCallback = @'

function escapeTimeAnalysisCallback(~, ~)
% v24: Amplitude Growth & Event-Time Analysis
params = getAnalysisParameters();
modal = solve_structural_modes(params);

esc_opts = struct();
esc_opts.run_sweeps = true;
esc_opts.run_stability = true;
esc_opts.run_numerics = false;

% Read A_crit from GUI (mm -> m)
try
    esc_opts.A_crit = AcritEdit.Value / 1000;
    if isnan(esc_opts.A_crit) || esc_opts.A_crit <= 0
        esc_opts.A_crit = NaN;
        esc_opts.threshold_source = 'undefined';
    else
        esc_opts.threshold_source = 'user_defined';
    end
catch
    esc_opts.A_crit = NaN;
    esc_opts.threshold_source = 'undefined';
end

result = compute_escape_analysis_v24(params, modal, esc_opts);

% ---- (a) Dynamic displacement + envelope ----
cla(ax_esc_disp); hold(ax_esc_disp, 'on');
plot(ax_esc_disp, result.t_vec, result.u_dyn*1000, 'r-', 'LineWidth', 1.2);
if result.cyc.n_cycles > 0
    plot(ax_esc_disp, result.cyc.cyc_t, result.cyc.cyc_A*1000, 'b-', 'LineWidth', 1.8);
    plot(ax_esc_disp, result.cyc.cyc_t, -result.cyc.cyc_A*1000, 'b-', 'LineWidth', 1.8);
end
t0 = params.heat_flux_start_time;
xline(ax_esc_disp, t0, 'k--', 'Heat ON', 'LineWidth', 1);
if ~isnan(result.t_thermal_moment_stable)
    xline(ax_esc_disp, result.t_thermal_moment_stable, 'g--', 'Thermal stable', 'LineWidth', 1);
end
if ~isnan(result.A_crit) && result.A_crit > 0
    yline(ax_esc_disp, result.A_crit*1000, 'r:', sprintf('A_{crit}=%.1f mm', result.A_crit*1000), 'LineWidth', 1);
end
if result.event_observed
    xline(ax_esc_disp, result.t_event, 'r-', 'Event', 'LineWidth', 1.5);
end
xlabel(ax_esc_disp, 'Time (s)'); ylabel(ax_esc_disp, 'Dynamic Disp (mm)');
title(ax_esc_disp, sprintf('(a) Dynamic Displacement | Regime: %s', strrep(result.regime, '_', '\_')));
grid(ax_esc_disp, 'on'); hold(ax_esc_disp, 'off');

% ---- (b) Cycle amplitude + robust growth fit ----
cla(ax_esc_env); hold(ax_esc_env, 'on');
if result.cyc.n_cycles > 0
    plot(ax_esc_env, result.cyc.cyc_t, result.cyc.cyc_A*1000, 'b-o', ...
        'LineWidth', 1.5, 'MarkerSize', 4);
end
yline(ax_esc_env, result.A_floor*1000, 'k:', 'A_{floor} (num.)', 'LineWidth', 0.8);

if result.fit_valid && ~isnan(result.gamma)
    t_fit = result.cyc.cyc_t(result.cyc.cyc_t >= result.fit_start & ...
        result.cyc.cyc_t <= result.fit_end);
    if length(t_fit) > 2
        A_fit = exp(result.gr.intercept + result.gamma * t_fit) * 1000;
        plot(ax_esc_env, t_fit, A_fit, 'r-', 'LineWidth', 1.8);
        A_lo = exp(result.gr.intercept + result.gamma_CI_low * t_fit) * 1000;
        A_hi = exp(result.gr.intercept + result.gamma_CI_high * t_fit) * 1000;
        patch(ax_esc_env, [t_fit; flipud(t_fit)], [A_lo; flipud(A_hi)], ...
            'r', 'FaceAlpha', 0.1, 'EdgeColor', 'none');
    end
end
if ~isnan(result.A_crit) && result.A_crit > 0
    yline(ax_esc_env, result.A_crit*1000, 'r--', 'A_{crit}', 'LineWidth', 1.2);
end
if result.cp.has_change_point
    xline(ax_esc_env, result.cp.t_change, 'm--', 't_c', 'LineWidth', 1.5);
end
if result.event_observed
    xline(ax_esc_env, result.t_event, 'r-', 'Event', 'LineWidth', 1.5);
end
xlabel(ax_esc_env, 'Time (s)'); ylabel(ax_esc_env, 'Cycle Amplitude (mm)');
if ~isnan(result.gamma)
    tstr = sprintf('(b) Cycle Amp | \\gamma=%.2e [%.2e,%.2e] s^{-1} | 10-cyc=%.1f%% | R^2=%.3f', ...
        result.gamma, result.gamma_CI_low, result.gamma_CI_high, result.gamma10_pct, result.R2);
else
    tstr = '(b) Cycle Amplitude (growth rate unavailable)';
end
title(ax_esc_env, tstr);
grid(ax_esc_env, 'on'); hold(ax_esc_env, 'off');

% ---- (c) Gamma + Event map: Heat flux ----
cla(ax_esc_flux);
if isfield(result.sweep, 'flux_sweep') && ~isempty(result.sweep.flux_sweep)
    fs_all = result.sweep.flux_sweep;
    q_vals = [fs_all.flux];
    g_vals = [fs_all.gamma];
    g_lo = [fs_all.gamma_CI_low];
    g_hi = [fs_all.gamma_CI_high];
    valid_g = ~isnan(g_vals);

    yyaxis(ax_esc_flux, 'left');
    hold(ax_esc_flux, 'on');
    if sum(valid_g) > 1
        errorbar(ax_esc_flux, q_vals(valid_g), g_vals(valid_g), ...
            g_vals(valid_g)-g_lo(valid_g), g_hi(valid_g)-g_vals(valid_g), ...
            'bo-', 'LineWidth', 1.5, 'MarkerSize', 8, 'MarkerFaceColor', 'b');
    end
    stress_idx = [fs_all.is_stress_test];
    if any(stress_idx)
        plot(ax_esc_flux, q_vals(stress_idx), g_vals(stress_idx), ...
            'rs', 'MarkerSize', 10, 'LineWidth', 1.5);
    end
    if ~isnan(result.sweep.critical_flux)
        xline(ax_esc_flux, result.sweep.critical_flux, 'k--', ...
            sprintf('q_{cr}=%.0f', result.sweep.critical_flux), 'LineWidth', 1);
    end
    yline(ax_esc_flux, 0, 'k-', 'LineWidth', 0.5);
    ylabel(ax_esc_flux, '\gamma (s^{-1})', 'FontSize', 10);

    yyaxis(ax_esc_flux, 'right');
    obs_idx = find([fs_all.event_observed]);
    cen_idx = find(~[fs_all.event_observed]);
    if ~isempty(obs_idx)
        plot(ax_esc_flux, q_vals(obs_idx), [fs_all(obs_idx).t_event], ...
            'bo', 'MarkerSize', 8, 'MarkerFaceColor', 'b');
    end
    if ~isempty(cen_idx)
        plot(ax_esc_flux, q_vals(cen_idx), [fs_all(cen_idx).t_end], ...
            'rv', 'MarkerSize', 8, 'LineWidth', 1.5);
    end
    ylabel(ax_esc_flux, 't_{event} / t_{end} (s)', 'FontSize', 10);
end
xlabel(ax_esc_flux, 'Heat Flux (W/m^2)');
title(ax_esc_flux, sprintf('(c) Flux Map | %d obs / %d censored', ...
    sum([fs_all.event_observed]), sum(~[fs_all.event_observed])));
grid(ax_esc_flux, 'on'); hold(ax_esc_flux, 'off');

% ---- (d) Gamma + Event map: Damping ----
cla(ax_esc_damp);
if isfield(result.sweep, 'damping_sweep') && ~isempty(result.sweep.damping_sweep)
    ds_all = result.sweep.damping_sweep;
    z_vals = [ds_all.zeta];
    gd_vals = [ds_all.gamma];
    gd_lo = [ds_all.gamma_CI_low];
    gd_hi = [ds_all.gamma_CI_high];
    valid_gd = ~isnan(gd_vals);

    yyaxis(ax_esc_damp, 'left');
    hold(ax_esc_damp, 'on');
    if sum(valid_gd) > 1
        errorbar(ax_esc_damp, z_vals(valid_gd), gd_vals(valid_gd), ...
            gd_vals(valid_gd)-gd_lo(valid_gd), gd_hi(valid_gd)-gd_vals(valid_gd), ...
            'bs-', 'LineWidth', 1.5, 'MarkerSize', 8, 'MarkerFaceColor', 'b');
    end
    if ~isnan(result.sweep.critical_damping)
        xline(ax_esc_damp, result.sweep.critical_damping, 'k--', ...
            sprintf('\\zeta_{cr}=%.4f', result.sweep.critical_damping), 'LineWidth', 1);
    end
    yline(ax_esc_damp, 0, 'k-', 'LineWidth', 0.5);
    set(ax_esc_damp, 'XScale', 'log');
    ylabel(ax_esc_damp, '\gamma (s^{-1})', 'FontSize', 10);

    yyaxis(ax_esc_damp, 'right');
    obs_d = find([ds_all.event_observed]);
    cen_d = find(~[ds_all.event_observed]);
    if ~isempty(obs_d)
        plot(ax_esc_damp, z_vals(obs_d), [ds_all(obs_d).t_event], ...
            'bo', 'MarkerSize', 8, 'MarkerFaceColor', 'b');
    end
    if ~isempty(cen_d)
        plot(ax_esc_damp, z_vals(cen_d), [ds_all(cen_d).t_end], ...
            'rv', 'MarkerSize', 8, 'LineWidth', 1.5);
    end
    if result.sweep.n_censored_damp == length(ds_all)
        text(ax_esc_damp, mean(z_vals), mean([ds_all.t_end]), ...
            'ALL CENSORED', 'FontSize', 10, 'Color', 'r', ...
            'HorizontalAlignment', 'center', 'FontWeight', 'bold');
    end
    ylabel(ax_esc_damp, 't_{event} / t_{end} (s)', 'FontSize', 10);
end
xlabel(ax_esc_damp, 'Modal Damping Ratio \zeta');
title(ax_esc_damp, sprintf('(d) Damping Map | %d obs / %d censored', ...
    sum([ds_all.event_observed]), sum(~[ds_all.event_observed])));
grid(ax_esc_damp, 'on'); hold(ax_esc_damp, 'off');

% ---- Table ----
updateEscapeTable(result);

% ---- Status ----
censor_info = '';
if result.censored
    censor_info = sprintf(' | Right-censored at %.0f s', result.t_end);
end
escape_note = '';
if ~result.model_supports_nonlinear_escape
    escape_note = ' | Nonlinear escape: DISABLED (beam->ANCF plate required)';
end
stab_info = '';
if isfield(result, 'ls') && ~isnan(result.ls.sigma_max)
    stab_info = sprintf(' | sigma_{max}=%.2e s^{-1}', result.ls.sigma_max);
end
statusText.Value = {sprintf(['[v24 Growth & Event] Regime: %s | gamma=%.2e [%.2e,%.2e] s^{-1} | ' ...
    '10-cyc=%.1f%% | R^2=%.3f%s%s%s'], ...
    result.regime, result.gamma, result.gamma_CI_low, result.gamma_CI_high, ...
    result.gamma10_pct, result.R2, censor_info, stab_info, escape_note)};

fprintf('\n');
for i = 1:length(result.diag)
    fprintf('%s\n', result.diag{i});
end
fprintf('\n');

tabGroup.SelectedTab = escapeTab;
end

%% ---- Table toggle helper ----
function toggleEscapeTable()
if strcmp(escapeTableMode, 'summary')
    escapeTableMode = 'full';
    escTableToggleBtn.Text = '切换摘要表';
else
    escapeTableMode = 'summary';
    escTableToggleBtn.Text = '切换完整诊断表';
end
end

function updateEscapeTable(result)
if strcmp(escapeTableMode, 'summary')
    T = result.table;
    if ~isempty(T)
        summary_cols = {'Case', 'ResponseRegime', 'Gamma_sInv', 'Gamma10_pct', ...
            'EventStatus', 'EventTime_s', 'ObservationEnd_s', 'CensorType'};
        avail_cols = intersect(summary_cols, T.Properties.VariableNames, 'stable');
        escResultTable.Data = table2cell(T(:, avail_cols));
        escResultTable.ColumnName = avail_cols;
        col_w = zeros(1, length(avail_cols));
        for j = 1:length(avail_cols)
            col_w(j) = min(120, max(55, length(avail_cols{j})*8));
        end
        escResultTable.ColumnWidth = num2cell(col_w);
    end
else
    T = result.table;
    if ~isempty(T)
        escResultTable.Data = table2cell(T);
        escResultTable.ColumnName = T.Properties.VariableNames;
    end
end
end
'@

# Combine: before func + new callback + after old func (keep section marker for radiation)
$before = $content.Substring(0, $func_start)
$after = $content.Substring($end_pos + 5)  # +5 for "end\r\n"
$newContent = $before + $newCallback + $after

[System.IO.File]::WriteAllText($file, $newContent, [System.Text.Encoding]::UTF8)
$newSize = (Get-Item $file).Length
Write-Output "Patch applied. New file size: $newSize bytes"
Write-Output "Done. Original backed up to: $bak"
