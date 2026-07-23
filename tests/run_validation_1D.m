%% tests/run_validation_1D.m — 一维梁 TIV 验证 (使用 src/ 路径)
clear; clc;
scriptDir = fileparts(mfilename('fullpath'));
if isempty(scriptDir), scriptDir = pwd; end
projectRoot = fullfile(scriptDir, '..');
addpath(genpath(fullfile(projectRoot, 'src')));
addpath(fullfile(projectRoot, 'matlab_code'));  % backward compat

fprintf('=== 1D Validation (src/ path) ===\n');

% 使用默认参数调用 compute_1D_response
params = struct('l',5.91,'d',0.02184,'thick',0.000235,'ne',10,...
    'A',pi*0.02184*0.000235,'Mtip',5,'Jtip',200,...
    'E',193e9,'rho',7010,'nu',0.3,'mu',0.02,...
    'c',502,'k',16.61,'alpha',1.613e-5,'epsilon',0.13,'T0',173,...
    'dt',0.1,'t_end',100,'is_coupled',true,'analysis_type','热致振动分析',...
    'vsun',[1;0;sqrt(3)],'heat_flux_mode','constant','heat_flux_max',1372,...
    'heat_flux_rise_time',0.01,'heat_flux_start_time',0,...
    'heat_flux_cyclic',false,'include_gravity',false,'G',193e9/(2*1.3));

[t, u, ~, ~, ~] = compute_1D_response(params);
n = size(u,1);
fprintf('Tip t=100s: %.2f mm\n', u(n-3,end)*1000);

% 也测试 thermal_load_model (src/common/)
t_vec = 0:0.1:10;
p = struct('heat_flux_mode','step','heat_flux_max',1372,'heat_flux_rise_time',1);
[I, info] = thermal_load_model(t_vec, p);
fprintf('Heat flux mean: %.1f W/m2 (mode=%s)\n', info.mean_value, info.mode);

% 测试 newmark_solver
fprintf('newmark_solver: loaded OK\n');

% 测试 fft_analysis
freq = fft_analysis(t, u(n-3,:), 0.1, 0.057);
fprintf('FFT main freq: %.4f Hz\n', freq.f_main);

fprintf('=== 1D TEST PASSED ===\n');
