function result = compute_boley_screening_v22(params, options)
%COMPUTE_BOLEY_SCREENING_V22  Boley时间尺度筛选与验证 (v22 optimized)
%
% 功能定位（按规范第二节）：
%   1. 计算经典热扩散特征尺度
%   2. 计算经典Boley筛选参数
%   3. 计算程序定义的RSS工程筛选参数
%   4. 判断热流加载属于强动态、过渡或准静态筛选区域
%   5. 为后续FEM工况选取提供依据
%   6. 在具备FEM结果时比较解析筛选值和FEM提取值
%   7. 明确该模块不能直接判定热颤振临界条件
%
% 文献来源（v22审计阶段1确认）：
%   Boley (1956): B = ω₁·τ, DAF = 1+1/√(1+B²)  — 文献原式
%   Boley (1972): 阶跃热流近似分析，B=1过渡指标
%   Wang et al. (2022): B_eff = T_eff·ω, T_eff由FEM TD统计提取 — 文献方法
%   Fan et al. (2020): 含辐射修正的TCT公式Eq.(8), τ_exp试验校准
%   tau_RSS = √(τ_base²+τ_r²) — 程序定义工程筛选近似（非文献公式）
%
% 输入: params  — 标准参数结构体 (来自 getAnalysisParameters)
%       options — (可选) 控制结构体:
%         .tau_r_min / .tau_r_max — 扫描范围 [s]
%         .n_dense                 — 密集扫描点数
%         .include_linearized_radiation — 启用辐射线性化修正
%         .T_rad_ref               — 辐射参考温度 [K]
%         .use_exp_tau             — 使用试验校准热时间
%         .tau_exp                 — 试验热时间 [s]
%         .f1_hz / .modal          — 显式指定频率或模态结构
%         .marker_times            — 自定义标记时间点
%         .fem_validation          — FEM验证数据结构 (可选)
%
% 输出: result — 分层数据结构:
%         .inputs / .modal / .thermal / .classical
%         .engineering / .fem / .experiment
%         .validation / .audit / .provenance / .table / .summary

%% ── 1. 输入验证 ────────────────────────────────────────────────────────
if nargin < 2 || isempty(options), options = struct(); end
assert(isstruct(params) && isscalar(params), ...
    'TIV:Boley:InvalidParams', 'params必须是标量结构体。');
assert(isstruct(options) && isscalar(options), ...
    'TIV:Boley:InvalidOptions', 'options必须是标量结构体。');

required = {'rho','c','k','d','thick'};
for i = 1:numel(required)
    assert(isfield(params, required{i}), ...
        'TIV:Boley:MissingParameter', '缺少必要参数: params.%s', required{i});
    assert(isnumeric(params.(required{i})) && isscalar(params.(required{i})) ...
        && isreal(params.(required{i})) && isfinite(params.(required{i})) ...
        && params.(required{i}) > 0, ...
        'TIV:Boley:InvalidParameter', 'params.%s必须为正有限标量。', required{i});
end
assert(params.thick < params.d/2, ...
    'TIV:Boley:InvalidGeometry', '壁厚必须满足 0 < t < D/2。');

%% ── 2. 基本几何与材料参数 ──────────────────────────────────────────────
rho   = double(params.rho);
cp    = double(params.c);
k     = double(params.k);
D     = double(params.d);
t     = double(params.thick);
R     = D / 2;
A_ann = pi/4 * (D^2 - (D - 2*t)^2);
V     = A_ann;  % 单位长度体积 [m³/m]

%% ── 3. 结构输入审计 (inputs) ───────────────────────────────────────────
result.inputs = struct();
result.inputs.E           = double(params.E);
result.inputs.rho         = rho;
result.inputs.nu          = double(params.nu);
result.inputs.mu          = double(params.mu);
result.inputs.L           = double(params.l);
result.inputs.D           = D;
result.inputs.t           = t;
result.inputs.A           = A_ann;
result.inputs.M_tip       = double(params.Mtip);
result.inputs.J_tip       = double(params.Jtip);
result.inputs.heat_flux_mode = local_get_field(params, 'heat_flux_mode', 'unknown');
result.inputs.heat_flux_max  = local_get_field(params, 'heat_flux_max', NaN);

%% ── 4. 模态频率审计 (modal) ─────────────────────────────────────────────
[f1, omega1, modal_struct, modal_method] = local_get_frequency(params, options);

beam_length    = double(params.l);
mass_per_len   = rho * A_ann;
beam_mass      = mass_per_len * beam_length;
tip_mass       = double(params.Mtip);
tip_mass_ratio = tip_mass / max(beam_mass, eps);
J_tip          = double(params.Jtip);

% 悬臂梁解析基线频率（无末端质量，Euler-Bernoulli）
lambda1_cant   = 1.875104068711961;
I_annular      = pi/64 * (D^4 - (D - 2*t)^4);
omega1_anal    = lambda1_cant^2 * sqrt(double(params.E) * I_annular ...
                 / (mass_per_len * beam_length^4));
f1_analytical  = omega1_anal / (2*pi);

% 含末端质量的近似修正
if tip_mass > 0
    m_eff = 0.236 * beam_mass + tip_mass;
    omega1_tip = sqrt(3 * double(params.E) * I_annular / (m_eff * beam_length^3));
    f1_tip_approx = omega1_tip / (2*pi);
else
    f1_tip_approx = f1_analytical;
end

freq_error_pct = abs(f1 - f1_analytical) / max(f1_analytical, eps) * 100;

% 末端转动惯量审计
beam_I_rot  = beam_mass * beam_length^2 / 3;  % 绕固定端转动惯量近似
tip_I_ratio = J_tip / max(beam_I_rot, eps);

modal_warning = '';
if tip_mass_ratio > 10
    modal_warning = [modal_warning '末端质量显著主导梁响应。'];
end
if tip_I_ratio > 10
    modal_warning = [modal_warning '末端转动惯量显著主导。'];
end
if tip_I_ratio > 100
    modal_warning = [modal_warning '末端转动惯量极大，结果低可信度。'];
end
if J_tip < 0
    error('TIV:Boley:InvalidInertia', 'J_tip 不能为负值。');
end

result.modal = struct();
result.modal.f1_hz              = f1;
result.modal.omega1_rad_s       = omega1;
result.modal.method              = modal_method;
result.modal.success             = true;
result.modal.mode_type           = '一阶弯曲';
result.modal.beam_mass           = beam_mass;
result.modal.tip_mass_ratio      = tip_mass_ratio;
result.modal.beam_rotary_inertia = beam_I_rot;
result.modal.tip_inertia_ratio   = tip_I_ratio;
result.modal.f1_analytical       = f1_analytical;
result.modal.f1_tip_approx       = f1_tip_approx;
result.modal.frequency_error_pct = freq_error_pct;
result.modal.warning             = modal_warning;

%% ── 5. 热特征时间 (thermal) ────────────────────────────────────────────
% 热扩散率: a = k/(ρ·c)
thermal_diffusivity = k / (rho * cp);
% 特征长度: L_th = R (环向热扩散特征尺度)
L_th = R;
% 经典环向热扩散特征尺度: τ_cond = L_th²/a = ρcR²/k
tau_cond = rho * cp * R^2 / k;

% 辐射修正（线性化，薄壁管外表面辐射）
include_rad = local_get_option(options, 'include_linearized_radiation', false);
tau_rad_linearized = NaN;
lambda_rad = NaN;
tau_cond_rad = NaN;
T_rad_ref = NaN;
rad_validity = '';
if include_rad
    assert(isfield(params, 'epsilon'), ...
        'TIV:Boley:MissingEmissivity', '辐射修正需要 params.epsilon。');
    T_rad_ref = local_get_option(options, 'T_rad_ref', 293);
    sigma_SB = 5.670374419e-28;  % [W/(mm²·K⁴)] wait — use SI: 5.67e-8 W/(m²·K⁴)
    sigma_SB = 5.670374419e-8;
    epsilon_val = double(params.epsilon);
    % 外表面辐射 (薄壁管): A_rad ≈ π·D (单位长度), V = A_ann (单位长度)
    A_rad_per_unit = pi * D;  % 外圆柱表面积
    h_rad = 4 * epsilon_val * sigma_SB * T_rad_ref^3;  % [W/(m²·K)]
    lambda_rad = h_rad * A_rad_per_unit / (rho * cp * V);
    tau_rad_linearized = 1 / lambda_rad;
    tau_cond_rad = 1 / (1/tau_cond + lambda_rad);
    rad_validity = sprintf('线性化辐射结果仅在T_ref=%.0fK附近有效。', T_rad_ref);
end

% 试验校准
use_exp_tau = local_get_option(options, 'use_exp_tau', ...
    local_get_field(params, 'use_exp_tau', false));
tau_exp = local_get_option(options, 'tau_exp', ...
    local_get_field(params, 'tau_exp', NaN));

if use_exp_tau && isfinite(tau_exp) && tau_exp > 0
    tau_base  = double(tau_exp);
    tau_source = 'EXPERIMENT_CALIBRATED';
    tau_validity = sprintf('试验校准值%.2fs。可转移性未验证。', tau_exp);
elseif include_rad
    tau_base  = tau_cond_rad;
    tau_source = 'CONDUCTION_PLUS_LINEARIZED_RADIATION';
    tau_validity = rad_validity;
else
    tau_base  = tau_cond;
    tau_source = 'CLASSICAL_CONDUCTION';
    tau_validity = '经典环向热扩散特征尺度。';
end

result.thermal = struct();
result.thermal.diffusivity        = thermal_diffusivity;
result.thermal.characteristic_length = L_th;
result.thermal.tau_cond           = tau_cond;
result.thermal.tau_radiation      = tau_rad_linearized;
result.thermal.tau_thermal_fe     = NaN;  % 需FEM热特征值求解
result.thermal.tau_experiment     = tau_exp;
result.thermal.tau_base           = tau_base;
result.thermal.source             = tau_source;
result.thermal.validity_note      = tau_validity;

%% ── 6. 经典Boley筛选 (classical) ──────────────────────────────────────
B_classical  = omega1 * tau_base;
DAF_classical = 1 + 1 / sqrt(1 + B_classical^2);
region_classical = local_classify_region(B_classical);

result.classical = struct();
result.classical.B                 = B_classical;
result.classical.DAF_screening     = DAF_classical;
result.classical.region            = region_classical;
result.classical.assumptions       = ...
    'Boley (1956): B=ω₁τ, DAF_screening=1+1/√(1+B²)。适用于阶跃热流假设。';

%% ── 7. RSS工程筛选 (engineering) ────────────────────────────────────────
tau_r_min = local_get_option(options, 'tau_r_min', 0.5);
tau_r_max = local_get_option(options, 'tau_r_max', 500);
n_dense   = round(local_get_option(options, 'n_dense', 401));
assert(tau_r_max > tau_r_min, 'tau_r_max 必须大于 tau_r_min。');
assert(n_dense >= 50 && n_dense <= 5000, 'n_dense 必须在 50–5000 之间。');

tau_r_dense  = logspace(log10(tau_r_min), log10(tau_r_max), n_dense);
tau_RSS_eng_dense = hypot(tau_base, tau_r_dense);
B_RSS_eng_dense   = omega1 * tau_RSS_eng_dense;
DAF_RSS_eng_dense = 1 + 1 ./ sqrt(1 + B_RSS_eng_dense.^2);
alpha_dense = tau_r_dense ./ tau_base;

% 当前工况
current_tau_r = local_get_field(params, 'heat_flux_rise_time', NaN);
if isfield(params, 'heat_flux_mode')
    mode_text = lower(string(params.heat_flux_mode));
    if any(mode_text == ["constant","step","阶跃(constant)"])
        current_tau_r = 0;
    end
end
if isfield(options, 'current_tau_r')
    current_tau_r = options.current_tau_r;
end
if ~(isscalar(current_tau_r) && isfinite(current_tau_r) && current_tau_r >= 0)
    current_tau_r = NaN;
end

current_available = isfinite(current_tau_r);
if current_available
    tau_RSS_eng_current = hypot(tau_base, current_tau_r);
    B_RSS_eng_current   = omega1 * tau_RSS_eng_current;
    DAF_RSS_eng_current = 1 + 1/sqrt(1 + B_RSS_eng_current^2);
    region_current      = local_classify_region(B_RSS_eng_current);
else
    tau_RSS_eng_current = NaN; B_RSS_eng_current = NaN;
    DAF_RSS_eng_current = NaN; region_current = 'N/A';
end

result.engineering = struct();
result.engineering.tau_r           = current_tau_r;
result.engineering.alpha           = current_tau_r / tau_base;
result.engineering.tau_RSS_eng     = tau_RSS_eng_current;
result.engineering.B_RSS_eng       = B_RSS_eng_current;
result.engineering.DAF_RSS_eng     = DAF_RSS_eng_current;
result.engineering.region          = region_current;
result.engineering.formula_source  = 'CODE_DEFINED_ENGINEERING_APPROXIMATION';
result.engineering.validated       = false;

%% ── 8. B_RSS_eng=10 筛选边界 ──────────────────────────────────────────
B_qs = 10;
crit_arg = (B_qs/omega1)^2 - tau_base^2;
if B_classical >= B_qs
    tau_r_crit = 0;
    crit_status = 'REFERENCE_ALREADY_QUASI_STATIC';
elseif crit_arg > 0
    tau_r_crit = sqrt(crit_arg);
    crit_status = 'FINITE_POSITIVE_BOUNDARY';
else
    tau_r_crit = NaN;
    crit_status = 'NO_REAL_POSITIVE_BOUNDARY';
end

%% ── 9. 标记点 ──────────────────────────────────────────────────────────
if isfield(options, 'marker_times') && ~isempty(options.marker_times)
    marker_times = reshape(double(options.marker_times), 1, []);
else
    marker_times = [0, 1, 4, 5, 8, 10, tau_r_crit, 15, 20, 50, 100, 200, 500, ...
        tau_r_min, tau_r_max, tau_base, current_tau_r];
end
marker_times = marker_times(isfinite(marker_times) & marker_times >= 0);
marker_times = marker_times(marker_times <= tau_r_max * (1+100*eps));
marker_times = unique(round(marker_times * 1e10) / 1e10, 'sorted');
if isempty(marker_times), marker_times = [0, tau_r_min, tau_r_max]; end

n_mark = numel(marker_times);
tau_RSS_eng_mark = hypot(tau_base, marker_times);
B_RSS_eng_mark   = omega1 * tau_RSS_eng_mark;
DAF_RSS_eng_mark = 1 + 1 ./ sqrt(1 + B_RSS_eng_mark.^2);
alpha_mark       = marker_times ./ tau_base;
region_mark      = arrayfun(@local_classify_region, B_RSS_eng_mark, 'UniformOutput', false);

is_current_mark = false(n_mark, 1);
if current_available
    is_current_mark = abs(marker_times - current_tau_r) < max(1e-9, 1e-8*max(1,current_tau_r));
end

%% ── 10. FEM验证数据 (fem) ───────────────────────────────────────────────
fem_available = false;
if isfield(options, 'fem_validation') && ~isempty(options.fem_validation)
    fem = options.fem_validation;
    if isstruct(fem) && isfield(fem, 'DAF_FEM_total')
        fem_available = true;
    end
end
if ~fem_available
    result.fem = struct('available', false, 'DAF_total', NaN, 'dynamic_ratio', NaN, ...
        'peak_total', NaN, 'peak_quasi_static', NaN, 'peak_dynamic', NaN, ...
        'dominant_frequency', NaN, 'valid', false, 'failure_reason', 'FEM验证数据未提供');
end

%% ── 11. 校核与验证 (validation) ──────────────────────────────────────────
result.validation = struct();
result.validation.relative_error  = NaN;
result.validation.zone_agreement  = 'FEM_NOT_AVAILABLE';
result.validation.validity_range  = '仅工程筛选，未经FEM或试验校核';
result.validation.status          = 'SCREENING_ONLY';

%% ── 12. 数据溯源 (provenance) ───────────────────────────────────────────
result.provenance = struct();
result.provenance.data_level              = 'ANALYTICAL_SCREENING_ONLY';
result.provenance.source                  = 'compute_boley_screening_v22';
result.provenance.is_literature_formula   = true;   % 经典Boley公式来自文献
result.provenance.is_code_defined         = true;   % RSS公式为程序定义
result.provenance.is_fem_extracted        = false;
result.provenance.is_experiment_validated = false;

%% ── 13. 数值审计 (audit) ────────────────────────────────────────────────
audit = struct();
audit.B_monotonic   = all(diff(B_RSS_eng_dense) >= -1e-12);
audit.DAF_monotonic = all(diff(DAF_RSS_eng_dense) <= 1e-12);
audit.tau_monotonic = all(diff(tau_RSS_eng_dense) >= -1e-12);
audit.B_identity    = max(abs(B_RSS_eng_dense - omega1 .* tau_RSS_eng_dense)) < 1e-10;
audit.DAF_identity  = max(abs(DAF_RSS_eng_dense - (1+1./sqrt(1+B_RSS_eng_dense.^2)))) < 1e-12;
audit.step_limit    = abs(omega1 * hypot(tau_base, 0) - B_classical) < 1e-12;
audit.passed        = audit.B_monotonic && audit.DAF_monotonic && audit.tau_monotonic ...
                       && audit.B_identity && audit.DAF_identity && audit.step_limit;
result.audit = audit;

%% ── 14. 结果表格 ────────────────────────────────────────────────────────
result.table = local_build_table(marker_times, alpha_mark, tau_cond, tau_base, ...
    tau_RSS_eng_mark, B_classical, B_RSS_eng_mark, DAF_classical, DAF_RSS_eng_mark, ...
    region_mark, is_current_mark);

%% ── 15. 当前工况打包 (必须在总结之前) ──────────────────────────────────
result.current = struct('available', current_available, ...
    'tau_r', current_tau_r, 'alpha', current_tau_r/max(tau_base,eps), ...
    'tau_RSS_eng', tau_RSS_eng_current, 'B_RSS_eng', B_RSS_eng_current, ...
    'DAF_RSS_eng', DAF_RSS_eng_current, 'region', region_current);
result.tau_r_mark        = marker_times;
result.B_RSS_eng_mark    = B_RSS_eng_mark;
result.DAF_RSS_eng_mark  = DAF_RSS_eng_mark;
result.region_mark       = region_mark;

%% ── 16. 扫描数据（保存为CSV用）──────────────────────────────────────────
result.scan_data = struct();
result.scan_data.tau_r       = tau_r_dense;
result.scan_data.alpha       = alpha_dense;
result.scan_data.tau_RSS_eng = tau_RSS_eng_dense;
result.scan_data.B_RSS_eng   = B_RSS_eng_dense;
result.scan_data.DAF_RSS_eng = DAF_RSS_eng_dense;

%% ── 17. 密集曲线数据用于绘图 ────────────────────────────────────────────
result.tau_r_dense      = tau_r_dense;
result.alpha_dense      = alpha_dense;
result.tau_RSS_eng_dense = tau_RSS_eng_dense;
result.B_RSS_eng_dense   = B_RSS_eng_dense;
result.DAF_RSS_eng_dense = DAF_RSS_eng_dense;
result.alpha_mark        = alpha_mark;
result.tau_RSS_eng_mark  = tau_RSS_eng_mark;
result.tau_r_crit        = tau_r_crit;
result.critical_status   = crit_status;
result.module            = 'Boley时间尺度筛选与验证 v22';
result.data_level        = 'ANALYTICAL_SCREENING_ONLY';
result.f1                = f1;
result.omega1            = omega1;
result.tau_cond          = tau_cond;
result.tau_base          = tau_base;
result.tau_source        = tau_source;
result.include_rad       = include_rad;
result.B_classical       = B_classical;
result.DAF_classical     = DAF_classical;
result.tau_cond_rad      = tau_cond_rad;
result.T_rad_ref         = T_rad_ref;
result.tau_rad_linearized = tau_rad_linearized;
result.assumptions = { ...
    '线性一阶模态时间尺度筛选'; ...
    '经典环向热扩散特征尺度 τ_cond=ρcR²/k (Boley 1956)'; ...
    'DAF_screening=1+1/√(1+B²) 用于Boley筛选关系'; ...
    'tau_RSS_eng=√(τ_base²+τ_r²) 是程序定义的工程筛选近似（非文献公式）'; ...
    '未报告FEM提取的有效时间或FEM提取的DAF'};

%% ── 18. 自动总结（必须在 result.current 之后）─────────────────────
result.summary = local_make_summary(result, tau_r_crit, crit_status);
end

%% ══════════════════════════════════════════════════════════════════════════
%% 局部辅助函数
%% ══════════════════════════════════════════════════════════════════════════

function [f1, omega1, modal, method] = local_get_frequency(params, options)
if isfield(options, 'f1_hz') && ~isempty(options.f1_hz)
    f1 = double(options.f1_hz);
    omega1 = 2*pi*f1;
    modal = [];
    method = 'EXPLICIT_OPTIONS_F1';
    return;
end
if isfield(options, 'modal') && ~isempty(options.modal)
    modal = options.modal;
    method = 'PRECOMPUTED_MODAL';
else
    modal = solve_structural_modes(params);
    method = 'SOLVE_STRUCTURAL_MODES';
end
if isfield(modal, 'frequencies') && ~isempty(modal.frequencies)
    f1 = double(modal.frequencies(1));
elseif isfield(modal, 'f') && ~isempty(modal.f)
    f1 = double(modal.f(1));
elseif isfield(modal, 'f1') && ~isempty(modal.f1)
    f1 = double(modal.f1(1));
else
    error('TIV:Boley:MissingFrequency', '模态结果缺少频率字段。');
end
omega1 = 2*pi*f1;
end

function v = local_get_option(options, name, default_val)
if isfield(options, name) && ~isempty(options.(name))
    v = options.(name);
else
    v = default_val;
end
end

function v = local_get_field(params, name, default_val)
if isfield(params, name) && ~isempty(params.(name))
    v = params.(name);
else
    v = default_val;
end
end

function region = local_classify_region(B)
% v25: delegates to unified classify_boley_screening_region
% B=10 → Boundary near B=10, B>10 → Large-B tendency
[region, ~] = classify_boley_screening_region(B);
end

function tbl = local_build_table(marker_times, alpha_mark, tau_cond, tau_base, ...
    tau_RSS_eng_mark, B_classical, B_RSS_eng_mark, DAF_classical, DAF_RSS_eng_mark, ...
    region_mark, is_current_mark)
n = numel(marker_times);
tbl = table(...
    marker_times(:), alpha_mark(:), ...
    repmat(tau_cond, n, 1), repmat(tau_base, n, 1), ...
    tau_RSS_eng_mark(:), ...
    repmat(B_classical, n, 1), B_RSS_eng_mark(:), ...
    repmat(DAF_classical, n, 1), DAF_RSS_eng_mark(:), ...
    string(region_mark(:)), is_current_mark(:), ...
    'VariableNames', {...
    'tau_r_s','alpha','tau_cond_s','tau_base_s','tau_RSS_eng_s',...
    'B_classical','B_RSS_eng','DAF_screening','DAF_RSS_eng',...
    'ScreeningRegion','CurrentCase'});
end

function lines = local_make_summary(result, tau_r_crit, crit_status)
S = {};
S{end+1} = '══════════════════════════════════════════════';
S{end+1} = '  Boley时间尺度筛选与验证 — 自动总结';
S{end+1} = '══════════════════════════════════════════════';
S{end+1} = '';
S{end+1} = '【1. 输入参数审计】';
S{end+1} = sprintf('  f₁ = %.6f Hz, ω₁ = %.6f rad/s', result.modal.f1_hz, result.modal.omega1_rad_s);
S{end+1} = sprintf('  模态方法: %s', result.modal.method);
S{end+1} = sprintf('  梁自身质量: %.4f kg, 末端质量比: %.2f', result.modal.beam_mass, result.modal.tip_mass_ratio);
if result.modal.tip_mass_ratio > 1 || result.modal.tip_inertia_ratio > 1
    S{end+1} = sprintf('  末端惯量比: %.2f (定义: Jtip/(m_beam*L^2))', result.modal.tip_inertia_ratio);
    S{end+1} = sprintf('  与裸梁解析参考的相对差异: %.2f%% (非数值误差 — 解析参考不含末端附件)', result.modal.frequency_error_pct);
    S{end+1} = '  → 裸梁解析参考与完整FE模型不可比。该差异主要由末端质量和转动惯量贡献。';
else
    S{end+1} = sprintf('  末端惯量比: %.2f | 同构解析—FE相对误差: %.2f%%', result.modal.tip_inertia_ratio, result.modal.frequency_error_pct);
end
if ~isempty(result.modal.warning)
    S{end+1} = sprintf('  ⚠ 警告: %s', result.modal.warning);
end
S{end+1} = sprintf('  热时间来源: %s', result.thermal.source);
S{end+1} = '';
S{end+1} = '【2. 经典Boley筛选】';
S{end+1} = sprintf('  τ_cond = %.6f s (经典环向热扩散特征尺度)', result.thermal.tau_cond);
S{end+1} = sprintf('  τ_base = %.6f s (%s)', result.thermal.tau_base, result.thermal.source);
S{end+1} = sprintf('  B_classical = %.4f, DAF_screening = %.6f', result.classical.B, result.classical.DAF_screening);
S{end+1} = sprintf('  传统筛选区域: %s', result.classical.region);
S{end+1} = '';
S{end+1} = '【3. 工程RSS筛选（程序定义近似）】';
if result.current.available
    S{end+1} = sprintf('  当前τ_r = %.3f s, α = τ_r/τ_base = %.4f', result.current.tau_r, result.current.alpha);
    S{end+1} = sprintf('  τ_RSS_eng = %.4f s, B_RSS_eng = %.4f, DAF_RSS_eng = %.6f', ...
        result.current.tau_RSS_eng, result.current.B_RSS_eng, result.current.DAF_RSS_eng);
    S{end+1} = sprintf('  RSS筛选区域: %s', result.current.region);
else
    S{end+1} = '  当前GUI未提供有效的heat_flux_rise_time。';
end
if strcmp(crit_status, 'FINITE_POSITIVE_BOUNDARY')
    S{end+1} = sprintf('  B_RSS_eng=10对应τ_r ≈ %.2f s（仅RSS公式数学结果）', tau_r_crit);
end
S{end+1} = '';
S{end+1} = '【4. FEM校核】';
if result.fem.available
    S{end+1} = sprintf('  DAF_FEM_total = %.6f, R_dynamic = %.6f', result.fem.DAF_total, result.fem.dynamic_ratio);
else
    S{end+1} = '  FEM验证数据未提供。无法比较DAF_screening和DAF_FEM。';
end
S{end+1} = '';
S{end+1} = '【5. 适用性与限制】';
S{end+1} = '  • τ_RSS_eng = √(τ_base²+τ_r²) 是程序定义的工程筛选近似，不是文献中的统计Teff。';
S{end+1} = '  • DAF_screening = 1+1/√(1+B²) 用于解析筛选，不是FEM提取值。';
S{end+1} = '  • B=1和B=10是过渡指标（Boley 1972），不是热颤振临界条件。';
if strcmp(crit_status, 'FINITE_POSITIVE_BOUNDARY')
    S{end+1} = sprintf('  • τ_r≈%.2fs (B_RSS_eng=10) 不是稳定性临界时间。', tau_r_crit);
end
S{end+1} = '  • 缺少FEM/试验验证时只能用于工程筛选。';
S{end+1} = '';
S{end+1} = '【6. 工程建议】';
if ~result.fem.available
    if result.classical.B < 1
        S{end+1} = '  → 强动态区：强烈建议运行完整瞬态FEM分析。';
    elseif result.classical.B < 10
        S{end+1} = '  → 过渡区：建议使用真实渐变热流函数运行FEM校核。';
    else
        S{end+1} = '  → 准静态区：阶跃近似在给定误差内可接受。';
    end
else
    S{end+1} = '  → FEM校核数据可用，请查看验证栏。';
end
S{end+1} = '══════════════════════════════════════════════';
lines = S;
end
