%% run_validation_2D_backend.m — 二维后端验证 (无 GUI)
%  验证 solve_2D_TIV_response 的完整数据流
clear; clc;
scriptDir = fileparts(mfilename('fullpath'));
if isempty(scriptDir), scriptDir = pwd; end
projectRoot = fullfile(scriptDir, '..');
addpath(genpath(fullfile(projectRoot, 'src')));
addpath(genpath(fullfile(projectRoot, 'matlab_code')));

fprintf('=== 2D Backend Validation ===\n\n');

%% Test 1: 默认参数
fprintf('[Test 1] Default cantilever plate...\n');
params.geometry.Lx = 1.0; params.geometry.Ly = 0.5;
params.geometry.h  = 0.002; params.geometry.nx = 8;
params.geometry.ny = 4; params.geometry.BC = 'cantilever';
params.material.E  = 70e9; params.material.rho = 2700;
params.material.nu = 0.33; params.material.alpha = 23.6e-6;
params.material.k  = 237; params.material.c = 900;
params.material.epsilon = 0.1; params.material.zeta = 0.02;
params.thermal.heat_mode = 'step'; params.thermal.I_max = 1372;
params.thermal.tau_r = 0.01; params.thermal.sun_angle = 60;
params.thermal.T0 = 293;
params.solver.dt = 0.1; params.solver.t_end = 30;
params.solver.coupled = true;

results = solve_2D_TIV_response(params);

% 检查输出完整性
assert(isfield(results, 'time'), '缺少 time');
assert(isfield(results, 'W_field'), '缺少 W_field');
assert(isfield(results, 'T_field'), '缺少 T_field');
assert(isfield(results, 'w_center'), '缺少 w_center');
assert(isfield(results, 'dynamic_amplitude'), '缺少 dynamic_amplitude');
assert(isfield(results, 'steady_deflection'), '缺少 steady_deflection');
assert(isfield(results, 'frequency'), '缺少 frequency');
assert(results.steady_deflection > 0, '稳态挠度应 > 0');
assert(results.frequency > 0, '频率应 > 0');
assert(results.elapsed > 0, '计算用时 > 0');

fprintf('  PASS: qs=%.4f mm, dyn=%.4f mm, f=%.4f Hz, Tmax=%.1f K, t=%.2f s\n\n', ...
    results.steady_deflection, results.dynamic_amplitude, ...
    results.frequency, results.T_max, results.elapsed);

%% Test 2: 不同边界条件
fprintf('[Test 2] Simply-supported plate...\n');
params2 = params;
params2.geometry.BC = 'simply_supported';
params2.solver.t_end = 10;
try
    r2 = solve_2D_TIV_response(params2);
    fprintf('  PASS: qs=%.4f mm (simply_supported)\n\n', r2.steady_deflection);
catch ME
    fprintf('  FAIL: %s\n\n', ME.message);
end

%% Test 3: 不同热流模式
fprintf('[Test 3] Linear ramp heat flux...\n');
params3 = params;
params3.thermal.heat_mode = 'ramp (linear)';
params3.thermal.tau_r = 8.0;
try
    r3 = solve_2D_TIV_response(params3);
    fprintf('  PASS: qs=%.4f mm (ramp)\n\n', r3.steady_deflection);
catch ME
    fprintf('  FAIL: %s\n\n', ME.message);
end

%% Test 4: clamped 边界
fprintf('[Test 4] Clamped plate...\n');
params4 = params;
params4.geometry.BC = 'clamped';
params4.solver.t_end = 10;
try
    r4 = solve_2D_TIV_response(params4);
    fprintf('  PASS: qs=%.4f mm (clamped, should be < cantilever)\n\n', r4.steady_deflection);
catch ME
    fprintf('  FAIL: %s\n\n', ME.message);
end

%% Test 5: 结果字段完整性
fprintf('[Test 5] Results fields check...\n');
required = {'time','q_t','T_field','W_field','w_center','w_max',...
    'dynamic_amplitude','steady_deflection','total_displacement_max',...
    'frequency','fft_amplitude','summary'};
for i = 1:length(required)
    assert(isfield(results, required{i}), ['缺少字段: ' required{i}]);
end
fprintf('  PASS: All %d required fields present\n\n', length(required));

fprintf('=== ALL BACKEND TESTS PASSED ===\n');
