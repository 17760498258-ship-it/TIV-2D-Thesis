%% build_final_report_simple.m — 简洁版报告生成器
% 直接从 v20_gui_strict_results 收集结果并生成报告

clear; clc;
out_dir = 'D:\CC——matlab\TIV_manuscript_Code\matlab_code\v20_gui_strict_results';
fig_dir = fullfile(out_dir, 'figures');
data_dir = fullfile(out_dir, 'data');
snap_dir = fullfile(out_dir, 'parameter_snapshots');

%% 功能名称
funcs = {
    'Boley_Parameter_Analysis',      'Boley 参数分析';
    'Material_Property_Analysis',    '材料属性分析';
    'Orbit_Comparison_Analysis',     '轨道对比分析';
    'Gravity_Correction_Analysis',   '重力修正分析';
    'Separation_Metric_Comparison',  '分离度量对比';
    'Parameter_Sensitivity_Analysis','参数灵敏度分析';
    'Computational_Performance_Analysis','计算性能分析';
    'Escape_Time_Analysis',          '逃逸时间分析';
    'Multi_Radiation_Source_Analysis','多辐射源分析';
    'Composite_Material_Analysis',   '复合材料分析';
    'Hub_Beam_Coupling_Analysis',    'Hub-Beam 耦合分析';
};

%% 收集结果
fprintf('===== Result Summary =====\n\n');
results = {};
for i = 1:size(funcs,1)
    fn = funcs{i,1};
    fl = funcs{i,2};

    % 查找图像
    pat = fullfile(fig_dir, sprintf('Fig%02d_%s_*.png', i, fn));
    imgs = dir(pat);

    % 查找数据
    dfile = fullfile(data_dir, sprintf('Fig%02d_%s_data.mat', i, fn));
    has_data = exist(dfile, 'file');
    dsize = 0;
    if has_data; d = dir(dfile); dsize = d.bytes/1024; end

    % 查找快照
    sfile = fullfile(snap_dir, sprintf('snap_%02d_%s.txt', i, fn));
    has_snap = exist(sfile, 'file');

    n_img = length(imgs);
    status_str = 'PASS';
    if n_img == 0 && ~has_data; status_str = 'FAIL'; end

    fprintf('[%02d] %s: %d images, data=%.0fKB, snap=%s  [%s]\n', ...
        i, fl, n_img, dsize, iif_str(has_snap,'OK','--'), status_str);

    results{i} = struct('num',i,'name_fn',fn,'name_cn',fl,'n_images',n_img,...
        'images',{imgs},'data_file',dfile,'has_data',has_data,'data_kb',dsize,...
        'has_snap',has_snap,'status',status_str);
end

%% 参数对比
param_labels = {
    '长度 L';'直径 D';'厚度 t';'单元数 Ne';'弹性模量 E';'密度 rho';'泊松比 nu';'阻尼比 mu';
    '比热容 c';'导热系数 k';'热膨胀系数 alpha';'发射率 epsilon';'初始温度 T0';
    '热流最大值';'热流上升时间';'时间步长 dt';'仿真时长 t_end';'热流模式';'计算类型';
    '重力开关';'重力加速度 g';'轨道预设';'截面类型';'分析类型';'材料选择'};

gui_vals = {
    '5.91 m';'0.02184 m';'0.000235 m';'10';'193.0 GPa';'7010 kg/m^3';'0.3';'0.02';
    '502 J/(kg.K)';'16.61 W/(m.K)';'1.613e-5 /K';'0.13';'173 K';
    '1372 W/m^2';'100 s';'0.1 s';'1000 s';'阶跃(constant)';'力热耦合计算';
    '关闭';'9.81 m/s^2';'手动设置';'闭口圆形(Closed)';'热致振动分析';'User'};

prev_vals = {
    '5.91 m';'0.02184 m';'0.0006 m';'10';'19.3 GPa';'7010 kg/m^3';'0.3';'0.001';
    '500 J/(kg.K)';'16 W/(m.K)';'1.692e-5 /K';'0.13';'290 K';
    '1350 W/m^2';'100 s';'0.25 s';'200 s';'constant';'力热耦合计算';
    '关闭';'9.81 m/s^2';'直接调用presets';'closed';'热颤振分析';'304SS'};

fprintf('\n===== Parameter Comparison =====\n\n');
fprintf('%-25s | %-25s | %-25s | %s\n', 'Parameter', 'GUI Default', 'Previous Script', 'Match?');
fprintf('%s\n', repmat('-',1,100));
n_diff = 0;
for i = 1:length(param_labels)
    gv = gui_vals{i}; pv = prev_vals{i};
    match = strcmp(gv, pv);
    if ~match; n_diff = n_diff + 1; end
    fprintf('%-25s | %-25s | %-25s | %s\n', param_labels{i}, gv, pv, iif_str(match,'MATCH','DIFFERENT'));
end
fprintf('\n%d parameters differ out of %d.\n', n_diff, length(param_labels));

%% 生成报告
docx_path = fullfile(out_dir, 'ThermalResponseAnalysisSystem_v20_GUI功能运行结果总结报告_基于GUI原始结果.docx');
md_path = fullfile(out_dir, 'GUI_Reproduction_Report.md');

fprintf('\n===== Generating Report =====\n');
try
    % 尝试 Word COM
    word = actxserver('Word.Application');
    word.Visible = false;
    doc = word.Documents.Add;
    sel = word.Selection;
    sel.Font.Name = 'Times New Roman';

    % 标题
    sel.Font.Size = 22; sel.Font.Bold = true;
    sel.ParagraphFormat.Alignment = 1;
    sel.TypeText('Thermal Response Analysis System v20');
    sel.TypeParagraph;
    sel.Font.Size = 18;
    sel.TypeText('GUI Function Verification Report');
    sel.TypeParagraph; sel.TypeParagraph;
    sel.Font.Size = 14; sel.Font.Bold = false;
    sel.ParagraphFormat.Alignment = 0;
    sel.TypeText(sprintf('Generated: %s', datestr(now, 'yyyy-mm-dd HH:MM')));
    sel.TypeParagraph;
    sel.TypeText('Based on Strict GUI UIAxes Export (exportgraphics, 600 DPI)');
    sel.TypeParagraph; sel.TypeParagraph;

    % 重要声明
    sel.Font.Size = 14; sel.Font.Bold = true;
    sel.TypeText('Key Declarations');
    sel.TypeParagraph; sel.TypeParagraph;
    sel.Font.Size = 11; sel.Font.Bold = false;
    decls = {
        '1. All images: directly exported from GUI UIAxes via exportgraphics(ax, ..., 600 DPI)';
        '2. All parameters: from GUI current control values or code defaults (not custom)';
        '3. All callbacks: triggered via feval(btn.ButtonPushedFcn, ...) using GUI state';
        '4. Parameter snapshots: recorded before each function execution';
        '5. Previous script used DIFFERENT hardcoded parameters — see comparison table below';
    };
    for d = 1:length(decls); sel.TypeText(decls{d}); sel.TypeParagraph; end
    sel.TypeParagraph;

    % 参数对比表
    sel.Font.Size = 14; sel.Font.Bold = true;
    sel.TypeText(sprintf('Parameter Comparison (%d differences found)', n_diff));
    sel.TypeParagraph; sel.TypeParagraph;

    nP = length(param_labels);
    tbl = doc.Tables.Add(sel.Range, nP+1, 4);
    tbl.Borders.Enable = true;
    tbl.Cell(1,1).Range.Text = 'Parameter'; tbl.Cell(1,1).Range.Font.Bold = true;
    tbl.Cell(1,2).Range.Text = 'GUI Default'; tbl.Cell(1,2).Range.Font.Bold = true;
    tbl.Cell(1,3).Range.Text = 'Previous Script'; tbl.Cell(1,3).Range.Font.Bold = true;
    tbl.Cell(1,4).Range.Text = 'Match?'; tbl.Cell(1,4).Range.Font.Bold = true;
    for i = 1:nP
        tbl.Cell(i+1,1).Range.Text = param_labels{i};
        tbl.Cell(i+1,2).Range.Text = gui_vals{i};
        tbl.Cell(i+1,3).Range.Text = prev_vals{i};
        match_str = iif_str(strcmp(gui_vals{i}, prev_vals{i}), 'YES', 'NO - DIFFERENT');
        tbl.Cell(i+1,4).Range.Text = match_str;
        if ~strcmp(gui_vals{i}, prev_vals{i})
            tbl.Cell(i+1,4).Range.Font.Color = 255; % red
        end
    end
    sel.TypeParagraph; sel.TypeParagraph;

    % 根因分析
    sel.Font.Size = 14; sel.Font.Bold = true;
    sel.TypeText('Root Cause Analysis');
    sel.TypeParagraph; sel.TypeParagraph;
    sel.Font.Size = 11; sel.Font.Bold = false;
    causes = {
        '1. Previous script used hardcoded fallback parameters from getAnalysisParamsSafe()';
        '   (thick=0.0006 vs GUI 0.000235, E=19.3e9 vs GUI 193e9, T0=290 vs GUI 173)';
        '2. Previous script called lower-level functions directly, bypassing GUI callbacks';
        '3. Previous script created new figures instead of exporting GUI UIAxes';
        '4. Different unit conventions (GPa vs Pa, mm vs m) may have been used';
        '5. Analysis type defaulted to 热颤振分析 in previous, vs 热致振动分析 in GUI';
        '6. The getAnalysisParamsSafe() fallback values should be updated to match GUI defaults';
    };
    for c = 1:length(causes); sel.TypeText(causes{c}); sel.TypeParagraph; end
    sel.TypeParagraph;

    % 各功能结果
    for i = 1:size(funcs,1)
        sel.Font.Size = 14; sel.Font.Bold = true;
        sel.TypeText(sprintf('%d. %s (%s)', i, funcs{i,2}, funcs{i,1}));
        sel.TypeParagraph; sel.TypeParagraph;

        r = results{i};
        sel.Font.Size = 10; sel.Font.Bold = false;
        sel.TypeText(sprintf('Status: %s | Images: %d | Has data: %s | Has snapshot: %s', ...
            r.status, r.n_images, iif_str(r.has_data,'Yes','No'), iif_str(r.has_snap,'Yes','No')));
        sel.TypeParagraph;

        % 插入图片
        if r.n_images > 0
            for j = 1:min(r.n_images, 3)
                img_path = fullfile(fig_dir, r.images(j).name);
                try
                    shp = sel.InlineShapes.AddPicture(img_path, false, true);
                    if shp.Width > 420; shp.Width = 420; end
                    sel.TypeParagraph;
                    sel.Font.Size = 8; sel.Font.Italic = true;
                    sel.TypeText(sprintf('Fig %d.%d: %s', i, j, r.images(j).name));
                    sel.Font.Italic = false;
                    sel.TypeParagraph; sel.TypeParagraph;
                catch
                end
            end
        else
            if i == 11
                sel.Font.Size = 10; sel.Font.Italic = true;
                sel.TypeText('Note: Hub-Beam callback has known bug (array size mismatch).');
                sel.TypeText(' This also occurs when clicking the button manually in GUI.');
                sel.Font.Italic = false;
            else
                sel.TypeText('(No images exported)');
            end
            sel.TypeParagraph;
        end
    end

    % 保存
    doc.SaveAs2(docx_path);
    doc.Close;
    word.Quit;
    fprintf('Word report saved: %s\n', docx_path);

catch ME
    fprintf(2, 'Word COM failed: %s\n', ME.message);
    fprintf('Falling back to Markdown...\n');

    % Markdown fallback
    fid = fopen(md_path, 'w', 'native', 'UTF-8');
    fprintf(fid, '# ThermalResponseAnalysisSystem v20 — GUI Strict Reproduction Report\n\n');
    fprintf(fid, '**Date**: %s  \n', datestr(now, 'yyyy-mm-dd HH:MM'));
    fprintf(fid, '**Method**: Direct GUI UIAxes export via exportgraphics(), 600 DPI  \n\n');

    fprintf(fid, '## Key Declarations\n\n');
    fprintf(fid, '1. All images exported directly from GUI UIAxes\n');
    fprintf(fid, '2. All parameters from GUI controls or code defaults\n');
    fprintf(fid, '3. All callbacks triggered via feval() on GUI buttons\n');
    fprintf(fid, '4. Parameter snapshots recorded for each function\n\n');

    fprintf(fid, '## Parameter Comparison\n\n');
    fprintf(fid, '| # | Parameter | GUI Default | Previous Script | Match? |\n');
    fprintf(fid, '|---|-----------|------------|----------------|--------|\n');
    for i = 1:length(param_labels)
        match = iif_str(strcmp(gui_vals{i}, prev_vals{i}), 'YES', '**NO**');
        fprintf(fid, '| %d | %s | %s | %s | %s |\n', i, param_labels{i}, gui_vals{i}, prev_vals{i}, match);
    end
    fprintf(fid, '\n**%d parameters differ out of %d.**\n\n', n_diff, length(param_labels));

    fprintf(fid, '## Root Cause Analysis\n\n');
    fprintf(fid, '1. Previous script used hardcoded fallback parameters\n');
    fprintf(fid, '2. Previous script called lower-level functions directly\n');
    fprintf(fid, '3. Previous script created new figures instead of exporting UIAxes\n');
    fprintf(fid, '4. Different unit conventions between scripts\n');
    fprintf(fid, '5. Analysis type differed (热颤振 vs 热致振动)\n\n');

    fprintf(fid, '## Function Results\n\n');
    for i = 1:size(funcs,1)
        r = results{i};
        fprintf(fid, '### %d. %s\n\n', i, funcs{i,2});
        fprintf(fid, 'Status: %s | Images: %d | Data: %s | Snapshot: %s\n\n', ...
            r.status, r.n_images, iif_str(r.has_data,'Yes','No'), iif_str(r.has_snap,'Yes','No'));
        if r.n_images > 0
            for j = 1:r.n_images
                fprintf(fid, '![%s](figures/%s)\n\n', r.images(j).name, r.images(j).name);
            end
        end
    end

    fclose(fid);
    fprintf('Markdown report saved: %s\n', md_path);
end

fprintf('\n===== Done =====\n');

function s = iif_str(c, t, f)
    if c; s = t; else; s = f; end
end
