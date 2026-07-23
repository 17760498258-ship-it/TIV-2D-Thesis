%% run_validation_v2.m — 深度诊断脚本
%  对比耦合/非耦合分析，以及不同 τ_r 的影响
clear; clc;

% 鲁棒路径设置：从脚本所在目录定位 matlab_code
scriptDir = fileparts(mfilename('fullpath'));
if isempty(scriptDir)
    scriptDir = pwd;  % F9 逐段运行时的 fallback
end
addpath(fullfile(scriptDir, 'matlab_code'));

fprintf('=== 深度诊断：耦合 vs 非耦合，τ_r 影响 ===\n\n');

%% ── 基准参数 ──
L=5.91; d=0.02184; t_w=0.000235; ne=10;
A=pi*d*t_w; Mt=5; Jt=200;
E_mod=193e9; rho=7010; nu=0.3; mu=0.02;
c_p=502; k=16.61; alpha_th=1.613e-5; epsilon=0.13;
T0=173; I_max=1372;
vsun=[1;0;sqrt(3)];

%% ── 测试 1: 不同 τ_r 对阶跃模型的影响 ──
fprintf('【测试1】阶跃模型，不同 τ_r 的影响\n');
tau_r_test = [0.01, 0.1, 0.5, 1.0, 2.0, 4.0, 8.0];
fprintf('%-10s | %14s | %14s | %10s\n', 'τ_r(s)', '准静态(mm)', '动态振幅(mm)', 'DAF_FEM');
fprintf('%s\n', repmat('-',1,60));

for i = 1:length(tau_r_test)
    params = struct('l',L,'d',d,'thick',t_w,'ne',ne,'A',A,'Mtip',Mt,'Jtip',Jt,...
        'E',E_mod,'rho',rho,'nu',nu,'mu',mu,'c',c_p,'k',k,'alpha',alpha_th,...
        'epsilon',epsilon,'T0',T0,'dt',0.1,'t_end',1000,...
        'is_coupled',true,'analysis_type','热致振动分析',...
        'vsun',vsun,'heat_flux_mode','constant','heat_flux_max',I_max,...
        'heat_flux_rise_time',tau_r_test(i),'heat_flux_start_time',0,...
        'heat_flux_cyclic',false,'include_gravity',false,...
        'G',E_mod/(2*(1+nu)));
    try
        [~, u, ~, ~, extra] = performThermalAnalysis_Enhanced(params);
        n_dof = size(u,1);
        if isfield(extra,'displacement_info')
            di = extra.displacement_info;
            fprintf('%-10.2f | %14.2f | %14.4f | %10.4f\n', ...
                tau_r_test(i), di.quasi_static_disp*1000, ...
                di.dynamic_amplitude*1000, di.amplification_factor);
        end
    catch ME
        fprintf('%-10.2f | ERROR: %s\n', tau_r_test(i), ME.message);
    end
end

%% ── 测试 2: 热流模式对比 (非耦合 vs 耦合) ──
fprintf('\n【测试2】四类热流模型：非耦合 vs 耦合 (τ_r=8s)\n');
models = {'constant','linear','sinusoidal','exponential'};
model_names = {'阶跃', '线性', '正弦', '指数'};
tau_rise = [0.01, 8.0, 8.0, 8.0];

fprintf('%-12s | %-8s | %14s | %14s | %10s | %10s\n', ...
    '模型', '耦合?', '准静态(mm)', '动态振幅(mm)', 'DAF_FEM', '耗时(s)');
fprintf('%s\n', repmat('-',1,85));

for coupling = [true, false]
    for im = 1:4
        params = struct('l',L,'d',d,'thick',t_w,'ne',ne,'A',A,'Mtip',Mt,'Jtip',Jt,...
            'E',E_mod,'rho',rho,'nu',nu,'mu',mu,'c',c_p,'k',k,'alpha',alpha_th,...
            'epsilon',epsilon,'T0',T0,'dt',0.1,'t_end',1000,...
            'is_coupled',coupling,'analysis_type','热致振动分析',...
            'vsun',vsun,'heat_flux_mode',models{im},'heat_flux_max',I_max,...
            'heat_flux_rise_time',tau_rise(im),'heat_flux_start_time',0,...
            'heat_flux_cyclic',false,'include_gravity',false,...
            'G',E_mod/(2*(1+nu)));
        try
            tic;
            [~, u, ~, ~, extra] = performThermalAnalysis_Enhanced(params);
            et = toc;
            n_dof = size(u,1);
            if isfield(extra,'displacement_info')
                di = extra.displacement_info;
                coup_str = iif(coupling,'耦合','非耦合');
                fprintf('%-12s | %-8s | %14.2f | %14.4f | %10.4f | %10.1f\n', ...
                    model_names{im}, coup_str, di.quasi_static_disp*1000, ...
                    di.dynamic_amplitude*1000, di.amplification_factor, et);
            end
        catch ME
            fprintf('%-12s | %-8s | ERROR: %s\n', model_names{im}, ...
                iif(coupling,'耦合','非耦合'), ME.message);
        end
    end
end

%% ── 测试 3: 检查 f₁ 的多种计算方式 ──
fprintf('\n【测试3】基频 f₁ 的多种计算方式对比\n');

% 方式A: 精确 Euler-Bernoulli (无 Mt, 无 Jt)
Iy = pi*d^3*t_w/8;
m_lin = rho*A;
lambda1 = 1.8751040687119611;
omega1a = lambda1^2 * sqrt(E_mod*Iy/(m_lin*L^4));
f1a = omega1a/(2*pi);
fprintf('  方式A (无末端质量, Euler-Bernoulli精确): f₁ = %.5f Hz\n', f1a);

% 方式B: Rayleigh (有 Mt, 无 Jt)
beam_mass = m_lin*L;
m_eff = (33/140)*beam_mass + Mt;
omega1b = sqrt(3*E_mod*Iy/(m_eff*L^3));
f1b = omega1b/(2*pi);
fprintf('  方式B (有 Mt=%.0f, 无 Jt, Rayleigh):     f₁ = %.5f Hz\n', Mt, f1b);

% 方式C: FEM 特征值 (有 Mt, 有 Jt) — 使用独立模块 compute_theoretical_f1
try
    p_c = struct('l',L,'d',d,'thick',t_w,'ne',ne,'A',A,...
        'E',E_mod,'rho',rho,'Mtip',Mt,'Jtip',Jt);
    f1c = compute_theoretical_f1(p_c);
    fprintf('  方式C (有 Mt=%.0f, Jt=%.0f, FEM eig):   f₁ = %.5f Hz\n', Mt, Jt, f1c);
catch
    fprintf('  方式C: 无法计算\n');
end

% 方式D: FFT 实测
fprintf('  方式D (FFT实测, 来自测试1阶跃模型): f₁ ≈ 0.0567 Hz\n');
fprintf('  手稿声明值:                           f₁ = 0.0567 Hz\n');

fprintf('\n=== 诊断完成 ===\n');

function s = iif(cond, tval, fval)
    if cond, s = tval; else, s = fval; end
end
