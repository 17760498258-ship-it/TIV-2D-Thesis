function run_TIV_v21_verified()
% run_TIV_v21_verified — Unified entry point for v21 verified system
% Clears cache, sets project path, checks required functions, launches GUI.

fprintf('========================================\n');
fprintf('  TIV Analysis System v21 verified\n');
fprintf('  Launching: %s\n', datestr(now));
fprintf('========================================\n\n');

%% 1. Clean environment
restoredefaultpath;
rehash toolboxcache;

%% 2. Set project path (exclude backup/legacy directories)
projectDir = 'D:\CC——matlab\TIV_manuscript_Code\matlab_code';
cd(projectDir);

% Add main code directory and plate subdirectory
addpath(projectDir);
addpath(fullfile(projectDir, 'plate'));

% Explicitly EXCLUDE backup and legacy directories from path
% (do NOT use genpath which would pick up backup .m.bak files)
fprintf('Project path set: %s\n', projectDir);
fprintf('(backup and legacy directories excluded from path)\n\n');

%% 3. Check required functions
requiredFuncs = {
    'ThermalResponseAnalysisSystem_v21_verified'
    'performThermalAnalysis_Enhanced'
    'solve_structural_modes'
    'evaluate_boley'
    'build_rayleigh_damping'
    'compute_separation_metrics'
    'material_database'
    'orbit_presets'
    };

fprintf('--- Required Function Check ---\n');
allFound = true;
for i = 1:length(requiredFuncs)
    w = which(requiredFuncs{i});
    if isempty(w)
        fprintf('  MISSING: %s\n', requiredFuncs{i});
        allFound = false;
    else
        fprintf('  OK: %s\n', w);
    end
end

if ~allFound
    error('run_TIV_v21_verified: missing required functions. Check project path.');
end

%% 4. Display version info
fprintf('\n--- Environment ---\n');
fprintf('  MATLAB: %s\n', version);
fprintf('  OS: %s\n', computer);
ver_info = ver;
fprintf('  Signal Processing Toolbox: %s\n', ...
    iif_has_toolbox(ver_info, 'Signal Processing Toolbox'));
fprintf('\n');

%% 5. Launch GUI
fprintf('--- Launching GUI ---\n');
try
    ThermalResponseAnalysisSystem_v21_verified();
    fprintf('GUI launched successfully.\n');
catch ME
    fprintf('GUI launch FAILED: %s\n', ME.message);
    fprintf('Stack:\n');
    for k = 1:min(5, length(ME.stack))
        fprintf('  %s:%d\n', ME.stack(k).name, ME.stack(k).line);
    end
    rethrow(ME);
end
end

function s = iif_has_toolbox(ver_info, name)
    for i = 1:length(ver_info)
        if contains(ver_info(i).Name, name)
            s = ver_info(i).Version;
            return;
        end
    end
    s = 'NOT FOUND';
end
