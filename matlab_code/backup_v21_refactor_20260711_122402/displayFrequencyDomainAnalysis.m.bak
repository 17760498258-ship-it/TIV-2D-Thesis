function displayFrequencyDomainAnalysis(da, tabGroup)
% displayFrequencyDomainAnalysis - 频域能量分析独立显示模块
% 参数：
%   da      - DAF-alpha 数据结构体
%   tabGroup - uitabgroup 句柄
%
% 版本：v2.1 (独立文件版)
% 修改后只需执行：clear displayFrequencyDomainAnalysis

    % ===== 强制版本验证（命令行必输出）=====
    fprintf('[独立文件 v2.1] displayFrequencyDomainAnalysis 已执行 | %s\n', char(datetime('now','Format','HH:mm:ss')));

    % ===== 1. 销毁所有同名旧 Tab（严格清理）=====
    allTabs = tabGroup.Children;
    for k = length(allTabs):-1:1
        if strcmp(allTabs(k).Title, '频域能量分析')
            delete(allTabs(k));
        end
    end
    
    % ===== 2. 新建唯一 Tab =====
    freqTab = uitab(tabGroup, 'Title', '频域能量分析');
    tabGroup.SelectedTab = freqTab;  % 强制停留，防止闪回
    drawnow;
    
    % ===== 3. 创建白底画布（放大版）=====
    if ~isempty(freqTab.Children)
        delete(freqTab.Children);
    end
    
    bgPanel = uipanel(freqTab, 'Position', [15, 15, 1120, 900], ...
        'BackgroundColor', 'w', 'BorderType', 'none', 'Tag', 'WhiteCanvas_v21');
    
    % 全局大标题（字号同步放大）
    uilabel(bgPanel, 'Text', ...
        'Section 2.5: Frequency-Domain Characteristics [Rev.2.2]', ...
        'Position', [50, 860, 1050, 35], ...  % y 坐标上移
        'FontSize', 18, 'FontName', 'Times New Roman', ...  % 原15→18
        'FontWeight', 'bold', 'HorizontalAlignment', 'center', 'FontColor', 'k');

    % ===== 4. 创建四个坐标轴（2×2 放大布局）=====
    ax_c1 = uiaxes(bgPanel, 'Position', [50, 480, 500, 370]);
    ax_c2 = uiaxes(bgPanel, 'Position', [590, 480, 500, 370]);
    ax_c3 = uiaxes(bgPanel, 'Position', [50, 50, 500, 370]);
    ax_c4 = uiaxes(bgPanel, 'Position', [590, 50, 500, 370]);

    % ===== 5. 坐标轴基础格式（提前设置，消除后向覆盖）=====
    ax_list = {ax_c1, ax_c2, ax_c3, ax_c4};
    for i = 1:4
        set(ax_list{i}, ...
            'FontName', 'Times New Roman', ...
            'FontSize', 14, ...              % 刻度字体：14pt
            'TickLabelInterpreter', 'latex', ...
            'LineWidth', 1.2, ...
            'Box', 'on', 'TickDir', 'in', ...
            'TickLength', [0.015 0.008], ...
            'Color', 'w', 'XColor', 'k', 'YColor', 'k', ...
            'XMinorTick', 'on', 'YMinorTick', 'on');
        grid(ax_list{i}, 'off');
    end
    
    % 后续物理参数计算与绘图代码保持不变...

    % --- [物理参数提取] ---
    f1 = da.f1; 
    omega1 = 2*pi*f1; 
    tau_r = 8.0; 
    xi = 0.02;   
    omega_vec = logspace(-2, 2, 5000);
    x_vec = omega_vec .* tau_r;
    
    % --- [四类模型解析解计算] ---
    f_step = ones(size(x_vec));
    f_lin = ones(size(x_vec));
    idx_nonzero = x_vec > 1e-10;
    x_half = x_vec(idx_nonzero) / 2.0;
    f_lin(idx_nonzero) = abs(sin(x_half) ./ max(x_half, eps));
    
    f_sin = zeros(size(x_vec));
    for k = 1:length(x_vec)
        r = 2.0 * x_vec(k) / pi;
        if abs(r - 1.0) < 0.3
            f_sin(k) = sqrt(1.0 + pi^2/4.0) / 2.0;
        else
            val = 1.0 + r^2 - 2.0*r*sin(x_vec(k));
            val = max(val, eps * (1.0 + r^2));  
            numerator   = sqrt(val);
            denominator = abs(1.0 - r^2);
            f_sin(k) = numerator / max(denominator, eps);
        end
    end
    f_sin_exact = f_sin;
    
    f_exp = 1 ./ sqrt(1 + (x_vec/4).^2);
    
    r_struct  = omega_vec / omega1;
    H_omega   = 1 ./ sqrt((1 - r_struct.^2).^2 + (2*xi*r_struct).^2);
    R_step = f_step .* H_omega; 
    R_lin = f_lin .* H_omega;
    R_sin  = f_sin_exact .* H_omega; 
    R_exp = f_exp .* H_omega;
    
    % 色彩字典
    c_step = [0.10, 0.10, 0.10]; 
    c_lin = [0.00, 0.447, 0.741]; 
    c_sin = [0.85, 0.325, 0.098]; 
    c_exp = [0.20, 0.63, 0.17];
    lw_step = 2.2; 
    lw_base = 1.8;
    ls_step = '-'; 
    ls_lin = '--'; 
    ls_sin = '-.'; 
    ls_exp = ':';

    % ================= 绘图 1: |Q(w)| =================
    hold(ax_c1, 'on');
    plot(ax_c1, omega_vec, f_step, ls_step, 'Color', c_step, 'LineWidth', lw_step, 'DisplayName', 'Step (Baseline)');
    plot(ax_c1, omega_vec, f_lin, ls_lin, 'Color', c_lin, 'LineWidth', lw_base, 'DisplayName', 'Linear');
    plot(ax_c1, omega_vec, f_sin_exact, ls_sin, 'Color', c_sin, 'LineWidth', lw_base, 'DisplayName', 'Sinusoidal');
    plot(ax_c1, omega_vec, f_exp, ls_exp, 'Color', c_exp, 'LineWidth', 2.5, 'DisplayName', 'Exponential');
    xline(ax_c1, omega1, 'k-', 'HandleVisibility', 'off', 'Alpha', 0.45, 'LineWidth', 0.8);
    text(ax_c1, omega1*1.08, 2e-3, '$f_1$', 'Interpreter', 'latex', 'FontSize', 16, 'FontName', 'Times New Roman', 'Color', 'k');
    
    set(ax_c1, 'XScale', 'log', 'YScale', 'log', 'XLim', [1e-2, 1e2], 'YLim', [1e-3, 2]);
    xlabel(ax_c1, 'Frequency (rad/s)', 'Interpreter', 'latex', 'FontSize', 16);
    ylabel(ax_c1, 'Spectral Factor $f(\alpha)$', 'Interpreter', 'latex', 'FontSize', 16);
    title(ax_c1, 'a) Heat Flux Input Spectrum $|Q(\omega)|$', 'Interpreter', 'latex', 'FontSize', 16, 'FontWeight', 'bold');
    legend(ax_c1, 'Location', 'southwest', 'Box', 'off', 'FontSize', 12);

    % ================= 绘图 2: |H(w)| =================
    hold(ax_c2, 'on');
    plot(ax_c2, omega_vec, H_omega, '-', 'Color', c_step, 'LineWidth', lw_step);
    xline(ax_c2, omega1, 'k-', 'HandleVisibility', 'off', 'Alpha', 0.45, 'LineWidth', 0.8);
    text(ax_c2, omega1*1.08, 1.5e-2, '$f_1$', ...
        'Interpreter', 'latex', 'FontSize', 16, 'FontName', 'Times New Roman', 'Color', 'k');
    
    set(ax_c2, 'XScale', 'log', 'YScale', 'log', 'XLim', [1e-2 1e2], 'YLim', [1e-2 100]);
    xlabel(ax_c2, 'Frequency (rad/s)', 'Interpreter', 'latex', 'FontSize', 16);
    ylabel(ax_c2, 'Transmissibility $|H(\omega)|$', 'Interpreter', 'latex', 'FontSize', 16);
    title(ax_c2, 'b) Structural Transfer Function $|H(\omega)|$', 'Interpreter', 'latex', 'FontSize', 16, 'FontWeight', 'bold');

    % ================= 绘图 3: |R(w)| =================
    hold(ax_c3, 'on');
    plot(ax_c3, omega_vec, R_step, ls_step, 'Color', c_step, 'LineWidth', lw_step);
    plot(ax_c3, omega_vec, R_lin, ls_lin, 'Color', c_lin, 'LineWidth', lw_base);
    plot(ax_c3, omega_vec, R_sin, ls_sin, 'Color', c_sin, 'LineWidth', lw_base);
    plot(ax_c3, omega_vec, R_exp, ls_exp, 'Color', c_exp, 'LineWidth', 2.5);
    xline(ax_c3, omega1, 'k-', 'HandleVisibility', 'off', 'Alpha', 0.45, 'LineWidth', 0.8);
    text(ax_c3, omega1*1.08, 1.2e-4, '$f_1$', 'Interpreter', 'latex', 'FontSize', 12, 'FontName', 'Times New Roman', 'Color', 'k');
    
    set(ax_c3, 'XScale', 'log', 'YScale', 'log', 'XLim', [1e-2, 1e2], 'YLim', [1e-4, 100]);
    xlabel(ax_c3, 'Frequency (rad/s)', 'Interpreter', 'latex', 'FontSize', 16);
    ylabel(ax_c3, 'Response Spectrum $|R(\omega)|$', 'Interpreter', 'latex', 'FontSize', 16);
    title(ax_c3, 'c) Response Spectrum $|R(\omega)| = |Q| \cdot |H|$', 'Interpreter', 'latex', 'FontSize', 16, 'FontWeight', 'bold');

    % ================= 绘图 4: Modal Efficiency =================
    modal_ratio = [1, 6.267, 17.55];
    omega_modes = omega1 .* modal_ratio;   
    x_modes = omega_modes .* tau_r;   
    
    e_step = ones(1,3); 
    e_lin = ones(1,3); 
    e_sin = ones(1,3);
    for k=1:3
        if x_modes(k) > 1e-10
            e_lin(k) = abs(sin(x_modes(k)/2) / (x_modes(k)/2));
        end
        r_k = 2.0 * x_modes(k) / pi;
        if abs(r_k - 1.0) < 1e-6
            e_sin(k) = sqrt(1.0 + pi^2/4.0) / 2.0;
        else
            num_k = sqrt(max(0.0, 1.0 + r_k^2 - 2.0*r_k*sin(x_modes(k))));
            den_k = abs(1.0 - r_k^2);
            e_sin(k) = num_k / max(den_k, 1e-10);
        end
    end
    e_exp = 1 ./ sqrt(1 + (x_modes/4).^2);
    
    hold(ax_c4, 'on');
    b4 = bar(ax_c4, 1:3, [e_step; e_lin; e_sin; e_exp]', 'grouped', 'EdgeColor', 'k', 'LineWidth', 0.8);
    b4(1).FaceColor = c_step; 
    b4(2).FaceColor = c_lin; 
    b4(3).FaceColor = c_sin; 
    b4(4).FaceColor = c_exp;
    
    set(ax_c4, 'XTickMode', 'manual', 'XTick', 1:3, 'XTickLabel', {'Mode 1', 'Mode 2', 'Mode 3'});
    set(ax_c4, 'YScale', 'log', 'YLim', [1e-4, 10]);
    xlabel(ax_c4, 'Modal Order', 'Interpreter', 'latex', 'FontSize', 16);
    ylabel(ax_c4, 'Modal Efficiency $f(\alpha_i)$', 'Interpreter', 'latex', 'FontSize', 16);
    title(ax_c4, 'd) Modal Excitation Efficiency (LEO)', 'Interpreter', 'latex', 'FontSize', 16, 'FontWeight', 'bold');
    legend(ax_c4, {'Step','Linear','Sinusoidal','Exponential'}, 'Location', 'northeast', 'Box', 'off', 'FontSize', 12);

    
    
    % ===== 5. 内联导出按钮（原 embedExportButton 局部函数）=====
    try
        existingBtn = findobj(freqTab, 'Tag', 'LocalExportBtn');
        if isempty(existingBtn)
            btn = uibutton(freqTab, 'push');
            btn.Position = [950, 880, 160, 35]; 
            btn.Text = '📥 导出 2x2 期刊大图';
            btn.Tag = 'LocalExportBtn';
            btn.BackgroundColor = [0.6 0.1 0.2]; 
            btn.FontColor = 'white';
            btn.FontWeight = 'bold';
            btn.ButtonPushedFcn = @(~,~) executeLocalExport(freqTab, freqTab.Title);
        end
    catch
    end
    
    % 强制刷新
    drawnow limitrate;
    
end % 主函数结束

%% ========== 局部函数：导出执行 ==========
function executeLocalExport(parentTab, tabName)
    bgPanel = findobj(parentTab, '-regexp', 'Tag', 'WhiteCanvas.*');
    fig = ancestor(parentTab, 'figure');
    if isempty(bgPanel)
        uialert(fig, '未找到图表画板，请先运行分析！', '提示'); 
        return;
    end
    [file, path] = uiputfile({'*.pdf', 'SCI 纯白矢量组合图 (*.pdf)'; '*.eps', '矢量 EPS (*.eps)'}, ...
                              ['保存【', tabName, '】组合图'], sprintf('%s_组合大图.pdf', tabName));
    if isequal(file, 0), return; end
    wb = uiprogressdlg(fig, 'Title', '导出中', 'Message', '正在剥离像素，生成印刷级纯矢量图...', 'Indeterminate', 'on');
    try
        exportgraphics(bgPanel, fullfile(path, file), 'ContentType', 'vector', 'BackgroundColor', 'w');
        close(wb); 
        uialert(fig, '组合大图已生成！', '完成', 'Icon', 'success');
    catch ME
        close(wb); 
        uialert(fig, ['导出失败: ', ME.message], '错误');
    end
end