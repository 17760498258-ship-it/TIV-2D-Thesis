function render_material_gui_optimized(result, ax_a, ax_alpha, ax_sm, ...
    ax_f1, result_table, detail_text, varargin)
%RENDER_MATERIAL_GUI_OPTIMIZED  Render material audit results (v22 phase3 fix)
%
% Fixes applied:
%   F1: Scientific notation for thermal diffusivity (%.4e not %f)
%   F2: Safe uitable Data conversion
%   F3: Mutually-exclusive status + overlapping flag display
%   F4: Proper blank-chart labelling when <2 valid materials

%% ── Audit mode label ────────────────────────────────────────────────────
n_valid = sum(result.source_verified & ~result.requires_clt);
if nargin >= 9, status_label = varargin{1}; else, status_label = []; end

%% ── 图(a): 热扩散率 ─────────────────────────────────────────────────────
cla(ax_a, 'reset'); hold(ax_a, 'on');
n = length(result.names);
colors = lines(n);
valid_idx = find(isfinite(result.thermal_diffusivity) & result.thermal_diffusivity > 0);
if length(valid_idx) >= 2
    for j = 1:length(valid_idx)
        i = valid_idx(j);
        fc = colors(i,:);
        if ~result.source_verified(i), fc = [0.7 0.7 0.7]; end
        if result.extrapolated(i), fc = fc * 0.5 + [0.5 0.5 0.5]; end
        bar(ax_a, i, result.thermal_diffusivity(i), 'FaceColor', fc);
        val_str = sprintf('%.4e', result.thermal_diffusivity(i));
        if result.extrapolated(i) && result.source_verified(i)
            val_str = [val_str ' (EXTRAP)'];
        end
        text(ax_a, i, result.thermal_diffusivity(i)*1.15, val_str, ...
            'HorizontalAlignment','center','FontSize',7,'Rotation',45);
    end
else
    text(ax_a, 0.5, 0.5, 'Data Availability Audit\n(insufficient valid materials for comparison)', ...
        'Units','normalized','FontSize',12,'Color',[0.5 0.5 0.5],...
        'HorizontalAlignment','center','FontWeight','bold');
end
set(ax_a, 'XTick', 1:n, 'XTickLabel', result.names, 'YScale', 'log');
ylabel(ax_a, 'a = k/(\rho c_p) (m^2 s^{-1})');
title(ax_a, sprintf('(a) Thermal Diffusivity at T_{ref}=%.1f K', result.T_ref));
xtickangle(ax_a, 25); grid(ax_a, 'on'); hold(ax_a, 'off');
local_style(ax_a);

%% ── 图(b): CTE ──────────────────────────────────────────────────────────
cla(ax_alpha, 'reset'); hold(ax_alpha, 'on');
alpha_vals = result.alpha * 1e6;
if length(valid_idx) >= 2
    for j = 1:length(valid_idx)
        i = valid_idx(j);
        if ~isfinite(alpha_vals(i))
            text(ax_alpha, i, 0.5, 'N/A','Color','r','FontWeight','bold',...
                'HorizontalAlignment','center','FontSize',8);
        else
            fc = colors(i,:);
            if ~result.source_verified(i), fc = [0.7 0.7 0.7]; end
            if result.extrapolated(i), fc = fc * 0.5 + [0.5 0.5 0.5]; end
            bar(ax_alpha, i, alpha_vals(i), 'FaceColor', fc);
            if result.requires_clt(i)
                text(ax_alpha, i, alpha_vals(i)+1, 'REQUIRES CLT',...
                    'Color','r','FontSize',7,'HorizontalAlignment','center');
            end
        end
    end
else
    text(ax_alpha, 0.5, 0.5, 'Data Availability Audit', ...
        'Units','normalized','FontSize',12,'Color',[0.5 0.5 0.5],...
        'HorizontalAlignment','center','FontWeight','bold');
end
yline(ax_alpha, 0, '-', 'Color',[0.35 0.35 0.35], 'LineWidth',0.8, 'HandleVisibility','off');
set(ax_alpha, 'XTick', 1:n, 'XTickLabel', result.names);
ylabel(ax_alpha, '\alpha (10^{-6} K^{-1})');
title(ax_alpha, sprintf('(b) CTE at T_{ref}=%.1f K', result.T_ref));
xtickangle(ax_alpha, 25); grid(ax_alpha, 'on'); hold(ax_alpha, 'off');
local_style(ax_alpha);

%% ── 图(c): 比模量 ───────────────────────────────────────────────────────
cla(ax_sm, 'reset'); hold(ax_sm, 'on');
sm_vals = result.specific_modulus / 1e6;
if length(valid_idx) >= 2
    for j = 1:length(valid_idx)
        i = valid_idx(j);
        if isfinite(sm_vals(i))
            fc = colors(i,:);
            if ~result.source_verified(i), fc = [0.7 0.7 0.7]; end
            bar(ax_sm, i, sm_vals(i), 'FaceColor', fc);
        end
    end
else
    text(ax_sm, 0.5, 0.5, 'Data Availability Audit', ...
        'Units','normalized','FontSize',12,'Color',[0.5 0.5 0.5],...
        'HorizontalAlignment','center','FontWeight','bold');
end
set(ax_sm, 'XTick', 1:n, 'XTickLabel', result.names);
ylabel(ax_sm, 'E/\rho (10^6 m^2 s^{-2})');
title(ax_sm, '(c) Specific Modulus (Material Index Only)');
xtickangle(ax_sm, 25); grid(ax_sm, 'on'); hold(ax_sm, 'off');
local_style(ax_sm);

%% ── 图(d): 结构基频 ─────────────────────────────────────────────────────
cla(ax_f1, 'reset'); hold(ax_f1, 'on');
if length(valid_idx) >= 2
    for j = 1:length(valid_idx)
        i = valid_idx(j);
        if isfinite(result.f1(i))
            fc = colors(i,:);
            if ~result.source_verified(i), fc = [0.7 0.7 0.7]; end
            if result.attachment_dominated(i), fc = fc * 0.6 + [0.4 0.4 0.4]; end
            bar(ax_f1, i, result.f1(i), 'FaceColor', fc);
            if result.attachment_dominated(i)
                text(ax_f1, i, result.f1(i)*1.05, 'ATT.DOM.',...
                    'Color','r','FontSize',6,'HorizontalAlignment','center');
            end
        else
            text(ax_f1, i, 0.002, 'N/A','Color','r','FontWeight','bold',...
                'HorizontalAlignment','center','FontSize',9);
        end
    end
else
    text(ax_f1, 0.5, 0.5, 'Data Availability Audit', ...
        'Units','normalized','FontSize',12,'Color',[0.5 0.5 0.5],...
        'HorizontalAlignment','center','FontWeight','bold');
end
set(ax_f1, 'XTick', 1:n, 'XTickLabel', result.names);
ylabel(ax_f1, 'f_1 (Hz)');
title(ax_f1, '(d) Fundamental Frequency with Current Attachments');
xtickangle(ax_f1, 25); grid(ax_f1, 'on'); hold(ax_f1, 'off');
local_style(ax_f1);

%% ── 表格 (F1+F2 修复) ───────────────────────────────────────────────────
if ~isempty(result_table) && isvalid(result_table)
    % Build safe cell array for uitable
    T_safe = local_build_safe_table(result);
    result_table.Data = T_safe;
    result_table.ColumnName = local_column_names(width(T_safe));
    result_table.RowName = [];
end

%% ── 总结文本 (F3 修复：互斥状态 + 重叠标志分离) ─────────────────────────
if ~isempty(detail_text) && isvalid(detail_text)
    detail_text.Value = local_build_summary(result, n_valid);
end

%% ── 状态标签 ────────────────────────────────────────────────────────────
if ~isempty(status_label) && isvalid(status_label)
    if n_valid < 2
        status_label.Text = 'AUDIT ONLY — insufficient valid materials';
        status_label.FontColor = [0.75 0.12 0.10];
    else
        status_label.Text = sprintf('PROPERTY/MODAL SCREENING — %d valid materials', n_valid);
        status_label.FontColor = [0.15 0.55 0.25];
    end
end
end

%% ══════════════════════════════════════════════════════════════════════════
function local_style(ax)
set(ax, 'FontName','Times New Roman','FontSize',9,'LineWidth',0.8,...
    'Box','on','TickDir','in','Color','white',...
    'XColor',[0 0 0],'YColor',[0 0 0],'XGrid','on','YGrid','on','GridAlpha',0.12);
ax.Title.FontName = 'Times New Roman'; ax.Title.FontSize = 10;
ax.Title.FontWeight = 'bold';
try ax.Toolbar.Visible = 'off'; catch, end
end

function T = local_build_safe_table(result)
% F1+F2: Safe table with scientific notation strings and compatible types
n = length(result.names);
T = cell(n, 14);  % Pre-allocate: 14 columns
for i = 1:n
    T{i,1}  = result.names{i};                        % Material
    T{i,2}  = result.source_id{i};                    % Source
    T{i,3}  = result.T_ref;                           % Tref (K)
    T{i,4}  = local_status_str(result, i);             % Main status (F3)
    T{i,5}  = local_sci_str(result.rho(i), '%.0f');   % rho
    T{i,6}  = local_sci_str(result.E(i)/1e9, '%.1f'); % E (GPa)
    T{i,7}  = local_sci_str(result.k(i), '%.2f');     % k
    T{i,8}  = local_sci_str(result.thermal_diffusivity(i), '%.4e'); % a (F1 fix)
    T{i,9}  = local_sci_str(result.alpha(i)*1e6, '%.3f');  % alpha (10^-6/K)
    T{i,10} = local_sci_str(result.specific_modulus(i)/1e6, '%.1f'); % E/rho
    T{i,11} = local_freq_str(result.f1(i));            % f1 (Hz)
    T{i,12} = local_bool_str(result.source_verified(i)); % Verified
    T{i,13} = local_flag_str(result, i);               % Flags (F3)
    T{i,14} = local_warn_str(result, i);               % Warning/Note
end
end

function cols = local_column_names(n)
base = {'Material','Source ID','T_{ref} (K)','Main Status',...
    '\rho (kg/m^3)','E (GPa)','k (W/mK)','a (m^2/s)',...
    '\alpha (10^{-6}/K)','E/\rho (10^6 m^2/s^2)','f_1 (Hz)',...
    'Verified','Flags','Note'};
cols = base(1:min(n, length(base)));
end

function s = local_sci_str(val, fmt)
if ~isfinite(val), s = 'N/A';
else, s = sprintf(fmt, val); end
end

function s = local_freq_str(val)
if ~isfinite(val), s = 'N/A';
elseif val < 1e-4, s = '<1e-4';
else, s = sprintf('%.6f', val); end
end

function s = local_bool_str(val)
if val, s = 'Yes'; else, s = 'No'; end
end

function s = local_status_str(result, i)
% F3: Mutually exclusive primary status
if result.requires_clt(i)
    s = 'REQUIRES_CLT';
elseif ~isfinite(result.rho(i)) || ~isfinite(result.E(i))
    s = 'MISSING_REQUIRED_DATA';
elseif result.extrapolated(i)
    s = 'OUT_OF_VALID_RANGE';
elseif ~result.source_verified(i)
    s = 'USER_CONSTANT';
else
    s = 'VALIDATED_AT_REFERENCE';
end
end

function s = local_flag_str(result, i)
% F3: Non-exclusive overlapping flags (comma-separated)
flags = {};
if result.extrapolated(i) && ~result.requires_clt(i)
    flags{end+1} = 'EXTRAPOLATED';
end
if result.requires_clt(i)
    flags{end+1} = 'CLT_REQUIRED';
end
if result.attachment_dominated(i)
    flags{end+1} = 'ATTACHMENT_DOMINATED';
end
if ~result.source_verified(i) && ~result.requires_clt(i)
    flags{end+1} = 'USER_INPUT';
end
if isempty(flags)
    s = '';
else
    s = strjoin(flags, ', ');
end
end

function s = local_warn_str(result, i)
w = {};
if result.extrapolated(i) && result.source_verified(i)
    w{end+1} = 'T_ref outside valid range';
end
if result.requires_clt(i)
    w{end+1} = 'Cannot use isotropic beam model';
end
if ~result.source_verified(i)
    w{end+1} = 'Add traceable source before publication';
end
if isempty(w), s = ''; else, s = strjoin(w, '; '); end
end

function lines = local_build_summary(result, n_valid)
% F3: Separate mutually-exclusive status counts from overlapping flags
S = {};
S{end+1} = '══════════════════════════════════════════════';
S{end+1} = '  材料属性有效性审计 — 自动总结';
S{end+1} = '══════════════════════════════════════════════';
S{end+1} = '';
S{end+1} = '【分析等级】';
S{end+1} = '  Level 0: DATA AUDIT ONLY — 未经瞬态TIV验证';
S{end+1} = '  Level 1: PROPERTY SCREENING — 温度相关属性审计';
S{end+1} = sprintf('  有效材料数(来源验证+温区内): %d', n_valid);
S{end+1} = '';
S{end+1} = '【互斥主状态统计】(每种材料只有一个主状态)';
S{end+1} = sprintf('  VALIDATED:           %d', sum(result.source_verified & ~result.extrapolated & ~result.requires_clt));
S{end+1} = sprintf('  OUT_OF_VALID_RANGE:  %d', sum(result.extrapolated & ~result.requires_clt));
S{end+1} = sprintf('  REQUIRES_CLT:        %d', sum(result.requires_clt));
S{end+1} = sprintf('  USER_CONSTANT:       %d', sum(~result.source_verified & ~result.requires_clt));
S{end+1} = '';
S{end+1} = '【附加标志统计】(可与主状态重叠)';
S{end+1} = sprintf('  外推:                %d', sum(result.extrapolated));
S{end+1} = sprintf('  附件主导:            %d', sum(result.attachment_dominated));
S{end+1} = sprintf('  模态已计算:          %d', sum(isfinite(result.f1)));
S{end+1} = '';
S{end+1} = '【属性筛选说明】';
S{end+1} = '  a(T)是热扩散指标，alpha(T)是热应变指标';
S{end+1} = '  E/rho是材料比刚度指标';
S{end+1} = '  这些指标不能独立决定TIV优劣';
S{end+1} = '  当前附件控制程度高(Jtip/Jbeam≈26)，';
S{end+1} = '  材料属性差异被末端惯量部分掩盖';
S{end+1} = '';
S{end+1} = '【可比性结论】';
if n_valid < 2
    S{end+1} = '  材料数据正式比较条件: NOT AVAILABLE';
    S{end+1} = '  瞬态TIV验证状态: NOT RUN';
    S{end+1} = '  材料排名许可: NO';
    S{end+1} = '  → 建议: 补充至少2种温区完整的材料卡';
else
    S{end+1} = '  材料数据正式比较条件: AVAILABLE';
    S{end+1} = '  瞬态TIV验证状态: NOT RUN';
    S{end+1} = '  材料排名许可: NO (需要瞬态TIV)';
end
S{end+1} = '══════════════════════════════════════════════';
lines = S;
end
