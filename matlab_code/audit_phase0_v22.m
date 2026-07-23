%% Phase 0: Full project audit for v22
restoredefaultpath; rehash toolboxcache;
projDir = 'D:\CC——matlab\TIV_manuscript_Code\matlab_code';
cd(projDir); addpath(projDir); addpath(fullfile(projDir,'plate'));
diary(fullfile(projDir,'audit_phase0_v22.log'));
fprintf('=== V22 PHASE 0 AUDIT: %s ===\n\n', datestr(now));

%% 1. All .m files
mfiles = dir(fullfile(projDir, '*.m'));
fprintf('--- 1. FILE INVENTORY (%d .m files) ---\n', length(mfiles));

%% 2. Filename vs function name mismatch
fprintf('\n--- 2. FILENAME vs FUNCTION NAME ---\n');
mismatch_list = {};
dup_suffix = {};
for i = 1:length(mfiles)
    fn = mfiles(i).name;
    [~, base] = fileparts(fn);
    % Check for (1) (2) etc
    if contains(base, '(1)') || contains(base, '(2)') || contains(base, '(3)')
        dup_suffix{end+1} = fn;
    end
    fid = fopen(fullfile(projDir, fn), 'r');
    firstLine = fgetl(fid); fclose(fid);
    if contains(firstLine, 'function')
        tok = regexp(firstLine, 'function\s+(?:\w+\s*=\s*)?(\w+)', 'tokens');
        if ~isempty(tok)
            funcName = tok{1}{1};
            if ~strcmp(funcName, base)
                mismatch_list{end+1} = sprintf('FILE=%s FUNC=%s', fn, funcName);
            end
        end
    end
end
fprintf('Mismatches: %d\n', length(mismatch_list));
for i = 1:length(mismatch_list); fprintf('  %s\n', mismatch_list{i}); end
fprintf('Duplicate suffix files: %d\n', length(dup_suffix));
for i = 1:length(dup_suffix); fprintf('  %s\n', dup_suffix{i}); end

%% 3. which -all for key functions
fprintf('\n--- 3. PATH CONFLICTS ---\n');
keyFns = {'ThermalResponseAnalysisSystem_v21_verified','ThermalResponseAnalysisSystem_v22_separation_verified',...
    'performThermalAnalysis_Enhanced','solve_structural_modes','evaluate_boley',...
    'compute_effective_boley_analytical','compute_theoretical_f1',...
    'gravity_correction_factor','gravity_correction_factor_v21',...
    'compute_sensitivity_tornado','compute_sensitivity_v21',...
    'detect_escape_time','detect_escape_time_v21',...
    'compute_hub_beam_frequency','compute_hub_beam_frequency_v21',...
    'laminate_effective_props','laminate_CLT_v21',...
    'compute_separation_metrics','compute_separation_metrics_v21',...
    'radiation_orbit_model_v21','material_database','orbit_presets',...
    'compute_heat_flux_profile','build_rayleigh_damping',...
    'solve_thermal_transient_v21','adapt_time_step_v21'};
for i = 1:length(keyFns)
    w = which(keyFns{i}, '-all');
    if isempty(w)
        fprintf('  MISSING: %s\n', keyFns{i});
    elseif length(w) > 1
        fprintf('  CONFLICT(%d): %s\n', length(w), keyFns{i});
        for j = 1:length(w); fprintf('    [%d] %s\n', j, w{j}); end
    else
        fprintf('  OK: %s\n', keyFns{i});
    end
end

%% 4. Call graph analysis
fprintf('\n--- 4. CALL GRAPH ---\n');
% For each key function, find callers and callees
analysisFns = {'compute_theoretical_f1','solve_structural_modes','evaluate_boley',...
    'compute_effective_boley_analytical','performThermalAnalysis_Enhanced',...
    'gravity_correction_factor','compute_separation_metrics',...
    'detect_escape_time','compute_hub_beam_frequency',...
    'laminate_effective_props','compute_heat_flux_profile'};
for idx = 1:length(analysisFns)
    fn = analysisFns{idx};
    % Find callers
    callers = {};
    for j = 1:length(mfiles)
        content = fileread(fullfile(projDir, mfiles(j).name));
        if contains(content, [fn '('])
            callers{end+1} = mfiles(j).name; %#ok<AGROW>
        end
    end
    fprintf('  %s: called by %d files\n', fn, length(callers));
end

%% 5. Fallback detection
fprintf('\n--- 5. FALLBACK PATHS ---\n');
for i = 1:length(mfiles)
    content = fileread(fullfile(projDir, mfiles(i).name));
    if contains(content, 'fallback') || contains(content, '_fallback')
        fprintf('  %s: contains fallback\n', mfiles(i).name);
    end
end

%% 6. Hardcoded constants
fprintf('\n--- 6. HARDCODED VALUES ---\n');
patterns = {'2\.24','0\.5','0\.3','0\.1','0\.98','1\.875','1367','964\.4','165\.2','280\.7'};
for i = 1:length(mfiles)
    content = fileread(fullfile(projDir, mfiles(i).name));
    for j = 1:length(patterns)
        if contains(content, patterns{j})
            fprintf('  %s: %s\n', mfiles(i).name, patterns{j});
        end
    end
end

%% 7. Silent catches
fprintf('\n--- 7. SILENT CATCH BLOCKS ---\n');
for i = 1:length(mfiles)
    content = fileread(fullfile(projDir, mfiles(i).name));
    lines = splitlines(content);
    for j = 1:length(lines)-1
        if contains(strtrim(lines{j}), 'catch') && ...
           (isempty(strtrim(lines{j+1})) || contains(strtrim(lines{j+1}), 'end') || ...
            contains(strtrim(lines{j+1}), '%'))
            fprintf('  %s:L%d\n', mfiles(i).name, j+1);
        end
    end
end

%% 8. 11-module function mapping
fprintf('\n--- 8. MODULE -> FUNCTION MAPPING ---\n');
modules = {'Boley','Material','Orbit','Gravity','Separation','Sensitivity',...
    'Performance','Escape','Radiation','Composite','HubBeam'};
% Search v21_verified.m for each callback
c = fileread('ThermalResponseAnalysisSystem_v21_verified.m');
for i = 1:length(modules)
    cb = [modules{i} 'Callback'];
    % Find what functions the callback calls
    idx = strfind(c, ['function ' lower(cb(1)) cb(2:end)]);
    if ~isempty(idx)
        % Read ~50 lines after callback start
        cb_start = idx(1);
        cb_end = min(cb_start + 3000, length(c));
        cb_content = c(cb_start:cb_end);
        % Find function calls
        calls = regexp(cb_content, '(\w+)\(', 'tokens');
        calledFns = unique([calls{:}]);
        % Filter to known functions
        known = {};
        for k = 1:length(calledFns)
            if exist(calledFns{k}, 'file')
                known{end+1} = calledFns{k};
            end
        end
        fprintf('  %s: %s\n', modules{i}, strjoin(known, ', '));
    end
end

fprintf('\n=== PHASE 0 AUDIT COMPLETE ===\n');
diary off;
fprintf('Log: audit_phase0_v22.log\n');
