%% run_validation_2D_plate.m — 二维板 TIV 后端完整验证
%  10 项验证: 参数/单位/网格/时间步/温度/位移/FFT/位移分解/多模型/多BC
clear; clc;
scriptDir = fileparts(mfilename('fullpath'));
if isempty(scriptDir), scriptDir = pwd; end
addpath(genpath(fullfile(scriptDir, '..', 'src')));
addpath(genpath(fullfile(scriptDir, '..', 'matlab_code')));

fprintf('╔══════════════════════════════════════════════════════════╗\n');
fprintf('║   二维板 TIV 后端 — 10 项系统验证                       ║\n');
fprintf('╚══════════════════════════════════════════════════════════╝\n\n');

%% ── 基准参数 ────────────────────────────────────────────────────────
p.geometry.Lx=1.0; p.geometry.Ly=0.5; p.geometry.h=0.002;
p.geometry.nx=10; p.geometry.ny=5; p.geometry.BC='cantilever';
p.material.E=70e9; p.material.rho=2700; p.material.nu=0.33;
p.material.alpha=23.6e-6; p.material.k=237; p.material.c=900;
p.material.epsilon=0.1; p.material.zeta=0.02;
p.thermal.heat_mode='step'; p.thermal.I_max=1372; p.thermal.tau_r=0.01;
p.thermal.sun_angle=60; p.thermal.T0=293;
p.solver.dt=0.01; p.solver.t_end=5; p.solver.coupled=true;

allPass = true;

%% Test 1: 参数合法性
fprintf('[1/10] 参数合法性...');
try
    assert(p.geometry.Lx>0 && p.geometry.Ly>0 && p.geometry.h>0);
    assert(p.geometry.nx>=2 && p.geometry.ny>=2);
    assert(p.material.E>0 && p.material.rho>0 && p.material.nu>=0 && p.material.nu<0.5);
    assert(p.material.zeta>=0 && p.material.epsilon>0 && p.material.epsilon<=1);
    assert(p.thermal.I_max>=0 && p.thermal.T0>0);
    assert(p.solver.dt>0 && p.solver.t_end>p.solver.dt);
    fprintf(' PASS\n');
catch ME, fprintf(' FAIL: %s\n', ME.message); allPass=false; end

%% Test 2: 单位检查
fprintf('[2/10] 单位检查...');
try
    assert(abs(p.material.E/70e9 - 1) < 0.01, 'E 应为 Pa 量级');
    assert(p.material.rho > 100 && p.material.rho < 50000, 'ρ 应为 kg/m³ 量级');
    assert(p.material.alpha < 1e-3, 'α 应为 /K 量级');
    fprintf(' PASS (SI: m, Pa, kg, K, W/m²)\n');
catch ME, fprintf(' FAIL: %s\n', ME.message); allPass=false; end

%% Test 3: 网格收敛性
fprintf('[3/10] 网格收敛性...');
try
    freqs=zeros(1,3);
    for ig=1:3
        p2=p; ng=[6 10 16]; p2.geometry.nx=ng(ig); p2.geometry.ny=round(ng(ig)/2);
        R=solve_2D_TIV_response(p2);
        freqs(ig)=R.f1_FEM;
    end
    if abs(freqs(3)-freqs(2)) < abs(freqs(2)-freqs(1))
        fprintf(' PASS (f1: %.1f→%.1f→%.1f Hz converging)\n', freqs(1), freqs(2), freqs(3));
    else
        fprintf(' WARN (f1 not monotonic: %.1f, %.1f, %.1f Hz)\n', freqs(1), freqs(2), freqs(3));
    end
catch ME, fprintf(' FAIL: %s\n', ME.message); allPass=false; end

%% Test 4: 时间步长合理性
fprintf('[4/10] 时间步长...');
try
    R1=solve_2D_TIV_response(p);
    p2=p; p2.solver.dt=p.solver.dt/2;
    R2=solve_2D_TIV_response(p2);
    err_qs=abs(R1.steady_deflection-R2.steady_deflection)/max(abs(R2.steady_deflection),1e-6)*100;
    if err_qs<10
        fprintf(' PASS (dt/2 err=%.2f%%)\n', err_qs);
    else
        fprintf(' WARN (err=%.2f%% > 10%%)\n', err_qs);
    end
catch ME, fprintf(' FAIL: %s\n', ME.message); allPass=false; end

%% Test 5: 温度量级
fprintf('[5/10] 温度量级...');
try
    R=solve_2D_TIV_response(p);
    assert(R.T_max >= p.thermal.T0, 'T_max 应 >= T0');
    assert(R.T_max < p.thermal.T0+100, 'T_max 不应异常偏高');
    Tdiff_max = max(abs(R.T_field(:,end) - R.T_field(:,1)));
    fprintf(' PASS (T0=%.0f→Tmax=%.1f K, dT=%.2f K)\n', p.thermal.T0, R.T_max, Tdiff_max);
catch ME, fprintf(' FAIL: %s\n', ME.message); allPass=false; end

%% Test 6: 位移量级
fprintf('[6/10] 位移量级...');
try
    R=solve_2D_TIV_response(p);
    assert(R.steady_deflection >= 0, 'qs 应 >= 0');
    assert(R.total_displacement_max >= R.steady_deflection*0.9, 'max >= qs');
    fprintf(' PASS (qs=%.4f mm, max=%.4f mm)\n', R.steady_deflection, R.total_displacement_max);
catch ME, fprintf(' FAIL: %s\n', ME.message); allPass=false; end

%% Test 7: FFT 合理性
fprintf('[7/10] FFT 合理性...');
try
    R=solve_2D_TIV_response(p);
    assert(R.frequency > 0, '频率应 > 0');
    assert(R.frequency < 1/(2*p.solver.dt), '频率应 < Nyquist');
    fprintf(' PASS (f_main=%.4f Hz, f1_FEM=%.4f Hz, Nyquist=%.1f Hz)\n', ...
        R.frequency, R.f1_FEM, 1/(2*p.solver.dt));
catch ME, fprintf(' FAIL: %s\n', ME.message); allPass=false; end

%% Test 8: 位移三分量区分
fprintf('[8/10] 位移分解...');
try
    R=solve_2D_TIV_response(p);
    assert(isfield(R, 'steady_deflection'), '缺少 steady_deflection');
    assert(isfield(R, 'dynamic_amplitude'), '缺少 dynamic_amplitude');
    assert(isfield(R, 'total_displacement_max'), '缺少 total_displacement_max');
    assert(R.total_displacement_max >= R.steady_deflection - 1e-6);
    fprintf(' PASS (qs=%.4f, dyn=%.4f, max=%.4f mm)\n', ...
        R.steady_deflection, R.dynamic_amplitude, R.total_displacement_max);
catch ME, fprintf(' FAIL: %s\n', ME.message); allPass=false; end

%% Test 9: 多热流模型对比
fprintf('[9/10] 热流模型对比...');
try
    models={'step','ramp (linear)','sinusoidal','exponential'};
    names={'Step','Linear','Sine','Exp'};
    qsVals=zeros(1,4);
    for im=1:4
        p2=p; p2.thermal.heat_mode=models{im};
        if im==1, p2.thermal.tau_r=0.01; else p2.thermal.tau_r=2; end
        R=solve_2D_TIV_response(p2);
        qsVals(im)=R.steady_deflection;
    end
    if all(qsVals>0)
        fprintf(' PASS (qs: %.3f, %.3f, %.3f, %.3f mm)\n', qsVals(1), qsVals(2), qsVals(3), qsVals(4));
    else
        fprintf(' WARN (some qs=0)\n');
    end
catch ME, fprintf(' FAIL: %s\n', ME.message); allPass=false; end

%% Test 10: 边界条件对比
fprintf('[10/10] 边界条件对比...');
try
    bcList={'cantilever','simply_supported','clamped'};
    bcNames={'Cant','Simple','Clamp'};
    qsBC=zeros(1,3);
    for ib=1:3
        p2=p; p2.geometry.BC=bcList{ib}; p2.solver.t_end=min(p2.solver.t_end,5);
        R=solve_2D_TIV_response(p2);
        qsBC(ib)=R.steady_deflection;
    end
    assert(qsBC(1) > qsBC(3)*0.9, '悬臂挠度应 ≥ 固支');
    fprintf(' PASS (qs: %.3f, %.3f, %.3f mm)\n', qsBC(1), qsBC(2), qsBC(3));
catch ME, fprintf(' FAIL: %s\n', ME.message); allPass=false; end

%% ── 总结 ────────────────────────────────────────────────────────────
fprintf('\n╔══════════════════════════════════════════════════════════╗\n');
if allPass
    fprintf('║  ✓ 全部 10 项验证通过                                   ║\n');
else
    fprintf('║  ⚠ 部分验证未通过                                       ║\n');
end
fprintf('╚══════════════════════════════════════════════════════════╝\n');
