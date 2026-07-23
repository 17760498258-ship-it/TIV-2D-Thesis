function result = compute_boley_scan_v24(params, options)
% compute_boley_scan_v24 — Boley scan with continuous curves + marker points (v24)
%
% Two-layer scan:
%   [A] Dense: logspace(log10(0.5),log10(1000),100) for smooth SCI curves
%   [B] Marker: [1,5,10,50,100,500] + refinement [12,13,15,20,30] for table
%
% Adds alpha = tau_r/tau_th dimensionless ratio.
% Clearly labels RSS as ENGINEERING_SCREENING.
% FEM columns reserved but filled with NaN until FEM is connected.
%
% OUTPUT:
%   result — struct:
%     .tau_th, .omega1, .f1, .B_classical, .DAF_classical
%     .tau_r_dense, .tau_eff_dense, .B_eff_dense, .DAF_eff_dense, .alpha_dense
%     .tau_r_mark, .tau_eff_mark, .B_eff_mark, .DAF_eff_mark, .alpha_mark
%     .B_crit_tau_r (tau_r where B_eff = 10)
%     .table (for GUI, based on marker points)
%     .has_FEM (always false unless FEM connected)
%     .summary

if nargin < 2, options = struct(); end

modal = solve_structural_modes(params);
f1 = modal.frequencies(1);
omega1 = modal.omega(1);

% Classical
b0 = evaluate_boley(params, modal);
tau_th = b0.tau_th_classical;
B_classical = omega1 * tau_th;
DAF_classical = 1 + 1/sqrt(1 + B_classical^2);

%% ── [A] Dense continuous scan ─────────────────────────────────────────
tau_r_dense = logspace(log10(0.5), log10(1000), 100);
n_dense = length(tau_r_dense);
tau_eff_dense = zeros(1, n_dense);
B_eff_dense = zeros(1, n_dense);
DAF_eff_dense = zeros(1, n_dense);

for i = 1:n_dense
    tau_eff_dense(i) = hypot(tau_th, tau_r_dense(i));
    B_eff_dense(i) = omega1 * tau_eff_dense(i);
    DAF_eff_dense(i) = 1 + 1/sqrt(1 + B_eff_dense(i)^2);
end
alpha_dense = tau_r_dense / tau_th;

%% ── [B] Marker points (for table + scatter markers) ───────────────────
tau_r_mark = [1, 5, 10, 12, 13, 15, 20, 30, 50, 100, 500];
n_mark = length(tau_r_mark);
tau_eff_mark = zeros(1, n_mark);
B_eff_mark = zeros(1, n_mark);
DAF_eff_mark = zeros(1, n_mark);

for i = 1:n_mark
    tau_eff_mark(i) = hypot(tau_th, tau_r_mark(i));
    B_eff_mark(i) = omega1 * tau_eff_mark(i);
    DAF_eff_mark(i) = 1 + 1/sqrt(1 + B_eff_mark(i)^2);
end
alpha_mark = tau_r_mark / tau_th;

%% ── Critical tau_r: find B_eff = 10 ───────────────────────────────────
tau_r_crit = NaN;
if B_eff_dense(1) < 10 && B_eff_dense(end) > 10
    % B_eff crosses 10 → interpolate
    tau_r_crit = interp1(B_eff_dense, tau_r_dense, 10, 'pchip');
end

%% ── Region classification ─────────────────────────────────────────────
regions = cell(1, n_mark);
for i = 1:n_mark
    if B_eff_mark(i) < 1
        regions{i} = 'Strong-dynamic';
    elseif B_eff_mark(i) < 10
        regions{i} = 'Transition';
    else
        regions{i} = 'Quasi-static';
    end
end

status_str = 'SCREENING_ONLY';

%% ── Build table (marker points, 12 columns) ───────────────────────────
tbl = cell(n_mark, 12);
for i = 1:n_mark
    tbl{i,1}  = tau_r_mark(i);          % tau_r [s]
    tbl{i,2}  = tau_th;                 % tau_th [s]
    tbl{i,3}  = tau_eff_mark(i);        % tau_eff [s]
    tbl{i,4}  = alpha_mark(i);          % alpha = tau_r/tau_th
    tbl{i,5}  = B_classical;            % B_classical
    tbl{i,6}  = B_eff_mark(i);          % B_eff
    tbl{i,7}  = DAF_classical;          % DAF_classical
    tbl{i,8}  = DAF_eff_mark(i);        % DAF_eff
    tbl{i,9}  = NaN;                    % DAF_FEM (not connected)
    tbl{i,10} = NaN;                    % Error_DAF_pct
    tbl{i,11} = regions{i};             % Region
    tbl{i,12} = status_str;             % Status
end

%% ── Summary ────────────────────────────────────────────────────────────
if B_classical < 1; reg_cla = '强动态区 (Strong-dynamic)';
elseif B_classical < 10; reg_cla = '过渡区 (Transition)';
else; reg_cla = '准静态主导区 (Quasi-static)'; end

if ~isnan(tau_r_crit)
    crit_line = sprintf('B_eff=10 对应的临界上升时间 tau_r_crit ≈ %.1f s。', tau_r_crit);
else
    crit_line = '在当前扫描范围内未达到 B_eff=10 阈值。';
end

summary_cn = {
    '===== Boley参数分析 — 自动总结 (v24) ====='; '';
    sprintf('一、结构参数: f1=%.4f Hz, omega1=%.4f rad/s', f1, omega1);
    sprintf('   经典热特征时间 tau_th = %.2f s (传导+辐射)', tau_th);
    sprintf('   经典Boley数 B_classical = omega1 * tau_th = %.2f', B_classical);
    sprintf('   经典DAF_classical = 1 + 1/sqrt(1+B^2) = %.4f', DAF_classical);
    sprintf('   响应区域: %s', reg_cla); '';
    sprintf('二、扫描范围: tau_r = [%.1f, %.1f] s (%d 个密集扫描点, %d 个标记点)', ...
        tau_r_dense(1), tau_r_dense(end), n_dense, n_mark);
    sprintf('   tau_eff 变化: %.2f → %.2f s', tau_eff_mark(1), tau_eff_mark(end));
    sprintf('   B_eff 变化:   %.2f → %.2f', B_eff_mark(1), B_eff_mark(end));
    sprintf('   DAF_eff 变化: %.4f → %.4f', DAF_eff_mark(1), DAF_eff_mark(end)); '';
    sprintf('三、%s', crit_line); '';
    '四、三阶段规律:';
    '   tau_r << tau_th (alpha << 1): 结构热惯性主导, tau_eff ≈ tau_th, DAF 高, 动态效应显著';
    sprintf('   tau_r ~ tau_th (alpha ~ 1): 过渡区, B_eff 在 1-10 之间');
    '   tau_r >> tau_th (alpha >> 1): 外部加载时间主导, tau_eff ≈ tau_r, DAF → 1, 趋于准静态'; '';
    '五、因果关系链:';
    '   tau_r  增大 → tau_eff  增大 → B  增大 → DAF  减小 → 系统趋于准静态'; '';
    '六、方法说明:';
    '   当前结果采用 RSS 工程近似: tau_eff = sqrt(tau_th^2 + tau_r^2)';
    '   DAF 公式: DAF = 1 + 1/sqrt(1+B^2) 适用于阶跃/快速热流、线性 Euler-Bernoulli 梁';
    '   尚未接入 FEM 瞬态温度场提取 DAF_FEM。';
    '   当前状态: SCREENING_ONLY — 仅为工程判别曲线，尚未形成 FEM 验证闭环。';
    '   B=1 和 B=10 是过渡指标，不是热颤振阈值。';
};

%% ── Output ─────────────────────────────────────────────────────────────
result.tau_th = tau_th;
result.omega1 = omega1;
result.f1 = f1;
result.B_classical = B_classical;
result.DAF_classical = DAF_classical;

result.tau_r_dense = tau_r_dense;
result.tau_eff_dense = tau_eff_dense;
result.B_eff_dense = B_eff_dense;
result.DAF_eff_dense = DAF_eff_dense;
result.alpha_dense = alpha_dense;

result.tau_r_mark = tau_r_mark;
result.tau_eff_mark = tau_eff_mark;
result.B_eff_mark = B_eff_mark;
result.DAF_eff_mark = DAF_eff_mark;
result.alpha_mark = alpha_mark;

result.tau_r_crit = tau_r_crit;
result.regions = regions;
result.has_FEM = false;
result.status = 'SCREENING_ONLY';
result.table = tbl;
result.summary_cn = summary_cn;
end
