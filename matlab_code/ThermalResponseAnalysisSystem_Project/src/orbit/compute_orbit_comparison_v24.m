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
    if B_RSS(i) < 1; regions{i} = 'Dynamic'; elseif B_RSS(i) < 10; regions{i} = 'Transition'; else; regions{i} = 'Quasi-static'; end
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
    tbl{i,11} = 'NaN';  % DAF_FEM
    tbl{i,12} = regions{i};
    tbl{i,13} = data_status{i};
    tbl{i,14} = 'SCREENING_ONLY';
    tbl{i,15} = iif_o4(strcmp(data_status{i}(1:9),'LITERATUR'), 'Jiang 2025', 'Representative');
    tbl{i,16} = '';
end

%% ── Summary ────────────────────────────────────────────────────────────
if ~isnan(tau_r_crit)
    crit_line = sprintf('临界半影时间 tau_r_crit (B_RSS=10) ≈ %.1f s。', tau_r_crit);
else
    crit_line = 'B_RSS 在当前范围未穿越 B=10。';
end

summary_cn = {
    '===== 轨道热激励时间尺度筛查 (v24) ====='; '';
    sprintf('结构: f1=%.6f Hz, omega1=%.4f rad/s', f1, omega1);
    sprintf('热特征时间 tau_th = %.2f s', tau_th);
    sprintf('经典 B_classical = %.2f, DAF_classical = %.4f', B_classical, DAF_classical); '';
    '--- 基于半影持续时间的 B_RSS 筛查 ---'; '';
    crit_line; '';
    '--- LEO/SSO (penumbra 9-10 s) ---';
    'tau_r << tau_th, B_RSS ~9-10, 过渡区, 惯性效应不可忽略。';
    'LEO与SSO的B_RSS差异不显著。'; '';
    '--- MEO (penumbra 45 s) ---';
    'B_RSS ~18, 已进入准静态主导区, 但DAF仍>1.05, 不可完全忽略动态响应。'; '';
    '--- GEO/DRO (penumbra 150-2196 s) ---';
    'tau_r >> tau_th, B_RSS > 50, 深度准静态区。'; '';
    '--- 数据来源 ---';
    'LEO/GEO/DRO: LITERATURE_REPLAY (Jiang et al. 2025 AST)';
    'SSO/MEO: REPRESENTATIVE_PRESET — 非 Jiang 文献验证点';
    sprintf('GEO 高度: 36000 km (Jiang 2025), 非标准 GEO 35786 km'); '';
    '--- 重要提示 ---';
    '1. 本分析仅为时间尺度筛查 (SCREENING_ONLY), 不是最终 TIV 风险结论。';
    '2. B_RSS/DAF_RSS 基于 penumbra duration 近似。';
    '3. 真实 TIV 评估需完整轨道热流时程 + 瞬态热-结构 FEM。';
    '4. 不得仅凭 B_RSS 排名宣称某轨道最危险。';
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
