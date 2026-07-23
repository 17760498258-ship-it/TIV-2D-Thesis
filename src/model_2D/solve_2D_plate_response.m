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
%% Block 4: 瞬态板厚温度场求解 (两节点模型: 顶面+底面)
%%
%% 物理模型:
%%   顶面: C_half·dT_top/dt = α_s·I_sun - εσ(T_top⁴ - T_space⁴) - k·(T_top - T_bot)/h
%%   底面: C_half·dT_bot/dt =         - εσ(T_bot⁴ - T_space⁴) + k·(T_top - T_bot)/h
%%   其中 C_half = ρ·c·h/2 (半板厚热容, J/(m²·K))
%%
%%   板厚温差: ΔT(x,y,t) = T_top - T_bot
%%   平均温度: T_avg(x,y,t) = (T_top + T_bot)/2
%%
%% 假设:
%%   - 面内无热传导 (节点温度独立演化)
%%   - 辐射仅从表面发出 (顶面+底面)
%%   - 材料属性不随温度变化
%%   - 导热系数 k 为体积值 (W/m·K)
%% ═══════════════════════════════════════════════════════════════════
fprintf('  [Block 4] 瞬态板厚温度场...\n');

A_node = dx * dy;
C_half = m.rho * m.c * (t / 2);           % J/(m²·K), 半板厚单位面积热容
k_cond = m.k / t;                          % W/(m²·K), 板厚方向导热系数
dt_solver = s.dt;

% 初始化顶面/底面温度 (每个节点)
T_top = ones(nNodes, nSteps) * th.T0;
T_bot = ones(nNodes, nSteps) * th.T0;
T_avg = ones(nNodes, nSteps) * th.T0;
T_diff = zeros(nNodes, nSteps);

% 显式 Euler 时间推进 (子步循环确保稳定性)
nSub = max(1, ceil(dt_solver / 0.001));  % 温度子步 ≤ 0.001s
dt_sub = dt_solver / nSub;

for ti = 2:nSteps
    Tt = T_top(:, ti-1);
    Tb = T_bot(:, ti-1);
    I_cur = I_sun_t(ti);

    for sub = 1:nSub
        Tt_safe = max(Tt, 10);
        Tb_safe = max(Tb, 10);

        % 顶面: 吸收 - 辐射 - 传导
        Q_abs = th.a_sr * I_cur;
        Q_rad_top = m.epsilon * th.sigma_SB * (Tt_safe.^4 - th.T_space^4);
        Q_cond    = k_cond * (Tt - Tb);

        dT_top = (Q_abs - Q_rad_top - Q_cond) * dt_sub / C_half;
        dT_bot = (-m.epsilon * th.sigma_SB * (Tb_safe.^4 - th.T_space^4) + Q_cond) * dt_sub / C_half;

        Tt = Tt + dT_top;
        Tb = Tb + dT_bot;
    end

    T_top(:, ti) = Tt;
    T_bot(:, ti) = Tb;
    T_avg(:, ti) = (Tt + Tb) / 2;
    T_diff(:, ti) = Tt - Tb;
end

T_max = max(T_avg(:, end));
fprintf('    瞬态温差范围: %.2f–%.2f K (稳态近似: %.4f K)\n', ...
    min(T_diff(:,end)), max(T_diff(:,end)), th.a_sr*th.I_max*t/m.k);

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

% 热弯矩系数: M_th = E·α·h²/12 · ΔT · beam_width  (per beam)
% 物理: 热曲率 κ_th = α·ΔT/h, 弯矩 = E·I·κ_th
alpha_M_coeff = m.alpha * m.E * t^2 / 12;  % N·m per unit width per K

for ti = 1:nSteps-1
    Td_now = T_diff(:, ti+1);
    Td_max = max(Td_now);
    F_th = zeros(nDOF, 1);

    if Td_max > 1e-6  % 有显著温差时才计算
        % 热弯矩 → 等效节点力
        for iy = 1:(ny+1)
            for ix = 1:(nx+1)
                nid = (iy-1)*(nx+1) + ix;
                if nodeCoords(nid,2) < 1e-8, continue; end

                M_th_node = alpha_M_coeff * Td_now(nid);  % N·m/m

                % x方向梁 (每根宽 dy)
                if ix > 1
                    Mxz = M_th_node * dy;
                    F_th(3*(nid-1)+1) = F_th(3*(nid-1)+1) + 6*Mxz/dx;
                end
                if ix < nx+1
                    Mxz = M_th_node * dy;
                    F_th(3*(nid-1)+1) = F_th(3*(nid-1)+1) + 6*Mxz/dx;
                end
                % y方向梁 (每根宽 dx)
                if iy > 1
                    Myz = M_th_node * dx;
                    F_th(3*(nid-1)+1) = F_th(3*(nid-1)+1) + 6*Myz/dy;
                end
                if iy < ny+1
                    Myz = M_th_node * dx;
                    F_th(3*(nid-1)+1) = F_th(3*(nid-1)+1) + 6*Myz/dy;
                end
            end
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

%% 别名
function varargout = solve_2D_plate_TIV(varargin)
    [varargout{1:nargout}] = plate_solver_2D(varargin{:});
end
