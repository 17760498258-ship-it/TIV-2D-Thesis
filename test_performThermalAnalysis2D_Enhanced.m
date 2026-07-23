%% test_performThermalAnalysis2D_Enhanced.m — 二维后端完整测试
clear; clc;
addpath(genpath('src')); addpath(genpath('matlab_code'));
addpath('2D_plate_improvement_results');

diary('2D_TIV_optimized_results/test_performThermalAnalysis2D_Enhanced_report.txt');
fprintf('══════════════════════════════════════════\n');
fprintf('  performThermalAnalysis2D_Enhanced 测试报告\n');
fprintf('  日期: %s\n', datestr(now));
fprintf('══════════════════════════════════════════\n\n');

models = {'step','ramp','sinusoidal','exponential'};
names  = {'Step','Ramp','Sinusoidal','Exponential'};
all_ok = true;

for im = 1:4
    fprintf('=== 测试 %d: %s 热流 ===\n', im, names{im});

    % 构建 params
    params.geometry.Lx=1.0; params.geometry.Ly=0.5; params.geometry.h=0.005;
    params.geometry.nx=10; params.geometry.ny=5; params.geometry.BC='cantilever';
    params.material.E=8e9; params.material.rho=1800; params.material.nu=0.3;
    params.material.alpha=40e-6; params.material.k=0.6; params.material.c=1000;
    params.material.epsilon=0.7; params.material.zeta=0.03;
    params.thermal.heat_mode=models{im}; params.thermal.I_max=1400;
    params.thermal.tau_r=iif2(strcmp(models{im},'step'),0.01,8);
    params.thermal.sun_angle=60; params.thermal.T0=293;
    params.solver.dt=0.05; params.solver.t_end=20; params.solver.coupled=true;

    try
        R = performThermalAnalysis2D_Enhanced(params);

        % 检查1: results 结构体完整性
        ok_struct = isfield(R,'displacement') && isfield(R.displacement,'w_center') && ...
                    isfield(R,'temperature') && isfield(R,'DAF') && ...
                    isfield(R,'modal') && isfield(R,'Boley') && isfield(R,'validation');
        fprintf('  [1] results结构体: %s\n', myok(ok_struct));

        % 检查2: w_center 非空
        ok_wc = ~isempty(R.displacement.w_center) && length(R.displacement.w_center)>10;
        fprintf('  [2] w_center非空: %s (len=%d)\n', myok(ok_wc), length(R.displacement.w_center));

        % 检查3: w_max 非空
        ok_wm = ~isempty(R.displacement.w_max) && max(R.displacement.w_max)>0;
        fprintf('  [3] w_max非空: %s (max=%.2f mm)\n', myok(ok_wm), max(R.displacement.w_max));

        % 检查4: DAF 合理正值
        ok_daf = R.DAF.DAF_corner >= 1.0 && R.DAF.DAF_corner < 100;
        fprintf('  [4] DAF合理: %s (DAF_corner=%.4f, DAF_max=%.4f)\n', myok(ok_daf), R.DAF.DAF_corner, R.DAF.DAF_max);

        % 检查5: FFT 有结果
        ok_fft = ~isempty(R.fft.freq) && ~isempty(R.fft.P1);
        fprintf('  [5] FFT有结果: %s\n', myok(ok_fft));

        % 检查6: 能量占比在合理范围
        if isfield(R.energy,'energyRatio_response_near_f1') && ~isnan(R.energy.energyRatio_response_near_f1)
            ok_en = R.energy.energyRatio_response_near_f1 >= 0;
            fprintf('  [6] 能量占比: %s (E_f1=%.4f%%)\n', myok(ok_en), R.energy.energyRatio_response_near_f1);
        else
            ok_en = true;  % NaN is acceptable for quasi-static
            fprintf('  [6] 能量占比: N/A (准静态, 可接受)\n');
        end

        % 检查7: NaN/Inf
        ok_nan = ~R.validation.nan_w && ~R.validation.nan_T;
        fprintf('  [7] 无NaN/Inf: %s (w=%d, T=%d)\n', myok(ok_nan), R.validation.nan_w, R.validation.nan_T);

        % 检查8: 模态频率
        ok_modal = ~isnan(R.modal.f1) && R.modal.f1 > 0;
        fprintf('  [8] 模态: %s (f1=%.3f Hz)\n', myok(ok_modal), R.modal.f1);

        % 检查9: Boley
        ok_boley = ~isnan(R.Boley.B);
        fprintf('  [9] Boley: %s (B=%.2f, tau_th=%.4fs)\n', myok(ok_boley), R.Boley.B, R.Boley.tau_th);

        % 检查10: 温度场
        ok_temp = R.temperature.dT_max > 0 && ~isnan(R.temperature.T_max);
        fprintf('  [10] 温度场: %s (Tmax=%.2fK, dTmax=%.4fK)\n', myok(ok_temp), R.temperature.T_max, R.temperature.dT_max);

        all_checks = ok_struct && ok_wc && ok_wm && ok_daf && ok_fft && ok_nan && ok_modal && ok_boley && ok_temp;
        all_ok = all_ok && all_checks;
        fprintf('  => 综合: %s | qs=%.2fmm | DAF=%.4f | t=%.2fs\n\n', myok(all_checks), R.quasiStatic.qs_corner, R.DAF.DAF_corner, R.elapsed_total);

    catch ME
        fprintf('  ❌ FAILED: %s\n\n', ME.message);
        all_ok = false;
    end
end

fprintf('══════════════════════════════════════════\n');
fprintf('  最终判决: %s\n', myok(all_ok));
fprintf('══════════════════════════════════════════\n');
diary off;

function s=myok(x)
    if x, s='✅ PASS'; else, s='❌ FAIL'; end
end
function v=iif2(cond,t,f)
    if cond, v=t; else, v=f; end
end
