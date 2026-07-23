function report=apply_v26_patch(targetRoot)
%APPLY_V26_PATCH Copy this package into an existing TIV project root.
% Existing same-name v26 files are backed up before replacement. Original
% v21-v25 files and the transient solver are not deleted or renamed.
if nargin<1||isempty(targetRoot),error('TIV:v26:Target','Provide the original TIV project root.');end
targetRoot=char(targetRoot);if ~isfolder(targetRoot),error('TIV:v26:Target','Target folder not found: %s',targetRoot);end
sourceRoot=fileparts(mfilename('fullpath'));
if strcmpi(string(sourceRoot),string(targetRoot)),report=struct('target',targetRoot,'copied',{{}},'backup','not required');return;end
stamp=char(datetime('now','Format','yyyyMMdd_HHmmss'));
backupRoot=fullfile(targetRoot,['backup_before_v26_' stamp]);mkdir(backupRoot);
items={'ThermalResponseAnalysisSystem_v26_reviewed.m','tiv_startup_v26.m','run_v26.m', ...
    'apply_v26_patch.m','README_v26.md','src_v26','tests_v26','docs'};
copied={};backed={};
for i=1:numel(items)
    src=fullfile(sourceRoot,items{i});if ~exist(src,'file')&&~isfolder(src),continue;end
    dst=fullfile(targetRoot,items{i});
    if exist(dst,'file')||isfolder(dst)
        copyfile(dst,fullfile(backupRoot,items{i}));backed{end+1}=items{i}; %#ok<AGROW>
    end
    [ok,msg]=copyfile(src,dst,'f');if ~ok,error('TIV:v26:Copy','Failed to copy %s: %s',items{i},msg);end
    copied{end+1}=items{i}; %#ok<AGROW>
end
report=struct('target',targetRoot,'copied',{copied},'backed_up',{backed},'backup',backupRoot);
fprintf('v26 patch copied to: %s\nBackup: %s\n',targetRoot,backupRoot);
fprintf('Next: cd(''%s''); tiv_startup_v26; run_v26(''tests''); run_v26(''gui'');\n',targetRoot);
end
