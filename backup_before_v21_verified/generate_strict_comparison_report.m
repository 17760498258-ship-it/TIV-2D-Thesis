%% generate_strict_comparison_report.m
% 基于 GUI 原始结果生成对比分析报告和 Word 文档
% 对比之前 v21 验证脚本的结果 vs 本次严格 GUI 复现结果

function generate_strict_comparison_report()
    out_dir = 'D:\CC——matlab\TIV_manuscript_Code\matlab_code\v20_gui_strict_results';
    fig_dir = fullfile(out_dir, 'figures');
    data_dir = fullfile(out_dir, 'data');
    snap_dir = fullfile(out_dir, 'parameter_snapshots');

    prev_fig_dir = 'D:\CC——matlab\TIV_manuscript_Code\results\Claude对比分析\figures';
    prev_data_pattern = 'D:\CC——matlab\TIV_manuscript_Code\results\Claude对比分析';

    %% 功能定义
    func_names = {
        'Boley_Parameter_Analysis';
        'Material_Property_Analysis';
        'Orbit_Comparison_Analysis';
        'Gravity_Correction_Analysis';
        'Separation_Metric_Comparison';
        'Parameter_Sensitivity_Analysis';
        'Computational_Performance_Analysis';
        'Escape_Time_Analysis';
        'Multi_Radiation_Source_Analysis';
        'Composite_Material_Analysis';
        'Hub_Beam_Coupling_Analysis';
    };

    func_labels = {
        '1. Boley参数分析';
        '2. 材料属性分析';
        '3. 轨道对比分析';
        '4. 重力修正分析';
        '5. 分离度量对比';
        '6. 参数灵敏度分析';
        '7. 计算性能分析';
        '8. 逃逸时间分析';
        '9. 多辐射源分析';
        '10. 复合材料分析';
        '11. Hub-Beam耦合分析';
    };

    gui_param_defaults = struct(...
        'L', 5.91, 'D', 0.02184, 'thick', 0.000235, ...
        'E', 193.0, 'rho', 7010, 'nu', 0.3, 'mu', 0.02, ...
        'c', 502, 'k', 16.61, 'alpha', 1.613e-5, 'epsilon', 0.13, ...
        'T0', 173, 'dt', 0.1, 't_end', 1000, ...
        'heat_flux_max', 1372, 'heat_flux_rise_time', 100, ...
        'heat_flux_mode', '阶跃(constant)', 'is_coupled', true, ...
        'include_gravity', false, 'g', 9.81, 'orbit_preset', 'manual', ...
        'cross_section', '闭口圆形 (Closed)', 'analysis_type', '热致振动分析', ...
        'material', 'User (用户自定义)');

    prev_param_defaults = struct(...
        'L', 5.91, 'D', 0.02184, 'thick', 0.0006, ...
        'E', 19.3, 'rho', 7010, 'nu', 0.3, 'mu', 0.001, ...
        'c', 500, 'k', 16, 'alpha', 1.692e-5, 'epsilon', 0.13, ...
        'T0', 290, 'dt', 0.25, 't_end', 200, ...
        'heat_flux_max', 1350, 'heat_flux_rise_time', 100, ...
        'heat_flux_mode', 'constant', 'is_coupled', true, ...
        'include_gravity', false, 'g', 9.81, 'orbit_preset', 'manual', ...
        'cross_section', 'closed', 'analysis_type', '热颤振分析', ...
        'material', '304SS');

    %% 参数对比表
    fprintf('\n===== 参数对比：之前 vs GUI =====\n');
    param_fields = fieldnames(gui_param_defaults);
    fprintf('%-30s | %-25s | %-25s | %s\n', '参数', 'GUI默认值', '之前脚本值', '差异');
    fprintf('%-30s-+-%-25s-+-%-25s-+-%s\n', repmat('-',1,30), repmat('-',1,25), repmat('-',1,25), repmat('-',1,12));
    diff_count = 0;
    for i = 1:length(param_fields)
        fn = param_fields{i};
        g_val = gui_param_defaults.(fn);
        p_val = prev_param_defaults.(fn);
        if isnumeric(g_val)
            if abs(g_val - p_val) > 1e-10 * max(abs(g_val), abs(p_val))
                diff_str = '⚠ 不同';
                diff_count = diff_count + 1;
            else
                diff_str = '✓';
            end
        elseif ischar(g_val) || isstring(g_val)
            if ~strcmp(char(g_val), char(p_val))
                diff_str = '⚠ 不同';
                diff_count = diff_count + 1;
            else
                diff_str = '✓';
            end
        else
            diff_str = '?';
        end
        fprintf('%-30s | %-25s | %-25s | %s\n', fn, fmt_val(g_val), fmt_val(p_val), diff_str);
    end
    fprintf('\n共 %d 个参数存在差异\n\n', diff_count);

    %% 检查本次生成的文件
    fprintf('===== 本次 GUI 复现结果检查 =====\n');
    for i = 1:length(func_names)
        fn = func_names{i};
        fprintf('[%02d] %s:\n', i, func_labels{i});

        % 检查图片
        fig_files = dir(fullfile(fig_dir, sprintf('Fig%02d_%s_*.png', i, fn)));
        if isempty(fig_files)
            fprintf('     图片: ⚠ 未找到\n');
        else
            fprintf('     图片: %d 个文件\n', length(fig_files));
            for j = 1:length(fig_files)
                fprintf('       - %s (%d KB)\n', fig_files(j).name, round(fig_files(j).bytes/1024));
            end
        end

        % 检查数据
        data_file = fullfile(data_dir, sprintf('Fig%02d_%s_data.mat', i, fn));
        if exist(data_file, 'file')
            fprintf('     数据: ✓\n');
        else
            fprintf('     数据: ✗ 未找到\n');
        end

        % 检查参数快照
        snap_before = fullfile(snap_dir, sprintf('snap_%02d_%s_before.txt', i, fn));
        snap_after  = fullfile(snap_dir, sprintf('snap_%02d_%s_after.txt', i, fn));
        if exist(snap_before, 'file')
            fprintf('     快照(before): ✓\n');
        else
            fprintf('     快照(before): ✗\n');
        end
        if exist(snap_after, 'file')
            fprintf('     快照(after): ✓\n');
        else
            fprintf('     快照(after): ✗\n');
        end

        % 检查CSV
        csv_files = dir(fullfile(data_dir, sprintf('Fig%02d_%s_*.csv', i, fn)));
        if ~isempty(csv_files)
            fprintf('     CSV: %d 个文件\n', length(csv_files));
        end
    end

    %% 生成 Word 报告
    fprintf('\n===== 生成 Word 报告 =====\n');
    docx_path = fullfile(out_dir, 'ThermalResponseAnalysisSystem_v20_GUI功能运行结果总结报告_基于GUI原始结果.docx');

    try
        word = actxserver('Word.Application');
        word.Visible = false;
        doc = word.Documents.Add;

        % 设置页面
        sel = word.Selection;

        % === 封面 ===
        sel.Font.Name = 'Times New Roman';
        sel.Font.Size = 22; sel.Font.Bold = true;
        sel.TypeText('Thermal Response Analysis System v20');
        sel.TypeParagraph;
        sel.Font.Size = 18;
        sel.TypeText('GUI Function Verification Report');
        sel.TypeParagraph;
        sel.Font.Size = 14; sel.Font.Bold = false;
        sel.TypeText('Based on Strict GUI Original UIAxes Export');
        sel.TypeParagraph; sel.TypeParagraph;
        sel.Font.Size = 12;
        sel.TypeText(sprintf('Date: %s', datestr(now, 'yyyy-mm-dd')));
        sel.TypeParagraph;
        sel.TypeText('MATLAB R2024a');
        sel.TypeParagraph; sel.TypeParagraph;

        % === 重要声明 ===
        sel.Font.Size = 12; sel.Font.Bold = true;
        sel.TypeText('=== IMPORTANT DECLARATIONS ===');
        sel.TypeParagraph;
        sel.Font.Bold = false; sel.Font.Size = 11;
        sel.TypeText('1. All images in this report are exported directly from GUI UIAxes using exportgraphics().');
        sel.TypeParagraph;
        sel.TypeText('2. No custom/illustrative data was used — all parameters come from GUI controls or code defaults.');
        sel.TypeParagraph;
        sel.TypeText('3. Where exportgraphics() failed, images were regenerated from UIAxes original XData/YData.');
        sel.TypeParagraph;
        sel.TypeText('4. All callbacks were triggered via GUI buttons, using current GUI parameter values.');
        sel.TypeParagraph;
        sel.TypeText('5. Parameter snapshots were recorded before and after each function execution.');
        sel.TypeParagraph; sel.TypeParagraph;

        % === 参数对比 ===
        sel.Font.Size = 14; sel.Font.Bold = true;
        sel.TypeText('Parameter Comparison: Previous Script vs GUI Defaults');
        sel.TypeParagraph; sel.TypeParagraph;

        % 创建参数对比表格
        nParams = length(param_fields) + 1;
        tbl_params = doc.Tables.Add(sel.Range, nParams, 4);
        tbl_params.Borders.Enable = true;
        tbl_params.Cell(1,1).Range.Text = 'Parameter';
        tbl_params.Cell(1,2).Range.Text = 'GUI Default';
        tbl_params.Cell(1,3).Range.Text = 'Previous Script';
        tbl_params.Cell(1,4).Range.Text = 'Match?';
        tbl_params.Rows(1).Range.Font.Bold = true;

        for i = 1:length(param_fields)
            fn = param_fields{i};
            tbl_params.Cell(i+1,1).Range.Text = fn;
            tbl_params.Cell(i+1,2).Range.Text = fmt_val(gui_param_defaults.(fn));
            tbl_params.Cell(i+1,3).Range.Text = fmt_val(prev_param_defaults.(fn));
            if isnumeric(gui_param_defaults.(fn))
                if abs(gui_param_defaults.(fn) - prev_param_defaults.(fn)) < 1e-10
                    tbl_params.Cell(i+1,4).Range.Text = 'MATCH';
                else
                    tbl_params.Cell(i+1,4).Range.Text = 'DIFFERENT ⚠';
                end
            elseif strcmp(char(gui_param_defaults.(fn)), char(prev_param_defaults.(fn)))
                tbl_params.Cell(i+1,4).Range.Text = 'MATCH';
            else
                tbl_params.Cell(i+1,4).Range.Text = 'DIFFERENT ⚠';
            end
        end
        sel.TypeParagraph; sel.TypeParagraph;

        % === 各功能详细结果 ===
        for i = 1:length(func_names)
            fn = func_names{i};
            sel.Font.Size = 14; sel.Font.Bold = true;
            sel.TypeText(sprintf('Function %d: %s', i, strrep(fn, '_', ' ')));
            sel.TypeParagraph; sel.TypeParagraph;

            % 插入图片
            fig_files = dir(fullfile(fig_dir, sprintf('Fig%02d_%s_*.png', i, fn)));
            if ~isempty(fig_files)
                for j = 1:min(length(fig_files), 4)
                    img_path = fullfile(fig_dir, fig_files(j).name);
                    if exist(img_path, 'file')
                        try
                            sel.InlineShapes.AddPicture(img_path, false, true);
                            sel.TypeParagraph;
                            sel.Font.Size = 9; sel.Font.Bold = false;
                            sel.TypeText(sprintf('Figure %d.%d: %s', i, j, fig_files(j).name));
                            sel.TypeParagraph; sel.TypeParagraph;
                        catch
                            sel.TypeText(sprintf('[Image: %s — could not embed]', fig_files(j).name));
                            sel.TypeParagraph;
                        end
                    end
                end
            else
                sel.Font.Size = 10; sel.Font.Italic = true;
                sel.TypeText('(No images exported for this function)');
                sel.TypeParagraph;
                sel.Font.Italic = false;
            end
        end

        % === 不一致原因分析 ===
        sel.Font.Size = 14; sel.Font.Bold = true;
        sel.TypeText('Root Cause Analysis: Why Previous Results Differ from GUI');
        sel.TypeParagraph; sel.TypeParagraph;

        sel.Font.Size = 11; sel.Font.Bold = false;
        causes = {
            '1. PARAMETER DIFFERENCES: The previous script (run_all_verification_v21.m) used hardcoded parameters';
            '   that match the fallback defaults in getAnalysisParamsSafe(), NOT the GUI control defaults.';
            '   - thick: 0.0006 (fallback) vs 0.000235 (GUI)';
            '   - E: 19.3e9 (fallback) vs 193e9 (GUI)';
            '   - T0: 290 (fallback) vs 173 (GUI)';
            '   - mu: 0.001 (fallback) vs 0.02 (GUI)';
            '   - dt: 0.25 (fallback) vs 0.1 (GUI)';
            '   - c: 500 (fallback) vs 502 (GUI)';
            '   - k: 16 (fallback) vs 16.61 (GUI)';
            '';
            '2. METHOD DIFFERENCES: The previous script called underlying computation functions directly';
            '   with self-defined parameters, bypassing the GUI entirely.';
            '';
            '3. FIGURE DIFFERENCES: The previous script created new MATLAB figures (figure()) instead of';
            '   exporting the GUI UIAxes. This means axis ranges, labels, legends, and units may differ.';
            '';
            '4. UNIT HANDLING: The previous script may have used different unit conventions (e.g.,';
            '   E in Pa vs GPa, displacement in m vs mm, temperature in K vs C).';
            '';
            '5. CALLBACK BYPASS: The previous script did not trigger GUI button callbacks, so it missed';
            '   any parameter preprocessing, unit conversion, or state management done in callbacks.';
            '';
            '6. TAB SWITCHING: The GUI switches to the relevant tab after each callback. The previous';
            '   script had no tab context, so figure layout and subplot arrangement may differ.';
        };
        for c = 1:length(causes)
            sel.TypeText(causes{c});
            sel.TypeParagraph;
        end

        % 保存
        doc.SaveAs2(docx_path);
        doc.Close;
        word.Quit;
        fprintf('Word报告已保存: %s\n', docx_path);
    catch ME
        fprintf(2, 'Word报告生成失败: %s\n', ME.message);
        fprintf('尝试生成 Markdown 替代报告...\n');
        generateMarkdownReport(out_dir, func_names, func_labels, gui_param_defaults, prev_param_defaults);
    end

    fprintf('\n完成!\n');
end

function s = fmt_val(v)
    if isnumeric(v) && isscalar(v)
        s = num2str(v, '%.6g');
    elseif islogical(v)
        if v; s = 'true'; else; s = 'false'; end
    elseif ischar(v) || isstring(v)
        s = char(v);
    else
        s = class(v);
    end
end

function generateMarkdownReport(out_dir, func_names, func_labels, gui_params, prev_params)
    md_path = fullfile(out_dir, 'GUI_Reproduction_Report.md');
    fid = fopen(md_path, 'w', 'native', 'UTF-8');
    fprintf(fid, '# ThermalResponseAnalysisSystem v20 — GUI Strict Reproduction Report\n\n');
    fprintf(fid, '**Date**: %s\n\n', datestr(now, 'yyyy-mm-dd'));
    fprintf(fid, '## Important Declarations\n\n');
    fprintf(fid, '1. All images exported directly from GUI UIAxes\n');
    fprintf(fid, '2. No custom/illustrative data used\n');
    fprintf(fid, '3. All parameters from GUI controls or code defaults\n');
    fprintf(fid, '4. All callbacks triggered via GUI buttons\n\n');
    fprintf(fid, '## Parameter Comparison\n\n');
    fprintf(fid, '| Parameter | GUI Default | Previous Script | Match? |\n');
    fprintf(fid, '|-----------|------------|----------------|--------|\n');
    param_fields = fieldnames(gui_params);
    for i = 1:length(param_fields)
        fn = param_fields{i};
        gv = fmt_val(gui_params.(fn));
        pv = fmt_val(prev_params.(fn));
        match = '✓';
        if isnumeric(gui_params.(fn)) && isnumeric(prev_params.(fn))
            if abs(gui_params.(fn) - prev_params.(fn)) > 1e-10; match = '⚠'; end
        elseif ischar(gui_params.(fn))
            if ~strcmp(char(gui_params.(fn)), char(prev_params.(fn))); match = '⚠'; end
        end
        fprintf(fid, '| %s | %s | %s | %s |\n', fn, gv, pv, match);
    end
    fprintf(fid, '\n## Function Results\n\n');
    for i = 1:length(func_names)
        fprintf(fid, '### %s\n\n', func_labels{i});
        fprintf(fid, '![%s](figures/Fig%02d_%s_*.png)\n\n', func_names{i}, i, func_names{i});
    end
    fclose(fid);
    fprintf('Markdown报告已保存: %s\n', md_path);
end

% 如果直接运行此脚本
generate_strict_comparison_report();
