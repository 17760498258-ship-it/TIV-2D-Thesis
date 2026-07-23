%% Separation path diagnostics
close all force; clear functions; clear classes; rehash toolboxcache;
addpath('D:\CC——matlab\TIV_manuscript_Code\matlab_code');
addpath('D:\CC——matlab\TIV_manuscript_Code\matlab_code\plate');

diary('D:\CC——matlab\TIV_manuscript_Code\matlab_code\diagnostics\separation_path_diagnostics.txt');
fprintf('=== SEPARATION PATH DIAGNOSTICS ===\n');
fprintf('Date: %s\n', datestr(now));
fprintf('pwd: %s\n', pwd);

w = which('compute_separation_metrics', '-all');
fprintf('\nwhich compute_separation_metrics -all:\n');
for i = 1:length(w)
    fprintf('  [%d] %s\n', i, w{i});
end

w2 = which('compute_separation_metrics_v21', '-all');
fprintf('\nwhich compute_separation_metrics_v21 -all:\n');
for i = 1:length(w2)
    fprintf('  [%d] %s\n', i, w2{i});
end

% Check for duplicates
f1 = dir('D:\CC——matlab\TIV_manuscript_Code\matlab_code\*separation*(1).m');
if ~isempty(f1)
    fprintf('\nWARNING: Duplicate files:\n');
    for i = 1:length(f1)
        fprintf('  %s\n', f1(i).name);
    end
else
    fprintf('\nNo (1) suffix duplicates.\n');
end

% Print current function
fprintf('\n=== Current compute_separation_metrics.m ===\n');
type compute_separation_metrics;

% Check if delegate pattern exists
c = fileread('compute_separation_metrics.m');
if contains(c, 'energy_dynamic = 0')
    fprintf('\nWARNING: Contains NaN->0 conversion!\n');
end
if contains(c, 'compute_separation_metrics_v21')
    fprintf('WARNING: Contains delegate to v21!\n');
end

diary off;
fprintf('Diagnostics saved.\n');
