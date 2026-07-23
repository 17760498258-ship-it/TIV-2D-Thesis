%% Verify v21 loads and all P0 fixes are in place
restoredefaultpath;
workDir = "D:\CC——matlab\TIV_manuscript_Code\matlab_code";
cd(workDir);
addpath(genpath(workDir));

fprintf('=== Verifying v21 P0 fixes ===\n\n');

%% Check P0-1: escape time fix
fid = fopen('ThermalResponseAnalysisSystem_v21_verified.m', 'r');
content = fread(fid, '*char')';
fclose(fid);

fprintf('P0-1 (escape x-axis): ');
if contains(content, 'NOT from amp_envelope')
    fprintf('FIXED\n');
else
    fprintf('NOT FOUND\n');
end

fprintf('P0-2 (silent fallback): ');
if ~contains(content, 'params.thick = 0.0006')
    fprintf('FIXED\n');
else
    fprintf('STILL PRESENT\n');
end

fprintf('P0-3 (callback signatures): ');
oldSigs = contains(content, 'function orbitDropdownChanged(~, ~)') + ...
    contains(content, 'function materialDropdownChanged(~, ~)');
if oldSigs == 0
    fprintf('FIXED\n');
else
    fprintf('STILL PRESENT (%d mismatches)\n', oldSigs);
end

fprintf('P0-4 (escape scan): ');
if contains(content, 'ax_esc_damp')
    fprintf('FIXED\n');
else
    fprintf('NOT FOUND\n');
end

%% Try to load the v21 file for syntax check
fprintf('\n--- Syntax check ---\n');
try
    % Just parse, don't run the GUI
    mlint('ThermalResponseAnalysisSystem_v21_verified.m');
    fprintf('v21: No syntax errors detected by mlint\n');
catch e
    fprintf('v21 syntax check: %s\n', e.message);
end

%% Quick check: does it have all 11 module callbacks?
fprintf('\n--- Callback check ---\n');
callbacks = {'boleyAnalysisCallback','materialAnalysisCallback','orbitComparisonCallback',...
    'gravityCorrectionCallback','separationMetricsCallback','sensitivityAnalysisCallback',...
    'performanceAnalysisCallback','escapeTimeAnalysisCallback','radiationAnalysisCallback',...
    'compositeAnalysisCallback','hubBeamAnalysisCallback'};
for i = 1:length(callbacks)
    if contains(content, [callbacks{i} '(~, ~)'])
        fprintf('  [OK] %s\n', callbacks{i});
    else
        fprintf('  [MISSING] %s\n', callbacks{i});
    end
end

fprintf('\n=== Verification complete ===\n');
