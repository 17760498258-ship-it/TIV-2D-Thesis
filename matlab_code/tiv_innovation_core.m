function result = tiv_innovation_core(mode, params, inputData, options)
% TIV_INNOVATION_CORE — Unified entry for innovation modules 2 & 4
%   mode: 'inverse' | 'spectral' | 'probability' | 'risk' | 'full'
%   params: standard TIV parameter struct
%   inputData: measured/imported data struct
%   options: control struct
%
% Innovation 2: Real transient heat flux inversion + unified spectral factor
% Innovation 4: Probabilistic heat flux selection + TIV risk maps
%
% Status: METHOD VALIDATION — not validated against experimental data

if nargin < 4, options = struct(); end

result = struct();
result.meta = struct();
result.meta.codeVersion = 'TIV_INNOVATION_v1_0';
result.meta.date = datestr(now, 'yyyy-mm-dd HH:MM:SS');
result.meta.mode = mode;
result.meta.status = 'METHOD_VALIDATION';
result.meta.warnings = {};

%% ── Innovation 2: Heat flux inversion ─────────────────────────────────
if any(strcmp(mode, {'inverse', 'full'}))
    result.inverse = compute_inverse_heat_flux(params, inputData, options);
end

%% ── Innovation 2: Unified spectral factor ─────────────────────────────
if any(strcmp(mode, {'spectral', 'full'}))
    if isfield(result, 'inverse') && isfield(result.inverse, 'qInv')
        q_source = result.inverse;
    elseif isfield(inputData, 'heatFlux')
        q_source = inputData.heatFlux;
    else
        q_source = struct('t', [], 'q', [], 'source', 'NOT_PROVIDED');
    end
    result.spectral = compute_unified_spectral_factor(params, q_source, options);
end

%% ── Innovation 4: Probabilistic model selection ───────────────────────
if any(strcmp(mode, {'probability', 'full'}))
    q_for_fit = [];
    if isfield(result, 'inverse') && isfield(result.inverse, 'qInv')
        q_for_fit.t = result.inverse.t;
        q_for_fit.q = result.inverse.qInv;
    elseif isfield(inputData, 'heatFlux')
        q_for_fit = inputData.heatFlux;
    end
    if ~isempty(q_for_fit)
        result.modelProbability = compute_heat_flux_model_probability(q_for_fit, options);
    else
        result.modelProbability = struct('status', 'NO_OBSERVED_DATA', ...
            'posterior', [], 'prior', ones(1,4)/4, 'warnings', {{'No data for model selection'}});
    end
end

%% ── Innovation 4: Risk analysis ───────────────────────────────────────
if any(strcmp(mode, {'risk', 'full'}))
    result.risk = run_probabilistic_tiv_risk(params, inputData, options);
end
end

%% ══════════════════════════════════════════════════════════════════════════
%% Innovation 2: Heat Flux Inversion
%% ══════════════════════════════════════════════════════════════════════════

function result = compute_inverse_heat_flux(params, data, options)
% Inverse heat flux from temperature/displacement/strain measurements
% Using Tikhonov regularization with GCV or L-curve parameter selection

result = struct();
result.meta = struct('method', 'Tikhonov_regularization', 'version', 'v1.0');

%% Data validation
if ~isfield(data, 't') || ~isfield(data, 'y')
    result.status = 'INSUFFICIENT_DATA';
    result.warning = 'Input data must contain fields .t and .y';
    return;
end

t = data.t(:); y_data = data.y(:);
N = length(t);
dt = median(diff(t));

%% Build response operator via impulse response
% Use existing thermal-structural solver for impulse response
h_opts = struct('impulse_amplitude', params.heat_flux_max, ...
    'impulse_duration', dt, 'n_steps', N);
try
    G = build_heat_flux_response_operator(params, t, h_opts);
catch ME
    result.status = 'RESPONSE_OPERATOR_FAILED';
    result.warning = ME.message;
    return;
end

%% Regularization matrix (2nd order)
D2 = diff(eye(N), 2);
D2 = D2(1:end-2, :);  % size: (N-2)×N
L = D2' * D2;

%% GCV for lambda selection
lambda_range = logspace(-6, 3, 50);
gcv_vals = zeros(size(lambda_range));
for i = 1:numel(lambda_range)
    lam = lambda_range(i);
    A_reg = G' * G + lam * L;
    q_hat = A_reg \ (G' * y_data);
    H_lam = G * (A_reg \ G');
    gcv_vals(i) = N * norm(y_data - G * q_hat)^2 / (N - trace(H_lam))^2;
end
[~, idx_min] = min(gcv_vals);
lambda_opt = lambda_range(idx_min);

%% Solve regularized inverse problem
A_reg = G' * G + lambda_opt * L;
q_inv = A_reg \ (G' * y_data);

% Bounds enforcement
q_min = 0;
if isfield(options, 'q_min'), q_min = options.q_min; end
q_max = params.heat_flux_max * 1.5;
if isfield(options, 'q_max'), q_max = options.q_max; end
q_inv = max(q_min, min(q_max, q_inv));

%% Reconstruct forward response
y_recon = G * q_inv;
residual = y_data - y_recon;

%% Uncertainty estimation
sigma2 = var(residual);
G_inv = A_reg \ G';
q_var = diag(sigma2 * (G_inv * G_inv'));
q_std = sqrt(max(0, q_var));  % protect against numerical negatives
q_lower = q_inv - 2 * q_std;
q_upper = q_inv + 2 * q_std;

%% Identifiability diagnosis
s = svd(G);
result.singularValues = s;
result.conditionNumber = max(s) / max(min(s), eps);
result.effectiveRank = sum(s > max(s) * 1e-6);
result.identifiabilityLevel = 'MODERATE';
if result.conditionNumber > 1e4
    result.identifiabilityLevel = 'POOR';
elseif result.conditionNumber < 100
    result.identifiabilityLevel = 'GOOD';
end

%% Output
result.t = t;
result.qInv = q_inv;
result.qLower = q_lower;
result.qUpper = q_upper;
result.yMeasured = y_data;
result.yReconstructed = y_recon;
result.residual = residual;
result.rmse = sqrt(mean(residual.^2));
result.nrmse = result.rmse / (max(y_data) - min(y_data) + eps);
result.r2 = 1 - sum(residual.^2) / max(sum((y_data - mean(y_data)).^2), eps);
result.lambdaOpt = lambda_opt;
result.gcvCurve = struct('lambda', lambda_range, 'gcv', gcv_vals);
result.converged = true;
result.status = 'CONVERGED';
result.warnings = {};
if result.conditionNumber > 1e4
    result.warnings{end+1} = 'High condition number — regularization dominates solution.';
end
if result.nrmse > 0.2
    result.warnings{end+1} = 'Large reconstruction error — verify sensor locations and model.';
end
end

function G = build_heat_flux_response_operator(params, t, options)
% Build discretized impulse response matrix
% Uses current thermal-structural solver for unit impulse response
N = length(t);
dt = median(diff(t));
G = zeros(N, N);

% Generate impulse response for each time step via FEM solver
impulse_width = dt;
for i = 1:min(N, 100)  % limit to 100 columns for performance
    p_impulse = params;
    p_impulse.heat_flux_max = options.impulse_amplitude;
    p_impulse.heat_flux_start_time = (i-1) * dt;
    p_impulse.heat_flux_rise_time = impulse_width;
    p_impulse.t_end = max(t);
    p_impulse.dt = dt;
    try
        [t_out, u_out, ~, ~, ~] = performThermalAnalysis_Enhanced(p_impulse);
        nd = size(u_out, 1);
        G(:, i) = interp1(t_out(:), u_out(nd-3, :)', t, 'linear', 0);
    catch
        % Fallback: analytical first-order response
        tau_sys = params.rho * params.c * (params.d/2)^2 / params.k;
        G(:, i) = (1 - exp(-(t - (i-1)*dt) / max(tau_sys, eps))) .* (t >= (i-1)*dt);
    end
end
end

%% ══════════════════════════════════════════════════════════════════════════
%% Innovation 2: Unified Spectral Factor
%% ══════════════════════════════════════════════════════════════════════════

function result = compute_unified_spectral_factor(params, heatFlux, options)
% USF: model-independent spectral amplification indicator
% Works for any heat flux — step, ramp, sine, exponential, arbitrary

result = struct();
if ~isfield(heatFlux, 't') || ~isfield(heatFlux, 'q')
    result.status = 'NO_HEAT_FLUX_DATA';
    return;
end

t = heatFlux.t(:); q = heatFlux.q(:);
N = length(t); dt = median(diff(t));
fs = 1 / dt;

%% Modal frequency
f1 = compute_theoretical_f1(params);
omega1 = 2 * pi * f1;

%% Windowing for FFT
win = hann(N, 'periodic');
q_detrend = q - mean(q);
q_win = q_detrend .* win;

%% Single-sided PSD of heat flux
nfft = 2^nextpow2(N);
Q = fft(q_win, nfft);
Q_ss = Q(1:nfft/2+1);
f_vec = (0:nfft/2)' * fs / nfft;
PSD_q = (abs(Q_ss).^2) / (fs * N);
PSD_q(2:end-1) = 2 * PSD_q(2:end-1);  % single-sided

%% Frequency response function (analytical for first mode)
H_omega = @(f) 1 ./ (omega1^2 - (2*pi*f).^2 + 1i*2*0.02*omega1*(2*pi*f));
H_mag = abs(H_omega(f_vec));
H_mag = H_mag / max(H_mag + eps);  % normalize

%% USF computation
numerator = trapz(f_vec(2:end), PSD_q(2:end) .* H_mag(2:end).^2);
denominator = trapz(f_vec(2:end), PSD_q(2:end) .* H_mag(1)^2 + eps);
USF = sqrt(max(0, numerator / max(denominator, eps)));

%% SOF computation
SOF = trapz(f_vec(2:end), PSD_q(2:end) .* H_mag(2:end)) / max(trapz(f_vec(2:end), PSD_q(2:end)), eps);

%% Output
result.USF = USF;
result.SOF = SOF;
result.frequency = f_vec;
result.heatFluxPSD = PSD_q;
result.transferFunction = H_mag;
result.f1 = f1;
result.omega1 = omega1;
result.dominantFrequency = f_vec(find(PSD_q == max(PSD_q), 1));
result.spectralOverlap = (abs(result.dominantFrequency - f1) / f1 < 0.5);
result.status = 'COMPUTED';
result.warnings = {};
if denominator < 1e-15
    result.warnings{end+1} = 'Quasi-static reference near zero — USF may be unreliable.';
end
end

%% ══════════════════════════════════════════════════════════════════════════
%% Innovation 4: Probabilistic Heat Flux Model Selection
%% ══════════════════════════════════════════════════════════════════════════

function result = compute_heat_flux_model_probability(heatFlux, options)
% BIC-weighted posterior model probability for 4 candidate models

modelNames = {'Step', 'Ramp', 'Sine', 'Exponential'};
nModels = 4;
t = heatFlux.t(:); q_data = heatFlux.q(:);
N = length(t);

%% Fit each model
params_fit = cell(1, nModels);
q_fit = cell(1, nModels);
rss = zeros(1, nModels);
nParams = [1, 2, 3, 2];  % step:1 param, ramp:2, sine:3, exp:2

for k = 1:nModels
    switch k
        case 1  % Step
            a0 = max(q_data);
            a_fit = fminbnd(@(a) sum((q_data - a * (t >= t(find(q_data > 0.1*a0, 1)))).^2), 0, 2*a0);
            q_fit{k} = a_fit * ones(size(t));
            params_fit{k} = a_fit;
        case 2  % Ramp
            a0 = max(q_data); tr0 = mean(diff(t)) * N * 0.1;
            x0 = [a0, tr0];
            obj = @(x) sum((q_data - min(1, max(0, (t - t(1)) / max(x(2), eps))) * x(1)).^2);
            x_fit = fminsearch(obj, x0);
            q_fit{k} = min(1, max(0, (t - t(1)) / max(x_fit(2), eps))) * x_fit(1);
            params_fit{k} = x_fit;
        case 3  % Sine
            a0 = max(q_data); f0 = 1/(N*mean(diff(t))*5);
            x0 = [a0, f0, 0];
            obj = @(x) sum((q_data - x(1) * sin(2*pi*x(2)*t + x(3))).^2);
            x_fit = fminsearch(obj, x0);
            q_fit{k} = x_fit(1) * sin(2*pi*x_fit(2)*t + x_fit(3));
            params_fit{k} = x_fit;
        case 4  % Exponential
            a0 = max(q_data); tau0 = mean(diff(t)) * N * 0.2;
            x0 = [a0, tau0];
            obj = @(x) sum((q_data - x(1) * (1 - exp(-(t - t(1)) / max(x(2), eps)))).^2);
            x_fit = fminsearch(obj, x0);
            q_fit{k} = x_fit(1) * (1 - exp(-max(0, t - t(1)) / max(x_fit(2), eps)));
            params_fit{k} = x_fit;
    end
    rss(k) = sum((q_data - q_fit{k}).^2);
end

%% BIC computation
BIC = N * log(rss / N) + nParams * log(N);
[~, idx_best] = min(BIC);
delta_BIC = BIC - min(BIC);

%% Posterior model probability (uniform prior)
prior = ones(1, nModels) / nModels;
if isfield(options, 'prior'), prior = options.prior(:)'; end
posterior = exp(-delta_BIC / 2) .* prior;
posterior = posterior / sum(posterior);

%% Model adequacy audit
residuals = cell(1, nModels);
rmse_fit = zeros(1, nModels);
for k = 1:nModels
    residuals{k} = q_data - q_fit{k};
    rmse_fit(k) = sqrt(mean(residuals{k}.^2));
end
all_inadequate = all(rmse_fit > 0.15 * max(abs(q_data)));

%% Output
result.modelNames = modelNames;
result.parameters = params_fit;
result.qFitted = q_fit;
result.RSS = rss;
result.RMSE = rmse_fit;
result.BIC = BIC;
result.deltaBIC = delta_BIC;
result.prior = prior;
result.posterior = posterior;
result.bestModel = modelNames{idx_best};
result.posteriorEntropy = -sum(posterior .* log(max(posterior, eps)));
result.modelAdequacy = 'ADEQUATE';
if all_inadequate
    result.modelAdequacy = 'ALL_MODELS_INADEQUATE';
    result.warnings = {'All candidate models show poor fit. Consider non-parametric model.'};
else
    result.warnings = {};
end
result.status = 'CONVERGED';
end

%% ══════════════════════════════════════════════════════════════════════════
%% Innovation 4: Probabilistic TIV Risk Analysis
%% ══════════════════════════════════════════════════════════════════════════

function result = run_probabilistic_tiv_risk(params, inputData, options)
% Monte Carlo / LHS-based probabilistic TIV risk assessment
% Computes: exceedance probability, VaR, CVaR, model-averaged risk

nSamples = 200;
if isfield(options, 'nSamples'), nSamples = options.nSamples; end
nModels = 4;
modelNames = {'Step', 'Ramp', 'Sine', 'Exponential'};

%% Define uncertain parameters
uncertainParams = define_uncertain_parameters(params);
nParams = numel(uncertainParams);

%% LHS sampling
seed = 42;
if isfield(options, 'seed'), seed = options.seed; end
rng(seed, 'twister');
X = lhs_custom(nSamples, nParams);

%% Scale samples
samples = zeros(nSamples, nParams);
for j = 1:nParams
    up = uncertainParams(j);
    if strcmp(up.distribution, 'uniform')
        samples(:, j) = up.lower + (up.upper - up.lower) * X(:, j);
    elseif strcmp(up.distribution, 'normal')
        samples(:, j) = up.nominal + up.std * randn(nSamples, 1);
    elseif strcmp(up.distribution, 'lognormal')
        mu_ln = log(up.nominal^2 / sqrt(up.nominal^2 + up.std^2));
        sig_ln = sqrt(log(1 + up.std^2 / up.nominal^2));
        samples(:, j) = lognrnd(mu_ln, sig_ln, nSamples, 1);
    else
        samples(:, j) = up.nominal * (0.7 + 0.6 * X(:, j));  % default ±30%
    end
end

%% Run TIV solver for each sample and each model
responseMetrics = cell(nSamples, nModels);
validFlag = false(nSamples, nModels);

for i = 1:nSamples  % serial execution
    ps = params;  % start from full params (preserves vsun, etc.)
    for j = 1:nParams
        fld = uncertainParams(j).field;
        if isfield(ps, fld)
            ps.(fld) = samples(i, j);
        end
    end
    % Update dependent fields
    ps.G = ps.E / (2 * (1 + ps.nu));
    ps.A = pi/4 * (ps.d^2 - (ps.d - 2*ps.thick)^2);
    ps.t_end = min(ps.t_end, 200);
    for k = 1:nModels
        try
            ps_k = ps;
            ps_k.heat_flux_mode = lower(modelNames{k});
            if strcmp(modelNames{k}, 'Step'), ps_k.heat_flux_rise_time = 0; end
            [~, u_out, ~, ~, ~] = performThermalAnalysis_Enhanced(ps_k);
            nd = size(u_out, 1);
            if nd >= 4
                tip_disp = u_out(nd-3, :);
                responseMetrics{i, k} = struct('maxDisp', max(abs(tip_disp)), ...
                    'rmsDisp', sqrt(mean(tip_disp.^2)), 'valid', true);
                validFlag(i, k) = true;
            else
                responseMetrics{i, k} = struct('maxDisp', NaN, 'rmsDisp', NaN, 'valid', false);
            end
        catch ME
            responseMetrics{i, k} = struct('maxDisp', NaN, 'rmsDisp', NaN, ...
                'valid', false, 'error', ME.message);
        end
    end
end

%% Risk metrics
u_lim = 0.5;  % 0.5 m displacement limit (example)
if isfield(options, 'u_limit'), u_lim = options.u_limit; end

model_prob = ones(1, nModels) / nModels;  % default uniform
if isfield(inputData, 'modelProbability') && isfield(inputData.modelProbability, 'posterior')
    model_prob = inputData.modelProbability.posterior;
end

% Model-averaged exceedance probability
exceed_count = 0; total_valid = 0;
conditional_risk = zeros(1, nModels);
for k = 1:nModels
    valid_k = validFlag(:, k);
    if any(valid_k)
        max_disp_k = arrayfun(@(r) r.maxDisp, [responseMetrics{valid_k, k}]);
        conditional_risk(k) = mean(max_disp_k > u_lim);
    end
end
model_averaged_risk = sum(model_prob .* conditional_risk);

%% VaR and CVaR for max displacement
all_valid_disp = [];
for i = 1:nSamples
    for k = 1:nModels
        if validFlag(i, k)
            all_valid_disp(end+1) = responseMetrics{i, k}.maxDisp;
        end
    end
end
all_valid_disp = sort(all_valid_disp);
n_valid = length(all_valid_disp);
idx_var = max(1, min(n_valid, round(0.95 * n_valid)));
VaR95 = all_valid_disp(idx_var);
CVaR95 = mean(all_valid_disp(idx_var:end));

%% Output
result.samples = samples;
result.uncertainParams = uncertainParams;
result.responseMetrics = responseMetrics;
result.validFlags = validFlag;
result.conditionalRisk = conditional_risk;
result.modelAveragedRisk = model_averaged_risk;
result.modelProbability = model_prob;
result.VaR95 = VaR95;
result.CVaR95 = CVaR95;
result.uLimit = u_lim;
result.nSamples = nSamples;
result.seed = seed;
result.status = 'COMPUTED';
result.convergenceNote = sprintf('Sample size: %d. Convergence not verified.', nSamples);
end

%% ══════════════════════════════════════════════════════════════════════════
%% Utility functions
%% ══════════════════════════════════════════════════════════════════════════

function up = define_uncertain_parameters(params)
% Define uncertain parameters with default distributions
% ALL distributions are user-configurable — defaults are placeholders
up = struct();
i = 1;
up(i).field = 'heat_flux_max';  up(i).name = 'Peak heat flux';      up(i).nominal = params.heat_flux_max;  up(i).distribution = 'uniform';  up(i).lower = 0.7*params.heat_flux_max;  up(i).upper = 1.3*params.heat_flux_max;  up(i).std = 0.1*params.heat_flux_max;  up(i).source = 'USER_DEFAULT'; i=i+1;
up(i).field = 'heat_flux_rise_time'; up(i).name = 'Rise time';    up(i).nominal = params.heat_flux_rise_time; up(i).distribution = 'uniform'; up(i).lower = 0.5*params.heat_flux_rise_time; up(i).upper = 1.5*params.heat_flux_rise_time; up(i).std = 0.1*params.heat_flux_rise_time; up(i).source = 'USER_DEFAULT'; i=i+1;
up(i).field = 'mu';               up(i).name = 'Damping ratio';   up(i).nominal = params.mu;               up(i).distribution = 'uniform'; up(i).lower = 0.5*params.mu;               up(i).upper = 2.0*params.mu;               up(i).std = 0.2*params.mu;              up(i).source = 'USER_DEFAULT'; i=i+1;
up(i).field = 'alpha';            up(i).name = 'CTE';             up(i).nominal = params.alpha;            up(i).distribution = 'uniform'; up(i).lower = 0.8*params.alpha;            up(i).upper = 1.2*params.alpha;            up(i).std = 0.05*params.alpha;           up(i).source = 'USER_DEFAULT'; i=i+1;
up(i).field = 'E';                up(i).name = 'Youngs modulus';  up(i).nominal = params.E;                up(i).distribution = 'uniform'; up(i).lower = 0.9*params.E;                up(i).upper = 1.1*params.E;                up(i).std = 0.03*params.E;               up(i).source = 'USER_DEFAULT'; i=i+1;
up(i).field = 'rho';              up(i).name = 'Density';         up(i).nominal = params.rho;              up(i).distribution = 'uniform'; up(i).lower = 0.95*params.rho;             up(i).upper = 1.05*params.rho;             up(i).std = 0.02*params.rho;             up(i).source = 'USER_DEFAULT'; i=i+1;
up(i).field = 'epsilon';          up(i).name = 'Emissivity';      up(i).nominal = params.epsilon;          up(i).distribution = 'uniform'; up(i).lower = 0.8*params.epsilon;          up(i).upper = 1.2*params.epsilon;          up(i).std = 0.1*params.epsilon;           up(i).source = 'USER_DEFAULT'; i=i+1;
up(i).field = 'k';                up(i).name = 'Conductivity';    up(i).nominal = params.k;                up(i).distribution = 'uniform'; up(i).lower = 0.85*params.k;               up(i).upper = 1.15*params.k;               up(i).std = 0.05*params.k;               up(i).source = 'USER_DEFAULT';
end

function X = lhs_custom(n, p)
% Custom LHS implementation (no toolbox dependency)
X = zeros(n, p);
for j = 1:p
    perm_vec = randperm(n);
    X(:, j) = (perm_vec' - rand(n, 1)) / n;
end
end
