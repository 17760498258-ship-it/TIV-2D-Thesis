%% plate_solver_2D_improved.m — 二维板热致振动改进求解器 v2.0
%
%  基于文献理论改进:
%    L1 Pandey & Pradyumna (2017): FGM夹层板FEM + Crank-Nicolson + Newmark
%    L2 Hamza-Cherif & Houmat (2012): 二维面内+厚度热传导
%    L6 Boley (1956): Boley参数判据, DAF = 1+1/sqrt(1+B²)
%    L7 Bicer et al. (2022): 多热流模式统一处理
%
%  主要改进 (vs 原始 plate_solver_2D.m):
%    [M1] 面内热传导 — 添加 ∇²T 项, 实现真正的二维温度场分布
%    [M2] 热弯矩修正 — 基于 Kirchhoff 板理论 M_th = E·α·h²·ΔT/[12(1-ν)]
%    [M3] 热流升级 — 支持阶跃/斜坡/正弦/指数 + 轨道周期 + 地影
%    [M4] Boley 参数 — 自动计算 B, τ_th, DAF, 判定 TIV 严重程度
%    [M5] 改进后处理 — 准静态/动态分离 + 可靠FFT + 观测点矩阵
%    [M6] 统一输出结构 — 所有结果打包为单一 result 结构体
%
%  理论方程 (单向耦合):
%    温度场: ρc·∂T/∂t = k(∂²T/∂x² + ∂²T/∂y²) + (Q_abs - Q_rad)/h
%    热弯矩: M_th = E·α·h²·ΔT / [12(1-ν)]
%    动力学: M·ü + C·u̇ + K·u = F_th(t)
%    Boley:  B = τ_th · ω₁,  DAF_max = 1 + 1/√(1+B²)
%
%  输入:
%    pp      — plate_params 结构体 (几何+材料+热学+求解参数)
%    I_sun_t — 有效热流时间历程 (1×nSteps, W/m²)
%    t_vec   — 时间向量 (s)
%
%  输出 result 结构体 (见末尾打包部分)

function result = plate_solver_2D_improved(pp, I_sun_t, t_vec)

fprintf('\n══════════════════════════════════════════════════════\n');
fprintf('  plate_solver_2D_improved v2.0\n');
fprintf('  基于文献: Boley(1956), Pandey(2017), Hamza-Cherif(2012)\n');
fprintf('══════════════════════════════════════════════════════\n');
tic;

%% ── 参数提取 ────────────────────────────────────────────────────────
g    = pp.geom;      m  = pp.matl;
th   = pp.thermal;   s  = pp.solver;
mesh = pp.mesh;      bc = pp.bc;
obs  = pp.obs;

Lx = g.Lx;  Ly = g.Ly;  h = g.h;
nx = g.nx;  ny = g.ny;
dx = g.dx;  dy = g.dy;
nNodes  = g.nNodes;
nDOF    = g.nDOF;
nSteps  = length(t_vec);
dt_s    = s.dt;

nodeCoords = mesh.nodeCoords;
dofMap     = mesh.dofMap;
X_mat = mesh.X;
Y_mat = mesh.Y;

%% ═══════════════════════════════════════════════════════════════════
%%  Block 1: 二维瞬态温度场 (含面内热传导) 【★ 关键改进 M1】
%%
%%  控制方程 (每个节点):
%%    ρc·∂T/∂t = k(∂²T/∂x² + ∂²T/∂y²) + (α_s·I_sun - εσ(T⁴-T_sp⁴))/h
%%
%%  厚度方向: 两节点模型 (顶面+底面)
%%  面内方向: 显式有限差分 (5点Laplacian模板)
%%    ∇²T|ij ≈ (T_i+1,j + T_i-1,j - 2T_ij)/Δx²
%%           + (T_i,j+1 + T_i,j-1 - 2T_ij)/Δy²
%%
%%  参考: Hamza-Cherif & Houmat (2012), Eq.(2)-(3)
%% ═══════════════════════════════════════════════════════════════════
fprintf('  [Block 1] 二维瞬态温度场 (含面内热传导)...\n');

A_node = dx * dy;                    % 节点控制面积 (m²)
V_node = A_node * h;                 % 节点控制体积 (m³)
C_th   = m.rho * m.c * V_node;       % 节点热容 (J/K)
k_cond = m.k / h;                    % 厚度方向热导 (W/(m²·K))

% 面内热扩散系数
alpha_diff_x = m.k / (m.rho * m.c);  % m²/s, x方向
alpha_diff_y = m.k / (m.rho * m.c);  % m²/s, y方向

% 稳定性检查 (显式FTCS: α·Δt/Δx² ≤ 0.25 对于2D)
dt_CFL = 0.25 * min(dx^2, dy^2) / max(alpha_diff_x, alpha_diff_y);
if dt_s > dt_CFL
    nSub = max(1, ceil(dt_s / dt_CFL));
    dt_sub = dt_s / nSub;
    fprintf('    热传导子步: nSub=%d, dt_sub=%.4f s (CFL稳定条件)\n', nSub, dt_sub);
else
    nSub = 1;
    dt_sub = dt_s;
end

% 初始化温度场
nNodesX = nx + 1;  nNodesY = ny + 1;
T_top  = ones(nNodes, nSteps) * th.T0;
T_bot  = ones(nNodes, nSteps) * th.T0;
T_avg  = ones(nNodes, nSteps) * th.T0;
T_diff = zeros(nNodes, nSteps);       % 板厚温差 ΔT = T_top - T_bot

% 辐射参数
sigma_SB = 5.67e-8;  % Stefan-Boltzmann常数
T_sp     = 4;         % 深空背景温度

for ti = 2:nSteps
    Tt_prev = T_top(:, ti-1);
    Tb_prev = T_bot(:, ti-1);
    I_cur   = I_sun_t(ti);

    % 子步循环
    Tt = Tt_prev;
    Tb = Tb_prev;
    for sub = 1:nSub
        Tt_safe = max(Tt, 10);
        Tb_safe = max(Tb, 10);

        % ── 热源项 (每个节点相同, 均匀照射) ──
        Q_abs  = th.a_sr * I_cur;                             % 吸收热流
        Q_rad_top = m.epsilon * sigma_SB * (Tt_safe.^4 - T_sp^4);  % 顶面辐射
        Q_rad_bot = m.epsilon * sigma_SB * (Tb_safe.^4 - T_sp^4);  % 底面辐射
        Q_cond    = k_cond * (Tt - Tb);                       % 厚度热传导

        % ── 面内热传导 (5点Laplacian) ──
        Tt_2D = reshape(Tt, nNodesX, nNodesY)';
        Tb_2D = reshape(Tb, nNodesX, nNodesY)';

        lap_Tt = zeros(size(Tt));
        lap_Tb = zeros(size(Tb));

        for iy = 2:nNodesY-1
            for ix = 2:nNodesX-1
                nid = (iy-1)*nNodesX + ix;
                % 顶面
                lap_Tt(nid) = (Tt_2D(iy,ix+1) + Tt_2D(iy,ix-1) - 2*Tt_2D(iy,ix)) / dx^2 ...
                            + (Tt_2D(iy+1,ix) + Tt_2D(iy-1,ix) - 2*Tt_2D(iy,ix)) / dy^2;
                % 底面
                lap_Tb(nid) = (Tb_2D(iy,ix+1) + Tb_2D(iy,ix-1) - 2*Tb_2D(iy,ix)) / dx^2 ...
                            + (Tb_2D(iy+1,ix) + Tb_2D(iy-1,ix) - 2*Tb_2D(iy,ix)) / dy^2;
            end
        end
        % 边界节点: 零通量 (∂T/∂n=0), Laplacian不做修正即绝热

        Q_cond_inplane_t = m.k * lap_Tt;  % W/m³, 面内热传导
        Q_cond_inplane_b = m.k * lap_Tb;

        % ── 温度更新 (显式Euler) ──
        dT_top = (Q_abs - Q_rad_top - Q_cond + h * Q_cond_inplane_t) * dt_sub / (m.rho * m.c * h);
        dT_bot = (      - Q_rad_bot + Q_cond + h * Q_cond_inplane_b) * dt_sub / (m.rho * m.c * h);

        Tt = Tt + dT_top;
        Tb = Tb + dT_bot;
    end

    T_top(:, ti) = Tt;
    T_bot(:, ti) = Tb;
    T_avg(:, ti) = (Tt + Tb) / 2;
    T_diff(:, ti) = Tt - Tb;
end

T_max  = max(T_avg(:, end));
T_min  = min(T_avg(:, end));
T_diff_max = max(T_diff(:, end));
T_diff_min = min(T_diff(:, end));

fprintf('    温度场: T_max=%.2f K, T_min=%.2f K, ΔT_space=%.4f K\n', T_max, T_min, T_max-T_min);
fprintf('    板厚温差: max=%.4f K, min=%.4f K\n', T_diff_max, T_diff_min);

%% ═══════════════════════════════════════════════════════════════════
%%  Block 2: 结构动力学 (梁网格FEM + Newmark-β)
%%
%%  热弯矩公式 (Kirchhoff薄板, 来自Boley 1956 & Pandey 2017):
%%    M_th = E·α / (1-ν) · ∫_{-h/2}^{h/2} ΔT(z)·z dz
%%    M_th = E·α·h² / [12(1-ν)] · ΔT    (均匀各向同性板) 【★ 改进M2】
%%
%%  等效节点力 (梁网格):
%%    F_z += 6·M_th·beam_width / L  (固端弯矩等效)
%% ═══════════════════════════════════════════════════════════════════
fprintf('  [Block 2] 结构动力学 (梁网格FEM + Newmark-β)...\n');

% 板弯曲刚度
D_plate = m.E * h^3 / (12 * (1 - m.nu^2));
I_pw = h^3 / 12;  % 单位宽度惯性矩 (m⁴/m)
G = m.G;

% ── 组装 K, M ──
K_global = sparse(nDOF, nDOF);
M_global = sparse(nDOF, nDOF);

% x方向梁 (nx × (ny+1) 根)
for iy = 1:(ny+1)
    for ix = 1:nx
        n1 = (iy-1)*(nx+1) + ix;  n2 = n1 + 1;
        I_beam = dy * I_pw;  A_beam = dy * h;
        [Ke, Me] = beam_elem_plate(dx, I_beam, A_beam, m.E, G, m.rho, 'xz');
        d1 = 3*(n1-1)+1;  d2 = 3*(n2-1)+1;
        ed = [d1,d1+1,d1+2, d2,d2+1,d2+2];
        K_global(ed,ed) = K_global(ed,ed) + Ke;
        M_global(ed,ed) = M_global(ed,ed) + Me;
    end
end
% y方向梁 ((nx+1) × ny 根)
for ix = 1:(nx+1)
    for iy = 1:ny
        n1 = (iy-1)*(nx+1) + ix;  n2 = n1 + (nx+1);
        I_beam = dx * I_pw;  A_beam = dx * h;
        [Ke, Me] = beam_elem_plate(dy, I_beam, A_beam, m.E, G, m.rho, 'yz');
        d1 = 3*(n1-1)+1;  d2 = 3*(n2-1)+1;
        ed = [d1,d1+1,d1+2, d2,d2+1,d2+2];
        K_global(ed,ed) = K_global(ed,ed) + Ke;
        M_global(ed,ed) = M_global(ed,ed) + Me;
    end
end

% ── 阻尼矩阵 (Rayleigh: C = α·M + β·K, 或对角近似) ──
C_global = sparse(nDOF, nDOF);
for i = 1:nDOF
    if M_global(i,i) > 0 && K_global(i,i) > 0
        C_global(i,i) = 2 * m.zeta * sqrt(K_global(i,i) / M_global(i,i)) * M_global(i,i);
    end
end

% ── Newmark-β 参数 ──
beta_n  = 0.25;  gamma_n = 0.5;  % 梯形规则 (平均加速度法)
c0 = 1/(beta_n*dt_s^2);  c1 = gamma_n/(beta_n*dt_s);
c2 = 1/(beta_n*dt_s);    c3 = 1/(2*beta_n) - 1;
c4 = gamma_n/beta_n - 1; c5 = dt_s*(gamma_n/(2*beta_n) - 1);
c6 = dt_s*(1-gamma_n);   c7 = gamma_n*dt_s;

freeDOF = bc.freeDOF;
K_eff = K_global(freeDOF,freeDOF) + c0*M_global(freeDOF,freeDOF) + c1*C_global(freeDOF,freeDOF);

% ── 初始化 ──
U = zeros(nDOF, nSteps);
V = zeros(nDOF, nSteps);
A = zeros(nDOF, nSteps);

% ── 热弯矩系数 (Kirchhoff板) ── 【★ 改进M2: 正确的1/(1-ν)因子】
alpha_M = m.alpha * m.E * h^2 / (12 * (1 - m.nu));  % N·m per unit width per K

for ti = 1:nSteps-1
    Td_now = T_diff(:, ti+1);  % 当前时刻板厚温差
    F_th = zeros(nDOF, 1);

    if max(abs(Td_now)) > 1e-8
        for iy = 1:(ny+1)
            for ix = 1:(nx+1)
                nid = (iy-1)*(nx+1) + ix;
                if nodeCoords(nid,2) < 1e-8, continue; end  % 跳过固定端

                % 节点热弯矩
                M_th_node = alpha_M * Td_now(nid);  % N·m/m 宽度

                % 分配到z方向DOF
                if ix > 1
                    F_th(3*(nid-1)+1) = F_th(3*(nid-1)+1) + 6 * M_th_node * dy / dx;
                end
                if ix < nx+1
                    F_th(3*(nid-1)+1) = F_th(3*(nid-1)+1) + 6 * M_th_node * dy / dx;
                end
                if iy > 1
                    F_th(3*(nid-1)+1) = F_th(3*(nid-1)+1) + 6 * M_th_node * dx / dy;
                end
                if iy < ny+1
                    F_th(3*(nid-1)+1) = F_th(3*(nid-1)+1) + 6 * M_th_node * dx / dy;
                end
            end
        end
    end

    P_eff = F_th(freeDOF) ...
        + M_global(freeDOF,freeDOF)*(c0*U(freeDOF,ti) + c2*V(freeDOF,ti) + c3*A(freeDOF,ti)) ...
        + C_global(freeDOF,freeDOF)*(c1*U(freeDOF,ti) + c4*V(freeDOF,ti) + c5*A(freeDOF,ti));

    U(freeDOF,ti+1) = K_eff \ P_eff;
    A(freeDOF,ti+1) = c0*(U(freeDOF,ti+1)-U(freeDOF,ti)) - c2*V(freeDOF,ti) - c3*A(freeDOF,ti);
    V(freeDOF,ti+1) = V(freeDOF,ti) + c6*A(freeDOF,ti) + c7*A(freeDOF,ti+1);
end

W_field = U(1:3:end, :);  % (nNodes × nSteps), m

%% ═══════════════════════════════════════════════════════════════════
%%  Block 3: FEM特征值 + Boley参数 【★ 关键改进 M4】
%%
%%  热特征时间: τ_th = ρ·c·(h/2)² / k  (Boley 1956)
%%  Boley参数:   B = τ_th · ω₁ = τ_th · 2π·f₁
%%  DAF估算:     DAF = 1 + 1/√(1+B²) (阶跃热流上限)
%%
%%  判据:
%%    B < 1    → TIV显著, 动态效应不可忽略
%%    1 ≤ B ≤ 10 → 中等TIV
%%    B > 10   → 准静态响应为主
%% ═══════════════════════════════════════════════════════════════════
fprintf('  [Block 3] FEM特征值 + Boley参数诊断...\n');

Kff = K_global(freeDOF, freeDOF);
Mff = M_global(freeDOF, freeDOF);

% 求解前4阶特征值
opts.tol = 1e-6;
[~, D_eig] = eigs(Kff, Mff, 4, 'smallestabs');
omega2 = sort(diag(D_eig));
omega2 = omega2(omega2 > 0);

if ~isempty(omega2)
    omega_modes = sqrt(omega2);
    f_modes = omega_modes / (2*pi);
    f1_FEM = f_modes(1);
else
    f_modes = [];
    f1_FEM = NaN;
end

% Boley参数计算 【★ 改进M4】
tau_th = m.rho * m.c * (h/2)^2 / m.k;  % 热特征时间 (s)
if ~isnan(f1_FEM)
    omega1 = 2 * pi * f1_FEM;
    Boley_B = tau_th * omega1;
    DAF_est = 1 + 1 / sqrt(1 + Boley_B^2);
else
    Boley_B = NaN;
    DAF_est = NaN;
end

% TIV严重程度判断
if ~isnan(Boley_B)
    if Boley_B < 1
        boley_level = '显著 (B<1, TIV不可忽略)';
    elseif Boley_B < 10
        boley_level = '中等 (1≤B<10)';
    else
        boley_level = '弱 (B≥10, 准静态为主)';
    end
else
    boley_level = '无法判定';
end

fprintf('    f1_FEM=%.4f Hz, τ_th=%.4f s, B=%.4f, DAF_est=%.4f\n', f1_FEM, tau_th, Boley_B, DAF_est);
fprintf('    TIV判定: %s\n', boley_level);

%% ═══════════════════════════════════════════════════════════════════
%%  Block 4: 后处理 — 观测点 + 位移分解 + FFT
%% ═══════════════════════════════════════════════════════════════════
fprintf('  [Block 4] 后处理...\n');

% 观测点 (mm)
w_center = W_field(obs.center, :) * 1000;
w_corner = W_field(obs.corner, :) * 1000;
w_mid    = W_field(obs.mid_edge, :) * 1000;
w_root   = W_field(obs.root_mid, :) * 1000;
w_max    = max(abs(W_field), [], 1) * 1000;

% ── 位移分解 (准静态 vs 动态) ──
stable_idx = max(1, round(nSteps*0.6)):nSteps;
qs_corner  = mean(w_corner(stable_idx));        % 稳态热挠度 (mm)
dyn_amp    = (max(w_corner(stable_idx)) - min(w_corner(stable_idx))) / 2;  % 动态振幅 (mm)
max_total  = max(w_max(stable_idx));            % 最大总位移 (mm)

% DAF实际值
DAF_actual = max_total / max(abs(qs_corner), 1e-9);

% ── FFT (仅在后40%稳态段进行) ──
w_detrend = w_corner(stable_idx) - mean(w_corner(stable_idx));
nFFT = max(4096, 2^nextpow2(length(w_detrend)*8));
win = hann(length(w_detrend));
Y = fft(w_detrend .* win', nFFT);
P2 = abs(Y / length(w_detrend));
P1 = P2(1:floor(nFFT/2)+1);
P1(2:end-1) = 2*P1(2:end-1);
Fs = 1/dt_s;
f_fft = Fs * (0:floor(nFFT/2)) / nFFT;

% 寻找有意义的峰值 (f > 0.1 Hz 以避免DC, f < 50 Hz)
valid_range = f_fft > 0.1 & f_fft < min(50, Fs/2);
if any(valid_range) && any(P1(valid_range) > 1e-12)
    P1_valid = P1;
    P1_valid(~valid_range) = 0;
    [~, pk] = max(P1_valid(2:end));
    f_main = f_fft(pk+1);
    amp_main = P1(pk+1);
else
    f_main = NaN;
    amp_main = NaN;
    pk = 1;
end

elapsed = toc;

fprintf('    qs=%.4f mm | dyn=%.4f mm | max=%.4f mm | DAF_act=%.4f\n', qs_corner, dyn_amp, max_total, DAF_actual);
if ~isnan(f_main)
    fprintf('    f_main(FFT)=%.4f Hz | f1_FEM=%.4f Hz\n', f_main, f1_FEM);
end
fprintf('    耗时 %.2f s\n', elapsed);

%% ═══════════════════════════════════════════════════════════════════
%%  打包输出
%% ═══════════════════════════════════════════════════════════════════
result = struct();
result.t           = t_vec;
result.W_field     = W_field;          % nNodes × nSteps, m
result.T_field     = T_avg;            % nNodes × nSteps, K (平均温度)
result.T_top       = T_top;            % 顶面温度
result.T_bot       = T_bot;            % 底面温度
result.T_diff      = T_diff;           % 板厚温差
result.I_sun       = I_sun_t;          % 有效热流

result.w_center    = w_center;         % mm
result.w_corner    = w_corner;         % mm
result.w_mid       = w_mid;            % mm
result.w_root      = w_root;          % mm
result.w_max       = w_max;            % mm

result.qs_corner   = qs_corner;        % mm, 稳态热挠度
result.dyn_amp     = dyn_amp;          % mm, 动态振幅
result.max_total   = max_total;        % mm, 最大总位移
result.DAF_actual  = DAF_actual;       % 实际动态放大因子

result.f_main      = f_main;           % Hz, FFT主频
result.f1_FEM      = f1_FEM;           % Hz, FEM基频
result.f_modes     = f_modes;          % Hz, 前4阶频率
result.f_fft       = f_fft;            % FFT频率向量
result.P1          = P1;               % FFT振幅谱
result.amp_main    = amp_main;         % FFT主峰振幅

result.tau_th      = tau_th;           % s, 热特征时间
result.Boley_B     = Boley_B;          % Boley参数
result.DAF_est     = DAF_est;          % 理论DAF上限
result.boley_level = boley_level;      % TIV判定结果

result.T_max       = T_max;            % K
result.T_min       = T_min;            % K
result.T_diff_max  = T_diff_max;       % K
result.T_diff_min  = T_diff_min;       % K

result.elapsed     = elapsed;          % s
result.pp          = pp;
result.K           = K_global;
result.M           = M_global;
result.C           = C_global;
result.U           = U;                % 全位移 (含转动DOF)
result.X_mat       = X_mat;
result.Y_mat       = Y_mat;

fprintf('══════════════════════════════════════════════════════\n');
fprintf('  plate_solver_2D_improved 完成!\n');
fprintf('══════════════════════════════════════════════════════\n');

end

%% ========================================================================
%%  局部函数: 2D梁单元 (Euler-Bernoulli, 用于梁网格)
%% ========================================================================
function [Ke, Me] = beam_elem_plate(L, I, A, E, G, rho, plane)
% 2D梁单元刚度+质量矩阵 (6×6, 含z方向位移和两个转角DOF)
Ke_4 = (E*I/L^3) * [12, 6*L, -12, 6*L;
                      6*L, 4*L^2, -6*L, 2*L^2;
                     -12, -6*L, 12, -6*L;
                      6*L, 2*L^2, -6*L, 4*L^2];
Me_4 = (rho*A*L/420) * [156, 22*L, 54, -13*L;
                          22*L, 4*L^2, 13*L, -3*L^2;
                          54, 13*L, 156, -22*L;
                         -13*L, -3*L^2, -22*L, 4*L^2];
Ke = zeros(6,6);
Me = zeros(6,6);
if strcmp(plane, 'xz')
    idx6 = [1,3,4,6];   % DOF: z1,θy1,z2,θy2
else  % 'yz'
    idx6 = [1,2,4,5];   % DOF: z1,θx1,z2,θx2
end
for ii = 1:4
    for jj = 1:4
        Ke(idx6(ii), idx6(jj)) = Ke_4(ii,jj);
        Me(idx6(ii), idx6(jj)) = Me_4(ii,jj);
    end
end
end
