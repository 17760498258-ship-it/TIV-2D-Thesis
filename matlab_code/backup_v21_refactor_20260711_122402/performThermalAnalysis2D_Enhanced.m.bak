function results = performThermalAnalysis2D_Enhanced(params)
% performThermalAnalysis2D_Enhanced — 二维板热致振动分析后端总入口
%  对应 v20 一维系统: performThermalAnalysis_Enhanced.m (2709行)
%  二维化重写: 基于板半厚 τth, FEM eigs 基频, Kirchhoff 板热弯矩
%
% 输入: params — 来自 GUI buildP() 的统一参数结构体
% 输出: results — 完整结果结构体, 驱动 GUI 13 Tabs + DAF-α + 频域能量
%
% 参考文献:
%   Boley (1956) — 热致振动基础
%   Pandey & Pradyumna (2017) — FEM 板壳热致振动框架
%   Hamza-Cherif & Houmat (2012) — 二维热传导模型
%
% 调用链:
%   GUI → performThermalAnalysis2D_Enhanced(params) → results → showAll(results)

fprintf('\n══════════════════════════════════════════════\n');
fprintf('  performThermalAnalysis2D_Enhanced v1.0\n');
fprintf('  二维板热致振动分析后端引擎\n');
fprintf('══════════════════════════════════════════════\n');
tic_total = tic;

%% ═══════════════════════════════════════════════
%%  Step 0: 参数解析 + 默认值 + 材料处理
%% ═══════════════════════════════════════════════
fprintf('  [Step 0] 参数解析...\n');

% 几何 — 从 GUI params 或直接传入的 plateParams 中提取
if isfield(params,'geometry')
    g = params.geometry; m = params.material; th = params.thermal; s = params.solver;
else
    % 兼容旧格式: 扁平 params
    g.Lx = iif_f(params,'Lx',1.0);  g.Ly = iif_f(params,'Ly',0.5);
    g.h  = iif_f(params,'h',0.005); g.nx = iif_f(params,'nx',10);
    g.ny = iif_f(params,'ny',5);    g.BC = iif_s(params,'BC','cantilever');
    m.E  = iif_f(params,'E',8e9);   m.rho = iif_f(params,'rho',1800);
    m.nu = iif_f(params,'nu',0.3);  m.alpha = iif_f(params,'alpha',40e-6);
    m.k  = iif_f(params,'k',0.6);   m.c    = iif_f(params,'c',1000);
    m.epsilon = iif_f(params,'epsilon',0.7);
    m.zeta    = iif_f(params,'zeta',0.03);
    th.heat_mode = iif_s(params,'heat_mode','step');
    th.I_max   = iif_f(params,'I_max',1400);
    th.tau_r   = iif_f(params,'tau_r',8);
    th.sun_angle = iif_f(params,'sun_angle',60);
    th.T0      = iif_f(params,'T0',293);
    s.dt       = iif_f(params,'dt',0.05);
    s.t_end    = iif_f(params,'t_end',25);
    s.coupled  = iif_f(params,'coupled',true);
end

% 材料温度依赖 (简化处理, 常数属性)
% TODO: 集成 material_database.m
results.params_used = struct('geometry',g,'material',m,'thermal',th,'solver',s);

%% ═══════════════════════════════════════════════
%%  Step 1: 建立二维板模型 + 网格
%% ═══════════════════════════════════════════════
fprintf('  [Step 1] 建立二维板模型...\n');
pp = plate_params('Lx',g.Lx,'Ly',g.Ly,'h',g.h,'nx',g.nx,'ny',g.ny,'BC',g.BC,...
    'E',m.E,'rho',m.rho,'nu',m.nu,'alpha',m.alpha,'k',m.k,'c',m.c,...
    'epsilon',m.epsilon,'zeta',m.zeta,'T0',th.T0,'I_max',th.I_max,...
    'heat_mode',th.heat_mode,'dt',s.dt,'t_end',s.t_end);

results.mesh.X = pp.mesh.X;
results.mesh.Y = pp.mesh.Y;
results.mesh.nodeCoords = pp.mesh.nodeCoords;
results.mesh.elemConn = pp.mesh.elemConn;
results.mesh.nNodes = pp.geom.nNodes;
results.mesh.nDOF = pp.geom.nDOF;
results.mesh.Lx = g.Lx;
results.mesh.Ly = g.Ly;
results.mesh.h  = g.h;

%% ═══════════════════════════════════════════════
%%  Step 2: 生成二维热流 q(t) — 4种模式
%% ═══════════════════════════════════════════════
fprintf('  [Step 2] 生成热流 (%s)...\n', th.heat_mode);
t_vec = 0:pp.solver.dt:pp.solver.t_end;

pFlux.qMax = th.I_max; pFlux.t0 = 0; pFlux.tauRise = th.tau_r;
pFlux.theta = th.sun_angle; pFlux.useCosTheta = true; pFlux.expRatio = 0.982;

% 映射热流模式名
hm_lower = lower(th.heat_mode);
if contains(hm_lower,'ramp')||contains(hm_lower,'linear'), hm='ramp';
elseif contains(hm_lower,'sin'), hm='sinusoidal';
elseif contains(hm_lower,'exp'), hm='exponential';
else hm='step';
end

q_t = heatFluxModel(t_vec, hm, pFlux);

results.heatFlux.modelType = hm;
results.heatFlux.q_t = q_t;
results.heatFlux.qMax = th.I_max;
results.heatFlux.tauRise = th.tau_r;
results.heatFlux.sunAngle = th.sun_angle;
results.time.t  = t_vec;
results.time.dt = s.dt;
results.time.tEnd = s.t_end;

%% ═══════════════════════════════════════════════
%%  Step 3+4+5: 温度场 + 热载荷 + 结构动力学 (统一求解)
%% ═══════════════════════════════════════════════
fprintf('  [Step 3-5] 温度场+热载荷+动力学 (plate_solver_2D_robust)...\n');
sOpt.dt = s.dt; sOpt.t_end = s.t_end;
sOpt.enable_inplane = true; sOpt.enable_radiation = true; sOpt.verbose = true;
solver_result = plate_solver_2D_robust(pp, q_t, t_vec, sOpt);

%% ═══════════════════════════════════════════════
%%  Step 6: 提取关键点响应
%% ═══════════════════════════════════════════════
fprintf('  [Step 6] 提取响应...\n');

w_center = solver_result.w_center;   % mm
w_corner = solver_result.w_corner;   % mm
w_mid    = solver_result.w_mid;      % mm
w_max    = solver_result.w_max;      % mm
nSteps = length(t_vec);
stable_idx = max(1, round(nSteps*0.4)):nSteps;

% 准静态
qs_center = mean(w_center(stable_idx));
qs_corner = mean(w_corner(stable_idx));
qs_max    = mean(w_max(stable_idx));

% 动态分量
dyn_center = w_center - qs_center;
dyn_corner = w_corner - qs_corner;
dyn_amp = (max(w_corner(stable_idx)) - min(w_corner(stable_idx))) / 2;

% DAF (FEM 时域提取)
DAF_center = max(abs(w_center(stable_idx))) / max(abs(qs_center), 1e-9);
DAF_corner = max(abs(w_corner(stable_idx))) / max(abs(qs_corner), 1e-9);
DAF_max_field = max(w_max(stable_idx)) / max(abs(qs_max), 1e-9);

results.displacement.w_center = w_center;
results.displacement.w_corner = w_corner;
results.displacement.w_mid    = w_mid;
results.displacement.w_max    = w_max;
results.displacement.W_field  = solver_result.W_field;  % nNodes×nSteps, m

results.quasiStatic.qs_center = qs_center;
results.quasiStatic.qs_corner = qs_corner;
results.quasiStatic.qs_max    = qs_max;

results.dynamic.dyn_center = dyn_center;
results.dynamic.dyn_corner = dyn_corner;
results.dynamic.dyn_amp    = dyn_amp;

%% ═══════════════════════════════════════════════
%%  Step 7: 温度场结果
%% ═══════════════════════════════════════════════
results.temperature.T_avg   = solver_result.T_field;
results.temperature.T_top   = solver_result.T_top;
results.temperature.T_bot   = solver_result.T_bot;
results.temperature.T_diff  = solver_result.T_diff;
results.temperature.T_max   = solver_result.T_max;
results.temperature.dT_max  = solver_result.T_diff_max;

%% ═══════════════════════════════════════════════
%%  Step 8: 模态分析
%% ═══════════════════════════════════════════════
results.modal.frequencies = solver_result.f_modes;
results.modal.f1 = solver_result.f1_FEM;
if length(solver_result.f_modes) >= 2
    results.modal.f2 = solver_result.f_modes(2);
else
    results.modal.f2 = NaN;
end
if length(solver_result.f_modes) >= 3
    results.modal.f3 = solver_result.f_modes(3);
else
    results.modal.f3 = NaN;
end
results.modal.dampingRatio = m.zeta;

%% ═══════════════════════════════════════════════
%%  Step 8b: 面内热应力 (文献增强 P1)
%%  文献: Pandey & Pradyumna (2017), Hamza-Cherif (2012)
%% ═══════════════════════════════════════════════
fprintf('  [Step 8b] 面内热应力...\n');
try
    stressR = computeThermalStress2D(solver_result.W_field, solver_result.T_field, pp, []);
    results.thermalStress.sigma_xx = stressR.sigma_xx;
    results.thermalStress.sigma_yy = stressR.sigma_yy;
    results.thermalStress.sigma_vm = stressR.sigma_vm;
    results.thermalStress.maxSigma = stressR.maxSigma;
    results.thermalStress.thermalStrain = stressR.thermalStrain;
    fprintf('    max(sigma_vm)=%.2e Pa\n', stressR.maxSigma);
catch ME
    warning('Thermal stress failed: %s', ME.message);
    results.thermalStress = struct('sigma_xx',[],'sigma_yy',[],'sigma_vm',[],'maxSigma',NaN,'thermalStrain',NaN);
end

%% ═══════════════════════════════════════════════
%%  Step 8c: 热屈曲/后屈曲风险 (文献增强 P1)
%%  文献: Pandey & Pradyumna (2017), 丁勇 (2006)
%% ═══════════════════════════════════════════════
fprintf('  [Step 8c] 热屈曲评价...\n');
try
    buckR = evaluateThermalBuckling2D(pp, solver_result.T_field, solver_result.f_modes);
    results.buckling = buckR;
    fprintf('    DeltaT_max=%.2fK, DeltaT_cr=%.2fK, Risk=%s, FreqShift=%.2f%%\n',...
        buckR.DeltaT_max, buckR.DeltaT_cr_est, buckR.riskLevel, buckR.freqShiftEst);
catch ME
    warning('Buckling evaluation failed: %s', ME.message);
    results.buckling = struct('riskLevel','Unknown','isSafe',true);
end

%% ═══════════════════════════════════════════════
%%  Step 9: Boley 参数诊断
%% ═══════════════════════════════════════════════
tau_th  = solver_result.tau_th;
Boley_B = solver_result.Boley_B;
DAF_est = solver_result.DAF_est;
boley_level = solver_result.boley_level;

results.Boley.tau_th     = tau_th;
results.Boley.B          = Boley_B;
results.Boley.DAF_est    = DAF_est;
results.Boley.DAF_actual = DAF_corner;
results.Boley.level      = boley_level;

fprintf('  Boley: tau_th=%.4fs, B=%.2f, DAF_act=%.4f [%s]\n', tau_th, Boley_B, DAF_corner, boley_level);

%% ═══════════════════════════════════════════════
%%  Step 10: DAF-α 分析
%% ═══════════════════════════════════════════════
fprintf('  [Step 10] DAF-α 分析...\n');
try
    tauRiseList = [0.001, 0.01, 0.05, 0.1, 0.5, 1, 3, 5, 8, 15, 30, 60];
    pPlate.Lx=g.Lx; pPlate.Ly=g.Ly; pPlate.h=g.h; pPlate.nx=min(g.nx,8); pPlate.ny=min(g.ny,4);
    pPlate.BC=g.BC; pPlate.E=m.E; pPlate.rho=m.rho; pPlate.nu=m.nu;
    pPlate.alpha_T=m.alpha; pPlate.k=m.k; pPlate.c=m.c;
    pPlate.epsilon=m.epsilon; pPlate.zeta=m.zeta;
    pTherm.I_max=th.I_max; pTherm.sun_angle=th.sun_angle; pTherm.T0=th.T0;
    pTherm.heat_mode = hm;  % 使用用户选择的热流模式
    daOpt.dt=s.dt; daOpt.t_end=min(s.t_end,15);
    daOpt.enable_inplane=true; daOpt.enable_radiation=true; daOpt.verbose=false;
    da = computeDAFAlpha2D(tauRiseList, pPlate, pTherm, daOpt);

    results.DAF.DAF_center  = DAF_center;
    results.DAF.DAF_corner  = DAF_corner;
    results.DAF.DAF_max     = DAF_max_field;
    results.DAF.alpha_th    = da.alpha_th;
    results.DAF.alpha_dyn   = da.alpha_dyn;
    results.DAF.alpha_inplane = tauRiseList / (min(g.Lx,g.Ly)^2 * m.rho * m.c / m.k);
    results.DAF.DAF_scan    = da;
catch ME
    warning('DAF-α scan failed: %s', ME.message);
    results.DAF.DAF_center = DAF_center;
    results.DAF.DAF_corner = DAF_corner;
    results.DAF.DAF_max    = DAF_max_field;
    results.DAF.alpha_th   = NaN;
    results.DAF.alpha_dyn  = NaN;
end

%% ═══════════════════════════════════════════════
%%  Step 11: 频域能量分析
%% ═══════════════════════════════════════════════
fprintf('  [Step 11] 频域能量分析...\n');
try
    sd.t = t_vec; sd.q_heatFlux = q_t; sd.w_center = w_center;
    sd.w_corner = w_corner; sd.modelType = hm;
    fn_list = solver_result.f_modes;
    fn_list = fn_list(~isnan(fn_list) & fn_list > 0);
    if length(fn_list) < 1, fn_list = solver_result.f1_FEM; end
    mp.naturalFrequencies = fn_list(1:min(3,end))';
    mp.dampingRatio = m.zeta;
    fr = computeFrequencyEnergy2D(sd, mp, struct('deltaF_frac',0.15,'verbose',false));

    results.frequency.f_axis        = fr.f_axis;
    results.frequency.spectrum_q    = fr.spectrum_q;
    results.frequency.spectrum_wc   = fr.spectrum_wc;
    results.frequency.naturalFreqs  = fr.naturalFrequencies;
    results.energy.E_input_total    = fr.E_total_input;
    results.energy.E_near_f1_input  = fr.E_near_fi_input(1);
    results.energy.E_response_total  = NaN;  % from spectrum_wc integration
    results.energy.energyRatio_input_near_f1   = fr.energyRatio_input_near_fi(1);
    results.energy.energyRatio_response_near_f1 = fr.energyRatio_response_near_fi(1);
    results.energy.modalEfficiency  = fr.modalEfficiency;
    results.energy.freqResult       = fr;
catch ME
    warning('Frequency energy analysis failed: %s', ME.message);
    results.frequency = struct('f_axis',[],'spectrum_q',[],'spectrum_wc',[],'naturalFreqs',NaN);
    results.energy = struct('E_input_total',NaN,'energyRatio_input_near_f1',NaN);
end

%% ═══════════════════════════════════════════════
%%  Step 11b: DAF-α 三区间判据
%% ═══════════════════════════════════════════════
fprintf('  [Step 11b] DAF-α 三区间判据...\n');
try
    critCfg = struct('alphaFastLimit',2.0,'alphaSlowLimit',10.0,...
        'DAFHighLimit',1.15,'energyHighLimit',5.0);
    crit = classifyDAFAlphaRegime2D(results.DAF, results.energy, critCfg, th.tau_r);
    results.criterion = crit;
    fprintf('    Regime %d: %s\n', crit.regimeID, crit.regimeNameCN);
catch ME
    warning('Criterion classification failed: %s', ME.message);
    results.criterion = struct('regimeID',0,'regimeName','Unknown');
end

%% ═══════════════════════════════════════════════
%%  Step 12: FFT 频谱 (向后兼容 v20 results 格式)
%% ═══════════════════════════════════════════════
results.fft.freq     = solver_result.f_fft;
results.fft.P1       = solver_result.P1;
results.fft.f_main   = solver_result.f_main;
results.fft.f1_FEM   = solver_result.f1_FEM;

%% ═══════════════════════════════════════════════
%%  Step 13: 验证检查
%% ═══════════════════════════════════════════════
fprintf('  [Step 13] 验证检查...\n');
v.nan_w = any(isnan(w_center));
v.nan_T = any(isnan(solver_result.T_field(:)));
v.inf_w = any(isinf(w_center));
v.ok_daf = DAF_corner >= 1.0 && DAF_corner < 100;
v.ok_temp = solver_result.T_diff_max > 0;
v.ok_disp = solver_result.max_total > 0;
v.warnings = {};

if v.nan_w, v.warnings{end+1} = 'NaN detected in w_center'; end
if v.nan_T, v.warnings{end+1} = 'NaN detected in temperature field'; end
if ~v.ok_daf, v.warnings{end+1} = sprintf('DAF=%.4f out of reasonable range', DAF_corner); end
if isempty(v.warnings), v.warnings{1} = 'All checks passed'; end

results.validation = v;

%% ═══════════════════════════════════════════════
%%  Step 14: 元数据
%% ═══════════════════════════════════════════════
results.elapsed_total = toc(tic_total);
results.timestamp = datestr(now);
results.solver_version = 'performThermalAnalysis2D_Enhanced v1.0';
results.pp = pp;  % 内部 plate_params

fprintf('  All steps complete. Elapsed: %.2f s\n', results.elapsed_total);
fprintf('  qs_corner=%.2f mm | DAF=%.4f | dT_max=%.4f K | f1=%.3f Hz\n',...
    qs_corner, DAF_corner, solver_result.T_diff_max, solver_result.f1_FEM);
fprintf('══════════════════════════════════════════════\n');
end

%% ── 辅助函数 ──────────────────────────────────────────────────
function v = iif_f(params, field, default)
    if isfield(params,field), v = params.(field); else v = default; end
end
function v = iif_s(params, field, default)
    if isfield(params,field), v = params.(field); else v = default; end
end
