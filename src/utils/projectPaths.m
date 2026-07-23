function projectPaths()
% projectPaths — 统一项目路径管理
%  确保 MATLAB 优先搜索新整理的 src/ 目录

projectRoot = fileparts(fileparts(fileparts(mfilename('fullpath'))));
if isempty(projectRoot)
    projectRoot = pwd;
end

% 1. 二维后端核心 (最高优先级)
addpath(fullfile(projectRoot, 'src', 'model_2D'));

% 2. 公共模块
addpath(fullfile(projectRoot, 'src', 'common'));

% 3. 绘图模块
addpath(fullfile(projectRoot, 'src', 'plotting'));

% 4. 工具
addpath(fullfile(projectRoot, 'src', 'utils'));

% 5. GUI 前端
addpath(fullfile(projectRoot, 'apps'));

% 6. 兼容旧路径 (低优先级, 防止破坏未迁移的引用)
addpath(fullfile(projectRoot, 'matlab_code'));
addpath(genpath(fullfile(projectRoot, 'matlab_code', 'plate')));
addpath(fullfile(projectRoot, '2D_plate_improvement_results'));

% 7. 测试 + 示例
addpath(fullfile(projectRoot, 'tests'));
addpath(fullfile(projectRoot, 'examples'));

fprintf('[projectPaths] Root: %s\n', projectRoot);
fprintf('  src/model_2D: %d files\n', length(dir(fullfile(projectRoot,'src','model_2D','*.m'))));
fprintf('  src/common:   %d files\n', length(dir(fullfile(projectRoot,'src','common','*.m'))));
end
