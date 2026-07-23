function result = compute_orbit_comparison_v24(params)
% compute_orbit_comparison_v24 — Orbit Boley screening + dense curve (v24)
% Fixes: GEO 36000km consistency, SSO/MEO REPRESENTATIVE, dense tau_r scan
% Table: 16 columns, LITERATURE_REPLAY vs REPRESENTATIVE_PRESET marked.

modal = solve_structural_modes(params);
f1 = modal.frequencies(1); omega1 = modal.omega(1);

bb = evaluate_boley(params, modal);
tau_th = bb.tau_th_classical;
B_classical = omega1 * tau_th;
DAF_classical = 1 + 1/sqrt(1 + B_classical^2);

%% ── Orbit data (Jiang 2025 for LEO/GEO/DRO, SSO/MEO representative) ──
% GEO altitude: 36000 km per Jiang 2025 (NOT 35786 km standard GEO)
orbit_data = {
    'LEO', 508,    5687,   2146,    9,    'LITERATURE_REPLAY (Jiang 2025)';
    'SSO', 600,    5800,   2100,   10,    'REPRESENTATIVE_PRESET (not Jiang)';
    'MEO', 20200,  43200,  4500,   45,    'REPRESENTATIVE_PRESET (GPS-like)';
    'GEO', 36000,  86400,  3860,  150,    'LITERATURE_REPLAY (Jiang 2025)';
    'DRO', 70000,  1209600,17280, 2196,   'LITERATURE_REPLAY (Jiang 2025)';
};
n_orb = size(orbit_data,1);

orb_names = orbit_data(:,1); alt_km = cell2mat(orbit_data(:,2));
period_s = cell2mat(orbit_data(:,3)); umbra_s = cell2mat(orbit_data(:,4));
pen_s = cell2mat(orbit_data(:,5)); data_status = orbit_data(:,6);

%% ── Dense tau_r scan for continuous Boley curve ───────────────────────
tau_r_dense = logspace(log10(0.5), log10(3000), 120);
tau_eff_dense = hypot(tau_th, tau_r_dense);
B_eff_dense = omega1 * tau_eff_dense;
DAF_eff_dense = 1 + 1./sqrt(1 + B_eff_dense.^2);
alpha_dense = tau_r_dense / tau_th;

%% ── Per-orbit RSS screening ───────────────────────────────────────────
tau_RSS = hypot(tau_th, pen_s');
B_RSS = omega1 * tau_RSS;
DAF_RSS = 1 + 1./sqrt(1 + B_RSS.^2);

regions = cell(1, n_orb);
for i = 1:n_orb
    dyn_excess = 100 * (DAF_RSS(i) - 1);
    if dyn_excess > 10,       regions{i} = 'Dynamic-transition';
    elseif dyn_excess > 5,    regions{i} = 'Weak-dynamic';
    elseif dyn_excess > 2,    regions{i} = 'Quasi-static screening';
    elseif dyn_excess > 1,    regions{i} = 'Deep quasi-static';
    else,                     regions{i} = 'Dynamic negligible';
    end
end

%% ── tau_r_crit: B_eff = 10 ────────────────────────────────────────────
tau_r_crit = NaN;
if B_eff_dense(1) < 10 && B_eff_dense(end) > 10
    tau_r_crit = interp1(B_eff_dense, tau_r_dense, 10, 'pchip');
end

%% ── Table (16 columns) ────────────────────────────────────────────────
tbl = cell(n_orb, 16);
for i = 1:n_orb
    tbl{i,1}  = orb_names{i};
    tbl{i,2}  = sprintf('%d', alt_km(i));
    tbl{i,3}  = sprintf('%d', period_s(i));
    tbl{i,4}  = sprintf('%.0f', period_s(i)/60);
    tbl{i,5}  = sprintf('%d', umbra_s(i));
    tbl{i,6}  = sprintf('%.0f', umbra_s(i)/60);
    tbl{i,7}  = sprintf('%.0f', pen_s(i));
    tbl{i,8}  = sprintf('%.2f', B_classical);
    tbl{i,9}  = sprintf('%.2f', B_RSS(i));
    tbl{i,10} = sprintf('%.4f', DAF_RSS(i));
    tbl{i,11} = 'NOT_RUN';  % DAF_FEM
    tbl{i,12} = regions{i};
    tbl{i,13} = data_status{i};
    tbl{i,14} = 'SCREENING_ONLY';
    tbl{i,15} = iif_o4(strcmp(data_status{i}(1:9),'LITERATUR'), 'Literature', 'Preset');
    tbl{i,16} = '';
end

%% ── Sensitivity decomposition ──────────────────────────────────────────
S_tau_th_pct = 100 * tau_th^2 ./ (tau_th^2 + pen_s.^2);
S_tau_r_pct  = 100 * pen_s.^2  ./ (tau_th^2 + pen_s.^2);
result.sensitivity = struct('S_tau_th_pct', S_tau_th_pct, 'S_tau_r_pct', S_tau_r_pct, ...
    'note', 'Local log-sensitivity of B_RSS to tau_th and tau_r. Not energy or displacement.');

%% ── Critical transition time table ─────────────────────────────────────
tolerances_pct = [10, 5, 2, 1];
n_tol = length(tolerances_pct);
crit_table = cell(n_tol, 5);
for i = 1:n_tol
    delta = tolerances_pct(i) / 100;
    B_crit = sqrt(1/delta^2 - 1);
    arg = (B_crit/omega1)^2 - tau_th^2;
    if arg > 0
        tau_r_crit_i = sqrt(arg);
        status_i = 'FINITE';
    else
        tau_r_crit_i = 0;
        status_i = 'ALREADY_SATISFIED';
    end
    crit_table{i,1} = tolerances_pct(i);
    crit_table{i,2} = delta;
    crit_table{i,3} = round(B_crit, 3);
    crit_table{i,4} = round(tau_r_crit_i, 1);
    crit_table{i,5} = status_i;
end
result.critical_transition_table = crit_table;

%% ── Summary ────────────────────────────────────────────────────────────
if ~isnan(tau_r_crit)
    crit_line = sprintf('传统 B=10 对应 tau_r ≈ %.1f s (DAF ≈ 1.10)。', tau_r_crit);
else
    crit_line = 'B_RSS 在当前范围未穿越 B=10。';
end

summary_cn = {
    '===== 轨道热激励时间尺度筛查与无量纲判据 (v25.5) ====='; '';
    sprintf('结构: f1=%.6f Hz, omega1=%.4f rad/s', f1, omega1);
    sprintf('热特征时间 tau_th = %.2f s (经典传导)', tau_th);
    sprintf('经典 B_classical = %.2f, DAF_classical = %.4f', B_classical, DAF_classical); '';
    '--- 基于半影持续时间的解析筛查 ---'; '';
    crit_line; '';
    '--- LEO/SSO (penumbra 9-10 s, tau_r/tau_th ≈ 0.36-0.40) ---';
    'B_RSS ≈ 9-10, 动态附加量 ≈ 10.5%%, Dynamic-transition 区。';
    '半影过渡时间约为热特征时间的 0.36-0.40 倍, 惯性效应不可忽略。'; '';
    '--- MEO (penumbra 45 s, tau_r/tau_th ≈ 1.78) ---';
    'B_RSS ≈ 18, 动态附加量 ≈ 5.5%%, Weak-dynamic 区。';
    '已脱离强动态过渡区, 但动态附加量仍>5%%, 不能视为完全准静态。'; '';
    '--- GEO (penumbra 150 s, tau_r/tau_th ≈ 5.94) ---';
    'B_RSS ≈ 53, 动态附加量 ≈ 1.9%%, Deep quasi-static 区。';
    '--- DRO (penumbra 2196 s, tau_r/tau_th ≈ 86.9) ---';
    'B_RSS ≈ 769, 动态附加量 ≈ 0.1%%, 动态贡献可忽略。';
    '但不能据此判断其准静态热变形幅值较小。'; '';
    '--- 容差临界半影时间判据 ---';
    sprintf('10%% 动态附加量: tau_r >= %.0f s (LEO/SSO 接近此边界)', crit_table{1,4});
    sprintf('5%%  动态附加量: tau_r >= %.0f s', crit_table{2,4});
    sprintf('2%%  动态附加量: tau_r >= %.0f s', crit_table{3,4});
    sprintf('1%%  动态附加量: tau_r >= %.0f s', crit_table{4,4});
    '以上为解析容差判据, 不是 FEM 临界值。'; '';
    '--- 时间尺度灵敏度分解 ---';
    'LEO/SSO: B_RSS 主要受结构热特征时间影响 (S_tau_th ≈ 88-89%%)。';
    'MEO: 开始由轨道过渡时间占主导 (S_tau_r ≈ 76%%)。';
    'GEO/DRO: B_RSS 几乎完全受轨道过渡时间控制 (S_tau_r > 97%%)。';
    '注意: 这是 B_RSS 对时间尺度的局部对数灵敏度, 不是能量或位移占比。'; '';
    '--- 数据来源 ---';
    'LEO/GEO/DRO: LITERATURE_REPLAY (Jiang et al. 2025, REF_METADATA_REQUIRES_CONFIRMATION)';
    'SSO/MEO: REPRESENTATIVE_PRESET — 扩展筛查工况, 非 Jiang 文献验证点';
    sprintf('GEO 高度: 36000 km (Jiang 2025), 非标准 GEO 35786 km'); '';
    '--- 科学边界 ---';
    '1. 本模块比较同一结构在不同半影过渡时间下的解析时间尺度。';
    '2. 当前没有运行逐轨道瞬态热-结构 FEM。';
    '3. DAF_RSS 不是实际位移峰值, 较小不代表温度梯度或热变形较小。';
    '4. 完整轨道比较仍需太阳直射、红外、反照、姿态、beta 角和瞬态耦合计算。';
    '5. 本分析仅为时间尺度筛查 (SCREENING_ONLY)。';
};

%% ── Output ─────────────────────────────────────────────────────────────
result.f1 = f1; result.omega1 = omega1; result.tau_th = tau_th;
result.B_classical = B_classical; result.DAF_classical = DAF_classical;
result.tau_r_crit = tau_r_crit;

result.tau_r_dense = tau_r_dense; result.tau_eff_dense = tau_eff_dense;
result.B_eff_dense = B_eff_dense; result.DAF_eff_dense = DAF_eff_dense;
result.alpha_dense = alpha_dense;

result.orbits = struct('names', {orb_names}, 'alt_km', alt_km, 'period_s', period_s, ...
    'umbra_s', umbra_s, 'pen_s', pen_s, 'B_RSS', B_RSS, 'DAF_RSS', DAF_RSS, ...
    'regions', {regions}, 'data_status', {data_status});

result.table = tbl; result.summary_cn = summary_cn;
result.has_FEM = false; result.status = 'SCREENING_ONLY';
end

function s = iif_o4(cond, t, f)
if cond; s = t; else; s = f; end
end
