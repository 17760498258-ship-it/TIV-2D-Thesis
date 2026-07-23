%% analyze_2D_code_structure.m — 自动检查项目结构
%  扫描所有.m文件, 查找重复/路径冲突/2D相关文件
%  不修改任何文件

function analyze_2D_code_structure(projectRoot)
if nargin < 1
    projectRoot = fileparts(fileparts(mfilename('fullpath')));
end

fprintf('══════════════════════════════════════\n');
fprintf('  2D Code Structure Analyzer\n');
fprintf('  Root: %s\n', projectRoot);
fprintf('══════════════════════════════════════\n\n');

%% 1. 扫描所有 .m 文件
fprintf('=== Scanning .m files ===\n');
fileList = dir(fullfile(projectRoot, '**', '*.m'));
nFiles = length(fileList);
fprintf('  Total .m files: %d\n\n', nFiles);

%% 2. 提取函数名
fprintf('=== Extracting function declarations ===\n');
funcMap = containers.Map();  % funcName → {fullpaths}
dupFuncs = {};
dupFilesList = {};

for i = 1:nFiles
    fpath = fullfile(fileList(i).folder, fileList(i).name);
    try
        fid = fopen(fpath, 'r');
        firstLine = fgetl(fid);
        fclose(fid);
        % 匹配 "function [out] = name" 或 "function name"
        tokens = regexp(firstLine, 'function\s+(?:\[?.+\]?\s*=\s*)?(\w+)', 'tokens');
        if ~isempty(tokens)
            fname = tokens{1}{1};
            if isKey(funcMap, fname)
                funcMap(fname) = [funcMap(fname), {fpath}];
                dupFuncs{end+1} = struct('name',fname,'files',funcMap(fname));
            else
                funcMap(fname) = {fpath};
            end
        end
    catch
    end
end

% 查找重复文件名
nameMap = containers.Map();
for i = 1:nFiles
    nm = fileList(i).name;
    if isKey(nameMap, nm)
        nameMap(nm) = nameMap(nm) + 1;
        if nameMap(nm) == 2, dupFilesList{end+1} = nm; end
    else
        nameMap(nm) = 1;
    end
end

fprintf('  Unique function names: %d\n', funcMap.Count);
fprintf('  Duplicate function names: %d\n', length(dupFuncs));
fprintf('  Duplicate file names: %d\n\n', length(dupFilesList));

%% 3. 报告重复函数
if ~isempty(dupFuncs)
    fprintf('=== Duplicate Functions (top 20) ===\n');
    count = 0;
    for i = 1:min(20, length(dupFuncs))
        d = dupFuncs{i};
        if isstruct(d) && isfield(d,'files')
            nd = numel(d.files);
        else
            nd = 1;
        end
        if nd >= 2
            count = count + 1;
            fprintf('  [%s] in %d files:\n', d.name, nd);
            for j = 1:min(3, nd)
                fprintf('    %s\n', strrep(d.files{j}, [projectRoot filesep], ''));
            end
            if nd > 3, fprintf('    ... and %d more\n', nd-3); end
        end
    end
    fprintf('  (showing top 20 of %d total)\n', length(dupFuncs));
end

%% 4. 查找2D关键词
fprintf('\n=== 2D-related Files ===\n');
keywords2D = {'plate','shell','2D','twoD','panel','meshgrid','TIV_2D','w_corner','w_center',...
    'temperatureField','displacementField','heatFlux2D','performThermalAnalysis2D','plate_solver'};
for i = 1:nFiles
    fpath = fullfile(fileList(i).folder, fileList(i).name);
    [~,fname] = fileparts(fpath);
    for k = 1:length(keywords2D)
        if contains(fname, keywords2D{k}, 'IgnoreCase', true)
            fprintf('  %s\n', strrep(fpath, [projectRoot filesep], ''));
            break;
        end
    end
end

%% 5. GUI 依赖分析
fprintf('\n=== GUI Dependency (TIV_2D_GUI.m) ===\n');
guiFile = fullfile(projectRoot, 'apps', 'TIV_2D_GUI.m');
if exist(guiFile, 'file')
    txt = fileread(guiFile);
    calledFuncs = regexp(txt, '([a-zA-Z_][\w]*)\(', 'tokens');
    calledFuncs = unique([calledFuncs{:}]);
    % 过滤MATLAB内置函数
    builtins = {'plot','surf','area','bar','text','xlabel','ylabel','title','legend',...
        'hold','grid','set','get','findall','findobj','uifigure','uiaxes','uitab','uigridlayout',...
        'uilabel','uieditfield','uidropdown','uicheckbox','uibutton','uipanel','uitabgroup',...
        'uitable','uitextarea','addpath','fullfile','genpath','fileparts','mfilename',...
        'sprintf','fprintf','num2str','strcmp','contains','round','max','min','abs','mean',...
        'length','size','zeros','ones','linspace','meshgrid','reshape','isfield','isempty',...
        'struct','cell','drawnow','tic','toc','pause','try','catch','if','for','while','switch',...
        'error','warning','disp','cla','hold','grid','exportgraphics','close','saveas','mkdir',...
        'exist','cd','pwd','which','eval','disp','newplot','ancestor','delete','arrayfun',...
        'isnan','isinf','fieldnames','rmfield','setdiff','intersect','unique','sort','find',...
        'yline','xline','view','colormap','colorbar','sgtitle','nextpow2','logspace','semilogx',...
        'iif2','addSec','addRow','makeBtn','newTab2'};
    customFuncs = setdiff(calledFuncs, builtins);
    fprintf('  Custom functions called by GUI:\n');
    for i = 1:length(customFuncs)
        fprintf('    %s\n', customFuncs{i});
    end
end

%% 6. 输出报告
fprintf('\n══════════════════════════════════════\n');
fprintf('  Analysis complete.\n');
fprintf('══════════════════════════════════════\n');
end
