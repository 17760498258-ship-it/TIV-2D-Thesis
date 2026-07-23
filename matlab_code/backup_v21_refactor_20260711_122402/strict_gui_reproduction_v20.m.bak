%% strict_gui_reproduction_v20.m
% 严格复现 GUI 手动运行结果的批量脚本
%
% 核心原则:
%   1. 通过触发 GUI 按钮 callback 运行功能（使用 GUI 当前参数）
%   2. 直接导出 GUI 中 UIAxes 原始图像
%   3. 从 UIAxes 读取并保存原始曲线数据
%   4. 记录每次运行前后的 GUI 参数快照
%
% 输出目录: v20_gui_strict_results/

clear; clc;
fprintf('╔══════════════════════════════════════════════════╗\n');
fprintf('║  v20 严格 GUI 复现脚本                            ║\n');
fprintf('║  所有参数来自 GUI 当前控件值                       ║\n');
fprintf('║  所有图片来自 GUI 原始 UIAxes 导出                 ║\n');
fprintf('╚══════════════════════════════════════════════════╝\n\n');

%% ===== 环境准备 =====
base_dir = 'D:\CC——matlab\TIV_manuscript_Code\matlab_code';
out_dir = fullfile(base_dir, 'v20_gui_strict_results');
fig_dir = fullfile(out_dir, 'figures');
data_dir = fullfile(out_dir, 'data');
snap_dir = fullfile(out_dir, 'parameter_snapshots');

% 创建输出目录
if ~exist(fig_dir,'dir'); mkdir(fig_dir); end
if ~exist(data_dir,'dir'); mkdir(data_dir); end
if ~exist(snap_dir,'dir'); mkdir(snap_dir); end

cd(base_dir);
addpath(genpath(base_dir));

%% ===== 启动 GUI =====
fprintf('[初始化] 启动 GUI...\n');
ThermalResponseAnalysisSystem_v20;
pause(5);  % 等待 GUI 完全初始化
drawnow;

% 获取 figure handle
fig = findall(0, 'Name', '一维杆件结构热致响应分析系统 v20');
if isempty(fig)
    error('无法找到 GUI figure！请确保 GUI 已成功启动。');
end
fprintf('[初始化] GUI 已启动，figure handle: %d\n', fig.Number);

%% ===== 日志文件 =====
log_path = fullfile(out_dir, 'run_log.txt');
diary(log_path);
fprintf('开始时间: %s\n', datestr(now, 'yyyy-mm-dd HH:MM:SS'));
fprintf('MATLAB版本: %s\n', version);

%% ===== 功能列表定义 =====
% 每个功能: {序号, 名称, 按钮文本, Tab标题, 使用的UIAxes名称列表, 是否有FEM计算}
funcs = {
    1,  'Boley_Parameter_Analysis',      '执行Boley分析',         'Boley参数分析',     {'ax_boley_bar','ax_boley_daf','ax_boley_tau'}, false;
    2,  'Material_Property_Analysis',     '执行材料对比分析',       '材料属性分析',       {'ax_mat_k','ax_mat_alpha','ax_mat_ratio'}, false;
    3,  'Orbit_Comparison_Analysis',      '执行轨道对比分析',       '轨道对比分析',       {'ax_orb_boley','ax_orb_daf','ax_orb_eclipse'}, false;
    4,  'Gravity_Correction_Analysis',    '执行重力修正分析',       '重力修正分析',       {'ax_grav_freq','ax_grav_comp','ax_grav_boley'}, false;
    5,  'Separation_Metric_Comparison',   '执行分离度量对比分析',    '分离度量对比',       {'ax_sep_eta','ax_sep_daf','ax_sep_energy'}, true;
    6,  'Parameter_Sensitivity_Analysis', '执行灵敏度分析',         '参数灵敏度分析',      {'ax_sens_B','ax_sens_DAF','ax_sens_rank'}, false;
    7,  'Computational_Performance_Analysis','执行性能对比分析',     '计算性能分析',       {'ax_perf_dt','ax_perf_dT','ax_perf_eff'}, false;
    8,  'Escape_Time_Analysis',           '执行逃逸时间检测',       '逃逸时间分析',       {'ax_esc_disp','ax_esc_env','ax_esc_factor'}, true;
    9,  'Multi_Radiation_Source_Analysis','执行辐射源对比分析',     '多辐射源分析',       {'ax_rad_comp','ax_rad_frac','ax_rad_leo'}, false;
    10, 'Composite_Material_Analysis',    '执行铺层对比分析',       '复合材料分析',       {'ax_comp_E','ax_comp_alpha','ax_comp_ratio'}, false;
    11, 'Hub_Beam_Coupling_Analysis',     '执行Hub耦合分析',        'Hub-Beam耦合',      {'ax_hub_k','ax_hub_I','ax_hub_boley'}, false;
};

nFuncs = size(funcs, 1);
all_results = cell(nFuncs, 1);

%% ===== 逐个执行功能 =====
for f_idx = 1:nFuncs
    func_num   = funcs{f_idx, 1};
    func_name  = funcs{f_idx, 2};
    btn_text   = funcs{f_idx, 3};
    tab_title  = funcs{f_idx, 4};
    axes_names = funcs{f_idx, 5};
    has_fem    = funcs{f_idx, 6};

    fprintf('\n═══════════════════════════════════════════\n');
    fprintf('[功能 %d/11] %s\n', func_num, strrep(func_name, '_', ' '));
    fprintf('═══════════════════════════════════════════\n');

    try
        %% --- Step 1: 记录运行前 GUI 参数快照 ---
        fprintf('  [1/5] 记录参数快照...\n');
        param_snapshot = captureGUIParameters(fig);
        snap_file = fullfile(snap_dir, sprintf('snap_%02d_%s_before.txt', func_num, func_name));
        writeParamSnapshot(snap_file, func_name, 'before', param_snapshot);

        %% --- Step 2: 找到按钮并触发 callback ---
        fprintf('  [2/5] 触发按钮 callback: "%s"...\n', btn_text);
        btn = findButtonByText(fig, btn_text);
        if isempty(btn)
            warning('    无法找到按钮: %s', btn_text);
            % 尝试备用查找方式
            all_btns = findall(fig, 'Type', 'uibutton');
            fprintf('    可用按钮列表:\n');
            for b = 1:length(all_btns)
                fprintf('      "%s"\n', all_btns(b).Text);
            end
            continue;
        end

        % 触发 callback（callback 会自动读取 GUI 当前参数）
        t_start = tic;
        feval(btn.ButtonPushedFcn, btn, []);
        elapsed = toc(t_start);
        fprintf('    运行耗时: %.1f 秒\n', elapsed);

        % 等待 GUI 更新
        drawnow;
        if has_fem
            pause(3);  % FEM 计算后多等一会
        else
            pause(1);
        end
        drawnow;

        %% --- Step 3: 导出 GUI 原始 UIAxes 图片 ---
        fprintf('  [3/5] 导出 UIAxes 原始图片...\n');

        % 找到对应 tab 中的所有 UIAxes
        tab_axes = findTabAxes(fig, tab_title);
        if isempty(tab_axes)
            % 后备方案：通过名称查找 axes
            tab_axes = findAllAxesInFigure(fig);
            fprintf('    警告: 无法通过 Tab 精确定位 axes，使用全局搜索\n');
        end

        exported_files = {};
        for a = 1:length(tab_axes)
            ax = tab_axes(a);
            % 只导出有内容的 axes（有 line 对象）
            lines_in_ax = findall(ax, 'Type', 'Line');
            if isempty(lines_in_ax) && isempty(findall(ax, 'Type', 'Bar'))
                continue;  % 跳过空白 axes
            end

            % 找到该 axes 的标签（从 title 中提取）
            ax_title = ax.Title.String;
            if isempty(ax_title); ax_title = sprintf('axes_%d', a); end
            % 清理标题用于文件名
            safe_title = regexprep(ax_title, '[^\w\s]', '');
            safe_title = strrep(safe_title, ' ', '_');
            if length(safe_title) > 60; safe_title = safe_title(1:60); end

            export_name = sprintf('Fig%02d_%s_%s.png', func_num, func_name, safe_title);
            export_path = fullfile(fig_dir, export_name);

            try
                exportgraphics(ax, export_path, 'Resolution', 600);
                exported_files{end+1} = export_path;
                fprintf('    已导出: %s\n', export_name);
            catch ME_export
                fprintf('    exportgraphics 失败 (%s), 尝试 print...\n', ME_export.message);
                try
                    print(ancestor(ax,'figure'), export_path, '-dpng', '-r600');
                    exported_files{end+1} = export_path;
                catch
                    fprintf('    导出完全失败，跳过此 axes\n');
                end
            end
        end

        % 如果找到了多个有内容的 axes，也导出一个组合图
        % （此处不额外处理，每个 axes 单独导出）

        %% --- Step 4: 保存 UIAxes 原始曲线数据 ---
        fprintf('  [4/5] 保存 UIAxes 原始数据...\n');

        all_axes_data = struct();
        for a = 1:length(tab_axes)
            ax = tab_axes(a);
            lines_in_ax = findall(ax, 'Type', 'Line');
            bars_in_ax = findall(ax, 'Type', 'Bar');

            if isempty(lines_in_ax) && isempty(bars_in_ax)
                continue;
            end

            ax_data = struct();
            ax_data.axes_title = ax.Title.String;
            ax_data.xlabel = ax.XLabel.String;
            ax_data.ylabel = ax.YLabel.String;
            ax_data.xlim = [ax.XLim];
            ax_data.ylim = [ax.YLim];

            % 提取 line 数据
            line_data = struct();
            for l = 1:length(lines_in_ax)
                field_name = sprintf('line_%d', l);
                % 尝试获取 DisplayName
                disp_name = lines_in_ax(l).DisplayName;
                if ~isempty(disp_name)
                    field_name = matlab.lang.makeValidName(disp_name);
                end
                line_data.(field_name).x = lines_in_ax(l).XData;
                line_data.(field_name).y = lines_in_ax(l).YData;
                if ~isempty(lines_in_ax(l).DisplayName)
                    line_data.(field_name).display_name = lines_in_ax(l).DisplayName;
                end
            end
            ax_data.line_data = line_data;

            % 提取 bar 数据（bar 对象的 YData 不同，需要特殊处理）
            % 暂存 bar 的存在信息
            ax_data.has_bars = ~isempty(bars_in_ax);

            all_axes_data.(sprintf('axes_%d', a)) = ax_data;
        end

        % 保存为 .mat
        mat_file = fullfile(data_dir, sprintf('Fig%02d_%s_data.mat', func_num, func_name));
        save(mat_file, 'all_axes_data');

        % 同时保存为 .csv（每个 axes 每个 line 一个 csv）
        for a = 1:length(tab_axes)
            ax = tab_axes(a);
            lines_in_ax = findall(ax, 'Type', 'Line');
            for l = 1:length(lines_in_ax)
                csv_name = sprintf('Fig%02d_%s_axes%d_line%d.csv', func_num, func_name, a, l);
                csv_path = fullfile(data_dir, csv_name);
                xd = lines_in_ax(l).XData(:);
                yd = lines_in_ax(l).YData(:);
                min_len = min(length(xd), length(yd));
                T = table(xd(1:min_len), yd(1:min_len), 'VariableNames', {'XData', 'YData'});
                writetable(T, csv_path);
            end
        end

        fprintf('    数据已保存: %s\n', mat_file);

        %% --- Step 5: 记录运行后参数快照 ---
        param_snapshot_after = captureGUIParameters(fig);
        snap_file_after = fullfile(snap_dir, sprintf('snap_%02d_%s_after.txt', func_num, func_name));
        writeParamSnapshot(snap_file_after, func_name, 'after', param_snapshot_after);

        %% --- 汇总结果 ---
        all_results{f_idx} = struct(...
            'func_num', func_num, ...
            'func_name', func_name, ...
            'status', 'PASS', ...
            'elapsed_sec', elapsed, ...
            'exported_images', {exported_files}, ...
            'data_file', mat_file, ...
            'snap_before', snap_file, ...
            'snap_after', snap_file_after ...
        );

        fprintf('  [完成] %s ✓ (%.1fs)\n', func_name, elapsed);

    catch ME
        fprintf(2, '  [错误] %s 失败: %s\n', func_name, ME.message);
        fprintf(2, '  %s\n', getReport(ME, 'basic'));
        all_results{f_idx} = struct(...
            'func_num', func_num, ...
            'func_name', func_name, ...
            'status', 'FAIL', ...
            'error', ME.message ...
        );
    end
end

%% ===== 生成运行摘要 =====
fprintf('\n\n╔══════════════════════════════════════════════════╗\n');
fprintf('║  运行摘要                                         ║\n');
fprintf('╚══════════════════════════════════════════════════╝\n\n');

pass_count = 0;
fail_count = 0;
for i = 1:nFuncs
    r = all_results{i};
    if isempty(r); continue; end
    if strcmp(r.status, 'PASS')
        pass_count = pass_count + 1;
        fprintf('  ✓ [%02d] %-40s %.1fs\n', r.func_num, strrep(r.func_name,'_',' '), r.elapsed_sec);
    else
        fail_count = fail_count + 1;
        fprintf('  ✗ [%02d] %-40s FAIL: %s\n', r.func_num, strrep(r.func_name,'_',' '), r.error);
    end
end

fprintf('\n总计: %d/%d 通过\n', pass_count, pass_count + fail_count);

% 保存运行摘要
summary_file = fullfile(out_dir, 'run_summary.mat');
save(summary_file, 'all_results', 'pass_count', 'fail_count');

fprintf('\n结束时间: %s\n', datestr(now, 'yyyy-mm-dd HH:MM:SS'));
fprintf('输出目录: %s\n', out_dir);
diary off;

%% ===== 辅助函数 =====

function btn = findButtonByText(fig, btn_text)
    % 在 figure 中查找指定文本的按钮
    all_btns = findall(fig, 'Type', 'uibutton');
    btn = [];
    for b = 1:length(all_btns)
        if strcmp(all_btns(b).Text, btn_text)
            btn = all_btns(b);
            return;
        end
    end
    % 尝试部分匹配
    for b = 1:length(all_btns)
        if contains(all_btns(b).Text, btn_text)
            btn = all_btns(b);
            return;
        end
    end
end

function axes_list = findTabAxes(fig, tab_title)
    % 在指定 Tab 中查找所有 UIAxes
    tabgroups = findall(fig, 'Type', 'uitabgroup');
    axes_list = [];
    if isempty(tabgroups); return; end

    tg = tabgroups(1);
    tabs = tg.Children;
    for t = 1:length(tabs)
        if contains(tabs(t).Title, tab_title)
            % 找到目标 tab
            axes_list = findall(tabs(t), 'Type', 'uiaxes');
            return;
        end
    end
end

function axes_list = findAllAxesInFigure(fig)
    % 获取所有 UIAxes
    axes_list = findall(fig, 'Type', 'uiaxes');
end

function params = captureGUIParameters(fig)
    % 从 GUI 控件中读取所有参数
    % 查找左侧面板中的输入控件
    params = struct();
    params.timestamp = datestr(now, 'yyyy-mm-dd HH:MM:SS.FFF');

    % 查找所有 uieditfield (numeric 和 text)
    edits = findall(fig, 'Type', 'uieditfield');
    for e = 1:length(edits)
        tag = edits(e).Tag;
        if isempty(tag); tag = sprintf('edit_%d', e); end
        try
            params.(tag) = edits(e).Value;
        catch
            params.(tag) = 'N/A';
        end
    end

    % 查找所有 checkbox
    checkboxes = findall(fig, 'Type', 'uicheckbox');
    for c = 1:length(checkboxes)
        tag = checkboxes(c).Tag;
        if isempty(tag); tag = sprintf('checkbox_%d', c); end
        try
            params.(['chk_' tag]) = checkboxes(c).Value;
        catch
        end
    end

    % 查找所有 dropdown
    dropdowns = findall(fig, 'Type', 'uidropdown');
    for d = 1:length(dropdowns)
        tag = dropdowns(d).Tag;
        if isempty(tag); tag = sprintf('dropdown_%d', d); end
        try
            params.(['dd_' tag]) = dropdowns(d).Value;
        catch
        end
    end

    % 查找所有 radio button (buttongroup)
    radiogroups = findall(fig, 'Type', 'uibuttongroup');
    for r = 1:length(radiogroups)
        tag = radiogroups(r).Tag;
        if isempty(tag); tag = sprintf('radio_%d', r); end
        try
            params.(['rg_' tag]) = radiogroups(r).SelectedObject.Text;
        catch
        end
    end
end

function writeParamSnapshot(filepath, func_name, stage, params)
    fid = fopen(filepath, 'w', 'native', 'UTF-8');
    if fid == -1
        warning('无法创建参数快照文件: %s', filepath);
        return;
    end

    fprintf(fid, '========================================\n');
    fprintf(fid, 'GUI Parameter Snapshot\n');
    fprintf(fid, '========================================\n');
    fprintf(fid, 'Function: %s\n', strrep(func_name, '_', ' '));
    fprintf(fid, 'Stage: %s\n', stage);
    fprintf(fid, 'Timestamp: %s\n', params.timestamp);
    fprintf(fid, '----------------------------------------\n');

    % 列出所有参数
    fns = fieldnames(params);
    for i = 1:length(fns)
        fn = fns{i};
        if strcmp(fn, 'timestamp'); continue; end
        val = params.(fn);
        if isnumeric(val)
            fprintf(fid, '%-40s = %s\n', fn, mat2str(val));
        elseif islogical(val)
            fprintf(fid, '%-40s = %s\n', fn, iif_str(val, 'true', 'false'));
        elseif ischar(val) || isstring(val)
            fprintf(fid, '%-40s = "%s"\n', fn, char(val));
        else
            fprintf(fid, '%-40s = %s\n', fn, class(val));
        end
    end

    fprintf(fid, '----------------------------------------\n');
    fprintf(fid, 'Note: Parameters are read from GUI controls at runtime.\n');
    fprintf(fid, '========================================\n');
    fclose(fid);
end

function s = iif_str(cond, t, f)
    if cond; s = t; else; s = f; end
end
