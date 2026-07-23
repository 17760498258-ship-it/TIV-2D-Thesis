function result = plate_solver_2D(pp, I_sun_t, t_vec)
% plate_solver_2D — 二维板热致振动统一求解器
%
% 包含:
%   Block 4: 二维温度场求解 (集中热容 + 辐射)
%   Block 5: 二维结构动力学求解 (梁网格 + Newmark)
%   Block 6: 频域分析 (FFT)
%
% 输入:
%   pp      — plate_params 输出
%   I_sun_t — 有效热流时间历程 (1×nSteps, W/m²)
%   t_vec   — 时间向量 (s)
%
% 输出 result 结构体:
%   .t         — 时间向量
%   .W_field   — 挠度场 (nNodes × nSteps, m)
%   .T_field   — 温度场 (nNodes × nSteps, K)
%   .w_center  — 中心点位移时程 (mm)
%   .w_corner  — 角点位移时程 (mm)
%   .w_mid     — 边中点位移时程 (mm)
%   .w_max     — 全场最大位移时程 (mm)
%   .qs_corner — 稳态热挠度 (mm)
%   .dyn_amp   — 动态振幅 (mm)
%   .max_total — 最大总位移 (mm)
%   .f_main    — FFT 主频 (Hz)
%   .f1_FEM    — FEM 特征值基频 (Hz)
%   .T_max     — 全场最高温度 (K)
%   .elapsed   — 计算用时 (s)

fprintf('  [plate_solver] 开始求解...\n');
tic;

%% ── 提取参数 ────────────────────────────────────────────────────────
g  = pp.geom;
m  = pp.matl;
th = pp.thermal;
s  = pp.solver;
mesh = pp.mesh;
bc   = pp.bc;
obs  = pp.obs;

Lx = g.Lx; Ly = g.Ly; t = g.h;
nx = g.nx; ny = g.ny;
dx = g.dx; dy = g.dy;
nNodes = g.nNodes; nDOF = g.nDOF;
nodeCoords = mesh.nodeCoords;
dofMap = mesh.dofMap;
nSteps = length(t_vec);

%% ═══════════════════════════════════════════════════════════════════
%% Block 4: 温度场求解
%% ═══════════════════════════════════════════════════════════════════
fprintf('  [Block 4] 温度场求解...\n');

% 集中热容参数
A_node  = dx * dy;
V_node  = A_node * t;
A_rad   = 2 * A_node;
C_th    = m.rho * m.c * V_node;  % J/K, 节点热容

% 初始化
T_field = ones(nNodes, nSteps) * th.T0;
T_diff  = zeros(nNodes, nSteps);

% 显式 Euler 时间推进
for ti = 2:nSteps
    T_prev = T_field(:, ti-1);
    I_cur  = I_sun_t(ti);

    Q_absorbed = th.a_sr * I_cur * A_node;
    T_safe  = max(T_prev, 10);
    Q_rad   = m.epsilon * th.sigma_SB * A_rad .* (T_safe.^4 - th.T_space^4);
    dT      = (Q_absorbed - Q_rad) * s.dt / C_th;
    T_field(:, ti) = T_prev + dT;

    % 板厚温差 (稳态近似)
    q_top = th.a_sr * I_cur;
    T_diff(:, ti) = q_top * t / m.k;
end

T_max = max(T_field(:, end));
fprintf('    末端最高温度: %.1f K, 最大温差: %.4f K\n', T_max, max(T_diff(:,end)));

%% ═══════════════════════════════════════════════════════════════════
%% Block 5: 结构动力学求解 (梁网格 + Newmark)
%% ═══════════════════════════════════════════════════════════════════
fprintf('  [Block 5] 结构动力学求解...\n');

I_pw = t^3 / 12;  % 单位宽度惯性矩

% 组装 K, M
K = sparse(nDOF, nDOF);
M_mat = sparse(nDOF, nDOF);

for iy = 1:(ny+1)
    for ix = 1:nx
        n1 = (iy-1)*(nx+1) + ix; n2 = n1 + 1;
        Ix = dy * I_pw; A_beam = dy * t;
        [Ke, Me] = beam_elem_2D_plate(dx, Ix, A_beam, m.E, m.G, m.rho, 'xz');
        d1 = 3*(n1-1)+1; d2 = 3*(n2-1)+1;
        ed = [d1,d1+1,d1+2, d2,d2+1,d2+2];
        K(ed,ed) = K(ed,ed) + Ke; M_mat(ed,ed) = M_mat(ed,ed) + Me;
    end
end
for ix = 1:(nx+1)
    for iy = 1:ny
        n1 = (iy-1)*(nx+1) + ix; n2 = n1 + (nx+1);
        Iy = dx * I_pw; A_beam = dx * t;
        [Ke, Me] = beam_elem_2D_plate(dy, Iy, A_beam, m.E, m.G, m.rho, 'yz');
        d1 = 3*(n1-1)+1; d2 = 3*(n2-1)+1;
        ed = [d1,d1+1,d1+2, d2,d2+1,d2+2];
        K(ed,ed) = K(ed,ed) + Ke; M_mat(ed,ed) = M_mat(ed,ed) + Me;
    end
end

% 阻尼: C = 2*zeta*sqrt(k/m) * M (对角近似)
C_mat = sparse(nDOF, nDOF);
for i = 1:nDOF
    if M_mat(i,i) > 0 && K(i,i) > 0
        C_mat(i,i) = 2 * m.zeta * sqrt(K(i,i) / M_mat(i,i)) * M_mat(i,i);
    end
end

% Newmark 参数
dt_s = s.dt;
beta_n  = 0.25; gamma_n = 0.5;
c0 = 1/(beta_n*dt_s^2); c1 = gamma_n/(beta_n*dt_s);
c2 = 1/(beta_n*dt_s);   c3 = 1/(2*beta_n)-1;
c4 = gamma_n/beta_n-1;  c5 = dt_s*(gamma_n/(2*beta_n)-1);
c6 = dt_s*(1-gamma_n);  c7 = gamma_n*dt_s;

freeDOF = bc.freeDOF;
K_eff = K(freeDOF,freeDOF) + c0*M_mat(freeDOF,freeDOF) + c1*C_mat(freeDOF,freeDOF);

U = zeros(nDOF, nSteps);
V = zeros(nDOF, nSteps);
A_mat = zeros(nDOF, nSteps);

% 热弯矩系数
alpha_eff_coeff = m.alpha * m.E * t^2 / 6;

for ti = 1:nSteps-1
    Td_now = T_diff(:, ti+1);
    F_th = zeros(nDOF, 1);

    % 热弯矩 → 等效节点力
    for iy = 1:(ny+1)
        for ix = 1:(nx+1)
            nid = (iy-1)*(nx+1) + ix;
            if nodeCoords(nid,2) < 1e-8, continue; end

            M_th = alpha_eff_coeff * Td_now(nid);
            % 分配到 z 方向 DOF
            if ix > 1,     F_th(3*(nid-1)+1) = F_th(3*(nid-1)+1) + M_th * dy / dx; end
            if ix < nx+1,  F_th(3*(nid-1)+1) = F_th(3*(nid-1)+1) + M_th * dy / dx; end
            if iy > 1,     F_th(3*(nid-1)+1) = F_th(3*(nid-1)+1) + M_th * dx / dy; end
            if iy < ny+1,  F_th(3*(nid-1)+1) = F_th(3*(nid-1)+1) + M_th * dx / dy; end
        end
    end

    P_eff = F_th(freeDOF) ...
        + M_mat(freeDOF,freeDOF)*(c0*U(freeDOF,ti) + c2*V(freeDOF,ti) + c3*A_mat(freeDOF,ti)) ...
        + C_mat(freeDOF,freeDOF)*(c1*U(freeDOF,ti) + c4*V(freeDOF,ti) + c5*A_mat(freeDOF,ti));

    U(freeDOF,ti+1) = K_eff \ P_eff;
    A_mat(freeDOF,ti+1) = c0*(U(freeDOF,ti+1)-U(freeDOF,ti)) - c2*V(freeDOF,ti) - c3*A_mat(freeDOF,ti);
    V(freeDOF,ti+1) = V(freeDOF,ti) + c6*A_mat(freeDOF,ti) + c7*A_mat(freeDOF,ti+1);
end

W_field = U(1:3:end, :);  % (nNodes × nSteps), m

%% ═══════════════════════════════════════════════════════════════════
%% 后处理: 位移分解 + FFT
%% ═══════════════════════════════════════════════════════════════════
fprintf('  [后处理] 位移分解 + FFT...\n');

% 观测点
w_center = W_field(obs.center, :) * 1000;   % mm
w_corner = W_field(obs.corner, :) * 1000;
w_mid    = W_field(obs.mid_edge, :) * 1000;
w_max    = max(abs(W_field), [], 1) * 1000;

% 位移分解 (取后 40% 为稳态段)
stable_idx = max(1, round(nSteps*0.6)):nSteps;
qs_corner  = mean(w_corner(stable_idx));
dyn_amp    = (max(w_corner(stable_idx)) - min(w_corner(stable_idx))) / 2;
max_total  = max(w_max(stable_idx));

% FFT
w_detrend = w_corner(stable_idx) - mean(w_corner(stable_idx));
nFFT = max(4096, 2^nextpow2(length(w_detrend)*8));
Y = fft(w_detrend .* hann(length(w_detrend))', nFFT);
P2 = abs(Y / length(w_detrend));
P1 = P2(1:floor(nFFT/2)+1);
P1(2:end-1) = 2*P1(2:end-1);
Fs = 1/dt_s;
f_fft = Fs * (0:floor(nFFT/2)) / nFFT;
[~, pk] = max(P1(2:end));
f_main = f_fft(pk+1);

% FEM 特征值
Kff = K(freeDOF,freeDOF); Mff = M_mat(freeDOF,freeDOF);
[~, D_eig] = eigs(Kff, Mff, 4, 'smallestabs');
om2 = sort(diag(D_eig)); om2 = om2(om2>0);
f1_FEM = sqrt(om2(1))/(2*pi);

elapsed = toc;

%% ═══════════════════════════════════════════════════════════════════
%% 打包输出
%% ═══════════════════════════════════════════════════════════════════
result = struct();
result.t         = t_vec;
result.W_field   = W_field;
result.T_field   = T_field;
result.I_sun     = I_sun_t;
result.w_center  = w_center;
result.w_corner  = w_corner;
result.w_mid     = w_mid;
result.w_max     = w_max;
result.qs_corner = qs_corner;
result.dyn_amp   = dyn_amp;
result.max_total = max_total;
result.f_main    = f_main;
result.f1_FEM    = f1_FEM;
result.f_fft     = f_fft;
result.P1        = P1;
result.pk_idx    = pk;
result.T_max     = T_max;
result.T_diff_max = max(T_diff(:,end));
result.elapsed   = elapsed;
result.pp        = pp;
result.K         = K;
result.M         = M_mat;
result.U         = U;

fprintf('  [plate_solver] 完成! 耗时 %.2f s\n', elapsed);
fprintf('    qs=%.4f mm, dyn=%.4f mm, max=%.4f mm, f_main=%.4f Hz\n', ...
    qs_corner, dyn_amp, max_total, f_main);

end

%% ========================================================================
function [Ke, Me] = beam_elem_2D_plate(L, I, A, E, G, rho, plane)
    Ke_4 = (E*I/L^3)*[12,6*L,-12,6*L; 6*L,4*L^2,-6*L,2*L^2; -12,-6*L,12,-6*L; 6*L,2*L^2,-6*L,4*L^2];
    Me_4 = (rho*A*L/420)*[156,22*L,54,-13*L; 22*L,4*L^2,13*L,-3*L^2; 54,13*L,156,-22*L; -13*L,-3*L^2,-22*L,4*L^2];
    Ke = zeros(6,6); Me = zeros(6,6);
    idx6 = [1,2,4,5];
    if strcmp(plane,'xz'), idx6 = [1,3,4,6]; end
    for ii=1:4, for jj=1:4, Ke(idx6(ii),idx6(jj))=Ke_4(ii,jj); Me(idx6(ii),idx6(jj))=Me_4(ii,jj); end, end
end
