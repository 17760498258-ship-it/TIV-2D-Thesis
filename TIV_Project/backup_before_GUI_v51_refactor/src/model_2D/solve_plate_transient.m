%% solve_plate_transient.m — 板瞬态动力学求解器 (M4)
%  M·a + C·v + K·u = F_T(t) + F_g
%  Newmark average acceleration (β=0.25, γ=0.5)
%  时变准静态分解: u_qs(t) = K⁻¹·F_T(t), u_dyn(t) = u_total - u_qs - u_gravity

function dyn = solve_plate_transient(sys, bc, F_T_history, t_vec, options)
% solve_plate_transient — Mindlin 板瞬态热致振动求解
%
% 输入:
%   sys       — assemble_plate_system 输出 (.K, .M)
%   bc        — 边界条件 (.freeDOF, .fixedDOF)
%   F_T_history — 热载荷历史 (nDOF × nSteps, N)
%   t_vec     — 时间向量 (1×nSteps, s)
%   options   — .damping (struct), .F_gravity (nDOF×1), .verbose
%
% 输出 dyn:
%   .U_total, .V_total, .A_total — 位移/速度/加速度历史
%   .U_qs     — 时变准静态响应 (nDOF × nSteps)
%   .U_dyn    — 热动态分量
%   .W_total, .W_qs, .W_dyn — 横向挠度场 (nNodes × nSteps, m)
%   .DAF_point, .DAF_field, .DAF_modal — 重定义的 DAF
%   .status   — 'OK' | 'FAILED'

if nargin < 5, options = struct(); end
if ~isfield(options,'verbose'), options.verbose = true; end

nSteps = length(t_vec);
dt    = t_vec(2) - t_vec(1);
nDOF  = sys.nDOF;
nNodes = sys.nNodes;
freeDOF = bc.freeDOF;
nFree = length(freeDOF);

K = sys.K; M = sys.M;

%% ── Rayleigh 阻尼 ────────────────────────────────────────────────────
if isfield(options,'damping') && isfield(options.damping,'type') ...
   && strcmp(options.damping.type,'RAYLEIGH')
    a0 = options.damping.a0;
    a1 = options.damping.a1;
    C = a0 * M + a1 * K;
else
    % 默认: 1% 临界阻尼比在基频
    modal = solve_plate_modes(K, M, freeDOF, 4);
    if modal.success
        omega1 = 2 * pi * modal.f1;
        zeta = 0.01;
        a0 = 2 * zeta * omega1;
        a1 = 2 * zeta / omega1;
    else
        a0 = 0.1; a1 = 1e-5;
    end
    C = a0 * M + a1 * K;
end

%% ── 重力静态响应 ─────────────────────────────────────────────────────
if isfield(options,'F_gravity') && ~isempty(options.F_gravity)
    F_g = options.F_gravity;
else
    F_g = zeros(nDOF, 1);
end

U_gravity = zeros(nDOF, 1);
if any(F_g)
    Kff = K(freeDOF, freeDOF);
    U_gravity(freeDOF) = stable_linear_solve(Kff, F_g(freeDOF));
end

%% ── Newmark 参数 ──────────────────────────────────────────────────────
beta_n  = 0.25;
gamma_n = 0.5;
c0 = 1/(beta_n*dt^2);  c1 = gamma_n/(beta_n*dt);
c2 = 1/(beta_n*dt);    c3 = 1/(2*beta_n) - 1;
c4 = gamma_n/beta_n - 1; c5 = dt*(gamma_n/(2*beta_n) - 1);
c6 = dt*(1 - gamma_n); c7 = gamma_n*dt;

Kff = K(freeDOF, freeDOF); Mff = M(freeDOF, freeDOF); Cff = C(freeDOF, freeDOF);
K_eff = Kff + c0*Mff + c1*Cff;

%% ── 初始化 ───────────────────────────────────────────────────────────
U_total = zeros(nDOF, nSteps);
V_total = zeros(nDOF, nSteps);
A_total = zeros(nDOF, nSteps);
U_qs    = zeros(nDOF, nSteps);  % 时变准静态
U_dyn   = zeros(nDOF, nSteps);  % 热动态分量

status = 'OK';

%% ── 时间推进 ─────────────────────────────────────────────────────────
if options.verbose
    fprintf('  [solve_plate_transient] %d steps, dt=%.4fs, %d free DOF\n', nSteps, dt, nFree);
end

for n = 1:nSteps-1
    Un = U_total(:, n); Vn = V_total(:, n); An = A_total(:, n);
    Fn = F_T_history(:, n+1) + F_g;

    % ── 时变准静态: K·u_qs = F_T(t) ──────────────────────────────────
    U_qs_n = zeros(nDOF, 1);
    try
        U_qs_n(freeDOF) = stable_linear_solve(Kff, F_T_history(freeDOF, n+1));
    catch
        U_qs_n(freeDOF) = 0;
        status = 'FAILED';
    end
    U_qs(:, n+1) = U_qs_n;

    % ── Newmark 步 ───────────────────────────────────────────────────
    Fn_free = Fn(freeDOF);
    P_eff = Fn_free + Mff*(c0*Un(freeDOF) + c2*Vn(freeDOF) + c3*An(freeDOF)) ...
                     + Cff*(c1*Un(freeDOF) + c4*Vn(freeDOF) + c5*An(freeDOF));

    Unp1_free = stable_linear_solve(K_eff, P_eff);
    if any(isnan(Unp1_free)) || any(isinf(Unp1_free))
        status = 'FAILED';
        Unp1_free = Un(freeDOF);
    end

    Anp1_free = c0*(Unp1_free - Un(freeDOF)) - c2*Vn(freeDOF) - c3*An(freeDOF);
    Vnp1_free = Vn(freeDOF) + c6*An(freeDOF) + c7*Anp1_free;

    U_total(freeDOF, n+1) = Unp1_free;
    V_total(freeDOF, n+1) = Vnp1_free;
    A_total(freeDOF, n+1) = Anp1_free;

    % ── 动态分量: u_dyn = u_total - u_qs - u_gravity ──────────────────
    U_dyn(:, n+1) = U_total(:, n+1) - U_qs_n - U_gravity;
end

%% ── 提取横向挠度 ─────────────────────────────────────────────────────
W_total = U_total(3:5:end, :);    % (nNodes × nSteps, m)
W_qs    = U_qs(3:5:end, :);
W_dyn   = U_dyn(3:5:end, :);
W_grav  = U_gravity(3:5:end);      % (nNodes × 1, m)

%% ── DAF 计算 (重定义) ────────────────────────────────────────────────
% 关键点 DAF (角点)
nid_corner = nNodes;  % 右下角
w_total_c = abs(W_total(nid_corner, :) - W_grav(nid_corner));
w_qs_c     = abs(W_qs(nid_corner, :));
DAF_point  = max(w_total_c) / max(max(w_qs_c), eps);

% 全场 DAF
w_total_all = max(abs(W_total - W_grav), [], 1);
w_qs_all     = max(abs(W_qs), [], 1);
DAF_field    = max(w_total_all) / max(max(w_qs_all), eps);

% 模态 DAF (使用质量归一化模态)
modal_daf = struct('values', [], 'status', 'NOT_COMPUTED');
try
    modal_p = solve_plate_modes(K, M, freeDOF, 4);
    if modal_p.success && ~isempty(modal_p.modes)
        phi = zeros(nDOF, size(modal_p.modes, 2));
        phi(freeDOF, :) = modal_p.modes;
        M_diag = diag(phi' * M * phi);
        for im = 1:size(phi,2)
            if M_diag(im) > eps
                phi(:,im) = phi(:,im) / sqrt(M_diag(im));
            end
        end
        n_modes = size(phi, 2);
        modal_daf.values = zeros(1, n_modes);
        modal_daf.status = 'OK';
        for im = 1:n_modes
            q_total = phi(:,im)' * M * (U_total - U_gravity);
            q_qs    = phi(:,im)' * M * U_qs;
            denom = max(abs(q_qs));
            if denom > 1e-12 * max(abs(q_total))
                modal_daf.values(im) = max(abs(q_total)) / denom;
            else
                modal_daf.values(im) = NaN;
            end
        end
    end
catch
    modal_daf.status = 'FAILED';
end

%% ── 动静态恒等式检查 ─────────────────────────────────────────────────
% u_total = u_qs + u_dyn + u_gravity
identity_residual = zeros(1, nSteps);
for n = 1:nSteps
    diff_vec = U_total(:,n) - U_qs(:,n) - U_dyn(:,n) - U_gravity;
    identity_residual(n) = norm(diff_vec) / max(norm(U_total(:,n)), eps);
end
max_identity_residual = max(identity_residual);

%% ── 打包输出 ─────────────────────────────────────────────────────────
dyn = struct();
dyn.t_vec    = t_vec;
dyn.U_total  = U_total;   dyn.V_total  = V_total;   dyn.A_total = A_total;
dyn.U_qs     = U_qs;      dyn.U_dyn    = U_dyn;     dyn.U_gravity = U_gravity;
dyn.W_total  = W_total;   dyn.W_qs     = W_qs;      dyn.W_dyn    = W_dyn;
dyn.DAF_point = DAF_point; dyn.DAF_field = DAF_field;
dyn.DAF_modal = modal_daf;
dyn.status    = status;
dyn.identity_residual_max = max_identity_residual;
dyn.nSteps = nSteps; dyn.dt = dt; dyn.nDOF = nDOF;

if options.verbose
    fprintf('  [solve_plate_transient] DAF_point=%.3f, DAF_field=%.3f, ', DAF_point, DAF_field);
    fprintf('ident_resid=%.2e, status=%s\n', max_identity_residual, status);
end
end
