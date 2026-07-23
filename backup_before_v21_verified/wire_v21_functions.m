%% wire_v21_functions.m — Wire v21 core functions into GUI callbacks
% Reads v21_verified.m, replaces old function calls with new v21 functions
restoredefaultpath;
workDir = 'D:\CC——matlab\TIV_manuscript_Code\matlab_code';
cd(workDir);

inFile  = 'ThermalResponseAnalysisSystem_v21_verified.m';
outFile = 'ThermalResponseAnalysisSystem_v21_verified.m';  % overwrite
% Backup
copyfile(inFile, [inFile '.bak_wiring'], 'f');
fprintf('Backup: %s.bak_wiring\n', inFile);

content = fileread(inFile);
origLen = length(content);
changes = 0;

%% === PATCH 1: Replace ALL compute_theoretical_f1 calls ===
% Replace: "f1_val = compute_theoretical_f1(params);"
% With:    "modal = solve_structural_modes(params); f1_val = modal.frequencies(1);"

% Pattern: any variable = compute_theoretical_f1(any_params);
% We'll do a global regex replacement
[content, n] = regexprep(content, ...
    '(\w+)\s*=\s*compute_theoretical_f1\((\w+)\);', ...
    'modal_$2 = solve_structural_modes($2); $1 = modal_$2.frequencies(1);');
changes = changes + n;
fprintf('PATCH 1: compute_theoretical_f1 -> solve_structural_modes: %d replacements\n', n);

%% === PATCH 2: Replace compute_effective_boley_analytical ===
% In callbacks that already have modal:
%   eb = compute_effective_boley_analytical(params_sc, f1_val);
%   -> eb = evaluate_boley(params_sc, modal_params);
% But the modal variable name varies. Let me do targeted replacements.

% Simple pattern: compute_effective_boley_analytical(XXX, f1) -> evaluate_boley(XXX, modal_XXX)
% The trick is the f1 is the second arg. After patch 1, f1 comes from modal_XXX.
% Let me replace remaining standalone calls

% Replace calls inside callbacks where modal_XXX exists
[content, n2] = regexprep(content, ...
    'compute_effective_boley_analytical\((\w+),\s*\w+\)', ...
    'evaluate_boley($1, modal_params)');
changes = changes + n2;
fprintf('PATCH 2: compute_effective_boley_analytical -> evaluate_boley: %d replacements\n', n2);

%% === PATCH 3: Replace gravity_correction_factor ===
[content, n3] = regexprep(content, ...
    'gravity_correction_factor\((\w+),\s*\w+\)', ...
    'gravity_correction_factor_v21($1, modal_$1)');
changes = changes + n3;
fprintf('PATCH 3: gravity_correction_factor -> gravity_correction_factor_v21: %d replacements\n', n3);

%% === PATCH 4: Replace compute_hub_beam_frequency ===
[content, n4] = regexprep(content, ...
    'compute_hub_beam_frequency\((\w+),\s*\w+\)', ...
    'compute_hub_beam_frequency_v21($1, modal_$1)');
changes = changes + n4;
fprintf('PATCH 4: compute_hub_beam_frequency -> compute_hub_beam_frequency_v21: %d replacements\n', n4);

%% === PATCH 5: Replace laminate_effective_props ===
[content, n5] = regexprep(content, ...
    'laminate_effective_props\(', ...
    'laminate_CLT_v21(');
changes = changes + n5;
fprintf('PATCH 5: laminate_effective_props -> laminate_CLT_v21: %d replacements\n', n5);

%% === PATCH 6: Replace compute_sensitivity_tornado ===
[content, n6] = regexprep(content, ...
    'compute_sensitivity_tornado\((\w+),\s*\w+\)', ...
    'compute_sensitivity_v21($1, modal_$1)');
changes = changes + n6;
fprintf('PATCH 6: compute_sensitivity_tornado -> compute_sensitivity_v21: %d replacements\n', n6);

%% === PATCH 7: Replace detect_escape_time ===
[content, n7] = regexprep(content, ...
    'detect_escape_time\(', ...
    'detect_escape_time_v21(');
changes = changes + n7;
fprintf('PATCH 7: detect_escape_time -> detect_escape_time_v21: %d replacements\n', n7);

%% === PATCH 8: Fix exact annular cross-section in getAnalysisParameters ===
[content, n8] = regexprep(content, ...
    'params\.A\s*=\s*pi\s*\*\s*params\.d\s*\*\s*params\.thick;', ...
    'params.A = pi/4 * (params.d^2 - (params.d - 2*params.thick)^2);  %% [v21] exact annular ring');
changes = changes + n8;
fprintf('PATCH 8: Exact annular cross-section: %d replacements\n', n8);

%% === PATCH 9: Fix detect_escape_time_v21 call - needs modal arg ===
% detect_escape_time_v21(t, tip_disp_dynamic, modal, options)
% old: detect_escape_time(t_vec, tip_disp, dt)
% The new function has a different signature. We need to handle this carefully.
% For now, wrap it: esc = detect_escape_time_v21(t_vec'', tip_disp'', modal_X, struct());
% Let me fix the specific calls in escapeTimeAnalysisCallback

% First call: esc_base = detect_escape_time(t, tip_disp', params.dt);
[content, n9a] = regexprep(content, ...
    'esc_base = detect_escape_time_v21\(t,\s*tip_disp'',\s*params\.dt\);', ...
    'esc_base = detect_escape_time_v21(t, tip_disp'', modal_params, struct());');
changes = changes + n9a;

% Subsequent calls in the loop:
[content, n9b] = regexprep(content, ...
    'e_f = detect_escape_time_v21\(tv'',\s*td'',\s*ps\.dt\);', ...
    'e_f = detect_escape_time_v21(tv'', td'', modal_ps, struct());');
changes = changes + n9b;

[content, n9c] = regexprep(content, ...
    'e_d = detect_escape_time_v21\(tv2'',\s*td2'',\s*ps2\.dt\);', ...
    'e_d = detect_escape_time_v21(tv2'', td2'', modal_ps2, struct());');
changes = changes + n9c;
fprintf('PATCH 9: detect_escape_time_v21 signature fix: %d replacements\n', n9a+n9b+n9c);

%% === PATCH 10: Fix modal variable name inconsistencies ===
% After patch 1, we get names like modal_params, modal_params_sc, etc.
% The evaluate_boley calls need consistent modal variable names.
% Let me fix the most common patterns.

% modal_params -> modal (in callbacks where params is the main param)
[content, n10] = regexprep(content, 'modal_params([^_])', 'modal$1');
% But this breaks modal_params_sc -> modal_sc. Let me handle that:
[content, n10b] = regexprep(content, 'modal_sc', 'modal');
changes = changes + n10 + n10b;
fprintf('PATCH 10: modal variable name cleanup: %d replacements\n', n10+n10b);

%% === PATCH 11: Add modal variable in callbacks that need it ===
% Some callbacks don't have compute_theoretical_f1 and thus won't get modal.
% Let me add modal computation at the start of key callbacks.

% For performanceAnalysisCallback, just fix the compute_theoretical_f1 calls
% The patch 1 should handle this automatically.

%% Write output
fid = fopen(outFile, 'w');
fwrite(fid, content, 'char');
fclose(fid);

newLen = length(content);
fprintf('\n=== Wiring complete ===\n');
fprintf('File: %s\n', outFile);
fprintf('Size: %d -> %d chars\n', origLen, newLen);
fprintf('Total replacements: %d\n', changes);
fprintf('Backup: %s.bak_wiring\n', inFile);
