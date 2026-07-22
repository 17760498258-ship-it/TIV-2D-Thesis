function stressResult = computeThermalStress2D(W_field, T_field, pp, t_idx)
% computeThermalStress2D — 二维板面内热应力估计
%  文献依据: Pandey & Pradyumna (2017), Hamza-Cherif & Houmat (2012)
%  基于 Kirchhoff 板理论从挠度曲率和温度场估计面内热应力
%
% 输入:
%   W_field — 挠度场 (nNodes × nSteps, m)
%   T_field — 温度场 (nNodes × nSteps, K)
%   pp      — plate_params 结构体
%   t_idx   — 时间索引 (默认 end)
%
% 输出:
%   stressResult.sigma_xx — x方向面内应力 (nNodes×1, Pa)
%   stressResult.sigma_yy — y方向面内应力 (nNodes×1, Pa)
%   stressResult.sigma_xy — 剪切应力 (nNodes×1, Pa)
%   stressResult.sigma_vm — von Mises 等效应力 (nNodes×1, Pa)
%   stressResult.maxSigma — 最大 von Mises 应力 (Pa)
%   stressResult.thermalStrain — 热应变估计

if nargin < 4, t_idx = size(W_field,2); end

g = pp.geom; m = pp.matl; th = pp.thermal;
nx = g.nx; ny = g.ny; nNodes = g.nNodes;
dx = g.dx; dy = g.dy;
h = g.h;
E = m.E; nu = m.nu; alpha_T = m.alpha;

% 提取当前时刻的挠度和温度
w = W_field(:, t_idx);        % m
T = T_field(:, t_idx);        % K
T0 = th.T0;

% 节点坐标重构
nNodesX = nx + 1; nNodesY = ny + 1;
nNodesActual = length(w);
if nNodesActual ~= nNodesX * nNodesY
    warning('computeThermalStress2D: node count mismatch (expected %d, got %d). Using simple estimate.', nNodesX*nNodesY, nNodesActual);
    stressResult = struct();
    stressResult.sigma_xx = zeros(nNodesActual,1);
    stressResult.sigma_yy = zeros(nNodesActual,1);
    stressResult.sigma_xy = zeros(nNodesActual,1);
    stressResult.sigma_vm = zeros(nNodesActual,1);
    stressResult.maxSigma = 0;
    stressResult.thermalStrain = alpha_T * (max(T) - T0);
    stressResult.description = 'Stress estimate skipped (grid mismatch)';
    return;
end
W = reshape(w, nNodesX, nNodesY)';  % nNodesY × nNodesX
Tmat = reshape(T, nNodesX, nNodesY)';

% 有限差分计算曲率
sigma_xx = zeros(nNodes, 1);
sigma_yy = zeros(nNodes, 1);
sigma_xy = zeros(nNodes, 1);

D_iso = E/(1-nu^2);

for iy = 2:nNodesY-1
    for ix = 2:nNodesX-1
        nid = (iy-1)*nNodesX + ix;

        % 曲率 (中心差分)
        kappa_xx = -(W(iy,ix+1) - 2*W(iy,ix) + W(iy,ix-1)) / dx^2;
        kappa_yy = -(W(iy+1,ix) - 2*W(iy,ix) + W(iy-1,ix)) / dy^2;
        kappa_xy = -(W(iy+1,ix+1) - W(iy+1,ix-1) - W(iy-1,ix+1) + W(iy-1,ix-1)) / (4*dx*dy);

        % 热应变 (面内)
        deltaT = Tmat(iy,ix) - T0;
        eps_th = alpha_T * deltaT;

        % 面内应力 (Kirchhoff 板, z=h/2处最大)
        z_max = h/2;
        sigma_xx(nid) = D_iso * z_max * (kappa_xx + nu*kappa_yy) - E*eps_th/(1-nu);
        sigma_yy(nid) = D_iso * z_max * (kappa_yy + nu*kappa_xx) - E*eps_th/(1-nu);
        sigma_xy(nid) = D_iso * (1-nu)/2 * z_max * kappa_xy;
    end
end

% von Mises 等效应力
sigma_vm = sqrt(sigma_xx.^2 + sigma_yy.^2 - sigma_xx.*sigma_yy + 3*sigma_xy.^2);

stressResult = struct();
stressResult.sigma_xx = sigma_xx;
stressResult.sigma_yy = sigma_yy;
stressResult.sigma_xy = sigma_xy;
stressResult.sigma_vm = sigma_vm;
stressResult.maxSigma = max(abs(sigma_vm));
stressResult.thermalStrain = alpha_T * (max(T) - T0);
stressResult.description = sprintf(['Thermal stress estimate (Kirchhoff plate)\n'...
    '  max(sigma_vm)=%.2e Pa, max(sigma_xx)=%.2e Pa\n'...
    '  thermal strain ≈ %.2e'], stressResult.maxSigma, max(abs(sigma_xx)), stressResult.thermalStrain);
end
