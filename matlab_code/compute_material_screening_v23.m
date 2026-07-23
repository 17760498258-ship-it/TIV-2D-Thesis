function result = compute_material_screening_v23(params, material_list, T_ref)
% compute_material_screening_v23 — Pure material screening computation (v23)
% No GUI, no plotting. Returns unified result struct.

if nargin < 2
    material_list = {'304SS','Be-Cu','Al-6061','CFRP'};
end
if nargin < 3, T_ref = 293; end

n_mat = length(material_list);
result.temperature_grid = T_ref;
result.reference_temperature = T_ref;
result.comparison_basis = 'same_geometry';
result.has_full_FEM = false;

% Pre-allocate
names = material_list;
rho_vals = zeros(1,n_mat); cp_vals = zeros(1,n_mat);
E_vals = zeros(1,n_mat); k_vals = zeros(1,n_mat); alpha_vals = zeros(1,n_mat);
a_vals = zeros(1,n_mat); sm_vals = zeros(1,n_mat);
f1_vals = zeros(1,n_mat); tau_th_vals = zeros(1,n_mat);
B_cla_vals = zeros(1,n_mat); B_RSS_vals = zeros(1,n_mat);
DAF_vals = zeros(1,n_mat);
data_quality = cell(1,n_mat); valid_rank = true(1,n_mat);
warnings = cell(1,n_mat); sources = cell(1,n_mat);
is_iso = true(1,n_mat); direction = cell(1,n_mat);

tau_r = params.heat_flux_rise_time;
if strcmp(params.heat_flux_mode,'step')||strcmp(params.heat_flux_mode,'constant')
    tau_r = 1e-6;
end

for i = 1:n_mat
    try
        mt = bulk_material_database_v22(material_list{i}, T_ref);
        rho_vals(i) = mt.rho; cp_vals(i) = mt.c;
        E_vals(i) = mt.E; k_vals(i) = mt.k; alpha_vals(i) = mt.alpha;
        a_vals(i) = mt.k/(mt.rho*mt.c);
        sm_vals(i) = mt.E/mt.rho;

        % Data quality
        if strcmpi(material_list{i},'Be-Cu')||strcmpi(material_list{i},'becu')
            data_quality{i} = 'unverified (E=19.3e9?)';
            valid_rank(i) = false;
            warnings{i} = 'Be-Cu E=19.3 GPa UNVERIFIED. Excluded from ranking.';
        else
            data_quality{i} = 'standard';
        end

        % Directionality
        if strcmpi(material_list{i},'CFRP')||strcmpi(material_list{i},'cfrp')
            is_iso(i) = false;
            direction{i} = 'longitudinal';
            if isfield(mt,'alpha1'), alpha_vals(i) = mt.alpha1; end
            if isfield(mt,'k1'), k_vals(i) = mt.k1; end
            if isfield(mt,'E1'), E_vals(i) = mt.E1; end
        else
            is_iso(i) = true;
            direction{i} = 'isotropic';
        end
        sources{i} = mt.data_source;

        % Modal + Boley (same geometry)
        pp = params; pp.E = E_vals(i); pp.rho = rho_vals(i);
        pp.k = k_vals(i); pp.alpha = alpha_vals(i); pp.c = cp_vals(i);
        mm = solve_structural_modes(pp);
        f1_vals(i) = mm.frequencies(1);
        tau_th_vals(i) = rho_vals(i)*cp_vals(i)*(pp.d/2)^2/k_vals(i);
        % Radiation-corrected tau
        R = pp.d/2; sigma_SB = 5.67e-8; eps_b = 0.13; T0 = pp.T0;
        T_ss = (0.5*pp.heat_flux_max*0.866/(pi*eps_b*sigma_SB)+max(T0,2.7)^4)^0.25;
        rad_c = 4*sigma_SB*eps_b*T_ss^3/(rho_vals(i)*cp_vals(i)*pp.thick);
        if rad_c < 1/tau_th_vals(i)*0.1
            tau_th = tau_th_vals(i);
        else
            tau_th = 1/(1/tau_th_vals(i)+rad_c);
        end
        tau_th_vals(i) = tau_th;
        tau_RSS = hypot(tau_th, tau_r);
        B_cla_vals(i) = 2*pi*f1_vals(i)*tau_th;
        B_RSS_vals(i) = 2*pi*f1_vals(i)*tau_RSS;
        DAF_vals(i) = 1+1/sqrt(1+B_RSS_vals(i)^2);
    catch ME
        valid_rank(i) = false;
        warnings{i} = ME.message;
    end
end

% Table
tbl = cell(n_mat, 14);
for i = 1:n_mat
    tbl{i,1} = names{i};
    tbl{i,2} = sprintf('%d', T_ref);
    tbl{i,3} = direction{i};
    tbl{i,4} = sprintf('%.0f', rho_vals(i));
    tbl{i,5} = sprintf('%.0f', cp_vals(i));
    tbl{i,6} = sprintf('%.0f', E_vals(i)/1e9);
    tbl{i,7} = sprintf('%.1f', k_vals(i));
    tbl{i,8} = sprintf('%.1f', alpha_vals(i)*1e6);
    tbl{i,9} = sprintf('%.2e', a_vals(i));
    tbl{i,10} = sprintf('%.2e', sm_vals(i)/1e6);
    tbl{i,11} = sprintf('%.6f', f1_vals(i));
    tbl{i,12} = sprintf('%.2f', B_RSS_vals(i));
    if B_RSS_vals(i)<1; reg='Dynamic';
    elseif B_RSS_vals(i)<10; reg='Transition';
    else; reg='Quasi-static'; end
    tbl{i,13} = reg;
    tbl{i,14} = data_quality{i};
end

% Chinese summary
[~, idx_best_a] = max(a_vals(valid_rank));
[~, idx_best_sm] = max(sm_vals(valid_rank));
[~, idx_lowest_B] = min(B_RSS_vals(valid_rank));

summary_cn = {
    '===== 材料属性筛查总结 (v23) ====='; '';
    sprintf('参考温度：%d K', T_ref);
    sprintf('比较基准：相同几何尺寸');
    sprintf('热流上升时间：%.0f s（RSS工程近似）', tau_r); '';
    '--- 热扩散率 ---';
    sprintf('最大：%s (%.2e m^2/s)', names{idx_best_a}, a_vals(idx_best_a));
    sprintf('最小：%s (%.2e m^2/s)', names{setdiff(find(valid_rank),idx_best_a)}); '';
    '--- 比刚度 ---';
    sprintf('最高：%s (%.2e m^2/s^2)', names{idx_best_sm}, sm_vals(idx_best_sm)); '';
    '--- B_RSS时间尺度筛查 ---';
    sprintf('最低B_RSS：%s (%.2f，%s区)', names{idx_lowest_B}, B_RSS_vals(idx_lowest_B), '...');
    '注意：B_RSS仅反映热-结构时间尺度匹配，不代表完整TIV风险。'; '';
    '--- 数据质量 ---';
    'Be-Cu弹性模量E=19.3 GPa未核实，暂不参与排名。';
    'CFRP使用纵向（纤维方向）属性，横向性能需单独评估。'; '';
    '--- 重要提示 ---';
    '当前结果仅为材料属性与时间尺度筛查。';
    '最终TIV性能需由瞬态温度场、热弯矩、准静态位移和动态响应共同确定。';
    '不可仅凭B_RSS或alpha/k选择最优材料。';
};

% Output
result.names = names;
result.rho = rho_vals; result.cp = cp_vals; result.E = E_vals;
result.k = k_vals; result.alpha = alpha_vals;
result.diffusivity = a_vals; result.specific_modulus = sm_vals;
result.f1 = f1_vals; result.tau_classical = tau_th_vals;
result.B_classical = B_cla_vals; result.B_RSS = B_RSS_vals;
result.DAF_RSS = DAF_vals;
result.is_isotropic = is_iso; result.direction = direction;
result.data_quality = data_quality; result.valid_for_ranking = valid_rank;
result.warnings = warnings; result.sources = sources;
result.table = tbl; result.summary_cn = summary_cn;
result.valid = true;
end
