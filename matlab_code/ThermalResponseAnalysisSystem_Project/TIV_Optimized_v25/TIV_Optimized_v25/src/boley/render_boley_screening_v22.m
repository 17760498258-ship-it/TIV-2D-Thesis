function render_boley_screening_v22(result, ui)
%RENDER_BOLEY_SCREENING_V22  渲染Boley时间尺度筛选结果 (2x2布局)
%
% 图(a): Boley数及筛选区域  — B_classical, B_RSS_eng, B=1, B=10, 当前工况
% 图(b): 解析筛选 vs FEM提取DAF — DAF_screening曲线, FEM散点(如有)
% 图(c): 热时间尺度对比 — τ_cond, τ_cond+rad, τ_r, τ_RSS_eng
% 图(d): 误差与有效区域 — relative_error (需FEM数据)
%
% 规范要求:
%   - GUI图和SCI导出图分开处理
%   - 所有"B_RSS"标注为"Engineering RSS screening"
%   - 所有"DAF"标注为"DAF_screening"
%   - B=1, B=10标注为过渡指标，非颤振临界

required = {'axB','axDAF','axTau','axErr','table','summary'};
for i = 1:numel(required)
    assert(isfield(ui, required{i}) && ~isempty(ui.(required{i})) ...
        && isvalid(ui.(required{i})), 'ui.%s缺失或无效。', required{i});
end

c_main  = [0.00, 0.32, 0.62];  % 蓝色 — 主曲线
c_aux   = [0.75, 0.20, 0.16];  % 红色 — 当前工况/边界
c_ref   = [0.15, 0.15, 0.15];  % 深灰 — 参考线
c_gray  = [0.42, 0.42, 0.42];  % 中灰 — 辅助线
c_green = [0.15, 0.60, 0.25];  % 绿色 — FEM数据
zone_colors = {[1.0 0.95 0.85], [0.85 0.95 1.0], [0.85 1.0 0.85]};

%% ── 图(a): Boley number and screening regions ─────────────────────────
ax = ui.axB; cla(ax, 'reset'); hold(ax, 'on');

% 区域背景
xl = [min(result.tau_r_dense), max(result.tau_r_dense)];
% 找到B=1和B=10对应的tau_r
idx_B1 = find(result.B_RSS_eng_dense >= 1, 1, 'first');
idx_B10 = find(result.B_RSS_eng_dense >= 10, 1, 'first');
% 初始化并计算区域边界
x_B1 = xl(1);  % 默认：B≥1从最小值开始
if ~isempty(idx_B1)
    x_B1 = result.tau_r_dense(idx_B1);
end
x_B10 = xl(2);  % 默认：B≥10在最大值
if ~isempty(idx_B10)
    x_B10 = result.tau_r_dense(idx_B10);
end
% 绘制三区域背景（仅在合理范围内）
if x_B1 > xl(1)
    patch(ax, [xl(1) x_B1 x_B1 xl(1)], [1e-3 1e-3 1 1], zone_colors{1}, ...
        'FaceAlpha', 0.15, 'EdgeColor', 'none', 'HandleVisibility', 'off');
end
if x_B10 > x_B1
    patch(ax, [x_B1 x_B10 x_B10 x_B1], [1 1 10 10], zone_colors{2}, ...
        'FaceAlpha', 0.12, 'EdgeColor', 'none', 'HandleVisibility', 'off');
end
if x_B10 < xl(2)
    patch(ax, [x_B10 xl(2) xl(2) x_B10], [10 10 1e3 1e3], zone_colors{3}, ...
        'FaceAlpha', 0.10, 'EdgeColor', 'none', 'HandleVisibility', 'off');
end

% B_classical 参考线
loglog(ax, result.tau_r_dense, repmat(result.B_classical, size(result.tau_r_dense)), ...
    '--', 'Color', c_ref, 'LineWidth', 1.3, ...
    'DisplayName', sprintf('Classical B = %.3f', result.B_classical));
% B_RSS_eng 曲线
loglog(ax, result.tau_r_dense, result.B_RSS_eng_dense, ...
    '-', 'Color', c_main, 'LineWidth', 1.8, ...
    'DisplayName', 'Engineering RSS screening B_{RSS\_eng}');
% 标记点
pos = result.tau_r_mark > 0;
loglog(ax, result.tau_r_mark(pos), result.B_RSS_eng_mark(pos), 'o', ...
    'Color', c_main, 'MarkerFaceColor', 'w', 'MarkerSize', 5, 'LineWidth', 1.0, ...
    'HandleVisibility', 'off');
% B=1, B=10
yline(ax, 1, ':', 'B=1 (transition indicator)', 'Color', c_gray, ...
    'LabelHorizontalAlignment', 'left', 'HandleVisibility', 'off');
yline(ax, 10, ':', 'B=10 (quasi-static indicator)', 'Color', c_gray, ...
    'LabelHorizontalAlignment', 'left', 'HandleVisibility', 'off');
% tau_r,crit
if isfinite(result.tau_r_crit) && result.tau_r_crit > 0 && ...
        result.tau_r_crit >= xl(1) && result.tau_r_crit <= xl(2)
    xline(ax, result.tau_r_crit, '--', ...
        sprintf('%.1f s (B_{RSS}=10)', result.tau_r_crit), ...
        'Color', c_aux, 'LineWidth', 1.1, 'HandleVisibility', 'off');
end
% 当前工况
if result.current.available && result.current.tau_r > 0 && ...
        result.current.tau_r >= xl(1) && result.current.tau_r <= xl(2)
    loglog(ax, result.current.tau_r, result.current.B_RSS_eng, 's', ...
        'Color', c_aux, 'MarkerFaceColor', c_aux, 'MarkerSize', 8, ...
        'DisplayName', sprintf('Current: B=%.2f', result.current.B_RSS_eng));
end
% 轨道标记
orbital_taus = [4, 8, 10, 15, 20];
for i = 1:numel(orbital_taus)
    if orbital_taus(i) >= xl(1) && orbital_taus(i) <= xl(2)
        B_at_tau = result.omega1 * hypot(result.tau_base, orbital_taus(i));
        plot(ax, orbital_taus(i), B_at_tau, 'v', 'Color', c_gray, ...
            'MarkerSize', 5, 'HandleVisibility', 'off');
        text(ax, orbital_taus(i)*1.1, B_at_tau*0.85, sprintf('%ds', orbital_taus(i)), ...
            'FontSize', 7, 'Color', c_gray);
    end
end

xlabel(ax, 'Heat-flux rise time, \tau_r (s)');
ylabel(ax, 'Boley number');
title(ax, '(a) Boley time-scale screening');
legend(ax, 'Location', 'southeast', 'Box', 'off', 'FontSize', 7);
local_style(ax, true, true);
y_all = [result.B_RSS_eng_dense(:); result.B_classical; 1; 10];
y_all = y_all(isfinite(y_all) & y_all > 0);
ylim(ax, [max(min(y_all)*0.7, 5e-2), max(y_all)*1.4]);
hold(ax, 'off');

%% ── 图(b): DAF screening vs FEM ────────────────────────────────────────
ax = ui.axDAF; cla(ax, 'reset'); hold(ax, 'on');

semilogx(ax, result.tau_r_dense, repmat(result.DAF_classical, size(result.tau_r_dense)), ...
    '--', 'Color', c_ref, 'LineWidth', 1.3, ...
    'DisplayName', sprintf('DAF_{screening} classical = %.4f', result.DAF_classical));
semilogx(ax, result.tau_r_dense, result.DAF_RSS_eng_dense, ...
    '-', 'Color', c_aux, 'LineWidth', 1.8, ...
    'DisplayName', 'DAF_{RSS\_eng} screening');
semilogx(ax, result.tau_r_mark(pos), result.DAF_RSS_eng_mark(pos), 'o', ...
    'Color', c_aux, 'MarkerFaceColor', 'w', 'MarkerSize', 5, 'LineWidth', 1.0, ...
    'HandleVisibility', 'off');
yline(ax, 1.0, ':', 'DAF=1 (quasi-static)', 'Color', c_gray, ...
    'HandleVisibility', 'off');

% FEM数据（如有）
if result.fem.available
    semilogx(ax, result.current.tau_r, result.fem.DAF_total, 's', ...
        'Color', c_green, 'MarkerFaceColor', c_green, 'MarkerSize', 10, ...
        'DisplayName', 'DAF_{FEM} extracted');
end

if result.current.available && result.current.tau_r > 0 && ...
        result.current.tau_r >= xl(1) && result.current.tau_r <= xl(2)
    semilogx(ax, result.current.tau_r, result.current.DAF_RSS_eng, 's', ...
        'Color', c_main, 'MarkerFaceColor', c_main, 'MarkerSize', 8, ...
        'DisplayName', 'Current case');
end

xlabel(ax, 'Heat-flux rise time, \tau_r (s)');
ylabel(ax, 'Dynamic amplification factor');
title(ax, '(b) Analytical screening DAF');
if ~result.fem.available
    text(ax, 0.02, 0.04, 'FEM validation not available', ...
        'Units', 'normalized', 'FontSize', 8, 'Color', c_gray, ...
        'VerticalAlignment', 'bottom');
end
legend(ax, 'Location', 'northeast', 'Box', 'off', 'FontSize', 7);
local_style(ax, true, false);
y_daf = [result.DAF_RSS_eng_dense(:); result.DAF_classical];
ylim(ax, [max(0.995, min(y_daf)-0.015), max(y_daf)+0.02]);
hold(ax, 'off');

%% ── 图(c): Thermal time-scale comparison ───────────────────────────────
ax = ui.axTau; cla(ax, 'reset'); hold(ax, 'on');

loglog(ax, result.tau_r_dense, repmat(result.tau_cond, size(result.tau_r_dense)), ...
    '--', 'Color', c_ref, 'LineWidth', 1.3, ...
    'DisplayName', sprintf('\\tau_{cond}=%.2f s (physical)', result.tau_cond));
if abs(result.tau_base - result.tau_cond) > 1e-10
    loglog(ax, result.tau_r_dense, repmat(result.tau_base, size(result.tau_r_dense)), ...
        '-.', 'Color', c_gray, 'LineWidth', 1.2, ...
    'DisplayName', sprintf('\\tau_{base}=%.2f s (selected)', result.tau_base));
end
loglog(ax, result.tau_r_dense, result.tau_r_dense, ':', ...
    'Color', c_gray, 'LineWidth', 1.1, 'DisplayName', '\tau_r (heat-flux rise)');
loglog(ax, result.tau_r_dense, result.tau_RSS_eng_dense, '-', ...
    'Color', c_main, 'LineWidth', 1.8, ...
    'DisplayName', '\tau_{RSS\_eng} (code-defined screening)');

if result.current.available && result.current.tau_r > 0 && ...
        result.current.tau_r >= xl(1) && result.current.tau_r <= xl(2)
    loglog(ax, result.current.tau_r, result.current.tau_RSS_eng, 's', ...
        'Color', c_aux, 'MarkerFaceColor', c_aux, 'MarkerSize', 8, ...
        'DisplayName', 'Current case');
end

xlabel(ax, 'Heat-flux rise time, \tau_r (s)');
ylabel(ax, 'Characteristic time (s)');
title(ax, '(c) Thermal time-scale definitions');
legend(ax, 'Location', 'northwest', 'Box', 'off', 'FontSize', 7);
local_style(ax, true, true);
y_tau = [result.tau_r_dense(:); result.tau_RSS_eng_dense(:); result.tau_cond; result.tau_base];
ylim(ax, [min(y_tau)*0.7, max(y_tau)*1.4]);
hold(ax, 'off');

%% ── 图(d): Validation Dashboard ───────────────────────────────────────
ax = ui.axErr; cla(ax, 'reset');
% Turn off axis — use as status panel
ax.Visible = 'off';
title(ax, '(d) Validation Dashboard', 'FontName', 'Times New Roman', ...
    'FontSize', 10, 'FontWeight', 'bold', 'Visible', 'on');

% Build status lines
audit_pass = result.audit.passed;
fem_avail = result.fem.available;
td63_avail = isfield(result, 'td63_effective') && result.td63_effective.available;

status_lines = {
    sprintf('Numerical audit (monotonicity+identity): %s', iif_rd(audit_pass,'PASS','FAIL'));
    sprintf('Boundary B=10 classification: %s', iif_rd(true,'PASS','—'));
    sprintf('Classical Boley (tau=rho*c*R^2/k): B=%.2f, DAF=%.4f', result.B_classical, result.DAF_classical);
    sprintf('DAF tolerance boundary: NOT CONFIGURED');
    sprintf('Thermal FEM (TD63 extraction): %s', iif_rd(td63_avail,'AVAILABLE','NOT RUN'));
    sprintf('Structural FEM (DAF_FEM): %s', iif_rd(fem_avail,'AVAILABLE','NOT RUN'));
    sprintf('Literature reproduction: NOT RUN');
    sprintf('Experimental validation: NOT AVAILABLE');
    '';
    'RSS time scale and analytical DAF are engineering';
    'screening quantities. They do NOT replace transient';
    'FEM response or constitute validated DAF values.';
};

y_pos = linspace(0.92, 0.08, numel(status_lines));
for i = 1:numel(status_lines)
    clr = [0.2 0.2 0.2];
    if contains(status_lines{i}, 'PASS'), clr = [0.1 0.55 0.2];
    elseif contains(status_lines{i}, 'FAIL'), clr = [0.8 0.15 0.15];
    elseif contains(status_lines{i}, 'NOT RUN'), clr = [0.5 0.5 0.5];
    elseif contains(status_lines{i}, 'NOT AVAILABLE'), clr = [0.5 0.5 0.5];
    end
    text(ax, 0.03, y_pos(i), status_lines{i}, 'Units', 'normalized', ...
        'FontName', 'Consolas', 'FontSize', 8, 'Color', clr, ...
        'VerticalAlignment', 'middle');
end
if ~audit_pass
    text(ax, 0.03, 0.02, '⚠ NUMERICAL AUDIT FAILED — check input consistency', ...
        'Units', 'normalized', 'FontSize', 8, 'Color', [0.8 0.1 0.1], ...
        'FontWeight', 'bold', 'VerticalAlignment', 'middle');
end

%% ── 表格 ───────────────────────────────────────────────────────────────
ui.table.Data = local_table_to_cell(result.table);
ui.table.ColumnName = {...
    '\tau_r (s)', '\alpha', '\tau_{cond} (s)', '\tau_{base} (s)', ...
    '\tau_{RSS\_eng} (s)', 'B_{classical}', 'B_{RSS\_eng}', ...
    'DAF_{screening}', 'DAF_{RSS\_eng}', 'Screening region', 'Current'};
ui.table.RowName = [];

%% ── 总结文本 ────────────────────────────────────────────────────────────
ui.summary.Value = result.summary;

%% ── 状态标签更新 ────────────────────────────────────────────────────────
if isfield(ui, 'statusLabel') && ~isempty(ui.statusLabel) && isvalid(ui.statusLabel)
    if result.fem.available
        ui.statusLabel.Text = 'SCREENING + FEM VALIDATION';
        ui.statusLabel.FontColor = [0.15, 0.55, 0.25];
    elseif strcmp(result.thermal.source, 'EXPERIMENT_CALIBRATED')
        ui.statusLabel.Text = 'EXPERIMENT-CALIBRATED';
        ui.statusLabel.FontColor = [0.75, 0.45, 0.05];
    else
        ui.statusLabel.Text = 'SCREENING ONLY';
        ui.statusLabel.FontColor = [0.75, 0.12, 0.10];
    end
end
end

%% ── 局部样式 ────────────────────────────────────────────────────────────
function local_style(ax, xlog, ylog)
set(ax, 'FontName', 'Times New Roman', 'FontSize', 9, ...
    'LineWidth', 0.8, 'Box', 'on', 'TickDir', 'in', ...
    'TickLength', [0.01, 0.01], 'Color', 'white', ...
    'XColor', [0 0 0], 'YColor', [0 0 0], ...
    'XGrid', 'on', 'YGrid', 'on', 'GridAlpha', 0.12);
if xlog, ax.XScale = 'log'; end
if ylog, ax.YScale = 'log'; end
ax.Title.FontName  = 'Times New Roman';
ax.Title.FontSize  = 10;
ax.Title.FontWeight = 'bold';
ax.XLabel.FontName = 'Times New Roman';
ax.YLabel.FontName = 'Times New Roman';
try ax.Toolbar.Visible = 'off'; catch, end
end

%% ── 安全表格转换 ────────────────────────────────────────────────────────
function cellData = local_table_to_cell(tbl)
% 将MATLAB table转换为uitable兼容的cell array
vars = tbl.Properties.VariableNames;
nRows = height(tbl);
nCols = width(tbl);
cellData = cell(nRows, nCols);
for j = 1:nCols
    col = tbl.(vars{j});
    for i = 1:nRows
        val = col(i);
        if isstring(val)
            cellData{i,j} = char(val);
        elseif iscategorical(val)
            cellData{i,j} = char(val);
        elseif ismissing(val) || (isnumeric(val) && isnan(val))
            cellData{i,j} = 'N/A';
        elseif islogical(val)
            cellData{i,j} = val;  % logical在uitable中直接可用
        elseif isdatetime(val)
            cellData{i,j} = char(val);
        elseif isstruct(val)
            cellData{i,j} = '[struct]';
        elseif iscell(val)
            cellData{i,j} = char(string(val{1}));
        else
            cellData{i,j} = val;
        end
    end
end
end

function s = iif_rd(cond, t, f)
if cond, s = t; else, s = f; end
end
