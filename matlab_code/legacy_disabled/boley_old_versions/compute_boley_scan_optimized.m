function result = compute_boley_scan_optimized(params, options)
%COMPUTE_BOLEY_SCAN_OPTIMIZED Boley time-scale screening for the TIV GUI.
%
% This function intentionally separates three quantities:
%   1) Classical conduction time: tau_cond = rho*c*R^2/k
%   2) Selected reference time:  tau_base (classical, calibrated, or
%      explicitly linearized-radiation corrected)
%   3) Code-defined RSS screening time:
%         tau_RSS = sqrt(tau_base^2 + tau_r^2)
%
% The RSS quantity is an engineering screening approximation. It is not
% labelled as a literature-extracted effective thermal characteristic time,
% and it is not presented as FEM data.
%
% Required PARAMS fields:
%   rho, c, k, d, thick
% plus the fields required by solve_structural_modes(params), unless
% OPTIONS.f1_hz is explicitly supplied.
%
% Important OPTIONS fields (all optional):
%   f1_hz                         explicit first natural frequency [Hz]
%   modal                         precomputed modal structure
%   tau_r_min                     dense scan lower bound [s], default 0.5
%   tau_r_max                     dense scan upper bound [s], default 500
%   n_dense                       number of dense points, default 401
%   marker_times                  explicit marker times [s]
%   include_linearized_radiation  false by default
%   T_rad_ref                     radiation linearization temperature [K]
%   use_exp_tau                   override PARAMS.use_exp_tau
%   tau_exp                       override PARAMS.tau_exp [s]
%
% Output RESULT contains the dense curves, marker table, provenance,
% numerical audits, and GUI-ready Chinese summary text.

if nargin < 2 || isempty(options)
    options = struct();
end
if ~isstruct(params) || ~isscalar(params)
    error('TIV:Boley:InvalidParams', 'params must be a scalar structure.');
end
if ~isstruct(options) || ~isscalar(options)
    error('TIV:Boley:InvalidOptions', 'options must be a scalar structure.');
end

required = {'rho','c','k','d','thick'};
for i = 1:numel(required)
    name = required{i};
    if ~isfield(params, name)
        error('TIV:Boley:MissingParameter', ...
            'Missing required parameter: params.%s', name);
    end
    local_validate_positive_scalar(params.(name), ['params.' name]);
end
if params.thick >= params.d/2
    error('TIV:Boley:InvalidGeometry', ...
        'Tube thickness must satisfy 0 < thick < d/2.');
end

rho = double(params.rho);
cp  = double(params.c);
k   = double(params.k);
D   = double(params.d);
t   = double(params.thick);
R   = D/2;

[f1, omega1, modal, modal_source] = local_get_frequency(params, options);

% Classical circumferential-conduction time scale.
tau_cond = rho * cp * R^2 / k;
B_classical = omega1 * tau_cond;
DAF_classical = local_daf(B_classical);

% Optional, explicit linearized-radiation correction. It is disabled by
% default because a verified radiation linearization temperature is needed.
include_rad = local_get_option(options, 'include_linearized_radiation', false);
include_rad = logical(include_rad);
tau_rad_linearized = NaN;
lambda_rad = NaN;
tau_cond_rad = NaN;
T_rad_ref = NaN;
if include_rad
    if ~isfield(params, 'epsilon')
        error('TIV:Boley:MissingEmissivity', ...
            ['Linearized radiation was requested, but params.epsilon is ', ...
             'not available.']);
    end
    local_validate_unit_interval(params.epsilon, 'params.epsilon');
    T_rad_ref = local_get_option(options, 'T_rad_ref', NaN);
    local_validate_positive_scalar(T_rad_ref, 'options.T_rad_ref');
    sigmaSB = 5.670374419e-8;
    lambda_rad = 4 * sigmaSB * double(params.epsilon) * T_rad_ref^3 ...
        / (rho * cp * t);
    tau_rad_linearized = 1 / lambda_rad;
    tau_cond_rad = 1 / (1/tau_cond + lambda_rad);
end

% Experimental calibration is allowed only when explicitly enabled and a
% positive value is supplied. The classical result remains unchanged.
use_exp_tau = local_get_option(options, 'use_exp_tau', ...
    local_get_param(params, 'use_exp_tau', false));
use_exp_tau = logical(use_exp_tau);
tau_exp = local_get_option(options, 'tau_exp', ...
    local_get_param(params, 'tau_exp', NaN));

if use_exp_tau
    local_validate_positive_scalar(tau_exp, ...
        'experimental thermal characteristic time');
    tau_base = double(tau_exp);
    tau_source = 'EXPERIMENTAL_CALIBRATION';
elseif include_rad
    tau_base = tau_cond_rad;
    tau_source = 'CONDUCTION_PLUS_LINEARIZED_RADIATION';
else
    tau_base = tau_cond;
    tau_source = 'CLASSICAL_CONDUCTION';
end

B_reference = omega1 * tau_base;
DAF_reference = local_daf(B_reference);

% Scan definition.
tau_r_min = local_get_option(options, 'tau_r_min', 0.5);
tau_r_max = local_get_option(options, 'tau_r_max', 500.0);
n_dense = round(local_get_option(options, 'n_dense', 401));
local_validate_positive_scalar(tau_r_min, 'options.tau_r_min');
local_validate_positive_scalar(tau_r_max, 'options.tau_r_max');
if tau_r_max <= tau_r_min
    error('TIV:Boley:InvalidScanRange', ...
        'tau_r_max must be greater than tau_r_min.');
end
if ~isscalar(n_dense) || ~isfinite(n_dense) || n_dense < 50 || n_dense > 5000
    error('TIV:Boley:InvalidPointCount', ...
        'n_dense must be an integer between 50 and 5000.');
end

tau_r_dense = logspace(log10(tau_r_min), log10(tau_r_max), n_dense);
tau_RSS_dense = hypot(tau_base, tau_r_dense);
B_RSS_dense = omega1 .* tau_RSS_dense;
DAF_RSS_dense = local_daf(B_RSS_dense);
alpha_dense = tau_r_dense ./ tau_base;

% B_RSS = 10 screening boundary.
B_qs = 10.0;
critical_argument = (B_qs/omega1)^2 - tau_base^2;
if B_reference >= B_qs
    tau_r_crit = 0.0;
    critical_status = 'REFERENCE_ALREADY_QUASI_STATIC';
elseif critical_argument > 0
    tau_r_crit = sqrt(critical_argument);
    critical_status = 'FINITE_POSITIVE_BOUNDARY';
else
    tau_r_crit = NaN;
    critical_status = 'NO_REAL_POSITIVE_BOUNDARY';
end

current_tau_r = local_get_param(params, 'heat_flux_rise_time', NaN);
if isfield(params, 'heat_flux_mode')
    mode_text = lower(string(params.heat_flux_mode));
    if any(mode_text == ["constant", "step", "阶跃(constant)"])
        current_tau_r = 0;
    end
end
if isfield(options, 'current_tau_r')
    current_tau_r = options.current_tau_r;
end
if ~(isscalar(current_tau_r) && isfinite(current_tau_r) && current_tau_r >= 0)
    current_tau_r = NaN;
end

if isfield(options, 'marker_times') && ~isempty(options.marker_times)
    marker_times = reshape(double(options.marker_times), 1, []);
else
    marker_times = [0, tau_r_min, 1, 5, 10, 20, 50, 100, 200, 500, ...
        tau_r_max, tau_base, current_tau_r, tau_r_crit];
end
marker_times = marker_times(isfinite(marker_times) & marker_times >= 0);
marker_times = marker_times(marker_times <= tau_r_max * (1 + 100*eps));
marker_times = unique(round(marker_times * 1e10) / 1e10, 'sorted');
if isempty(marker_times)
    marker_times = [0, tau_r_min, tau_r_max];
end

tau_RSS_mark = hypot(tau_base, marker_times);
B_RSS_mark = omega1 .* tau_RSS_mark;
DAF_RSS_mark = local_daf(B_RSS_mark);
alpha_mark = marker_times ./ tau_base;
region_mark = arrayfun(@local_classify, B_RSS_mark, ...
    'UniformOutput', false);

is_current = false(size(marker_times));
if isfinite(current_tau_r)
    tolerance = max(1e-9, 1e-8 * max(1, current_tau_r));
    is_current = abs(marker_times - current_tau_r) <= tolerance;
end

warning_mark = repmat({''}, size(marker_times));
for i = 1:numel(marker_times)
    if marker_times(i) == 0
        warning_mark{i} = 'Step-limit reference';
    elseif B_RSS_mark(i) >= 10
        warning_mark{i} = 'Quasi-static screening region';
    elseif B_RSS_mark(i) >= 1
        warning_mark{i} = 'Transition screening region';
    else
        warning_mark{i} = 'Strong-dynamic screening region';
    end
end

n_mark = numel(marker_times);
result_table = table( ...
    marker_times(:), ...
    alpha_mark(:), ...
    repmat(tau_cond, n_mark, 1), ...
    repmat(tau_base, n_mark, 1), ...
    tau_RSS_mark(:), ...
    repmat(B_classical, n_mark, 1), ...
    repmat(B_reference, n_mark, 1), ...
    B_RSS_mark(:), ...
    repmat(DAF_classical, n_mark, 1), ...
    DAF_RSS_mark(:), ...
    string(region_mark(:)), ...
    is_current(:), ...
    string(warning_mark(:)), ...
    'VariableNames', { ...
      'tau_r_s','alpha','tau_cond_s','tau_base_s','tau_RSS_s', ...
      'B_classical','B_reference','B_RSS','DAF_classical','DAF_RSS', ...
      'ScreeningRegion','CurrentCase','Note'});

% Current point values.
current = struct('available', false, 'tau_r', NaN, 'alpha', NaN, ...
    'tau_RSS', NaN, 'B_RSS', NaN, 'DAF_RSS', NaN, 'region', 'N/A');
if isfinite(current_tau_r)
    current.available = true;
    current.tau_r = current_tau_r;
    current.alpha = current_tau_r / tau_base;
    current.tau_RSS = hypot(tau_base, current_tau_r);
    current.B_RSS = omega1 * current.tau_RSS;
    current.DAF_RSS = local_daf(current.B_RSS);
    current.region = local_classify(current.B_RSS);
end

% Numerical audits are returned and also enforced for gross inconsistencies.
audit = struct();
audit.B_monotonic_non_decreasing = all(diff(B_RSS_dense) >= -1e-12);
audit.DAF_monotonic_non_increasing = all(diff(DAF_RSS_dense) <= 1e-12);
audit.tau_monotonic_non_decreasing = all(diff(tau_RSS_dense) >= -1e-12);
audit.identity_B_max_abs = max(abs(B_RSS_dense - omega1 .* tau_RSS_dense));
audit.identity_DAF_max_abs = max(abs(DAF_RSS_dense - local_daf(B_RSS_dense)));
audit.step_limit_B_abs = abs(omega1 * hypot(tau_base, 0) - B_reference);
audit.passed = audit.B_monotonic_non_decreasing && ...
    audit.DAF_monotonic_non_increasing && ...
    audit.tau_monotonic_non_decreasing && ...
    audit.identity_B_max_abs < 1e-10 && ...
    audit.identity_DAF_max_abs < 1e-12 && ...
    audit.step_limit_B_abs < 1e-12;
if ~audit.passed
    error('TIV:Boley:NumericalAuditFailed', ...
        'Internal Boley screening audit failed.');
end

summary_cn = local_make_summary(f1, omega1, tau_cond, tau_base, tau_source, ...
    B_classical, B_reference, DAF_classical, DAF_reference, ...
    tau_r_crit, critical_status, current, include_rad, ...
    T_rad_ref, tau_rad_linearized, tau_cond_rad);

result = struct();
result.module = 'Boley parameter analysis - optimized screening';
result.version = 'BoleyBlock_2026-07';
result.data_level = 'ANALYTICAL_SCREENING_ONLY';
result.modal = modal;
result.modal_source = modal_source;
result.f1 = f1;
result.omega1 = omega1;
result.tau_cond = tau_cond;
result.tau_base = tau_base;
result.tau_source = tau_source;
result.include_linearized_radiation = include_rad;
result.T_rad_ref = T_rad_ref;
result.lambda_rad = lambda_rad;
result.tau_rad_linearized = tau_rad_linearized;
result.tau_cond_rad = tau_cond_rad;
result.B_classical = B_classical;
result.B_reference = B_reference;
result.DAF_classical = DAF_classical;
result.DAF_reference = DAF_reference;
result.tau_r_dense = tau_r_dense;
result.alpha_dense = alpha_dense;
result.tau_RSS_dense = tau_RSS_dense;
result.B_RSS_dense = B_RSS_dense;
result.DAF_RSS_dense = DAF_RSS_dense;
result.tau_r_mark = marker_times;
result.alpha_mark = alpha_mark;
result.tau_RSS_mark = tau_RSS_mark;
result.B_RSS_mark = B_RSS_mark;
result.DAF_RSS_mark = DAF_RSS_mark;
result.region_mark = region_mark;
result.current = current;
result.tau_r_crit = tau_r_crit;
result.critical_status = critical_status;
result.table = result_table;
result.audit = audit;
result.summary_cn = summary_cn;
result.assumptions = { ...
    'Linear first-mode time-scale screening'; ...
    'Classical circumferential conduction time tau=rho*c*R^2/k'; ...
    'DAF=1+1/sqrt(1+B^2) used as a Boley screening relation'; ...
    'tau_RSS=hypot(tau_base,tau_r) is a code-defined engineering approximation'; ...
    'No FEM-extracted effective time or FEM-extracted DAF is reported'};
end

function [f1, omega1, modal, source] = local_get_frequency(params, options)
modal = [];
if isfield(options, 'f1_hz') && ~isempty(options.f1_hz)
    f1 = double(options.f1_hz);
    local_validate_positive_scalar(f1, 'options.f1_hz');
    omega1 = 2*pi*f1;
    source = 'EXPLICIT_OPTIONS_F1';
    return;
end

if isfield(options, 'modal') && ~isempty(options.modal)
    modal = options.modal;
    source = 'PRECOMPUTED_MODAL';
else
    if exist('solve_structural_modes', 'file') ~= 2
        error('TIV:Boley:MissingDependency', ...
            ['solve_structural_modes.m is not on the MATLAB path. ', ...
             'Place this module in the project tree or add the project root ', ...
             'to the MATLAB path.']);
    end
    modal = solve_structural_modes(params);
    source = 'SOLVE_STRUCTURAL_MODES';
end

if ~isstruct(modal) || isempty(modal)
    error('TIV:Boley:InvalidModalResult', ...
        'solve_structural_modes returned an invalid modal structure.');
end

if isfield(modal, 'frequencies') && ~isempty(modal.frequencies)
    f1 = double(modal.frequencies(1));
elseif isfield(modal, 'f') && ~isempty(modal.f)
    f1 = double(modal.f(1));
elseif isfield(modal, 'f1') && ~isempty(modal.f1)
    f1 = double(modal.f1(1));
else
    error('TIV:Boley:MissingModalFrequency', ...
        'Modal result has no frequencies, f, or f1 field.');
end
local_validate_positive_scalar(f1, 'first natural frequency');

if isfield(modal, 'omega') && ~isempty(modal.omega)
    omega1 = double(modal.omega(1));
else
    omega1 = 2*pi*f1;
end
local_validate_positive_scalar(omega1, 'first angular frequency');

relative_consistency = abs(omega1 - 2*pi*f1) / max(2*pi*f1, eps);
if relative_consistency > 1e-6
    error('TIV:Boley:InconsistentModalFrequency', ...
        'modal.omega(1) is inconsistent with modal frequency f1.');
end
end

function value = local_get_option(options, name, default_value)
if isfield(options, name) && ~isempty(options.(name))
    value = options.(name);
else
    value = default_value;
end
end

function value = local_get_param(params, name, default_value)
if isfield(params, name) && ~isempty(params.(name))
    value = params.(name);
else
    value = default_value;
end
end

function daf = local_daf(B)
daf = 1 + 1 ./ sqrt(1 + B.^2);
end

function region = local_classify(B)
if B < 1
    region = 'Strong dynamic (B<1)';
elseif B < 10
    region = 'Transition (1<=B<10)';
else
    region = 'Quasi-static (B>=10)';
end
end

function local_validate_positive_scalar(value, name)
if ~(isnumeric(value) && isscalar(value) && isreal(value) && ...
        isfinite(value) && value > 0)
    error('TIV:Boley:InvalidPositiveScalar', ...
        '%s must be a finite positive scalar.', name);
end
end

function local_validate_unit_interval(value, name)
if ~(isnumeric(value) && isscalar(value) && isreal(value) && ...
        isfinite(value) && value > 0 && value <= 1)
    error('TIV:Boley:InvalidUnitInterval', ...
        '%s must satisfy 0 < value <= 1.', name);
end
end

function lines = local_make_summary(f1, omega1, tau_cond, tau_base, tau_source, ...
    B_classical, B_reference, DAF_classical, DAF_reference, ...
    tau_r_crit, critical_status, current, include_rad, ...
    T_rad_ref, tau_rad_linearized, tau_cond_rad)

lines = {
    '===== Boley参数分析（优化版） =====';
    sprintf('结构一阶频率 f_1 = %.6f Hz，omega_1 = %.6f rad/s。', f1, omega1);
    sprintf('经典导热特征时间 tau_cond = rho*c*R^2/k = %.6f s。', tau_cond);
    sprintf('经典Boley数 B_classical = %.6f，经典DAF = %.6f。', ...
        B_classical, DAF_classical);
    sprintf('当前筛选基准 tau_base = %.6f s，来源：%s。', ...
        tau_base, tau_source);
    sprintf('基准B_reference = %.6f，基准DAF = %.6f。', ...
        B_reference, DAF_reference);
    '';
    '【严格区分】';
    '1. B_classical只使用经典导热特征时间，不因实验校准而改名。';
    '2. tau_RSS = sqrt(tau_base^2 + tau_r^2)仅作为工程筛选近似。';
    '3. B_RSS与DAF_RSS不是FEM提取量，也不冒充文献中的统计Teff。';
    '4. B=1和B=10仅用于响应时间尺度分区，不是热颤振临界条件。';
    '';
    '【适用范围】';
    '线性结构、一阶模态主导、参数扫描与工况预筛选。';
    '对于具体有限上升热流的精确DAF，应由瞬态热-结构计算提取并独立比较。'};

if include_rad
    lines = [lines; {
        '';
        '【已启用辐射线性化】';
        sprintf('T_rad,ref = %.3f K，tau_rad = %.6f s。', ...
            T_rad_ref, tau_rad_linearized);
        sprintf('并联线性化时间 tau_cond+rad = %.6f s。', tau_cond_rad)}]; %#ok<AGROW>
end

if strcmp(critical_status, 'FINITE_POSITIVE_BOUNDARY')
    lines = [lines; {
        '';
        sprintf('B_RSS=10对应的筛选上升时间 tau_r,crit = %.6f s。', ...
            tau_r_crit)}]; %#ok<AGROW>
elseif strcmp(critical_status, 'REFERENCE_ALREADY_QUASI_STATIC')
    lines = [lines; {
        '';
        '当前参考时间尺度已满足B_reference>=10，因此tau_r=0即位于准静态筛选区。'}]; %#ok<AGROW>
end

if current.available
    lines = [lines; {
        '';
        '【当前GUI工况】';
        sprintf('tau_r = %.6f s，alpha = tau_r/tau_base = %.6f。', ...
            current.tau_r, current.alpha);
        sprintf('tau_RSS = %.6f s，B_RSS = %.6f，DAF_RSS = %.6f。', ...
            current.tau_RSS, current.B_RSS, current.DAF_RSS);
        sprintf('时间尺度筛选分区：%s。', current.region)}]; %#ok<AGROW>
end
end
