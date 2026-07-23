%% Field consistency scan
cd('D:\CC——matlab\TIV_manuscript_Code\matlab_code');
mfiles = dir('*.m');
diary('field_consistency_report.txt');
fprintf('=== V22 FIELD CONSISTENCY REPORT ===\n\n');

%% 1. Hub fields in v22 GUI
cv = fileread('ThermalResponseAnalysisSystem_v22.m');
hubFields = regexp(cv, 'hb\.(\w+)', 'tokens');
uniqueHub = unique([hubFields{:}]);
fprintf('Hub fields accessed in v22 GUI: %s\n', strjoin(uniqueHub, ', '));

%% 2. Check performThermalAnalysis_Enhanced for hb_info fields
pe = fileread('performThermalAnalysis_Enhanced.m');
peFields = regexp(pe, 'hb_info\.(\w+)', 'tokens');
uniquePE = unique([peFields{:}]);
fprintf('hb_info fields in performThermalAnalysis: %s\n', strjoin(uniquePE, ', '));

%% 3. Check v22 function output fields
fprintf('\n--- v22 function output fields ---\n');
% compute_hub_beam_frequency_v22
hbf = fileread('compute_hub_beam_frequency_v22.m');
hbOut = regexp(hbf, 'hb\.(\w+)\s*=', 'tokens');
uniqueHBO = unique([hbOut{:}]);
fprintf('compute_hub_beam_frequency_v22 outputs: %s\n', strjoin(uniqueHBO, ', '));

%% 4. Check for naming conflicts
fprintf('\n--- Naming conflict check ---\n');
pairs = {{'has_hub_coupling','has_coupling'}, {'M_HB','M_hb'}, {'K_HB','K_hb'}, ...
    {'energy_static','disp_sq_static_fraction'}, {'energy_dynamic','disp_sq_dynamic_fraction'}};
for pi = 1:length(pairs)
    a = pairs{pi}{1}; b = pairs{pi}{2};
    countA = 0; countB = 0; filesBoth = {};
    for i = 1:length(mfiles)
        if contains(mfiles(i).name, 'legacy') || contains(mfiles(i).name, 'backup')
            continue;
        end
        c = fileread(mfiles(i).name);
        hasA = contains(c, ['.' a]) || contains(c, [a '=']) || contains(c, [a '(']);
        hasB = contains(c, ['.' b]) || contains(c, [b '=']) || contains(c, [b '(']);
        if hasA, countA = countA + 1; end
        if hasB, countB = countB + 1; end
        if hasA && hasB, filesBoth{end+1} = mfiles(i).name; end
    end
    fprintf('  %s vs %s: A=%d files, B=%d files, both=%d\n', a, b, countA, countB, length(filesBoth));
    if ~isempty(filesBoth)
        fprintf('    Files using both: %s\n', strjoin(filesBoth, ', '));
    end
end

fprintf('\n=== SCAN COMPLETE ===\n');
diary off;
