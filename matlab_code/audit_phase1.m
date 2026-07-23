%% Phase 1 audit: Full scan, backup, function call graph, path conflicts
restoredefaultpath;
workDir = 'D:\CC——matlab\TIV_manuscript_Code\matlab_code';
cd(workDir);
addpath(genpath(workDir));

diary(fullfile(workDir, 'audit_phase1_log.txt'));
fprintf('=== PHASE 1 AUDIT: %s ===\n\n', datestr(now));

%% 1. Scan all .m files
fprintf('--- 1. ALL .M FILES IN PROJECT ---\n');
mfiles = dir(fullfile(workDir, '*.m'));
fprintf('Total .m files: %d\n', length(mfiles));

% Check filename vs function name
fprintf('\n--- 2. FILENAME vs FUNCTION NAME ---\n');
mismatches = {};
for i = 1:length(mfiles)
    fid = fopen(fullfile(workDir, mfiles(i).name), 'r');
    firstLine = fgetl(fid);
    fclose(fid);
    [~, fname] = fileparts(mfiles(i).name);
    if contains(firstLine, 'function')
        tokens = regexp(firstLine, 'function\s+(?:\w+\s*=\s*)?(\w+)', 'tokens');
        if ~isempty(tokens)
            funcName = tokens{1}{1};
            if ~strcmp(funcName, fname)
                mismatches{end+1} = sprintf('FILE=%s  FUNC=%s', mfiles(i).name, funcName);
            end
        end
    end
end
if isempty(mismatches)
    fprintf('All files: filename matches function name.\n');
else
    fprintf('MISMATCHES:\n');
    for i = 1:length(mismatches); fprintf('  %s\n', mismatches{i}); end
end

%% 3. Check for duplicates / old versions
fprintf('\n--- 3. DUPLICATE/OLD VERSIONS ---\n');
dupPatterns = {'_v20', '_v21', '_old', '_copy', '_fallback', '(1)', '_v21_verified'};
for i = 1:length(mfiles)
    name = mfiles(i).name;
    for j = 1:length(dupPatterns)
        if contains(name, dupPatterns{j})
            fprintf('  FLAGGED: %s (contains "%s")\n', name, dupPatterns{j});
        end
    end
end
% Check for backup/legacy dirs
subdirs = dir(workDir);
fprintf('\nSubdirectories:\n');
for i = 1:length(subdirs)
    if subdirs(i).isdir && ~strcmp(subdirs(i).name(1), '.')
        fprintf('  %s/\n', subdirs(i).name);
    end
end

%% 4. which -all for ALL key functions
fprintf('\n--- 4. WHICH -ALL (PATH CONFLICTS) ---\n');
funcList = {
    'ThermalResponseAnalysisSystem_v21_verified'
    'ThermalResponseAnalysisSystem_v20'
    'performThermalAnalysis_Enhanced'
    'solve_structural_modes'
    'evaluate_boley'
    'compute_effective_boley_analytical'
    'gravity_correction_factor'
    'gravity_correction_factor_v21'
    'compute_sensitivity_tornado'
    'compute_sensitivity_v21'
    'detect_escape_time'
    'detect_escape_time_v21'
    'compute_hub_beam_frequency'
    'compute_hub_beam_frequency_v21'
    'compute_separation_metrics'
    'compute_heat_flux_profile'
    'radiation_orbit_model_v21'
    'laminate_effective_props'
    'laminate_CLT_v21'
    'material_database'
    'orbit_presets'
    'compute_theoretical_f1'
    'build_rayleigh_damping'
    'adapt_time_step_v21'
    'solve_thermal_transient_v21'
    };
for i = 1:length(funcList)
    w = which(funcList{i}, '-all');
    if isempty(w)
        fprintf('  MISSING: %s\n', funcList{i});
    elseif length(w) > 1
        fprintf('  CONFLICT (%d copies): %s\n', length(w), funcList{i});
        for j = 1:length(w); fprintf('    [%d] %s\n', j, w{j}); end
    else
        fprintf('  OK: %s\n', funcList{i});
    end
end

%% 5. checkcode for main files
fprintf('\n--- 5. CHECKCODE (mlint) ---\n');
keyFiles = {'ThermalResponseAnalysisSystem_v21_verified.m', 'performThermalAnalysis_Enhanced.m'};
for i = 1:length(keyFiles)
    fprintf('\n  === %s ===\n', keyFiles{i});
    msgs = checkcode(keyFiles{i}, '-id');
    errCount = 0; warnCount = 0;
    for j = 1:length(msgs)
        if contains(msgs(j).message, 'error') || contains(msgs(j).id, 'ERR')
            fprintf('    ERROR: L%d: %s\n', msgs(j).line, msgs(j).message);
            errCount = errCount + 1;
        end
    end
    fprintf('    Errors: %d, Total messages: %d\n', errCount, length(msgs));
end

%% 6. Call graph — who calls whom
fprintf('\n--- 6. CALL GRAPH (key functions) ---\n');
keyFuncs = {'solve_structural_modes','evaluate_boley','compute_effective_boley_analytical',...
    'gravity_correction_factor_v21','compute_sensitivity_v21','detect_escape_time_v21',...
    'compute_hub_beam_frequency_v21','laminate_CLT_v21','radiation_orbit_model_v21',...
    'build_rayleigh_damping','solve_thermal_transient_v21'};
for i = 1:length(keyFuncs)
    callers = {};
    for j = 1:length(mfiles)
        if strcmp(mfiles(j).name, [keyFuncs{i} '.m']), continue; end
        content = fileread(fullfile(workDir, mfiles(j).name));
        if contains(content, [keyFuncs{i} '('])
            callers{end+1} = mfiles(j).name;
        end
    end
    if isempty(callers)
        fprintf('  %s: NOT CALLED by any file (orphan?)\n', keyFuncs{i});
    else
        fprintf('  %s: called by %d files: %s\n', keyFuncs{i}, length(callers), strjoin(callers, ', '));
    end
end

%% 7. Unused v21 functions
fprintf('\n--- 7. V21 FUNCTIONS — USAGE CHECK ---\n');
v21funcs = {'evaluate_boley','gravity_correction_factor_v21','compute_sensitivity_v21',...
    'detect_escape_time_v21','compute_hub_beam_frequency_v21','laminate_CLT_v21',...
    'radiation_orbit_model_v21','build_rayleigh_damping','solve_thermal_transient_v21',...
    'adapt_time_step_v21'};
for i = 1:length(v21funcs)
    used = false;
    for j = 1:length(mfiles)
        if strcmp(mfiles(j).name, [v21funcs{i} '.m']), continue; end
        content = fileread(fullfile(workDir, mfiles(j).name));
        if contains(content, [v21funcs{i} '('])
            used = true; break;
        end
    end
    if used
        fprintf('  USED: %s\n', v21funcs{i});
    else
        fprintf('  ORPHAN (never called): %s\n', v21funcs{i});
    end
end

%% 8. Check for empty catch blocks
fprintf('\n--- 8. EMPTY CATCH BLOCKS ---\n');
for i = 1:length(mfiles)
    content = fileread(fullfile(workDir, mfiles(i).name));
    lines = splitlines(content);
    for j = 1:length(lines)
        if contains(strtrim(lines{j}), 'catch') && j < length(lines)
            nextLine = strtrim(lines{j+1});
            if contains(nextLine, 'end') || isempty(nextLine) || contains(nextLine, '%')
                fprintf('  %s:L%d: %s\n', mfiles(i).name, j+1, strtrim(lines{j}));
            end
        end
    end
end

fprintf('\n=== PHASE 1 AUDIT COMPLETE ===\n');
diary off;
fprintf('Log: audit_phase1_log.txt\n');
