%% assemble_thermal_2d.m — 二维双表面热有限元系统组装 (M2)
%  每节点 2 热 DOF (T_top, T_bottom), 共 2*nNodes 自由度

function thermal_sys = assemble_thermal_2d(mesh, material, surface, heatFlux, t_current, options)
% assemble_thermal_2d — 组装 C_T·Tdot + K_T·T + R_rad(T) = Q_abs(t)
%
% 输入:
%   mesh     — build_rectangular_plate_mesh 输出
%   material — .h, .rho, .cp, .kx, .ky, .kz
%   surface  — .top.absorptivity, .top.emissivity, .bottom.absorptivity, .bottom.emissivity
%   heatFlux — 当前时刻热流结构体: .q_solar (标量, W/m²)
%   t_current — 当前时间 (s), 用于评估热流
%   options  — .radiationModel ('LINEARIZED'|'NONLINEAR_T4'), .T_space, .T_ref
%
% 输出 thermal_sys:
%   .C_T     — 热容矩阵 (sparse, 2*nNodes × 2*nNodes, J/K)
%   .K_T     — 导热矩阵 (sparse, 2*nNodes × 2*nNodes, W/K)
%   .Q_abs   — 吸收热流向量 (2*nNodes × 1, W)
%   .R_rad   — 辐射向量函数句柄: @(T) R_rad(T)
%   .nThermalDOF — 热自由度总数

if nargin < 6, options = struct(); end
if ~isfield(options,'radiationModel'), options.radiationModel = 'NONLINEAR_T4'; end
if ~isfield(options,'T_space'),        options.T_space = 4; end
if ~isfield(options,'T_ref'),          options.T_ref = 293; end

nNodes    = mesh.nNodes;
nElem     = mesh.nElem;
elemConn  = mesh.elemConn;
nodeCoords = mesh.nodeCoords;
nThermalDOF = 2 * nNodes;

h  = material.h;
kx = material.kx;  ky = material.ky;  kz = material.kz;
rho = material.rho;
cp  = material.cp;

alpha_s_top = surface.top.absorptivity;
alpha_s_bot = surface.bottom.absorptivity;
eps_top     = surface.top.emissivity;
eps_bot     = surface.bottom.emissivity;

q_solar = heatFlux.q_solar;

% 存储单位热流参考用于后续缩放
thermal_sys.q_solar_ref = q_solar;
if q_solar < eps, q_solar = 1; end  % 避免除零

C_T = sparse(nThermalDOF, nThermalDOF);
K_T = sparse(nThermalDOF, nThermalDOF);
Q_abs = zeros(nThermalDOF, 1);

%% ── 单元循环 ────────────────────────────────────────────────────────
for eid = 1:nElem
    nodes = elemConn(eid, :);
    xy = nodeCoords(nodes, :);

    % 单位热流下的吸收 (1 W/m²), 后续在求解器中缩放
    q_abs_top_elem = alpha_s_top * 1.0;
    q_abs_bot_elem = alpha_s_bot * 1.0;

    [C_e, K_e, F_e, ~] = element_heat_q4(xy, h, kx, ky, kz, rho, cp, ...
        q_abs_top_elem, q_abs_bot_elem);

    % 全局 DOF: 每节点 [T_top, T_bot]
    edof = zeros(1, 8);
    for k = 1:4
        nd = nodes(k);
        edof(2*(k-1)+1) = 2*(nd-1) + 1;  % T_top
        edof(2*(k-1)+2) = 2*(nd-1) + 2;  % T_bot
    end

    C_T(edof, edof) = C_T(edof, edof) + C_e;
    K_T(edof, edof) = K_T(edof, edof) + K_e;
    Q_abs(edof) = Q_abs(edof) + F_e;
end

%% ── 辐射向量 (P0 FIX: Q4 consistent surface integral) ─────────────────
sigma_SB = 5.67e-8;
T_space  = options.T_space;
rad_params.eps_top     = eps_top;
rad_params.eps_bot     = eps_bot;
rad_params.sigma_SB    = sigma_SB;
rad_params.T_space     = T_space;
rad_params.nNodes      = nNodes;
rad_params.model       = options.radiationModel;
rad_params.mesh        = mesh;  % Store for Q4 integral

if strcmp(options.radiationModel, 'LINEARIZED')
    error('LINEARIZED radiation removed in P0 fix. Use NONLINEAR_T4 with assemble_surface_radiation_q4.');
else
    % P0: Use Q4 consistent surface integral (NO dx*dy per-node)
    R_rad_func = @(T) radiation_q4_nonlinear(T, rad_params);
end

%% ── 打包输出 ─────────────────────────────────────────────────────────
thermal_sys = struct();
thermal_sys.C_T         = C_T;
thermal_sys.K_T         = K_T;
thermal_sys.Q_abs       = Q_abs;
thermal_sys.R_rad_func  = R_rad_func;
thermal_sys.nThermalDOF = nThermalDOF;
thermal_sys.rad_params  = rad_params;
fprintf('  [assemble_thermal_2d] %d elem, %d thermal DOF | radiation: Q4_GAUSS_2X2\n', ...
    nElem, nThermalDOF);
end

%% ── Q4 nonlinear radiation (P0 FIX: consistent surface integral) ─────────
function R = radiation_q4_nonlinear(T, p)
nNodes = p.nNodes;
R = zeros(2*nNodes, 1);
T_top = T(1:2:end);
T_bot = T(2:2:end);
[R_top, ~, ~] = assemble_surface_radiation_q4(p.mesh, T_top, p.eps_top, p.sigma_SB, p.T_space);
[R_bot, ~, ~] = assemble_surface_radiation_q4(p.mesh, T_bot, p.eps_bot, p.sigma_SB, p.T_space);
R(1:2:end) = R_top;
R(2:2:end) = R_bot;
end
