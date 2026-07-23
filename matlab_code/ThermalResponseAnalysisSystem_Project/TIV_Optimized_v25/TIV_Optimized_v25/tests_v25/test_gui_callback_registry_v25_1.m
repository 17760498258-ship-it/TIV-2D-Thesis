function test_gui_callback_registry_v25_1()
%TEST_GUI_CALLBACK_REGISTRY_V25_1 Verify all GUI button callbacks are resolvable.
%
% This test checks that every ButtonPushedFcn and ValueChangedFcn callback
% referenced in the main GUI can be resolved to an actual function handle.
%
% NOTE: This test reads the GUI source to extract callback registrations.
% It does NOT launch the GUI (no UIFigure created).

fprintf('=== GUI Callback Registry Test v25.1 ===\n\n');

% Path to main GUI file
gui_file = fullfile(fileparts(mfilename('fullpath')), '..', 'ThermalResponseAnalysisSystem_v25.m');
if ~exist(gui_file, 'file')
    gui_file = fullfile(fileparts(mfilename('fullpath')), '..', 'ThermalResponseAnalysisSystem_v25_1.m');
end
if ~exist(gui_file, 'file')
    error('Cannot find GUI source file.');
end

fprintf('Scanning: %s\n', gui_file);

% Read GUI source
fid = fopen(gui_file, 'r');
content = fread(fid, inf, 'char=>char')';
fclose(fid);

% Find all ButtonPushedFcn assignments
button_pattern = '''ButtonPushedFcn''\s*,\s*@?(\w+)';
button_matches = regexp(content, button_pattern, 'tokens');

% Find all ValueChangedFcn assignments
value_pattern = '''ValueChangedFcn''\s*,\s*@?\([^)]*\)\s*(\w+)';
value_matches = regexp(content, value_pattern, 'tokens');

% Also match inline function handles
inline_pattern = '''ButtonPushedFcn''\s*,\s*@\([^)]*\)\s*(\w+)';
inline_matches = regexp(content, inline_pattern, 'tokens');

all_callbacks = [button_matches; value_matches; inline_matches];
all_callbacks = unique(cellfun(@(c) c{1}, all_callbacks, 'UniformOutput', false));

fprintf('Found %d unique callback references.\n\n', length(all_callbacks));

% Check each callback
pass = 0;
fail = 0;
not_found = {};

for i = 1:length(all_callbacks)
    cb_name = all_callbacks{i};
    % Check if defined as nested function in GUI file
    pattern = sprintf('function\\s+%s\\s*\\(', cb_name);
    if ~isempty(regexp(content, pattern, 'once'))
        fprintf('  [PASS] %-40s (nested function in GUI)\n', cb_name);
        pass = pass + 1;
        continue;
    end
    % Check if defined as standalone .m file
    if exist(cb_name, 'file') == 2
        fprintf('  [PASS] %-40s (standalone .m file)\n', cb_name);
        pass = pass + 1;
        continue;
    end
    % Check if it's a known helper pattern (e.g., myIif handled inline)
    if any(strcmp(cb_name, {'myIif', 'compute_theoretical_f1', 'daf_f_spectral'}))
        fprintf('  [WARN] %-40s (legacy helper — must be replaced in v25.1)\n', cb_name);
        fail = fail + 1;
        not_found{end+1} = cb_name;
        continue;
    end
    fprintf('  [FAIL] %-40s (NOT FOUND)\n', cb_name);
    fail = fail + 1;
    not_found{end+1} = cb_name;
end

fprintf('\n---\n');
fprintf('Results: %d passed, %d failed, %d total\n', pass, fail, pass + fail);

if fail > 0
    fprintf('\nMissing callbacks:\n');
    for i = 1:length(not_found)
        fprintf('  - %s\n', not_found{i});
    end
end

% Now check for the 5 specific callbacks flagged as potentially missing
critical_callbacks = {'clearCallback', 'dafAlphaScanCallback', 'fourModeCompareCallback', ...
    'fourFreqCompareCallback', 'transientModeCompareCallback'};

fprintf('\n=== Critical Callback Verification ===\n');
for i = 1:length(critical_callbacks)
    cb = critical_callbacks{i};
    pattern = sprintf('function\\s+%s\\s*\\(', cb);
    if ~isempty(regexp(content, pattern, 'once'))
        fprintf('  [FOUND] %s\n', cb);
    elseif exist(cb, 'file') == 2
        fprintf('  [FOUND] %s (standalone file)\n', cb);
    else
        fprintf('  [MISSING] %s — MUST be implemented in v25.1\n', cb);
    end
end

fprintf('\n=== Test Complete ===\n');
end
