%% Environment check script for ThermalResponseAnalysisSystem_v20 validation
restoredefaultpath;
rehash toolboxcache;

workDir = "D:\CC——matlab\TIV_manuscript_Code\matlab_code";
cd(workDir);
addpath(genpath(workDir));

diary(fullfile(workDir, "validation_results_v20", "00_environment", "matlab_validation_log.txt"));
fprintf('=== MATLAB Environment Check ===\n');
fprintf('Date: %s\n', datestr(now));
fprintf('Working Directory: %s\n', workDir);

fprintf('\n--- Version Info ---\n');
ver_info = ver;
fprintf('MATLAB Version: %s\n', version);
fprintf('OS: %s\n', computer);

fprintf('\n--- Installed Toolboxes ---\n');
for i = 1:length(ver_info)
    fprintf('  %s v%s\n', ver_info(i).Name, ver_info(i).Version);
end

fprintf('\n--- Main Program Location ---\n');
which('ThermalResponseAnalysisSystem_v20', '-all')

fprintf('\n--- Dependency Check ---\n');
try
    [fList, pList] = matlab.codetools.requiredFilesAndProducts( ...
        fullfile(workDir, "ThermalResponseAnalysisSystem_v20.m"));
    fprintf('\nRequired Files (%d):\n', length(fList));
    for i = 1:length(fList)
        fprintf('  %s\n', fList{i});
    end
    fprintf('\nRequired Products (%d):\n', length(pList));
    for i = 1:length(pList)
        fprintf('  %s v%s\n', pList(i).Name, pList(i).Version);
    end
catch e
    fprintf('Dependency check error: %s\n', e.message);
end

fprintf('\n--- Key Function Locations ---\n');
funcs = {'compute_effective_boley_analytical', 'material_database', ...
    'orbit_presets', 'gravity_correction_factor', 'compute_separation_metrics', ...
    'compute_sensitivity_tornado', 'adapt_time_step', 'detect_escape_time', ...
    'heatFluxModel', 'laminate_effective_props', 'compute_hub_beam_frequency', ...
    'compute_theoretical_f1', 'daf_alpha_improved_v20', 'performThermalAnalysis_Enhanced', ...
    'TIV_Model', 'TIV_solve', 'model_to_params', 'element_factory'};
for i = 1:length(funcs)
    w = which(funcs{i}, '-all');
    if isempty(w)
        fprintf('  MISSING: %s\n', funcs{i});
    elseif length(w) > 1
        fprintf('  CONFLICT: %s -> %s\n', funcs{i}, strjoin(w, ' | '));
    else
        fprintf('  OK: %s -> %s\n', funcs{i}, w{1});
    end
end

fprintf('\n=== Environment Check Complete ===\n');
diary off;
fprintf('Log saved.\n');
