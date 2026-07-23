%% V21 Refactor Audit Script — Step 1: Dependency & Code Audit
restoredefaultpath;
workDir = "D:\CC——matlab\TIV_manuscript_Code\matlab_code";
cd(workDir);
addpath(genpath(workDir));

diary(fullfile(workDir, 'audit_v21_log.txt'));
fprintf('=== V21 Refactor Audit: %s ===\n\n', datestr(now));

%% 1. Dependency check
fprintf('--- 1. DEPENDENCY CHECK ---\n');
[files, products] = matlab.codetools.requiredFilesAndProducts('ThermalResponseAnalysisSystem_v20.m');
fprintf('Required files (%d):\n', length(files));
for i = 1:length(files)
    fprintf('  [%d] %s\n', i, files{i});
end
fprintf('\nRequired products (%d):\n', length(products));
for i = 1:length(products)
    fprintf('  %s v%s\n', products(i).Name, products(i).Version);
end

%% 2. Check for compute_separation_metrics
fprintf('\n--- 2. KEY FUNCTION EXISTENCE ---\n');
keyFuncs = {'compute_separation_metrics', 'compute_theoretical_f1', ...
    'compute_effective_boley_analytical', 'compute_heat_flux_profile', ...
    'compute_hub_beam_frequency', 'compute_sensitivity_tornado', ...
    'detect_escape_time', 'gravity_correction_factor', ...
    'laminate_effective_props', 'material_database', 'orbit_presets', ...
    'performThermalAnalysis_Enhanced', 'heatFluxModel', 'daf_alpha_improved_v20'};
for i = 1:length(keyFuncs)
    w = which(keyFuncs{i}, '-all');
    if isempty(w)
        fprintf('  MISSING: %s\n', keyFuncs{i});
    else
        fprintf('  FOUND: %s -> %s\n', keyFuncs{i}, w{1});
    end
end

%% 3. Check callback parameter mismatches
fprintf('\n--- 3. CALLBACK PARAMETER AUDIT ---\n');
% Read the main file and find all callback definitions and their assignments
fid = fopen('ThermalResponseAnalysisSystem_v20.m', 'r');
content = fread(fid, '*char')';
fclose(fid);

% Find all ValueChangedFcn assignments
vcPattern = 'ValueChangedFcn.*@';
vcMatches = regexp(content, 'ValueChangedFcn,\s*@[^\n,)]+', 'match');
fprintf('ValueChangedFcn assignments found: %d\n', length(vcMatches));
for i = 1:length(vcMatches)
    fprintf('  %s\n', strtrim(vcMatches{i}));
end

% Find all function definitions (nested callbacks)
cbPattern = 'function\s+\w+Callback\s*\([^)]*\)';
cbMatches = regexp(content, cbPattern, 'match');
fprintf('\nCallback function signatures:\n');
for i = 1:length(cbMatches)
    fprintf('  %s\n', strtrim(cbMatches{i}));
end

%% 4. Check for silent error suppression
fprintf('\n--- 4. ERROR SUPPRESSION AUDIT ---\n');
% Count try-catch blocks
tryCount = length(regexp(content, '\btry\b'));
catchCount = length(regexp(content, '\bcatch\b'));
fprintf('try blocks: %d, catch blocks: %d\n', tryCount, catchCount);

% Find empty catch blocks
emptyCatches = regexp(content, 'catch\s*\n\s*\n', 'match');
fprintf('Potentially empty catch blocks: %d\n', length(emptyCatches));

% Find catch blocks without rethrow or error
catchLines = regexp(content, 'catch[^\n]*\n[^\n]*', 'match');
fprintf('Sample catch blocks (first 5):\n');
for i = 1:min(5, length(catchLines))
    fprintf('  %s\n', strtrim(strrep(catchLines{i}, newline, ' ')));
end

%% 5. Check use_adaptive_dt integration
fprintf('\n--- 5. ADAPTIVE DT INTEGRATION CHECK ---\n');
adaptRefs = regexp(content, 'use_adaptive_dt|adaptiveDt|adaptive_dt|adapt_time_step', 'match');
fprintf('References to adaptive_dt: %d\n', length(adaptRefs));
for i = 1:length(adaptRefs)
    fprintf('  %s\n', adaptRefs{i});
end

%% 6. Check for NaN/Inf handling
fprintf('\n--- 6. NaN/Inf HANDLING AUDIT ---\n');
nanChecks = regexp(content, 'isnan|isinf|isfinite', 'match');
fprintf('NaN/Inf check occurrences: %d\n', length(nanChecks));

%% 7. Check for unit inconsistencies
fprintf('\n--- 7. UNIT CONSISTENCY AUDIT ---\n');
% Check E usage (should be Pa internally)
eGpaRefs = regexp(content, 'E\s*=\s*[^;]*[Gg][Pp][Aa]', 'match');
fprintf('E in GPa assignments: %d\n', length(eGpaRefs));
ePaRefs = regexp(content, 'E\s*=\s*[^;]*1e9', 'match');
fprintf('E * 1e9 conversions: %d\n', length(ePaRefs));

% Check displacement units
mmRefs = regexp(content, '1000|1e3|mm', 'match');
fprintf('mm/1000 references: %d\n', length(mmRefs));

%% 8. Check gravity correction hardcoded values
fprintf('\n--- 8. GRAVITY MODULE AUDIT ---\n');
gravContent = fileread('gravity_correction_factor.m');
fprintf('gravity_correction_factor.m key values:\n');
% Find hardcoded numbers
hcNums = regexp(gravContent, '=\s*[\d]+\.[\d]+', 'match');
fprintf('  Hardcoded numbers: %s\n', strjoin(unique(hcNums), ', '));

%% 9. Check Boley definition consistency
fprintf('\n--- 9. BOLEY DEFINITION AUDIT ---\n');
boleyContent = fileread('compute_effective_boley_analytical.m');
bDefs = regexp(boleyContent, 'B_classical|B_effective|omega1\s*=|tau_th\s*=|tau_eff\s*=', 'match');
fprintf('Boley definitions found: %d\n', length(bDefs));
% Check DAF formula
dafRefs = regexp(boleyContent, 'DAF\s*=\s*1\s*\+\s*1', 'match');
fprintf('DAF = 1+1/sqrt(1+B^2) occurrences: %d\n', length(dafRefs));

%% 10. Check for Rayleight freq vs FEM freq inconsistency
fprintf('\n--- 10. FREQUENCY INCONSISTENCY AUDIT ---\n');
freqRefs = regexp(content, 'compute_theoretical_f1|omega1\s*=|f1\s*=|Rayleigh|frequency', 'match');
fprintf('Frequency-related references: %d\n', length(freqRefs));

%% 11. Check laminate module for pseudo-CLT
fprintf('\n--- 11. LAMINATE MODULE AUDIT ---\n');
lamContent = fileread('laminate_effective_props.m');
cltRefs = regexp(lamContent, 'CLT|ABD|Qbar|classical', 'match');
fprintf('CLT/ABD references in laminate: %d\n', length(cltRefs));
empRefs = regexp(lamContent, '0\.1\*|cos\^4|0\.3\*alpha', 'match');
fprintf('Empirical factors: %s\n', strjoin(empRefs, ', '));

%% 12. Check Hub-Beam unit consistency
fprintf('\n--- 12. HUB-BEAM UNIT AUDIT ---\n');
hubContent = fileread('compute_hub_beam_frequency.m');
% Check for dimensionally inconsistent additions
dimRefs = regexp(hubContent, 'flex_total|flex_sada|flex_hub', 'match');
fprintf('Flexibility terms: %d\n', length(dimRefs));

%% 13. Check sensitivity method
fprintf('\n--- 13. SENSITIVITY METHOD AUDIT ---\n');
sensContent = fileread('compute_sensitivity_tornado.m');
sobolRefs = regexp(sensContent, 'Sobol|Morris|variance|global', 'match');
fprintf('Global SA references: %d\n', length(sobolRefs));
deltaRefs = regexp(sensContent, 'delta\s*=\s*0\.\d+', 'match');
fprintf('Delta values: %s\n', strjoin(deltaRefs, ', '));

%% 14. Find getAnalysisParamsSafe
fprintf('\n--- 14. SAFE PARAM FALLBACK AUDIT ---\n');
safeRefs = regexp(content, 'getAnalysisParamsSafe', 'match');
fprintf('getAnalysisParamsSafe references: %d\n', length(safeRefs));

%% 15. Check escape time x-axis
fprintf('\n--- 15. ESCAPE TIME X-AXIS AUDIT ---\n');
escContent = fileread('detect_escape_time.m');
tRefs = regexp(escContent, 'amp_envelope|t\(|time', 'match');
fprintf('Time/amp references: %d\n', length(tRefs));

%% 16. Look for hidden default parameter switches
fprintf('\n--- 16. HIDDEN DEFAULT SWITCHES ---\n');
defaultSwitches = regexp(content, 'catch\s+\n\s*[^e]', 'match');
fprintf('Potentially silent catch switches: %d\n', length(defaultSwitches));

fprintf('\n=== AUDIT COMPLETE ===\n');
diary off;
fprintf('Audit log saved to audit_v21_log.txt\n');
