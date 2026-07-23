function f1 = compute_theoretical_f1(params)
% compute_theoretical_f1 — FEM 特征值法计算结构基频
%
% 输入:
%   params — 结构体，需包含以下字段:
%     .l, .d, .thick, .ne, .A, .E, .rho, .Mtip, .Jtip
%
% 输出:
%   f1 — 一阶弯曲基频 (Hz)
%
% 方法:
%   Euler-Bernoulli 梁单元 (2 DOF/节点: w, θ)
%   组装全局刚度阵 K 和质量阵 M，求解广义特征值问题 Kφ = ω²Mφ
%   悬臂梁固定端边界条件 (根部 w=0, θ=0)
%   含末端集中质量 Mtip 和转动惯量 Jtip 的精确影响
%
% 参考文献:
%   与 ThermalResponseAnalysisSystem_v20 内嵌版本完全一致
%   验证: 对默认参数 (L=5.91, Mt=5, Jt=200), f₁ ≈ 0.05665 Hz

L   = params.l;
d   = params.d;
t_w = params.thick;
ne  = params.ne;
A   = params.A;
E   = params.E;
rho = params.rho;
Mt  = params.Mtip;
Jt  = params.Jtip;

L_e = L / ne;
Iy  = pi * d^3 * t_w / 8;
m_e = rho * A * L_e;
n_dof = (ne + 1) * 2;

K = zeros(n_dof);
M = zeros(n_dof);

% Euler-Bernoulli 梁单元矩阵 (弯曲平面 4×4)
Ke = (E * Iy / L_e^3) * [
    12,       6*L_e,    -12,       6*L_e;
    6*L_e,    4*L_e^2,  -6*L_e,    2*L_e^2;
   -12,      -6*L_e,     12,      -6*L_e;
    6*L_e,    2*L_e^2,  -6*L_e,    4*L_e^2
];

Me = (m_e / 420) * [
    156,      22*L_e,    54,      -13*L_e;
    22*L_e,    4*L_e^2,  13*L_e,   -3*L_e^2;
     54,      13*L_e,   156,      -22*L_e;
   -13*L_e,   -3*L_e^2, -22*L_e,    4*L_e^2
];

% 组装全局矩阵
for i = 1:ne
    idx = (i-1)*2 + 1 : (i-1)*2 + 4;
    K(idx, idx) = K(idx, idx) + Ke;
    M(idx, idx) = M(idx, idx) + Me;
end

% 末端集中质量 + 转动惯量
M(end-1, end-1) = M(end-1, end-1) + Mt;
M(end, end) = M(end, end) + Jt;

% 悬臂梁边界条件 (删除根部 2 个 DOF)
K = K(3:end, 3:end);
M = M(3:end, 3:end);

% 广义特征值求解
[~, D] = eig(K, M);
omega2 = diag(D);
omega1 = sqrt(min(omega2(omega2 > 0)));
f1 = omega1 / (2 * pi);
end
