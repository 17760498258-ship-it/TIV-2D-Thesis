function qxy = heatFluxModel2D(x, y, t, modelType, params)
% heatFluxModel2D — 二维板结构空间-时间热流函数
%  将一维热流模型 q(t) 扩展为二维 q(x,y,t), 支持多种空间分布模式
%
% 输入:
%   x, y      — 板面坐标 (标量/向量/矩阵), m
%   t         — 当前时间 (标量) 或时间数组
%   modelType — 热流类型: 'step'|'ramp'|'sinusoidal'|'exponential'
%   params    — 参数结构体:
%     .qMax              — 最大太阳热流 (W/m²), 默认 1372
%     .t0                — 热流开始时间 (s), 默认 0
%     .tauRise           — 热流上升时间 (s), 默认 8
%     .theta             — 太阳入射角 (°), 默认 0
%     .useCosTheta       — 入射角修正 (逻辑), 默认 false
%     .expRatio          — 指数达到比例, 默认 0.982
%     .spatialType       — 空间分布类型:
%       'uniform'        — 全板均匀 (默认)
%       'gradient_x'     — 沿x线性渐变 q·(x/Lx)
%       'gradient_y'     — 沿y线性渐变 q·(y/Ly)
%       'half_x'         — x>Lx/2 受照
%       'half_y'         — y>Ly/2 受照
%       'corner'         — 仅角部1/4受照
%       'custom'         — 使用 mask 字段
%     .Lx, .Ly           — 板长、板宽 (m), 用于渐变
%     .mask              — 自定义遮挡矩阵 (与x,y同尺寸, 0~1)
%     .orbitType         — 轨道类型 (预留, 用于未来地影周期)
%     .includeAlbedo     — 反照率 (W/m²), 默认 0
%     .includeEarthIR    — 地球红外 (W/m²), 默认 0
%
% 输出:
%   qxy — 热流空间-时间分布 (与 x, y 同尺寸), W/m², 保证非负
%
% 示例:
%   [X,Y] = meshgrid(0:0.1:1, 0:0.1:0.5);
%   p.Lx=1; p.Ly=0.5; p.qMax=1400; p.tauRise=8; p.theta=60;
%   p.spatialType='gradient_x'; p.useCosTheta=true;
%   q = heatFluxModel2D(X, Y, 5, 'ramp', p);
%   surf(X, Y, q);

%% ── 默认参数 ──────────────────────────────────────────────────
if ~isfield(params,'qMax'),        params.qMax = 1372;     end
if ~isfield(params,'t0'),          params.t0 = 0;          end
if ~isfield(params,'tauRise'),     params.tauRise = 8;     end
if ~isfield(params,'theta'),       params.theta = 0;       end
if ~isfield(params,'useCosTheta'), params.useCosTheta = false; end
if ~isfield(params,'expRatio'),    params.expRatio = 0.982; end
if ~isfield(params,'spatialType'), params.spatialType = 'uniform'; end
if ~isfield(params,'includeAlbedo'), params.includeAlbedo = 0; end
if ~isfield(params,'includeEarthIR'), params.includeEarthIR = 0; end

%% ── 时间热流 q(t) ────────────────────────────────────────────
p_time = struct('qMax',params.qMax,'t0',params.t0,'tauRise',params.tauRise,...
    'theta',0,'useCosTheta',false,'expRatio',params.expRatio);
q_t = heatFluxModel(t, modelType, p_time);  % 标量时间热流

%% ── 空间分布 mask(x,y) ──────────────────────────────────────
sz = size(x);
mask = ones(sz);

switch lower(params.spatialType)
    case 'uniform'
        mask = ones(sz);

    case 'gradient_x'
        if isfield(params,'Lx') && params.Lx > 0
            mask = max(0, min(1, x / params.Lx));
        else
            mask = max(0, min(1, x / max(x(:))));
        end

    case 'gradient_y'
        if isfield(params,'Ly') && params.Ly > 0
            mask = max(0, min(1, y / params.Ly));
        else
            mask = max(0, min(1, y / max(y(:))));
        end

    case 'half_x'
        Lx_ref = max(x(:));
        if isfield(params,'Lx'), Lx_ref = params.Lx; end
        mask = double(x >= Lx_ref/2);

    case 'half_y'
        Ly_ref = max(y(:));
        if isfield(params,'Ly'), Ly_ref = params.Ly; end
        mask = double(y >= Ly_ref/2);

    case 'corner'
        Lx_ref = max(x(:)); Ly_ref = max(y(:));
        if isfield(params,'Lx'), Lx_ref = params.Lx; end
        if isfield(params,'Ly'), Ly_ref = params.Ly; end
        mask = double(x >= Lx_ref/2 & y >= Ly_ref/2);

    case 'custom'
        if isfield(params,'mask') && isequal(size(params.mask), sz)
            mask = params.mask;
        else
            warning('heatFluxModel2D: custom 模式缺少有效 mask, 回退为 uniform');
        end

    otherwise
        warning('heatFluxModel2D: 未知 spatialType "%s", 回退为 uniform', params.spatialType);
end

%% ── 合成 q(x,y,t) = q(t) * mask(x,y) + 反照 + 红外 ──────────
qxy = q_t * mask + params.includeAlbedo + params.includeEarthIR;

%% ── 入射角修正 ──────────────────────────────────────────────
if params.useCosTheta && params.theta > 0
    thetaRad = params.theta * pi / 180;
    sinTheta = max(sin(thetaRad), 1e-6);
    qxy = qxy * sinTheta;
end

%% ── 非负保护 ────────────────────────────────────────────────
qxy = max(qxy, 0);

end
