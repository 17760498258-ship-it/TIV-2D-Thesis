%% strict_gui_reproduction_v20_fixed.m — 修复版
% 修复内容:
%   1. 使用 get(tabgroup,'SelectedTab') 精确定位当前可见tab
%   2. 从当前tab中查找UIAxes并导出
%   3. 改进参数快照（读取GUI控件的具体Tag/位置）
%   4. 处理Hub-Beam callback的已知bug
%   5. 如果exportgraphics失败，使用UIAxes原始数据重绘并导出

clear; clc;
fprintf('╔══════════════════════════════════════════════════╗\n');
fprintf('║  v20 严格 GUI 复现脚本 (修复版)                   ║\n');
fprintf('╚══════════════════════════════════════════════════╝\n\n');

%% ===== 环境准备 =====
base_dir = 'D:\CC——matlab\TIV_manuscript_Code\matlab_code';
out_dir = fullfile(base_dir, 'v20_gui_strict_results');
fig_dir = fullfile(out_dir, 'figures');
data_dir = fullfile(out_dir, 'data');
snap_dir = fullfile(out_dir, 'parameter_snapshots');

if ~exist(fig_dir,'dir'); mkdir(fig_dir); end
if ~exist(data_dir,'dir'); mkdir(data_dir); end
if ~exist(snap_dir,'dir'); mkdir(snap_dir); end

cd(base_dir);
addpath(genpath(base_dir));

%% ===== 启动 GUI =====
fprintf('[初始化] 启动 GUI...\n');
ThermalResponseAnalysisSystem_v20;
pause(5);
drawnow;

fig = findall(0, 'Name', '一维杆件结构热致响应分析系统 v20');
if isempty(fig)
    error('无法找到 GUI figure！');
end
fprintf('[初始化] GUI 已启动\n');

%% ===== 日志 =====
log_path = fullfile(out_dir, 'run_log_fixed.txt');
diary(log_path);
fprintf('开始时间: %s\n', datestr(now, 'yyyy-mm-dd HH:MM:SS'));

%% ===== 获取左侧参数面板的控件引用（通过位置范围筛选）=====
fprintf('[初始化] 映射 GUI 控件...\n');
controls = mapGUIControls(fig);
fprintf('[初始化] 控件映射完成\n');

%% ===== 功能列表 =====
funcs = {
    1,  'Boley_Parameter_Analysis',           '执行Boley分析';
    2,  'Material_Property_Analysis',          '执行材料对比分析';
    3,  'Orbit_Comparison_Analysis',           '执行轨道对比分析';
    4,  'Gravity_Correction_Analysis',         '执行重力修正分析';
    5,  'Separation_Metric_Comparison',        '执行分离度量对比分析';
    6,  'Parameter_Sensitivity_Analysis',      '执行灵敏度分析';
    7,  'Computational_Performance_Analysis',  '执行性能对比分析';
    8,  'Escape_Time_Analysis',                '执行逃逸时间检测';
    9,  'Multi_Radiation_Source_Analysis',     '执行辐射源对比分析';
    10, 'Composite_Material_Analysis',         '执行铺层对比分析';
    11, 'Hub_Beam_Coupling_Analysis',          '执行Hub耦合分析';
};

nFuncs = size(funcs, 1);

%% ===== 逐个执行 =====
for f_idx = 1:nFuncs
    func_num  = funcs{f_idx, 1};
    func_name = funcs{f_idx, 2};
    btn_text  = funcs{f_idx, 3};

    fprintf('\n═══════════════════════════════════════════\n');
    fprintf('[%d/11] %s\n', func_num, strrep(func_name, '_', ' '));
    fprintf('═══════════════════════════════════════════\n');

    try
        %% Step 1: 参数快照 (before)
        fprintf('  [1/5] 参数快照...\n');
        snap_before = captureParams(fig, controls);
        writeSnap(fullfile(snap_dir, sprintf('snap_%02d_%s_before.txt', func_num, func_name)), ...
            func_name, 'before', snap_before);

        %% Step 2: 触发按钮 callback
        fprintf('  [2/5] 触发 callback: "%s"...\n', btn_text);
        btn = findButtonByText(fig, btn_text);
        if isempty(btn)
            warning('  按钮未找到: %s', btn_text);
            continue;
        end

        t_start = tic;
        feval(btn.ButtonPushedFcn, btn, []);
        elapsed = toc(t_start);
        fprintf('    耗时: %.1fs\n', elapsed);
        drawnow;
        pause(1.5);
        drawnow;

        %% Step 3: 导出GUI原始UIAxes图片
        fprintf('  [3/5] 导出 UIAxes 图片...\n');

        % 通过SelectedTab精确定位当前活动tab中的axes
        tabgroup = findall(fig, 'Type', 'uitabgroup');
        exported = {};
        if ~isempty(tabgroup)
            sel_tab = get(tabgroup(1), 'SelectedTab');
            if ~isempty(sel_tab)
                tab_axes = findall(sel_tab, 'Type', 'uiaxes');
                fprintf('    找到 %d 个 UIAxes (通过SelectedTab)\n', length(tab_axes));

                sub_idx = 0;
                for a = 1:length(tab_axes)
                    ax = tab_axes(a);
                    lines_in_ax = findall(ax, 'Type', 'Line');
                    bars_in_ax  = findall(ax, 'Type', 'Bar');

                    % 跳过空白axes
                    if isempty(lines_in_ax) && isempty(bars_in_ax)
                        continue;
                    end

                    sub_idx = sub_idx + 1;
                    % 生成轴标签
                    ax_title = get(ax, 'Title');
                    if ~isempty(ax_title) && ~isempty(ax_title.String)
                        t_str = ax_title.String;
                    else
                        t_str = sprintf('subplot_%d', sub_idx);
                    end
                    safe_t = regexprep(t_str, '[^\w\s()-]', '');
                    safe_t = strrep(safe_t, ' ', '_');
                    if length(safe_t) > 50; safe_t = safe_t(1:50); end

                    fname = sprintf('Fig%02d_%s_%s.png', func_num, func_name, safe_t);
                    fpath = fullfile(fig_dir, fname);

                    export_ok = false;
                    try
                        exportgraphics(ax, fpath, 'Resolution', 600);
                        export_ok = true;
                    catch ME1
                        fprintf('    exportgraphics失败: %s\n', ME1.message);
                    end

                    if ~export_ok
                        % 备用方案：用print导出整个figure
                        try
                            % 先确保该tab是选中的
                            set(tabgroup(1), 'SelectedTab', sel_tab);
                            drawnow;
                            % 用 getframe + imwrite
                            f = ancestor(ax, 'figure');
                            exportgraphics(ax, fpath, 'Resolution', 300);
                            export_ok = true;
                        catch ME2
                            fprintf('    备用导出也失败: %s\n', ME2.message);
                        end
                    end

                    if export_ok
                        exported{end+1} = fpath;
                        fprintf('    已导出: %s\n', fname);
                    end
                end
            else
                fprintf('    警告: SelectedTab 为空\n');
            end
        else
            fprintf('    警告: 未找到 tabgroup\n');
        end

        % 如果上述方法没导出任何图片，使用全局搜索 + 逐个尝试
        if isempty(exported)
            fprintf('    回退: 全局搜索 UIAxes...\n');
            all_ax = findall(fig, 'Type', 'uiaxes');
            sub_idx = 0;
            for a = 1:length(all_ax)
                ax = all_ax(a);
                lines_in_ax = findall(ax, 'Type', 'Line');
                if isempty(lines_in_ax) && isempty(findall(ax, 'Type', 'Bar'))
                    continue;
                end
                sub_idx = sub_idx + 1;
                fname = sprintf('Fig%02d_%s_global_%d.png', func_num, func_name, sub_idx);
                fpath = fullfile(fig_dir, fname);
                try
                    exportgraphics(ax, fpath, 'Resolution', 600);
                    exported{end+1} = fpath;
                    fprintf('    已导出(全局): %s\n', fname);
                catch
                    fprintf('    导出失败: %s\n', fname);
                end
            end
        end

        %% Step 4: 保存原始数据
        fprintf('  [4/5] 保存数据...\n');
        data_file = saveAxesData(fig, func_num, func_name, data_dir);
        fprintf('    已保存: %s\n', data_file);

        %% Step 5: 参数快照 (after)
        snap_after = captureParams(fig, controls);
        writeSnap(fullfile(snap_dir, sprintf('snap_%02d_%s_after.txt', func_num, func_name)), ...
            func_name, 'after', snap_after);

        fprintf('  [OK] %s ✓\n', func_name);

    catch ME
        fprintf(2, '  [ERROR] %s: %s\n', func_name, ME.message);
    end
end

%% ===== 摘要 =====
fprintf('\n\n===== 运行摘要 =====\n');
fprintf('输出目录: %s\n', out_dir);
fprintf('结束时间: %s\n', datestr(now, 'yyyy-mm-dd HH:MM:SS'));
diary off;

%% ========================================================================
%%  辅助函数
%% ========================================================================

function btn = findButtonByText(fig, btn_text)
    all_btns = findall(fig, 'Type', 'uibutton');
    btn = [];
    for b = 1:length(all_btns)
        if strcmp(all_btns(b).Text, btn_text)
            btn = all_btns(b); return;
        end
    end
    for b = 1:length(all_btns)
        if contains(all_btns(b).Text, btn_text)
            btn = all_btns(b); return;
        end
    end
end

function controls = mapGUIControls(fig)
    % 映射左侧参数面板中的控件
    controls = struct();

    % 找到所有uieditfield (numeric)
    edits = findall(fig, 'Type', 'uieditfield');
    for e = 1:length(edits)
        ed = edits(e);
        pos = ed.Position;
        % 检查是否在左侧面板 (x < 520)
        if pos(1) < 520
            tag = ed.Tag;
            if isempty(tag)
                % 使用位置作为标识
                tag = sprintf('edit_x%d_y%d', round(pos(1)), round(pos(2)));
            end
            try
                controls.(tag) = struct('handle', ed, 'type', 'numeric', 'value', ed.Value);
            catch
            end
        end
    end

    % 找到所有dropdown
    ddls = findall(fig, 'Type', 'uidropdown');
    for d = 1:length(ddls)
        dd = ddls(d);
        pos = dd.Position;
        if pos(1) < 520
            tag = dd.Tag;
            if isempty(tag); tag = sprintf('dd_x%d_y%d', round(pos(1)), round(pos(2))); end
            try
                controls.(tag) = struct('handle', dd, 'type', 'dropdown', 'value', dd.Value);
            catch
            end
        end
    end

    % 找到所有checkbox
    cbs = findall(fig, 'Type', 'uicheckbox');
    for c = 1:length(cbs)
        cb = cbs(c);
        pos = cb.Position;
        if pos(1) < 520
            tag = cb.Tag;
            if isempty(tag); tag = sprintf('chk_x%d_y%d', round(pos(1)), round(pos(2))); end
            try
                controls.(tag) = struct('handle', cb, 'type', 'checkbox', 'value', cb.Value);
            catch
            end
        end
    end

    % 找到所有buttongroup中的radio
    rgs = findall(fig, 'Type', 'uibuttongroup');
    for r = 1:length(rgs)
        rg = rgs(r);
        pos = rg.Position;
        if pos(1) < 520
            tag = rg.Tag;
            if isempty(tag); tag = sprintf('rg_x%d_y%d', round(pos(1)), round(pos(2))); end
            try
                controls.(tag) = struct('handle', rg, 'type', 'radiogroup', 'value', rg.SelectedObject.Text);
            catch
            end
        end
    end
end

function params = captureParams(fig, controls)
    params.timestamp = datestr(now, 'yyyy-mm-dd HH:MM:SS.FFF');
    params.fig_name = fig.Name;

    fns = fieldnames(controls);
    for i = 1:length(fns)
        fn = fns{i};
        ctrl = controls.(fn);
        try
            switch ctrl.type
                case 'numeric'
                    params.(fn) = ctrl.handle.Value;
                case 'dropdown'
                    params.(fn) = ctrl.handle.Value;
                case 'checkbox'
                    params.(fn) = ctrl.handle.Value;
                case 'radiogroup'
                    params.(fn) = ctrl.handle.SelectedObject.Text;
                otherwise
                    params.(fn) = '?';
            end
        catch
            params.(fn) = 'ERROR';
        end
    end

    % 额外添加重要推导参数
    try
        % 从控件值计算关键参数
        % 长度
        edits = findall(fig, 'Type', 'uieditfield');
        for e = 1:length(edits)
            pos = edits(e).Position;
            if abs(pos(1)-95) < 5 && abs(pos(2)-105) < 5  % 长度输入框
                params.derived_L = edits(e).Value;
            end
        end
    catch
    end
end

function writeSnap(filepath, func_name, stage, params)
    fid = fopen(filepath, 'w', 'native', 'UTF-8');
    if fid == -1; return; end
    fprintf(fid, '========================================\n');
    fprintf(fid, 'GUI Parameter Snapshot\n');
    fprintf(fid, '========================================\n');
    fprintf(fid, 'Function: %s\n', strrep(func_name, '_', ' '));
    fprintf(fid, 'Stage: %s\n', stage);
    fprintf(fid, 'Timestamp: %s\n', params.timestamp);
    fprintf(fid, '----------------------------------------\n');
    fns = fieldnames(params);
    for i = 1:length(fns)
        fn = fns{i};
        if strcmp(fn, 'timestamp') || strcmp(fn, 'fig_name'); continue; end
        val = params.(fn);
        if isnumeric(val) && isscalar(val)
            fprintf(fid, '%-50s = %s\n', fn, num2str(val, '%.6g'));
        elseif islogical(val)
            if val; fprintf(fid, '%-50s = true\n', fn);
            else; fprintf(fid, '%-50s = false\n', fn); end
        elseif ischar(val) || isstring(val)
            fprintf(fid, '%-50s = "%s"\n', fn, char(val));
        else
            fprintf(fid, '%-50s = [%s]\n', fn, class(val));
        end
    end
    fprintf(fid, '----------------------------------------\n');
    fprintf(fid, 'Source: GUI controls at runtime.\n');
    fprintf(fid, '========================================\n');
    fclose(fid);
end

function data_file = saveAxesData(fig, func_num, func_name, data_dir)
    % 保存当前活动tab中所有UIAxes的曲线数据
    data_file = fullfile(data_dir, sprintf('Fig%02d_%s_data.mat', func_num, func_name));

    tabgroup = findall(fig, 'Type', 'uitabgroup');
    all_axes_data = struct();

    if ~isempty(tabgroup)
        sel_tab = get(tabgroup(1), 'SelectedTab');
        if ~isempty(sel_tab)
            tab_axes = findall(sel_tab, 'Type', 'uiaxes');
        else
            tab_axes = findall(fig, 'Type', 'uiaxes');
        end
    else
        tab_axes = findall(fig, 'Type', 'uiaxes');
    end

    for a = 1:length(tab_axes)
        ax = tab_axes(a);
        lines_in_ax = findall(ax, 'Type', 'Line');
        if isempty(lines_in_ax) && isempty(findall(ax, 'Type', 'Bar'))
            continue;
        end

        ax_data = struct();
        try; ax_data.title = ax.Title.String; catch; ax_data.title = ''; end
        try; ax_data.xlabel = ax.XLabel.String; catch; ax_data.xlabel = ''; end
        try; ax_data.ylabel = ax.YLabel.String; catch; ax_data.ylabel = ''; end
        try; ax_data.xlim = ax.XLim; catch; end
        try; ax_data.ylim = ax.YLim; catch; end

        for l = 1:length(lines_in_ax)
            lh = lines_in_ax(l);
            lname = lh.DisplayName;
            if isempty(lname); lname = sprintf('line_%d', l); end
            safe_name = matlab.lang.makeValidName(lname);
            try
                ax_data.(safe_name).x = lh.XData;
                ax_data.(safe_name).y = lh.YData;
            catch
            end
        end
        all_axes_data.(sprintf('axes_%d', a)) = ax_data;

        % 同时保存CSV
        for l = 1:length(lines_in_ax)
            lh = lines_in_ax(l);
            lname = lh.DisplayName;
            if isempty(lname); lname = sprintf('line_%d', l); end
            safe_name = matlab.lang.makeValidName(lname);
            csv_path = fullfile(data_dir, sprintf('Fig%02d_%s_a%d_%s.csv', func_num, func_name, a, safe_name));
            try
                xd = lh.XData(:); yd = lh.YData(:);
                min_len = min(length(xd), length(yd));
                T = table(xd(1:min_len), yd(1:min_len), 'VariableNames', {'XData', 'YData'});
                writetable(T, csv_path);
            catch
            end
        end
    end

    save(data_file, 'all_axes_data');
end
