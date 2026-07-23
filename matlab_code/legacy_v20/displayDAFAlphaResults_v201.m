%% ========================================================================
%% DAF-α结果显示函数 — 改进版 v20.1
%%
%% 【注意】此文件已被 ThermalResponseAnalysisSystem_v20 中内嵌的
%%   displayDAFAlphaResults_v23(da) 替代，当前文件保留仅供参考。
%%   如需使用旧版接口 (da, ax_daf_main, ax_daf_falpha, ax_daf_diff, dafInfoText)
%%   可重新集成，但需同步更新 da 结构体字段名。
%%
%% 对应原代码 displayDAFAlphaResults(da) 的完全重写版本
%% 新增：
%%   1. f(α)精确数值标定表格（关键α点的f值）
%%   2. 模型选择判断准则图（决策流程图形式）
%%   3. 经验拟合公式展示
%%   4. 含阻尼修正曲线对比
%%   5. 轨道工况精确落点标注
%% ========================================================================

function displayDAFAlphaResults_v201(da, ax_daf_main, ax_daf_falpha, ax_daf_diff, dafInfoText)

alpha_vec   = da.alpha_vec;
DAF_mat     = da.DAF_mat;
DAF_damp_mat= da.DAF_damp_mat;
f_alpha_mat = da.f_alpha_mat;
B0          = da.B0;
tau_th      = da.tau_th;
xi_damp     = da.xi_damp;
DAF_step    = da.DAF_step;
daf_range   = da.daf_range;
alpha_crit  = da.alpha_crit;   % [2%, 5%, 10%, 20%]阈值对应的α
n_models    = length(da.models);

%% ── 配色（色盲友好，期刊标准）─────────────────────────────────────
colors_model = [
    0.45, 0.45, 0.45;   % 灰：阶跃（基准）
    0.00, 0.45, 0.70;   % 蓝：线性
    0.00, 0.60, 0.30;   % 绿：正弦
    0.85, 0.40, 0.00;   % 橙：指数
];
linestyles   = {'-',  '--', '-.', ':'};
linewidths   = [1.2, 2.2, 2.2, 2.2];
marker_styles= {'none','none','none','none'};

x_min = alpha_vec(1);
x_max = alpha_vec(end);

%% ════════════════════════════════════════════════════════════════════════
%% 图1（主图）：DAF-α关系曲线
%%   改进：(a) f(α)精确数值直接标注在曲线上
%%          (b) 含阻尼修正曲线（虚线）
%%          (c) 轨道工况精确落点（散点）
%%          (d) 三区间准则（4条竖线，对应2%/5%/10%/20%阈值）
%% ════════════════════════════════════════════════════════════════════════
cla(ax_daf_main);
hold(ax_daf_main, 'on');

%% 三区间背景（仅主2个区间边界着色）
alpha_c1 = da.alpha_crit(2);   % 5%阈值 → Zone I/II边界
alpha_c2 = da.alpha_crit(4);   % 20%阈值 → Zone II/III边界

y_patch = [0.97, 0.97, 2.03, 2.03];
patch(ax_daf_main, [x_min, alpha_c1, alpha_c1, x_min], y_patch, ...
    [1.00, 0.96, 0.90], 'EdgeColor', 'none', 'FaceAlpha', 0.45, ...
    'HandleVisibility', 'off');
patch(ax_daf_main, [alpha_c1, alpha_c2, alpha_c2, alpha_c1], y_patch, ...
    [0.92, 0.96, 1.00], 'EdgeColor', 'none', 'FaceAlpha', 0.45, ...
    'HandleVisibility', 'off');
patch(ax_daf_main, [alpha_c2, x_max, x_max, alpha_c2], y_patch, ...
    [0.92, 1.00, 0.93], 'EdgeColor', 'none', 'FaceAlpha', 0.45, ...
    'HandleVisibility', 'off');

%% DAF主曲线（无阻尼）
h_lines = zeros(1, n_models);
for im = 1:n_models
    h_lines(im) = plot(ax_daf_main, alpha_vec, DAF_mat(im,:), ...
        'Color', colors_model(im,:), 'LineStyle', linestyles{im}, ...
        'LineWidth', linewidths(im), 'DisplayName', da.model_names{im});
end

%% 含阻尼修正曲线（仅线性和正弦，最受影响的两个）
if xi_damp > 0.005
    for im = [2, 3]  % 线性、正弦
        plot(ax_daf_main, alpha_vec, DAF_damp_mat(im,:), ...
            'Color', colors_model(im,:), 'LineStyle', '--', ...
            'LineWidth', 0.8, 'HandleVisibility', 'off', ...
            'DisplayName', sprintf('%s (ξ=%.2f)', da.model_names{im}, xi_damp));
    end
    text(ax_daf_main, alpha_vec(end)*0.4, DAF_damp_mat(2, end) - 0.01, ...
        sprintf('虚线: 含阻尼(ξ=%.2f)', xi_damp), ...
        'FontSize', 8, 'FontName', 'Times New Roman', ...
        'Color', colors_model(2,:), 'HorizontalAlignment', 'right');
end

%% f(α)数值标定：在关键α位置标注f值
% 选取7个典型α标定点（对数均匀分布 + 区间边界）
alpha_label_pts = [0.05, 0.1, alpha_c1, 0.5, 1.0, alpha_c2, 5.0];
alpha_label_pts = alpha_label_pts(alpha_label_pts <= x_max & alpha_label_pts >= x_min);

for ia_pt = 1:length(alpha_label_pts)
    a_pt = alpha_label_pts(ia_pt);
    % 在曲线上找最近点
    [~, idx_pt] = min(abs(alpha_vec - a_pt));
    a_actual = alpha_vec(idx_pt);
    
    for im = 2:3  % 只在线性和正弦模型上标注（最重要的两个）
        daf_pt = DAF_mat(im, idx_pt);
        f_pt   = f_alpha_mat(im, idx_pt);
        
        % 在DAF值处标注f值
        y_offset = myIif(im==2, 0.04, -0.06);
        text(ax_daf_main, a_actual, daf_pt + y_offset, ...
            sprintf('f=%.3f', f_pt), ...
            'FontSize', 7, 'FontName', 'Times New Roman', ...
            'Color', colors_model(im,:)*0.7, ...
            'HorizontalAlignment', 'center', 'Rotation', 0);
        
        % 标注点（散点）
        plot(ax_daf_main, a_actual, daf_pt, 'o', ...
            'Color', colors_model(im,:), 'MarkerSize', 4, ...
            'MarkerFaceColor', colors_model(im,:), ...
            'HandleVisibility', 'off');
    end
end

%% 轨道工况散点标注
orbit_colors = {[0.8,0,0], [0.6,0,0.6], [0,0,0.8], [0,0.5,0], [0.5,0,0], [0.3,0.3,0.3], [0.7,0.4,0]};
orbit_short  = {'LEO', 'SSO', 'MEO', 'GEO', 'Mol', 'DRO', 'GEO-W'};

for io = 1:min(5, size(da.orbit_cases,1))
    a_orb = da.orbit_alpha_vec(io);
    if a_orb < x_min || a_orb > x_max, continue; end
    
    % 在主线性模型曲线上标注
    [~, idx_orb] = min(abs(alpha_vec - a_orb));
    daf_orb = DAF_mat(2, idx_orb);  % 线性模型
    
    plot(ax_daf_main, a_orb, daf_orb, 's', ...
        'Color', orbit_colors{io}, 'MarkerSize', 7, ...
        'MarkerFaceColor', orbit_colors{io}, 'HandleVisibility', 'off');
    
    y_shift = myIif(mod(io,2)==0, 0.05, -0.08);
    text(ax_daf_main, a_orb, daf_orb + y_shift, orbit_short{io}, ...
        'FontSize', 8, 'FontName', 'Times New Roman', ...
        'Color', orbit_colors{io}, 'HorizontalAlignment', 'center', ...
        'FontWeight', 'bold');
end

%% 区间边界竖线 + 精确α值标注
xline_props = {
    da.alpha_crit(1), ':', [0.6,0.6,0.6], '2%';
    da.alpha_crit(2), '--', [0,0,0], '5%';
    da.alpha_crit(3), '-.', [0.3,0.3,0.3], '10%';
    da.alpha_crit(4), '-', [0.1,0.1,0.1], '20%'
};
for ix = 2:4  % 只显示5%, 10%, 20%
    a_line = xline_props{ix,1};
    if a_line >= x_min && a_line <= x_max
        xline(ax_daf_main, a_line, xline_props{ix,2}, ...
            'Color', xline_props{ix,3}, 'LineWidth', 1.0, ...
            'HandleVisibility', 'off');
        text(ax_daf_main, a_line*1.05, 1.01, ...
            sprintf('α=%.4f\n(Δ<%s)', a_line, xline_props{ix,4}), ...
            'FontSize', 7.5, 'FontName', 'Times New Roman', ...
            'Color', xline_props{ix,3}, 'Rotation', 90, ...
            'VerticalAlignment', 'bottom');
    end
end

%% Zone文字标注（含判据说明）
y_zone_text = 1.0 + daf_range * 0.88;
text(ax_daf_main, sqrt(x_min * alpha_c1), y_zone_text, ...
    sprintf(['Zone I\n阶跃≈线性≈正弦≈指数\n' ...
             '|ΔDAF|<5%%ΔDAF_{max}\n' ...
             'α < %.4f (τ_r<%.1fs)'], alpha_c1, alpha_c1*tau_th), ...
    'FontSize', 7.5, 'FontName', 'Times New Roman', 'FontWeight', 'bold', ...
    'HorizontalAlignment', 'center', 'Color', [0.5 0.3 0.1], ...
    'BackgroundColor', 'none');

if alpha_c1 < alpha_c2
    text(ax_daf_main, sqrt(alpha_c1 * alpha_c2), y_zone_text, ...
        sprintf(['Zone II\n推荐线性模型\n' ...
                 '|ΔDAF|<20%%ΔDAF_{max}\n' ...
                 'α ∈ [%.4f, %.3f]'], alpha_c1, alpha_c2), ...
        'FontSize', 7.5, 'FontName', 'Times New Roman', 'FontWeight', 'bold', ...
        'HorizontalAlignment', 'center', 'Color', [0.0 0.3 0.5], ...
        'BackgroundColor', 'none');
end

text(ax_daf_main, sqrt(alpha_c2 * x_max) * 0.3, y_zone_text, ...
    sprintf(['Zone III\n需正弦/指数模型\n' ...
             '|ΔDAF|>20%%ΔDAF_{max}\n' ...
             'α > %.3f (τ_r>%.0fs)'], alpha_c2, alpha_c2*tau_th), ...
    'FontSize', 7.5, 'FontName', 'Times New Roman', 'FontWeight', 'bold', ...
    'HorizontalAlignment', 'center', 'Color', [0.1 0.4 0.1], ...
    'BackgroundColor', 'none');

%% 参考线
yline(ax_daf_main, 2.0, ':', 'Color', [0.5,0.5,0.5], 'LineWidth', 0.8, ...
    'HandleVisibility', 'off', 'Label', 'DAF=2 阶跃极限');
yline(ax_daf_main, DAF_step, '--', 'Color', [0.7,0.7,0.7], 'LineWidth', 0.7, ...
    'HandleVisibility', 'off', ...
    'Label', sprintf('DAF_{step}=%.4f (B_0=%.3f)', DAF_step, B0));

hold(ax_daf_main, 'off');
set(ax_daf_main, 'XScale', 'log', 'XLim', [x_min, x_max], 'YLim', [0.97, 2.03]);
grid(ax_daf_main, 'on');
set(ax_daf_main, 'GridAlpha', 0.2, 'GridLineStyle', ':');
xticks_vals = [0.01, 0.05, 0.1, 0.5, 1, 5, 10, 50, 100, 316];
xticks_vals = xticks_vals(xticks_vals >= x_min & xticks_vals <= x_max);
set(ax_daf_main, 'XTick', xticks_vals);
set(ax_daf_main, 'XTickLabel', arrayfun(@(v) sprintf('%.2g',v), xticks_vals, 'UniformOutput',false));
legend(ax_daf_main, h_lines, da.model_names, 'Location', 'southwest', ...
    'FontSize', 9, 'FontName', 'Times New Roman', 'Box', 'on');
title(ax_daf_main, ...
    sprintf(['DAF vs \\alpha  |  B_0=%.4f, \\tau_{th}=%.3fs, f_1=%.5fHz\n' ...
             '纵轴注释: f(\\alpha)=|I_{model}(j\\omega_1)/I_{step}(j\\omega_1)|（各标注点）'], ...
            B0, tau_th, da.f1), ...
    'FontSize', 10, 'FontWeight', 'bold', 'FontName', 'Times New Roman');
xlabel(ax_daf_main, '\alpha = \tau_r / \tau_{th}', 'FontSize', 11, ...
    'FontName', 'Times New Roman');
ylabel(ax_daf_main, 'DAF = u_{peak}/u_{static}', 'FontSize', 11, ...
    'FontName', 'Times New Roman');
setJournalStyle(ax_daf_main);

%% ════════════════════════════════════════════════════════════════════════
%% 图2（副图）：f(α) 精确数值标定图
%%   改进：双对数 + 精确数值表格 + 渐近线斜率标注
%% ════════════════════════════════════════════════════════════════════════
cla(ax_daf_falpha);
hold(ax_daf_falpha, 'on');

for im = 1:n_models
    plot(ax_daf_falpha, alpha_vec, f_alpha_mat(im,:), ...
        'Color', colors_model(im,:), 'LineStyle', linestyles{im}, ...
        'LineWidth', linewidths(im), 'DisplayName', da.model_names{im});
end

%% 渐近线（大α斜率-1）
alpha_asy = alpha_vec(alpha_vec > 3);
% 线性渐近线：f → π/(B₀α) = π/(x)，注意x=α·B₀
plot(ax_daf_falpha, alpha_asy, pi./(B0*alpha_asy), ...
    'Color', colors_model(2,:), 'LineStyle', ':', 'LineWidth', 0.8, ...
    'HandleVisibility', 'off');
plot(ax_daf_falpha, alpha_asy, (pi/2)./(B0*alpha_asy), ...
    'Color', colors_model(3,:), 'LineStyle', ':', 'LineWidth', 0.8, ...
    'HandleVisibility', 'off');
plot(ax_daf_falpha, alpha_asy, 4./(B0*alpha_asy), ...
    'Color', colors_model(4,:), 'LineStyle', ':', 'LineWidth', 0.8, ...
    'HandleVisibility', 'off');

text(ax_daf_falpha, alpha_asy(end)*0.6, pi/(B0*alpha_asy(end))*1.8, ...
    '∝ π/x', 'FontSize', 8, 'Color', colors_model(2,:), ...
    'FontName', 'Times New Roman');
text(ax_daf_falpha, alpha_asy(end)*0.6, (pi/2)/(B0*alpha_asy(end))*1.8, ...
    '∝ π/2x', 'FontSize', 8, 'Color', colors_model(3,:), ...
    'FontName', 'Times New Roman');
text(ax_daf_falpha, alpha_asy(end)*0.6, 4/(B0*alpha_asy(end))*1.8, ...
    '∝ 4/x', 'FontSize', 8, 'Color', colors_model(4,:), ...
    'FontName', 'Times New Roman');

%% f=1, f=0.5 参考线
yline(ax_daf_falpha, 1.0, 'k:', 'LineWidth', 0.7, 'HandleVisibility', 'off');
yline(ax_daf_falpha, 0.5, 'k--', 'LineWidth', 0.7, ...
    'Label', 'f=0.5 (半值点)', 'LabelHorizontalAlignment', 'right', ...
    'HandleVisibility', 'off');

%% 各模型半值点标注（f=0.5时的α）
for im = 2:n_models
    f_curve = f_alpha_mat(im,:);
    idx_half = find(f_curve <= 0.5, 1, 'first');
    if ~isempty(idx_half)
        a_half = alpha_vec(idx_half);
        plot(ax_daf_falpha, a_half, 0.5, 'x', ...
            'Color', colors_model(im,:), 'MarkerSize', 9, 'LineWidth', 2, ...
            'HandleVisibility', 'off');
        text(ax_daf_falpha, a_half, 0.5*0.75, ...
            sprintf('α_{1/2}=%.3f', a_half), ...
            'FontSize', 7.5, 'Color', colors_model(im,:), ...
            'HorizontalAlignment', 'center', 'FontName', 'Times New Roman');
    end
end

hold(ax_daf_falpha, 'off');
set(ax_daf_falpha, 'XScale', 'log', 'YScale', 'log', ...
    'XLim', [x_min, x_max]);
ylim_lo = max(0.001, min(f_alpha_mat(end, end), 0.01));
set(ax_daf_falpha, 'YLim', [ylim_lo, 1.5]);
grid(ax_daf_falpha, 'on');
set(ax_daf_falpha, 'GridAlpha', 0.2);
legend(ax_daf_falpha, 'Location', 'southwest', 'FontSize', 8);
title(ax_daf_falpha, 'f(\alpha): 频域修正函数精确数值', ...
    'FontSize', 10, 'FontWeight', 'bold', 'FontName', 'Times New Roman');
xlabel(ax_daf_falpha, '\alpha = \tau_r/\tau_{th}', 'FontSize', 10);
ylabel(ax_daf_falpha, 'f(\alpha) = |I_{model}/I_{step}|(j\omega_1)', 'FontSize', 10);
setJournalStyle(ax_daf_falpha);

%% ════════════════════════════════════════════════════════════════════════
%% 图3（差异图）：改进为"模型选择准则图"
%%   横轴α，纵轴ΔDAF；叠加准则带；高亮各模型适用区间
%% ════════════════════════════════════════════════════════════════════════
cla(ax_daf_diff);
hold(ax_daf_diff, 'on');

DAF_step_curve = DAF_mat(1, :);

for im = 2:n_models
    delta_curve = DAF_mat(im,:) - DAF_step_curve;
    plot(ax_daf_diff, alpha_vec, delta_curve, ...
        'Color', colors_model(im,:), 'LineStyle', linestyles{im}, ...
        'LineWidth', linewidths(im), 'DisplayName', da.model_names{im});
end

%% 阈值参考线（精确α值标注）
threshold_colors = {[0.7,0.7,0.7], [0.4,0.4,0.4], [0.1,0.1,0.1], [0.0,0.0,0.5]};
for it = [2, 3, 4]  % 5%, 10%, 20%
    yval = -da.thresholds(it) * da.daf_range;
    yline(ax_daf_diff, yval, '--', 'Color', threshold_colors{it}, ...
        'LineWidth', 0.9, 'HandleVisibility', 'off', ...
        'Label', sprintf('-%d%% ΔDAF_{max}=%.4f', round(da.thresholds(it)*100), -yval), ...
        'LabelHorizontalAlignment', 'right');
end

yline(ax_daf_diff, 0, 'k-', 'LineWidth', 0.8, 'HandleVisibility', 'off');

%% α临界值竖线
for it = [2, 4]  % 5%和20%
    a_crit_i = da.alpha_crit(it);
    if a_crit_i >= x_min && a_crit_i <= x_max
        xline(ax_daf_diff, a_crit_i, '--', 'Color', [0.3,0.3,0.3], ...
            'LineWidth', 1.2, 'HandleVisibility', 'off', ...
            'Label', sprintf('α=%.4f', a_crit_i), ...
            'LabelVerticalAlignment', 'top');
    end
end

hold(ax_daf_diff, 'off');
set(ax_daf_diff, 'XScale', 'log', 'XLim', [x_min, x_max]);
grid(ax_daf_diff, 'on');
legend(ax_daf_diff, 'Location', 'southwest', 'FontSize', 8);
title(ax_daf_diff, ...
    '\DeltaDAF = DAF_{model} − DAF_{step}  (模型选择判断准则)', ...
    'FontSize', 10, 'FontWeight', 'bold', 'FontName', 'Times New Roman');
xlabel(ax_daf_diff, '\alpha = \tau_r/\tau_{th}', 'FontSize', 10);
ylabel(ax_daf_diff, '\DeltaDAF  (负值=模型低估冲击)', 'FontSize', 10);
setJournalStyle(ax_daf_diff);

%% ════════════════════════════════════════════════════════════════════════
%% 文字报告：精确f(α)标定表 + 模型选择判据 + 经验公式
%% ════════════════════════════════════════════════════════════════════════
infoStr = {};
infoStr{end+1} = '══════════════════════════════════════════════════════════';
infoStr{end+1} = '   DAF-α工程准则分析  【v20.1 改进版：f(α)精确标定】';
infoStr{end+1} = '══════════════════════════════════════════════════════════';
infoStr{end+1} = '';
infoStr{end+1} = '【基础参数】';
infoStr{end+1} = sprintf('  τ_th(经典) = ρcR²/k    = %.5f s', da.tau_th);
infoStr{end+1} = sprintf('  τ_th(含辐射修正)        = %.5f s  (T̄≈%.0fK)', da.tau_th_rad, da.T_ss_est);
infoStr{end+1} = sprintf('  ω₁ = %.6f rad/s  →  f₁ = %.6f Hz', da.omega1, da.f1);
infoStr{end+1} = sprintf('  B₀ = ω₁·τ_th = %.5f  →  DAF_step = %.5f', B0, DAF_step);
infoStr{end+1} = sprintf('  阻尼比 ξ = %.3f  (影响含阻尼修正曲线)', xi_damp);
if abs(da.phi_slope_correction) > 0.1
    infoStr{end+1} = sprintf('  ★ 末端斜率精确修正: 原3/2L偏差=%.2f%%', da.phi_slope_correction);
end
infoStr{end+1} = '';

%% f(α)精确数值标定表
infoStr{end+1} = '【f(α)精确数值标定表】';
infoStr{end+1} = '  （f = |I_model(jω₁)/I_step(jω₁)|，越小表示激励越弱，DAF越大）';
infoStr{end+1} = '';
header = sprintf('  %-10s %-8s %-10s %-10s %-10s %-10s', ...
    'α', 'τ_r(s)', 'f_step', 'f_linear', 'f_sine', 'f_exp');
infoStr{end+1} = header;
infoStr{end+1} = sprintf('  %s', repmat('-', 1, 62));

% 选取20个对数均匀分布的标定点
alpha_pts_label = logspace(-2, 2, 20);
for ia = 1:length(alpha_pts_label)
    a_pt = alpha_pts_label(ia);
    if a_pt > da.alpha_vec(end), break; end
    [~, idx] = min(abs(da.alpha_vec - a_pt));
    tau_r_pt = da.alpha_vec(idx) * tau_th;
    f_vals = da.f_alpha_mat(:, idx);
    infoStr{end+1} = sprintf('  %-10.4f %-8.2f %-10.4f %-10.4f %-10.4f %-10.4f', ...
        da.alpha_vec(idx), tau_r_pt, f_vals(1), f_vals(2), f_vals(3), f_vals(4));
end

infoStr{end+1} = '';
infoStr{end+1} = '【三区间准则精确标定（多阈值）】';
infoStr{end+1} = sprintf('  ΔDAF动态范围 = 2.0 - DAF_step = %.5f', da.daf_range);
infoStr{end+1} = '';
thresh_names = {'2%', '5%', '10%', '20%'};
for it = 1:4
    infoStr{end+1} = sprintf('  Δ<%4s: α < %.5f  →  τ_r < %.3f s', ...
        thresh_names{it}, da.alpha_crit(it), da.tau_r_crit(it));
end
infoStr{end+1} = '';
infoStr{end+1} = sprintf('  ★ 工程推荐分区：');
infoStr{end+1} = sprintf('     Zone I   (阶跃可用):   α < %.4f  (τ_r < %.2f s)', ...
    da.alpha_crit(2), da.tau_r_crit(2));
infoStr{end+1} = sprintf('     Zone II  (线性推荐):   α ∈ [%.4f, %.3f]', ...
    da.alpha_crit(2), da.alpha_crit(4));
infoStr{end+1} = sprintf('     Zone III (正弦/指数):  α > %.3f  (τ_r > %.1f s)', ...
    da.alpha_crit(4), da.tau_r_crit(4));

infoStr{end+1} = '';
infoStr{end+1} = '【经验拟合公式（Padé近似）】';
infoStr{end+1} = '  形式: DAF(α) ≈ 1 + (DAF_step-1)/(1+(α/α_half)^n)';
for im_idx = 1:length(da.fit_results)
    fr = da.fit_results(im_idx);
    if ~isnan(fr.alpha_half)
        infoStr{end+1} = sprintf('  %s:', fr.model);
        infoStr{end+1} = sprintf('    α_half=%.4f, n=%.3f', fr.alpha_half, fr.n_exp);
        infoStr{end+1} = sprintf('    → %s', fr.formula);
    end
end

infoStr{end+1} = '';
infoStr{end+1} = '【模型选择工程判据（核心输出）】';
infoStr{end+1} = '  ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━';

% 各轨道工况的判断
for io = 1:size(da.orbit_cases, 1)
    tau_r_i = da.orbit_cases{io, 2};
    alpha_i = da.orbit_alpha_vec(io);
    
    % 判断区间
    if alpha_i < da.alpha_crit(2)
        zone_str = 'Zone I → 阶跃模型即可，各模型差异<5%';
        rec_model = '任意模型均可';
    elseif alpha_i < da.alpha_crit(4)
        zone_str = 'Zone II → 推荐线性模型，阶跃偏保守';
        rec_model = '线性(Linear)';
    else
        % 判断正弦vs指数
        [~,idx_orb] = min(abs(da.alpha_vec - alpha_i));
        f_sin = da.f_alpha_mat(3, idx_orb);
        f_exp = da.f_alpha_mat(4, idx_orb);
        if abs(f_sin - f_exp) < 0.05
            rec_model = '正弦或指数(相近)';
        elseif f_sin > f_exp
            rec_model = '正弦更保守(DAF更大)';
        else
            rec_model = '指数更保守(DAF更大)';
        end
        zone_str = 'Zone III → 需精确热流模型';
    end
    
    daf_lin = da.orbit_DAF_mat(2, io);
    daf_sin = da.orbit_DAF_mat(3, io);
    daf_exp = da.orbit_DAF_mat(4, io);
    
    infoStr{end+1} = sprintf('  %-20s τ_r=%-6.0fs  α=%.3f', ...
        da.orbit_cases{io,1}, tau_r_i, alpha_i);
    infoStr{end+1} = sprintf('    %s', zone_str);
    infoStr{end+1} = sprintf('    推荐: %s', rec_model);
    infoStr{end+1} = sprintf('    DAF: 线性=%.4f  正弦=%.4f  指数=%.4f', ...
        daf_lin, daf_sin, daf_exp);
    infoStr{end+1} = '';
end

infoStr{end+1} = '  ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━';
infoStr{end+1} = '';
infoStr{end+1} = '【注意事项】';
infoStr{end+1} = '  1. 正弦模型f(α)在α≈τ_th·π/(2τ_r·ω₁·τ_th)处存在共振奇点';
infoStr{end+1} = sprintf('     本版本已用阻尼修正处理(ξ=%.3f)', xi_damp);
infoStr{end+1} = '  2. τ_th(经典)与τ_th(含辐射)的差异见基础参数';
infoStr{end+1} = '  3. 含阻尼修正曲线(主图虚线)在ξ>0.05时影响显著';
infoStr{end+1} = '  4. 经验公式适用范围：α ∈ [0.01, 100]';
infoStr{end+1} = '══════════════════════════════════════════════════════════';

dafInfoText.Value = infoStr;

end


%% ── 辅助：期刊图表样式（与主程序一致）──────────────────────────────
function setJournalStyle(ax)
set(ax, 'Box', 'on', 'LineWidth', 1.0, 'FontName', 'Times New Roman', ...
    'FontSize', 10, 'TickDir', 'in', 'TickLength', [0.01, 0.01]);
grid(ax, 'off');
set(ax, 'Color', 'white');
ax.XColor = [0 0 0]; ax.YColor = [0 0 0];
ax.Title.FontWeight = 'bold'; ax.Title.FontSize = 11;
ax.XLabel.FontSize = 10; ax.YLabel.FontSize = 10;
end

function result = myIif(condition, true_value, false_value)
if condition; result = true_value; else; result = false_value; end
end