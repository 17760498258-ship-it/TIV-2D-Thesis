function outputFile = patch_separation_module_v22(sourceFile)
%PATCH_SEPARATION_MODULE_V22 Create a full main-program copy with the v22
%separation callback and corrected GUI labels.
%
% Usage:
%   outputFile = patch_separation_module_v22( ...
%       'ThermalResponseAnalysisSystem_v21_verified.m');
%
% Place this patcher and separationMetricsCallback_v22.m in the same folder
% as the source program. The source file is never overwritten.

    if nargin < 1 || isempty(sourceFile)
        sourceFile = 'ThermalResponseAnalysisSystem_v21_verified.m';
    end
    if ~isfile(sourceFile)
        error('TIV:Patch:SourceMissing', ...
            'Source file not found: %s', sourceFile);
    end

    patchFolder = fileparts(mfilename('fullpath'));
    callbackFile = fullfile(patchFolder,'separationMetricsCallback_v22.m');
    if ~isfile(callbackFile)
        error('TIV:Patch:CallbackMissing', ...
            'Missing callback replacement file: %s',callbackFile);
    end

    src = fileread(sourceFile);
    callbackText = fileread(callbackFile);

    startMarker = '%% ===== 分离度量对比分析回调';
    endMarker = '%% ===== 参数灵敏度分析回调';

    i1all = strfind(src,startMarker);
    if isempty(i1all)
        error('TIV:Patch:StartMarkerMissing', ...
            'Could not locate the separation callback start marker.');
    end
    i1 = i1all(1);

    i2all = strfind(src,endMarker);
    i2all = i2all(i2all > i1);
    if isempty(i2all)
        error('TIV:Patch:EndMarkerMissing', ...
            'Could not locate the sensitivity callback marker after the separation callback.');
    end
    i2 = i2all(1);

    % Replace the whole callback block.
    src = [src(1:i1-1), callbackText, newline, newline, src(i2:end)];

    % Correct labels and table columns.
    src = strrep(src,'''(c) Energy Partition''', ...
        '''(c) Displacement Mean-Square Partition''');
    src = strrep(src,'''Energy %''', ...
        '''Component Mean-Square Share (%)''');
    src = strrep(src, ...
        '''ColumnName'', {''热流模型'', ''RMS_st(mm)'', ''RMS_dyn(mm)'', ''η'', ''DAF_ext'', ''DAF_theory'', ''E_dyn%'', ''TIV评估''}', ...
        '''ColumnName'', {''热流模型'', ''RMS_qs(mm)'', ''RMS_dyn(mm)'', ''η_trans'', ''DAF_FEM'', ''DAF_theory'', ''Dyn_trans%'', ''Dyn_steady%'', ''状态''}');
    src = strrep(src, ...
        '''ColumnWidth'', {90, 85, 90, 65, 75, 75, 65, 130}', ...
        '''ColumnWidth'', {90, 80, 80, 70, 75, 75, 80, 80, 120}');
    src = strrep(src,'''静态能量''','''准静态位移均方占比''');
    src = strrep(src,'''动态能量''','''动态位移均方占比''');

    % Rename the entry function and output file consistently.
    oldFunction = 'ThermalResponseAnalysisSystem_v21_verified';
    newFunction = 'ThermalResponseAnalysisSystem_v22_separation_fixed';
    src = regexprep(src, ...
        ['function\s+',oldFunction,'\s*\(\s*\)'], ...
        ['function ',newFunction,'()'], 'once');
    src = strrep(src,'一维杆件结构热致响应分析系统 v21 verified', ...
        '一维杆件结构热致响应分析系统 v22 separation fixed');

    [folder,~,~] = fileparts(sourceFile);
    if isempty(folder)
        folder = pwd;
    end
    outputFile = fullfile(folder,[newFunction,'.m']);

    if isfile(outputFile)
        stamp = datestr(now,'yyyymmdd_HHMMSS');
        copyfile(outputFile,[outputFile,'.backup_',stamp]);
    end

    fid = fopen(outputFile,'w','n','UTF-8');
    if fid < 0
        error('TIV:Patch:WriteFailed','Could not write %s.',outputFile);
    end
    cleaner = onCleanup(@() fclose(fid));
    fwrite(fid,src,'char');

    fprintf('Created patched main program:\n%s\n',outputFile);
    fprintf('Original source was not modified.\n');
end
