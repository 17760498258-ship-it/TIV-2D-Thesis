%% strict_gui_final.m — 最终版：严格复现 GUI 手动运行结果
%
% 关键修复:
%   - findall 使用 Type='axes' (而非 'uiaxes') — UIAxes 的 Type 属性是 'axes'
%   - 通过 SelectedTab 精确定位当前活动 tab 中的 axes
%   - exportgraphics 直接导出 GUI UIAxes
%   - 保存 UIAxes 原始曲线数据
%   - 记录参数快照
%
% 核心原则:
%   1. 所有参数来自 GUI 当前控件值（通过 getAnalysisParameters()）
%   2. 所有图片来自 GUI 原始 UIAxes 直接导出
%   3. 不使用自定义示意数据
%   4. 不重新创建 figure

clear; clc;
out_dir = 'D:\CC——matlab\TIV_manuscript_Code\matlab_code\v20_gui_strict_results';
fig_dir = fullfile(out_dir, 'figures');
data_dir = fullfile(out_dir, 'data');
snap_dir = fullfile(out_dir, 'parameter_snapshots');

for d = {out_dir, fig_dir, data_dir, snap_dir}
    if ~exist(d{1},'dir'); mkdir(d{1}); end
end

cd('D:\CC——matlab\TIV_manuscript_Code\matlab_code');
addpath(genpath('D:\CC——matlab\TIV_manuscript_Code\matlab_code'));

fprintf('╔══════════════════════════════════════════════════╗\n');
fprintf('║  v20 严格 GUI 复现脚本 (最终版)                    ║\n');
fprintf('╚══════════════════════════════════════════════════╝\n\n');

%% 启动 GUI
fprintf('[初始化] 启动 GUI...\n');
ThermalResponseAnalysisSystem_v20;
pause(5); drawnow;

fig = findall(0, 'Name', '一维杆件结构热致响应分析系统 v20');
if isempty(fig); error('GUI 未启动'); end
fprintf('[初始化] GUI 就绪\n');

%% 功能定义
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

nFuncs = size(funcs,1);
results = cell(nFuncs,1);

%% 逐个执行功能
for f_idx = 1:nFuncs
    fnum = funcs{f_idx,1};
    fname = funcs{f_idx,2};
    btext = funcs{f_idx,3};

    fprintf('\n===== [%d/11] %s =====\n', fnum, strrep(fname,'_',' '));

    try
        %% Step 1: 参数快照
        fprintf('  [1/4] 参数快照...\n');
        snap = snapshotGUIParams(fig);
        writeParamFile(fullfile(snap_dir, sprintf('snap_%02d_%s.txt',fnum,fname)), fname, snap);

        %% Step 2: 触发 callback
        fprintf('  [2/4] 触发 callback...\n');
        btn = findBtn(fig, btext);
        if isempty(btn)
            warning('按钮未找到: %s', btext);
            continue;
        end
        t0 = tic;
        feval(btn.ButtonPushedFcn, btn, []);
        dt = toc(t0);
        fprintf('    耗时: %.1fs\n', dt);
        drawnow; pause(1.5); drawnow;

        %% Step 3: 导出 UIAxes + 保存数据
        fprintf('  [3/4] 导出 UIAxes 图片 & 数据...\n');
        tg = findall(fig, 'Type', 'uitabgroup');
        if isempty(tg)
            warning('无 tabgroup');
            continue;
        end
        sel_tab = get(tg(1), 'SelectedTab');
        if isempty(sel_tab)
            warning('SelectedTab 为空');
            continue;
        end

        % ★ 关键修复: Type 是 'axes' 不是 'uiaxes' ★
        tab_axes = findall(sel_tab, 'Type', 'axes');
        fprintf('    当前 Tab 中有 %d 个 axes\n', length(tab_axes));

        exported = {};
        ax_idx = 0;
        all_data = struct();

        for a = 1:length(tab_axes)
            ax = tab_axes(a);
            % 检查是否有内容
            ls = findall(ax, 'Type', 'line');
            bs = findall(ax, 'Type', 'bar');
            if isempty(ls) && isempty(bs)
                continue;
            end
            ax_idx = ax_idx + 1;

            % 获取轴标题
            try; ttl = ax.Title.String; catch; ttl = sprintf('axes_%d', ax_idx); end
            safe_t = regexprep(ttl, '[^\w\s()-]', '');
            safe_t = strrep(safe_t, ' ', '_');
            if length(safe_t) > 60; safe_t = safe_t(1:60); end

            % --- 导出图片 ---
            img_name = sprintf('Fig%02d_%s_%s.png', fnum, fname, safe_t);
            img_path = fullfile(fig_dir, img_name);
            try
                exportgraphics(ax, img_path, 'Resolution', 600);
                exported{end+1} = img_path;
                fprintf('    ✓ 已导出: %s\n', img_name);
            catch ME
                fprintf('    ✗ exportgraphics 失败: %s\n', ME.message);
                % 后备: 用 getframe
                try
                    frame = getframe(ax);
                    imwrite(frame.cdata, img_path);
                    exported{end+1} = img_path;
                    fprintf('    ✓ 后备导出: %s\n', img_name);
                catch
                end
            end

            % --- 保存数据 ---
            dt_struct = struct();
            dt_struct.title = ttl;
            try; dt_struct.xlabel = ax.XLabel.String; catch; end
            try; dt_struct.ylabel = ax.YLabel.String; catch; end
            try; dt_struct.xlim = ax.XLim; catch; end
            try; dt_struct.ylim = ax.YLim; catch; end

            for l = 1:length(ls)
                ln = ls(l);
                dname = ln.DisplayName;
                if isempty(dname); dname = sprintf('line_%d', l); end
                sf = matlab.lang.makeValidName(dname);
                dt_struct.(sf) = struct('x', ln.XData, 'y', ln.YData, 'name', dname);

                % CSV
                csv_p = fullfile(data_dir, sprintf('Fig%02d_%s_a%d_%s.csv', fnum, fname, ax_idx, sf));
                try
                    xd = ln.XData(:); yd = ln.YData(:);
                    n = min(length(xd), length(yd));
                    writetable(table(xd(1:n), yd(1:n), 'VariableNames',{'X','Y'}), csv_p);
                catch
                end
            end
            all_data.(sprintf('axes_%d', ax_idx)) = dt_struct;
        end

        % 保存 mat 文件
        mat_path = fullfile(data_dir, sprintf('Fig%02d_%s_data.mat', fnum, fname));
        save(mat_path, 'all_data');
        fprintf('    数据已保存: %s\n', mat_path);

        %% Step 4: 记录结果
        results{f_idx} = struct('num',fnum,'name',fname,'status','PASS',...
            'time_sec',dt,'images',{exported},'data',mat_path,'snap',...
            fullfile(snap_dir, sprintf('snap_%02d_%s.txt',fnum,fname)));
        fprintf('  [4/4] ✓ 完成\n');

    catch ME
        fprintf(2, '  ✗ 错误: %s\n', ME.message);
        results{f_idx} = struct('num',fnum,'name',fname,'status','FAIL','error',ME.message);
    end
end

%% 输出摘要
fprintf('\n\n╔══════════════════════════════════════════════════╗\n');
fprintf('║  运行摘要                                         ║\n');
fprintf('╚══════════════════════════════════════════════════╝\n\n');
pass = 0; fail = 0;
for i = 1:nFuncs
    r = results{i};
    if isempty(r); continue; end
    if strcmp(r.status,'PASS')
        pass = pass + 1;
        fprintf('  ✓ [%02d] %-40s %.1fs, %d images\n', r.num, strrep(r.name,'_',' '), r.time_sec, length(r.images));
    else
        fail = fail + 1;
        fprintf('  ✗ [%02d] %-40s FAIL: %s\n', r.num, strrep(r.name,'_',' '), r.error);
    end
end
fprintf('\n通过: %d/%d, 失败: %d/%d\n', pass, pass+fail, fail, pass+fail);

save(fullfile(out_dir, 'final_results.mat'), 'results');
fprintf('结果已保存: final_results.mat\n');

%% ========================= 辅助函数 =========================

function btn = findBtn(fig, text)
    all_btns = findall(fig, 'Type', 'uibutton');
    btn = [];
    for i = 1:length(all_btns)
        if strcmp(all_btns(i).Text, text)
            btn = all_btns(i); return;
        end
    end
    for i = 1:length(all_btns)
        if contains(all_btns(i).Text, text)
            btn = all_btns(i); return;
        end
    end
end

function params = snapshotGUIParams(fig)
    % 从左侧面板读取所有控件值
    params.timestamp = datestr(now, 'yyyy-mm-dd HH:MM:SS');

    % 获取所有输入控件 (在左侧面板 x < 520)
    edits = findall(fig, 'Type', 'uieditfield');
    for i = 1:length(edits)
        pos = edits(i).Position;
        if pos(1) < 520
            tag = edits(i).Tag;
            if isempty(tag)
                % 用位置标识
                tag = sprintf('edit_%d_%d', round(pos(1)), round(pos(2)));
            end
            try; params.(tag) = edits(i).Value; catch; end
        end
    end

    dds = findall(fig, 'Type', 'uidropdown');
    for i = 1:length(dds)
        pos = dds(i).Position;
        if pos(1) < 520
            tag = dds(i).Tag;
            if isempty(tag)
                tag = sprintf('dropdown_%d_%d', round(pos(1)), round(pos(2)));
            end
            try; params.(tag) = dds(i).Value; catch; end
        end
    end

    cbs = findall(fig, 'Type', 'uicheckbox');
    for i = 1:length(cbs)
        pos = cbs(i).Position;
        if pos(1) < 520
            tag = cbs(i).Tag;
            if isempty(tag)
                tag = sprintf('checkbox_%d_%d', round(pos(1)), round(pos(2)));
            end
            try; params.(tag) = cbs(i).Value; catch; end
        end
    end

    rgs = findall(fig, 'Type', 'uibuttongroup');
    for i = 1:length(rgs)
        pos = rgs(i).Position;
        if pos(1) < 520
            tag = rgs(i).Tag;
            if isempty(tag)
                tag = sprintf('radiogroup_%d_%d', round(pos(1)), round(pos(2)));
            end
            try; params.(tag) = rgs(i).SelectedObject.Text; catch; end
        end
    end
end

function writeParamFile(filepath, func_name, params)
    fid = fopen(filepath, 'w', 'native', 'UTF-8');
    if fid == -1; return; end
    fprintf(fid, 'GUI Parameter Snapshot\n');
    fprintf(fid, '========================\n');
    fprintf(fid, 'Function: %s\n', strrep(func_name,'_',' '));
    fprintf(fid, 'Time: %s\n', params.timestamp);
    fprintf(fid, '------------------------\n');
    fns = fieldnames(params);
    for i = 1:length(fns)
        fn = fns{i};
        if strcmp(fn,'timestamp'); continue; end
        val = params.(fn);
        if isscalar(val) && isnumeric(val)
            fprintf(fid, '%-45s = %s\n', fn, num2str(val,'%.6g'));
        elseif islogical(val)
            fprintf(fid, '%-45s = %s\n', fn, iif_str(val,'true','false'));
        elseif ischar(val) || isstring(val)
            fprintf(fid, '%-45s = %s\n', fn, char(val));
        end
    end
    fprintf(fid, '========================\n');
    fclose(fid);
end

function s = iif_str(c,t,f)
    if c; s = t; else; s = f; end
end
