%% export_results_2d.m — 二维结果导出模块
%  提取自: plate_export.m (v2.0)

function export_results_2d(result, outputDir)
% export_results_2d — 导出二维板 TIV 分析结果
%
% 输入:
%   result    — 求解结果结构体
%   outputDir — 输出目录
%
% 生成:
%   - displacement_timeseries.csv  (位移时程)
%   - temperature_timeseries.csv   (温度时程)
%   - summary.txt                  (分析摘要)
%   - results.mat                  (MAT 格式完整结果)

if nargin < 2, outputDir = 'results'; end
if ~exist(outputDir, 'dir'), mkdir(outputDir); end

%% ── 1. 位移时程 CSV ──────────────────────────────────────────────────
if isfield(result, 't') && isfield(result, 'w_center')
    T_csv = table(result.t(:), result.w_center(:), result.w_corner(:), ...
        result.w_mid(:), result.w_max(:), ...
        'VariableNames', {'Time_s', 'w_center_mm', 'w_corner_mm', 'w_mid_mm', 'w_max_mm'});
    writetable(T_csv, fullfile(outputDir, 'displacement_timeseries.csv'));
    fprintf('  [export_results_2d] displacement_timeseries.csv\n');
end

%% ── 2. 温度时程 CSV ──────────────────────────────────────────────────
if isfield(result, 'T_avg') && isfield(result, 'pp')
    obs = result.pp.obs;
    nSteps = size(result.T_avg, 2);
    time_col = result.t(:);
    T_center = result.T_avg(obs.center, :)';
    T_corner = result.T_avg(obs.corner, :)';
    T_csv = table(time_col, T_center, T_corner, ...
        'VariableNames', {'Time_s', 'T_center_K', 'T_corner_K'});
    writetable(T_csv, fullfile(outputDir, 'temperature_timeseries.csv'));
    fprintf('  [export_results_2d] temperature_timeseries.csv\n');
end

%% ── 3. 摘要 TXT ──────────────────────────────────────────────────────
if isfield(result, 'summary')
    fid = fopen(fullfile(outputDir, 'summary.txt'), 'w');
    fprintf(fid, '%s', result.summary);
    fclose(fid);
    fprintf('  [export_results_2d] summary.txt\n');
end

%% ── 4. MAT 结果 ──────────────────────────────────────────────────────
save(fullfile(outputDir, 'results.mat'), '-struct', 'result', '-v7.3');
fprintf('  [export_results_2d] results.mat (v7.3)\n');

fprintf('  [export_results_2d] 完成: 所有文件已保存到 %s\n', outputDir);
end
