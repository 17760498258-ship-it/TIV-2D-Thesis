function result = compute_orbit_comparison_v23(params)
% compute_orbit_comparison_v23 — Pure orbit comparison computation (v23)
% Based on penumbra duration as tau_r. Time-scale screening only.
% NOT final TIV risk — requires full transient FEM response.

modal = solve_structural_modes(params);
f1 = modal.frequencies(1); omega1 = modal.omega(1);

% Classical thermal time
bb = evaluate_boley(params, modal);
tau_th = bb.tau_th_classical;
B_classical = omega1 * tau_th;
DAF_classical = 1 + 1/sqrt(1 + B_classical^2);

% Orbit data (Jiang reference values, corrected units)
orbit_data = {
    'LEO',      508,  5687,   2146,    9,   'Jiang ref.';
    'SSO',      600,  5800,   2100,   10,   'Representative SSO (LEO family)';
    'MEO',    20200, 43200,   4500,   45,   'Representative GPS orbit';
    'GEO',    35786, 86400,   3860,  150,   'Jiang ref. (eclipse season)';
    'DRO',    70000, 1209600, 17280, 2196, 'Jiang ref. (CR3BP, NOT two-body)';
};

n_orb = size(orbit_data,1);
orb_names = orbit_data(:,1);
alt_km = cell2mat(orbit_data(:,2));
period_s = cell2mat(orbit_data(:,3));
umbra_s = cell2mat(orbit_data(:,4));
pen_s = cell2mat(orbit_data(:,5));
notes = orbit_data(:,6);

% Compute per orbit
tau_RSS_all = zeros(1,n_orb); B_RSS_all = zeros(1,n_orb);
DAF_RSS_all = zeros(1,n_orb); regimes = cell(1,n_orb);

for i = 1:n_orb
    tau_RSS_all(i) = hypot(tau_th, pen_s(i));
    B_RSS_all(i) = omega1 * tau_RSS_all(i);
    DAF_RSS_all(i) = 1 + 1/sqrt(1 + B_RSS_all(i)^2);
    if B_RSS_all(i) < 1; regimes{i} = 'Dynamic';
    elseif B_RSS_all(i) < 10; regimes{i} = 'Transition';
    else; regimes{i} = 'Quasi-static'; end
end

% Table (all units clearly separated)
tbl = cell(n_orb, 10);
for i = 1:n_orb
    tbl{i,1} = orb_names{i};
    tbl{i,2} = sprintf('%d', alt_km(i));
    tbl{i,3} = sprintf('%.0f', period_s(i)/60);
    tbl{i,4} = sprintf('%.0f', umbra_s(i)/60);
    tbl{i,5} = sprintf('%.0f', pen_s(i));
    tbl{i,6} = sprintf('%.2f', B_classical);
    tbl{i,7} = sprintf('%.2f', B_RSS_all(i));
    tbl{i,8} = sprintf('%.4f', DAF_RSS_all(i));
    tbl{i,9} = regimes{i};
    tbl{i,10} = notes{i};
end

% Chinese summary
summary_cn = {
    '===== 轨道热激励时间尺度筛查总结 (v23) ====='; '';
    sprintf('结构基频 f1 = %.6f Hz', f1);
    sprintf('经典热特征时间 tau_th = %.2f s', tau_th);
    sprintf('经典 Boley 数 B_classical = %.2f (%s)', B_classical, ...
        iif_or3(B_classical<1,'强动态',iif_or3(B_classical<10,'过渡','准静态'))); '';
    '--- 基于半影持续时间的 B_RSS 筛查 ---'; '';
    '本分析以各轨道半影持续时间作为等效热流上升时间 tau_r，';
    '通过 RSS 工程近似计算有效热特征时间和 B_RSS。';
    'B_RSS 仅反映热-结构时间尺度的匹配程度，不代表最终位移幅值。'; '';
    '--- 时间尺度趋势 ---';
    'LEO/SSO：半影最短（9-10 s），tau_r << tau_th，B_RSS 约 9-10，';
    '处于过渡区，惯性效应不可忽略。从时间尺度角度看，LEO/SSO';
    '更易出现动态放大，这与文献中 LEO 热致振动更显著的结论定性一致。'; '';
    'MEO：半影 45 s，B_RSS 约 18，已进入准静态主导区。'; '';
    'GEO/DRO：半影 150-2196 s，tau_r >> tau_th，B_RSS > 50，';
    '处于深度准静态区，热环境变化平缓，动态效应可忽略。'; '';
    '--- 重要提示 ---';
    '1. 本分析仅为时间尺度筛查（screening），不是最终TIV风险结论。';
    '2. B_RSS/DAF_RSS 基于 penumbra duration 近似，真实热流时程更复杂。';
    '3. 真实TIV 评估需完整轨道热流时程输入 + 瞬态热-结构 FEM 求解。';
    '4. SSO 为 LEO 家族的代表性太阳同步轨道算例。';
    '5. DRO 为地月 CR3BP 轨道，非地心二体圆轨道。';
    sprintf('当前热流模式：%s', params.heat_flux_mode);
};

% Output
result.f1_Hz = f1;
result.omega1 = omega1;
result.tau_th = tau_th;
result.B_classical = B_classical;
result.DAF_classical = DAF_classical;
result.orbits.names = orb_names;
result.orbits.altitude_km = alt_km;
result.orbits.period_min = period_s/60;
result.orbits.period_s = period_s;
result.orbits.umbra_min = umbra_s/60;
result.orbits.umbra_s = umbra_s;
result.orbits.penumbra_s = pen_s;
result.orbits.tau_RSS = tau_RSS_all;
result.orbits.B_RSS = B_RSS_all;
result.orbits.DAF_RSS = DAF_RSS_all;
result.orbits.regime = regimes;
result.orbits.note = notes;
result.table = tbl;
result.summary_cn = summary_cn;
result.valid = true;
result.warnings = {};
end

function s = iif_or3(cond, t, f)
if cond; s = t; else; s = f; end
end
