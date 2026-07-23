function q = heatFluxModel(t, modelType, params)
% heatFluxModel — 四类太阳热流模型独立函数
%  维度无关: 一维梁/二维板/三维结构均可调用
%  提取自: compute_heat_flux_profile.m (v20) 和文献 Bicer et al. (2022)
%
% 输入:
%   t         — 时间数组 (1×N 或 N×1), 单位 s
%   modelType — 热流类型: 'step' | 'ramp' | 'sinusoidal' | 'exponential'
%   params    — 参数结构体:
%     .qMax        — 最大太阳热流 (W/m²), 默认 1372
%     .t0          — 热流开始时间 (s), 默认 0
%     .tauRise     — 热流上升时间 (s), 默认 8
%     .theta       — 太阳入射角 (°), 0=垂直照射, 默认 0
%     .useCosTheta — 是否使用 cos(θ) 修正 (逻辑值), 默认 false
%                    (注意: sin(θ) 用于板面, cos(θ) 用于轴向)
%     .expRatio    — 指数热流在 tauRise 时达到 qMax 的比例, 默认 0.982 (=1-e⁻⁴)
%
% 输出:
%   q — 热流时间序列 (与 t 同尺寸), 单位 W/m², 保证非负
%
% 数学表达式:
%   阶跃 (Step):
%     q(t) = 0                (t < t0)
%     q(t) = qMax             (t ≥ t0)
%
%   线性斜坡 (Ramp):
%     q(t) = 0                (t < t0)
%     q(t) = qMax*(t-t0)/τr   (t0 ≤ t < t0+τr)
%     q(t) = qMax             (t ≥ t0+τr)
%
%   正弦 (Sinusoidal, 1/4正弦过渡):
%     q(t) = 0                (t < t0)
%     q(t) = qMax*sin(π(t-t0)/(2τr))  (t0 ≤ t < t0+τr)
%     q(t) = qMax             (t ≥ t0+τr)
%
%   指数 (Exponential):
%     q(t) = 0                (t < t0)
%     q(t) = qMax*(1-exp(-(t-t0)/τc))  (t0 ≤ t < t0+τr)
%     q(t) = qMax             (t ≥ t0+τr)
%     其中 τc = -τr / ln(1-expRatio)
%
% 示例:
%   t = 0:0.1:20;
%   p.qMax=1372; p.t0=0; p.tauRise=8; p.theta=60;
%   q = heatFluxModel(t, 'ramp', p);
%   plot(t, q);

%% ── 默认参数 ──────────────────────────────────────────────────────
if ~isfield(params, 'qMax'),        params.qMax = 1372;     end
if ~isfield(params, 't0'),          params.t0 = 0;          end
if ~isfield(params, 'tauRise'),     params.tauRise = 8;     end
if ~isfield(params, 'theta'),       params.theta = 0;       end
if ~isfield(params, 'useCosTheta'), params.useCosTheta = false; end
if ~isfield(params, 'expRatio'),    params.expRatio = 0.982; end  % ~1-e⁻⁴

qMax   = params.qMax;
t0     = params.t0;
tauR   = max(params.tauRise, 1e-6);  % 保证非零
theta  = params.theta;

%% ── 主计算 ────────────────────────────────────────────────────────
t = t(:)';           % 保证行向量
n = length(t);
q = zeros(1, n);

% 确定使用哪种模式
modeLower = lower(modelType);
if strcmp(modeLower, 'step') || strcmp(modeLower, 'constant')
    modeLower = 'step';
end
if strcmp(modeLower, 'ramp') || strcmp(modeLower, 'linear')
    modeLower = 'ramp';
end

switch modeLower
    case 'step'
        for i = 1:n
            if t(i) >= t0
                q(i) = qMax;
            end
        end

    case 'ramp'
        for i = 1:n
            if t(i) < t0
                q(i) = 0;
            elseif t(i) < t0 + tauR
                q(i) = qMax * (t(i) - t0) / tauR;
            else
                q(i) = qMax;
            end
        end

    case 'sinusoidal'
        for i = 1:n
            if t(i) < t0
                q(i) = 0;
            elseif t(i) < t0 + tauR
                q(i) = qMax * sin(pi/2 * (t(i) - t0) / tauR);
            else
                q(i) = qMax;
            end
        end

    case 'exponential'
        % τc = -τr / ln(1-expRatio)
        tauC = -tauR / log(1 - params.expRatio);
        for i = 1:n
            if t(i) < t0
                q(i) = 0;
            elseif t(i) < t0 + tauR
                q(i) = qMax * (1 - exp(-(t(i) - t0) / tauC));
            else
                q(i) = qMax;
            end
        end

    otherwise
        error('heatFluxModel: 未知热流类型 "%s"。支持: step, ramp, sinusoidal, exponential', modelType);
end

%% ── 入射角修正 ────────────────────────────────────────────────────
if params.useCosTheta && theta > 0
    thetaRad = theta * pi / 180;
    % 对于面板: I_eff = I_raw × sin(θ) (θ 为太阳与面板法向夹角)
    sinTheta = max(sin(thetaRad), 1e-6);
    q = q * sinTheta;
end

%% ── 非负保护 ──────────────────────────────────────────────────────
q = max(q, 0);

end
