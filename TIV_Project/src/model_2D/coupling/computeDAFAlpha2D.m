function result = computeDAFAlpha2D(tauRiseList, plateParams, thermalParams, solverOptions)
% computeDAFAlpha2D — 二维板结构 DAF-α 分析 (基于真实FEM计算)
%
%  基于文献: Boley (1956) DAF框架, Bicer et al. (2022) 多热流模式
%  与一维 v20 的区别: 本函数通过运行二维板 FEM 求解器获得真实 DAF,
%  而非使用频谱衰减因子近似。α 使用板厚特征时间 τ_th = ρc(h/2)²/k。
%
% 输入:
%   tauRiseList   — 热流上升时间向量 (s), 例如 [0.01, 0.1, 1, 10, 100]
%   plateParams   — 板参数结构体 (传入 plate_params 的 key-value):
%     .Lx, .Ly, .h, .nx, .ny, .BC, .E, .rho, .nu, .alpha_T, .k, .c, .epsilon, .zeta
%   thermalParams — 热环境参数:
%     .I_max, .heat_mode ('step'|'ramp'|'sinusoidal'|'exponential')
%     .sun_angle (deg), .T0 (K)
%   solverOptions — 求解参数:
%     .dt, .t_end, .enable_inplane (默认 true)
%
% 输出 result 结构体:
%   .tauRiseList    — 输入的 tauRise 列表
%   .f1_FEM         — FEM 基频 (Hz)
%   .tau_th         — 热特征时间 τ_th = ρc(h/2)²/k (s)
%   .T1             — 结构固有周期 T₁ = 1/f₁ (s)
%   .alpha_th       — α_th = tauRise / τ_th (基于热扩散)
%   .alpha_dyn      — α_dyn = tauRise / T₁ (基于结构周期)
%   .DAF_corner     — 角点 DAF = max|w_corner|/|w_corner^qs|
%   .DAF_center     — 中心 DAF
%   .DAF_max        — 全场最大 DAF
%   .qs_corner      — 角点准静态挠度 (mm)
%   .peakDyn_corner — 角点峰值动态位移 (mm)
%   .maxTotal_corner— 角点最大总位移 (mm)
%   .T_max_list     — 各工况最高温度 (K)
%   .dT_max_list    — 各工况最大板厚温差 (K)
%   .Boley_B        — Boley 参数
%   .DAF_est        — 频域估计 DAF (基于 daf_f_spectral)
%   .modelType      — 热流模型类型
%   .description    — 说明文字

fprintf('\n══════════════════════════════════════════════\n');
fprintf('  computeDAFAlpha2D — 二维板 DAF-α 分析\n');
fprintf('  基于真实 FEM 计算 (非频谱估计)\n');
fprintf('══════════════════════════════════════════════\n');

%% ── 参数解析 ──────────────────────────────────────────────────────
if nargin < 4, solverOptions = struct(); end
if ~isfield(solverOptions,'dt'),              solverOptions.dt = 0.05; end
if ~isfield(solverOptions,'t_end'),           solverOptions.t_end = 30; end
if ~isfield(solverOptions,'enable_inplane'),  solverOptions.enable_inplane = true; end
if ~isfield(solverOptions,'enable_radiation'),solverOptions.enable_radiation = true; end
if ~isfield(solverOptions,'verbose'),         solverOptions.verbose = false; end

heat_mode = thermalParams.heat_mode;
if ~ismember(heat_mode, {'step','ramp','sinusoidal','exponential'})
    heat_mode = 'ramp';  % 默认斜坡
end

%% ── Step 1: 建立板模型 ────────────────────────────────────────────
pp = plate_params(...
    'Lx',plateParams.Lx,'Ly',plateParams.Ly,'h',plateParams.h,...
    'nx',plateParams.nx,'ny',plateParams.ny,'BC',plateParams.BC,...
    'E',plateParams.E,'rho',plateParams.rho,'nu',plateParams.nu,...
    'alpha',plateParams.alpha_T,'k',plateParams.k,'c',plateParams.c,...
    'epsilon',plateParams.epsilon,'zeta',plateParams.zeta,...
    'T0',thermalParams.T0,'I_max',thermalParams.I_max,...
    'heat_mode',heat_mode,...
    'dt',solverOptions.dt,'t_end',solverOptions.t_end);

%% ── Step 2: 计算特征参数 ──────────────────────────────────────────
h = plateParams.h;
rho_val = plateParams.rho;
c_val = plateParams.c;
k_val = plateParams.k;

% 板热特征时间 (板半厚): τ_th = ρc(h/2)²/k
tau_th = rho_val * c_val * (h/2)^2 / k_val;

% 先用阶跃热流运行一次获得基频
fprintf('  计算基频 (阶跃热流基准运行)...\n');
tv0 = 0:pp.solver.dt:min(5, pp.solver.t_end);
p_flux.qMax = thermalParams.I_max; p_flux.t0 = 0; p_flux.tauRise = 0.01;
p_flux.theta = thermalParams.sun_angle;
I0 = heatFluxModel(tv0, 'step', p_flux);
try
    r0 = plate_solver_2D_robust(pp, I0, tv0, solverOptions);
    f1_FEM = r0.f1_FEM;
catch
    f1_FEM = NaN;
end

T1 = 1 / max(f1_FEM, 1e-6);  % 结构固有周期 (s)

% Boley 参数 (阶跃基线)
if ~isnan(f1_FEM)
    Boley_B = tau_th * 2 * pi * f1_FEM;
else
    Boley_B = NaN;
end

fprintf('  h=%.1fmm, k=%.1fW/mK, τ_th=%.4fs, f₁=%.4fHz, T₁=%.4fs, B=%.2f\n',...
    h*1000, k_val, tau_th, f1_FEM, T1, Boley_B);

%% ── Step 3: 扫描 tauRise ──────────────────────────────────────────
nTau = length(tauRiseList);
fprintf('  扫描 %d 个 tauRise 值 (%s 热流)...\n', nTau, heat_mode);

% 预分配
DAF_corner = zeros(1, nTau);
DAF_center = zeros(1, nTau);
DAF_max    = zeros(1, nTau);
qs_corner  = zeros(1, nTau);
peakDyn_corner = zeros(1, nTau);
maxTotal_corner = zeros(1, nTau);
T_max_list = zeros(1, nTau);
dT_max_list = zeros(1, nTau);
DAF_est_list = zeros(1, nTau);
elapsed_list = zeros(1, nTau);

for iTau = 1:nTau
    tauR = tauRiseList(iTau);
    fprintf('    tauRise=%.4fs...', tauR);

    % 构建热流
    p_flux_i = p_flux;
    p_flux_i.tauRise = tauR;

    % 对于阶跃热流模式，tauRise 仅用于 DAF-α 分类标记
    % 实际仍使用阶跃热流
    if strcmp(heat_mode, 'step')
        I_sun = heatFluxModel(tv0, 'step', p_flux_i);
    else
        I_sun = heatFluxModel(tv0, heat_mode, p_flux_i);
    end

    % 运行求解
    try
        r = plate_solver_2D_robust(pp, I_sun, tv0, solverOptions);

        % 提取 DAF
        nSteps = length(r.t);
        ss = max(1, round(nSteps*0.4)):nSteps;

        % 角点
        qs_c = mean(r.w_corner(ss));
        qs_corner(iTau) = qs_c;
        peakDyn_corner(iTau) = max(abs(r.w_corner(ss) - qs_c));
        maxTotal_corner(iTau) = max(abs(r.w_corner(ss)));

        if abs(qs_c) > 1e-9
            DAF_corner(iTau) = max(abs(r.w_corner(ss))) / abs(qs_c);
        else
            DAF_corner(iTau) = 1.0;
        end

        % 中心
        qs_ctr = mean(r.w_center(ss));
        if abs(qs_ctr) > 1e-9
            DAF_center(iTau) = max(abs(r.w_center(ss))) / abs(qs_ctr);
        else
            DAF_center(iTau) = 1.0;
        end

        % 全场最大
        qs_field = mean(r.w_max(ss));
        if abs(qs_field) > 1e-9
            DAF_max(iTau) = max(r.w_max(ss)) / abs(qs_field);
        else
            DAF_max(iTau) = 1.0;
        end

        T_max_list(iTau) = r.T_max;
        dT_max_list(iTau) = r.T_diff_max;
        elapsed_list(iTau) = r.elapsed;

        % 频域估计 DAF (用于对比验证)
        if ~isnan(f1_FEM)
            omega1 = 2*pi*f1_FEM;
            x_val = omega1 * tauR;
            f_val = daf_f_spectral(x_val, heat_mode, plateParams.zeta);
            DAF_est_list(iTau) = 1 + f_val / sqrt(f_val^2 + Boley_B^2);
        end

        fprintf(' qs=%.3f, DAF_c=%.4f, DAF_est=%.4f, t=%.2fs\n',...
            qs_c, DAF_corner(iTau), DAF_est_list(iTau), r.elapsed);

    catch ME
        fprintf(' FAILED: %s\n', ME.message);
        DAF_corner(iTau) = NaN;
        DAF_center(iTau) = NaN;
        DAF_max(iTau) = NaN;
        qs_corner(iTau) = NaN;
    end
end

%% ── Step 4: 计算 α ─────────────────────────────────────────────────
alpha_th  = tauRiseList / tau_th;  % 基于热扩散时间
alpha_dyn = tauRiseList / T1;      % 基于结构固有周期

%% ── Step 5: 打包输出 ──────────────────────────────────────────────
result = struct();
result.tauRiseList    = tauRiseList;
result.f1_FEM         = f1_FEM;
result.tau_th         = tau_th;
result.T1             = T1;
result.Boley_B        = Boley_B;
result.alpha_th       = alpha_th;
result.alpha_dyn      = alpha_dyn;
result.DAF_corner     = DAF_corner;
result.DAF_center     = DAF_center;
result.DAF_max        = DAF_max;
result.DAF_est        = DAF_est_list;
result.qs_corner      = qs_corner;
result.peakDyn_corner = peakDyn_corner;
result.maxTotal_corner = maxTotal_corner;
result.T_max_list     = T_max_list;
result.dT_max_list    = dT_max_list;
result.elapsed_list   = elapsed_list;
result.modelType      = heat_mode;
result.pp             = pp;
result.description    = sprintf([...
    '2D Plate DAF-alpha Analysis\n',...
    '  Plate: %.2fx%.2f m, h=%.1f mm, BC: %s\n',...
    '  Material: E=%.0fGPa, k=%.2fW/mK, alpha_T=%.1e/K\n',...
    '  Heat flux: %s, I_max=%.0f W/m^2\n',...
    '  tau_th=%.4f s, f1=%.4f Hz, B=%.2f\n',...
    '  alpha_th = tauRise/tau_th, alpha_dyn = tauRise/T1'],...
    pp.geom.Lx, pp.geom.Ly, pp.geom.h*1000, pp.bc.type,...
    pp.matl.E/1e9, pp.matl.k, pp.matl.alpha,...
    heat_mode, thermalParams.I_max,...
    tau_th, f1_FEM, Boley_B);

fprintf('  DAF-alpha 分析完成!\n');
fprintf('  tau_th=%.4fs, f1=%.4fHz, B=%.2f\n', tau_th, f1_FEM, Boley_B);
fprintf('══════════════════════════════════════════════\n');
end
