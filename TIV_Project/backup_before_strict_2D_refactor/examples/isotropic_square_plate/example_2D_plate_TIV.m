%% example_2D_plate_TIV.m — 二维板热致振动快速示例
%  运行: run('examples/example_2D_plate_TIV.m')
clear; clc;
addpath(genpath(fullfile(fileparts(mfilename('fullpath')), '..', 'src')));

fprintf('=== 2D Plate TIV Example ===\n');

% 构建板模型
pp = create_2D_plate_model('Lx',0.5,'Ly',0.3,'h',0.001,'nx',8,'ny',4,'BC','cantilever',...
    't_end',20,'dt',0.1,'I_max',1372,'heat_mode','step');

% 热流
t_vec = 0:pp.solver.dt:pp.solver.t_end;
[I_sun, ~] = compute_2D_thermal_load(t_vec, pp, 60);

% 求解
result = solve_2D_plate_response(pp, I_sun, t_vec);

fprintf('Corner qs=%.4f mm, dyn=%.4f mm, max=%.4f mm\n', ...
    result.qs_corner, result.dyn_amp, result.max_total);
fprintf('f_main=%.4f Hz, T_max=%.1f K, elapsed=%.2f s\n', ...
    result.f_main, result.T_max, result.elapsed);
fprintf('Done.\n');
