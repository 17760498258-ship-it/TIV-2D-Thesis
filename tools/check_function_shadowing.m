%% check_function_shadowing.m — 检查 MATLAB path 中的同名函数遮蔽
%  列出所有在多个路径中出现的函数, 标记实际会被调用的版本
%  不修改任何文件

function check_function_shadowing(projectRoot)
if nargin < 1
    projectRoot = fileparts(fileparts(mfilename('fullpath')));
end

fprintf('══════════════════════════════════════\n');
fprintf('  MATLAB Path Shadowing Checker\n');
fprintf('══════════════════════════════════════\n\n');

% 还原 path 到仅包含项目路径 + MATLAB 默认
restoredefaultpath;
matlabroot_path = matlabroot;
addpath(genpath(matlabroot_path));
addpath(genpath(projectRoot));

% 扫描所有 .m 文件
fileList = dir(fullfile(projectRoot, '**', '*.m'));
funcToPaths = containers.Map();

for i = 1:length(fileList)
    fpath = fullfile(fileList(i).folder, fileList(i).name);
    [~, fname] = fileparts(fpath);
    if isKey(funcToPaths, fname)
        funcToPaths(fname) = [funcToPaths(fname), {fpath}];
    else
        funcToPaths(fname) = {fpath};
    end
end

% 检查每个函数
fprintf('=== Functions with Multiple Definitions ===\n\n');
nShadowed = 0;
keysList = keys(funcToPaths);
for i = 1:length(keysList)
    fname = keysList{i};
    paths = funcToPaths(fname);
    if length(paths) >= 2
        % 用 which 检查实际调用
        actualPath = which(fname);
        [~, actualFile] = fileparts(actualPath);

        fprintf('  [%s] defined in %d locations:\n', fname, length(paths));
        for j = 1:length(paths)
            marker = '  ';
            if contains(paths{j}, actualFile)
                marker = '▶ ';  % 实际被调用
            end
            fprintf('    %s%s\n', marker, strrep(paths{j}, [projectRoot filesep], ''));
        end
        fprintf('    → MATLAB calls: %s\n\n', strrep(actualPath, [projectRoot filesep], ''));
        nShadowed = nShadowed + 1;
    end
end

fprintf('  Total shadowed functions: %d\n', nShadowed);
fprintf('══════════════════════════════════════\n');

% 还原 path
restoredefaultpath;
addpath(genpath(matlabroot_path));
end
