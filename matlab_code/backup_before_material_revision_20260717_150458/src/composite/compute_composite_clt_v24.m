function result = compute_composite_clt_v24(options)
% compute_composite_clt_v24 — Composite CLT analysis with two modes (v24)
%
% MODE 1 — 'CLT_SCREENING': 6 user-defined layups, same total thickness.
%   Static CLT properties only. ΔT = 1 K. All curvatures are kappa/ΔT.
%
% MODE 2 — 'LITERATURE_REPLAY_LI2014': Strict Li & Yan (2014) replay.
%   Graphite-epoxy, stainless steel, honeycomb. Orbital geometry.
%   Modal frequencies, temperature histories, thermal deformation.
%
% OUTPUT:
%   result — struct: .mode, .layups, .lam_data, .table, .summary, .warnings

if nargin < 1, options = struct(); end

mode = 'CLT_SCREENING';
if isfield(options, 'mode'), mode = options.mode; end

switch upper(mode)
    case 'CLT_SCREENING'
        result = run_CLT_screening_v24(options);
    case 'LITERATURE_REPLAY_LI2014'
        result = run_Li2014_replay_v24(options);
    otherwise
        error('Unknown mode: %s. Use CLT_SCREENING or LITERATURE_REPLAY_LI2014.', mode);
end
end

%% ══════════════════════════════════════════════════════════════════════════
function result = run_CLT_screening_v24(options)
% CLT Screening: 6 layups, same total thickness 0.20 mm, ΔT=1K

same_t = 0.20;  % mm total thickness
% User-configurable via options
if isfield(options, 'total_thickness_mm'), same_t = options.total_thickness_mm; end
if isfield(options, 'layups')
    layup_specs = options.layups;
else
    % Default: 6 standard layups
    ply_t = same_t / 4;
    layup_specs = {
        {0,ply_t,'M60J_CFRP'; 0,ply_t,'M60J_CFRP'; 0,ply_t,'M60J_CFRP'; 0,ply_t,'M60J_CFRP'},               'UD [0]4';
        {90,ply_t,'M60J_CFRP'; 90,ply_t,'M60J_CFRP'; 90,ply_t,'M60J_CFRP'; 90,ply_t,'M60J_CFRP'},           'UD [90]4';
        {0,ply_t,'M60J_CFRP'; 90,ply_t,'M60J_CFRP'; 90,ply_t,'M60J_CFRP'; 0,ply_t,'M60J_CFRP'},             '[0/90]s';
        {45,ply_t,'M60J_CFRP'; -45,ply_t,'M60J_CFRP'; -45,ply_t,'M60J_CFRP'; 45,ply_t,'M60J_CFRP'},          '[+-45]s';
        {0,ply_t/2,'M60J_CFRP';45,ply_t/2,'M60J_CFRP';-45,ply_t/2,'M60J_CFRP';90,ply_t/2,'M60J_CFRP'; ...
         90,ply_t/2,'M60J_CFRP';-45,ply_t/2,'M60J_CFRP';45,ply_t/2,'M60J_CFRP';0,ply_t/2,'M60J_CFRP'},      '[0/+-45/90]s';
        {0,ply_t,'M60J_CFRP'; 90,ply_t,'M60J_CFRP'; 0,ply_t,'M60J_CFRP'; 90,ply_t,'M60J_CFRP'},             '[0/90/0/90]';
    };
end

nL = size(layup_specs, 1);
L_names = layup_specs(:, 2);

% Initialize output arrays
Ex = nan(1, nL); Ey = nan(1, nL); Gxy = nan(1, nL);
ax = nan(1, nL); ay = nan(1, nL); axy = nan(1, nL);
kx_th = nan(1, nL); ky_th = nan(1, nL); kxy_th = nan(1, nL);
chi_A = nan(1, nL); chi_B = nan(1, nL); chi_D = nan(1, nL);
Kx = nan(1, nL); Ky = nan(1, nL); Kz = nan(1, nL);
is_sym = false(1, nL); is_bal = false(1, nL);
is_qi = false(1, nL);
t_mm = nan(1, nL); n_ply = zeros(1, nL);
valid = true(1, nL); warns = cell(1, nL);
lam_data = cell(1, nL);

lam_opts = struct('DeltaT', 1, 'mode', 'CLT_SCREENING');

for i = 1:nL
    try
        lam = laminate_CLT_v24(layup_specs{i, 1}, @composite_material_database_v24, lam_opts);
        lam_data{i} = lam;

        Ex(i) = lam.E_eff_x / 1e9;
        Ey(i) = lam.E_eff_y / 1e9;
        Gxy(i) = lam.G_eff_xy / 1e9;

        ax(i) = lam.alpha_eff_vec(1) * 1e6;
        ay(i) = lam.alpha_eff_vec(2) * 1e6;
        axy(i) = lam.alpha_eff_vec(3) * 1e6;

        kx_th(i) = lam.kappa_x;
        ky_th(i) = lam.kappa_y;
        kxy_th(i) = lam.kappa_xy;

        chi_A(i) = lam.chi_A; chi_B(i) = lam.chi_B; chi_D(i) = lam.chi_D;
        Kx(i) = lam.Kx; Ky(i) = lam.Ky; Kz(i) = lam.Kz;

        is_sym(i) = lam.is_symmetric; is_bal(i) = lam.is_balanced;
        is_qi(i) = lam.is_quasi_isotropic;
        t_mm(i) = lam.t_total * 1000; n_ply(i) = lam.n_plies;

        warns{i} = lam.data_quality;
    catch ME
        valid(i) = false; warns{i} = ME.message;
    end
end

%% ── Build standardized table ───────────────────────────────────────────
n_rows = nL;
tbl_cols = {'Layup', 'Nplies', 't_mm', 'Ex_GPa', 'Ey_GPa', 'Gxy_GPa', ...
    'Alpha_x_microK', 'Alpha_y_microK', 'Alpha_xy_microK', ...
    'Kx_WmK', 'Ky_WmK', 'Kz_WmK', ...
    'Chi_A', 'Chi_B', 'Chi_D', ...
    'Kappa_x_perK', 'Kappa_y_perK', 'Kappa_xy_perK', ...
    'Symmetric', 'Balanced', 'QuasiIsotropic', ...
    'DataSource', 'DataQuality', 'Valid'};
n_cols = length(tbl_cols);
T = cell2table(cell(n_rows, n_cols), 'VariableNames', tbl_cols);

for i = 1:nL
    T.Layup{i} = L_names{i};
    T.Nplies{i} = n_ply(i);
    T.t_mm{i} = t_mm(i);
    T.Ex_GPa{i} = Ex(i); T.Ey_GPa{i} = Ey(i); T.Gxy_GPa{i} = Gxy(i);
    T.Alpha_x_microK{i} = ax(i); T.Alpha_y_microK{i} = ay(i); T.Alpha_xy_microK{i} = axy(i);
    T.Kx_WmK{i} = Kx(i); T.Ky_WmK{i} = Ky(i); T.Kz_WmK{i} = Kz(i);
    T.Chi_A{i} = chi_A(i); T.Chi_B{i} = chi_B(i); T.Chi_D{i} = chi_D(i);
    T.Kappa_x_perK{i} = kx_th(i); T.Kappa_y_perK{i} = ky_th(i); T.Kappa_xy_perK{i} = kxy_th(i);
    T.Symmetric{i} = iif_str4(is_sym(i), 'YES', 'NO');
    T.Balanced{i} = iif_str4(is_bal(i), 'YES', 'NO');
    T.QuasiIsotropic{i} = iif_str4(is_qi(i), 'YES', 'NO');
    T.DataSource{i} = 'composite_material_database_v24';
    T.DataQuality{i} = warns{i};
    T.Valid{i} = iif_str4(valid(i), 'OK', 'FAIL');
end

%% ── Summary ────────────────────────────────────────────────────────────
summary_cn = {
    '===== 复合材料层合板CLT筛查 (v24) ====='; '';
    sprintf('分析模式: CLT_SCREENING (ΔT=1 K)'); '';
    sprintf('比较基准: 相同总厚度 %.2f mm', same_t); '';
    '--- 关键说明 ---';
    '1. 所有热曲率为每K值 (kappa/ΔT, m^{-1} K^{-1})。';
    '2. CTE剪切分量包含工程应变系数2。';
    '3. chi_A = 拉伸-剪切耦合, chi_B = 拉伸-弯曲耦合, chi_D = 弯曲-扭转耦合。';
    '4. 对称铺层均匀温升kappa≈0，但B=0不等于无全部耦合。';
    '5. kx,ky,kz为各向异性导热系数 (非标量k)。'; '';
    '--- 数据质量 ---';
    'CFRP M60J: E2, G12, alpha2, k2 为估计值。';
    '标记为ESTIMATES的数据不得参与正式论文排名。';
    '当前结果仅为静态CLT筛查，最终TIV需瞬态热-结构动力响应确定。';
};

%% ── Output ─────────────────────────────────────────────────────────────
result.mode = 'CLT_SCREENING';
result.same_t = same_t;
result.L_names = L_names;
result.lam_data = lam_data;
result.Ex = Ex; result.Ey = Ey; result.Gxy = Gxy;
result.ax = ax; result.ay = ay; result.axy = axy;
result.kx_th = kx_th; result.ky_th = ky_th; result.kxy_th = kxy_th;
result.chi_A = chi_A; result.chi_B = chi_B; result.chi_D = chi_D;
result.Kx = Kx; result.Ky = Ky; result.Kz = Kz;
result.is_sym = is_sym; result.is_bal = is_bal; result.is_qi = is_qi;
result.t_mm = t_mm; result.n_ply = n_ply;
result.valid = valid; result.warns = warns;
result.table = T;
result.summary_cn = summary_cn;
result.analysis_level = 'static CLT screening';
end

%% ══════════════════════════════════════════════════════════════════════════
function result = run_Li2014_replay_v24(options)
% Li & Yan (2014) literature replay — graphite-epoxy vs stainless steel vs honeycomb

result = struct();
result.mode = 'LITERATURE_REPLAY_LI2014';
result.analysis_level = 'literature replay — Li & Yan (2014)';

% Li & Yan (2014) parameters
result.orbit = struct(...
    'height_km', 508, ...
    'period_s', 5687, ...
    'umbra_s', 2146, ...
    'penumbra_s', 9, ...
    'solar_flux_Wm2', 964.4, ...
    'earth_IR_Wm2', 165.2, ...
    'albedo_Wm2', 280.7);
result.T0 = 290;  % K initial temperature
result.dt = 0.25;  % s

% Materials from Tables 2,3
result.materials = {'T300_GraphiteEpoxy', '304SS', 'Al_Honeycomb'};
result.material_source = 'Li & Yan (2014) Tables 2-3';

% Layups for comparison (simplified — full implementation requires FEM)
result.layups_compared = {
    '[0/90]s T300/Epoxy';
    '[+-45]s T300/Epoxy';
    '304SS isotropic';
    'Al Honeycomb sandwich';
};

result.warnings = {['Li2014 replay requires full orbital thermal-structural FEM. ', ...
    'Current implementation provides material data and CLT properties only. ', ...
    'For complete modal/temperature/deformation replay, run composite transient TIV module.']};

result.summary_cn = {
    '===== Li & Yan (2014) 文献复现 (v24) ====='; '';
    '当前状态: 材料数据库已建立，CLT属性可计算。';
    '完整复现需要: 轨道热流 → 各向异性瞬态温度场 → 结构动力响应。';
    '参见: run_composite_TIV_v24.m'; '';
    '--- 已复现 ---';
    '1. T300/Epoxy 材料属性 (Table 2)';
    '2. 304SS 材料属性 (Table 3)';
    '3. Al Honeycomb 材料属性 (Table 3)';
    '4. LEO轨道参数 (508 km, 周期5687 s)'; '';
    '--- 待复现 ---';
    '1. 模态频率对比';
    '2. 温度时程对比';
    '3. 热变形对比';
    '4. 振动频率对比';
    '5. 材料影响对比';
};
end

function s = iif_str4(cond, t, f)
if cond, s = t; else, s = f; end
end
