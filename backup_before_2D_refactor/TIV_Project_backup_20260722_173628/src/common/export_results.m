%% export_results.m — 通用数据导出模块 (公共)
%  一维/二维/三维 均可调用
%  导出 CSV 时间序列 + 汇总表 + 报告 TXT

function export_results(t, signals, labels, units, outputDir, filename)
% export_results — 导出时间序列 CSV + 汇总 TXT
%
% 输入:
%   t         — 时间向量 (nSteps×1)
%   signals   — 信号矩阵 (nSteps×nCols), 每列一个信号
%   labels    — 列名 cell array, 例如 {'time_s','w_center_mm','T_corner_K'}
%   units     — 单位 cell array (可选)
%   outputDir — 输出目录
%   filename  — 文件名前缀 (不含扩展名)

if nargin < 4, units = {}; end
if nargin < 5, outputDir = 'results'; end
if nargin < 6, filename = 'export'; end

if ~exist(outputDir, 'dir'), mkdir(outputDir); end

% 时间序列 CSV
T = array2table([t(:), signals], 'VariableNames', labels);
writetable(T, fullfile(outputDir, [filename '_timeseries.csv']));

% 汇总 TXT
fid = fopen(fullfile(outputDir, [filename '_summary.txt']), 'w', 'n', 'UTF-8');
fprintf(fid, '=== Export Summary ===\n');
fprintf(fid, 'Columns: %s\n', strjoin(labels, ', '));
fprintf(fid, 'Time steps: %d\n', length(t));
fprintf(fid, 'Time range: %.2f - %.2f s\n', t(1), t(end));
for i = 1:length(labels)
    fprintf(fid, '%-20s: mean=%.4f, max=%.4f, min=%.4f', ...
        labels{i}, mean(signals(:,i)), max(signals(:,i)), min(signals(:,i)));
    if i <= length(units) && ~isempty(units{i})
        fprintf(fid, ' [%s]', units{i});
    end
    fprintf(fid, '\n');
end
fclose(fid);

fprintf('  [export_results] %s_timeseries.csv + _summary.txt\n', filename);
end
