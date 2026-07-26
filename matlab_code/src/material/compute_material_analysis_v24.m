function result = compute_material_analysis_v24(params, options)
% compute_material_analysis_v24 — Material property audit + TIV screening (v24)
%
% MODE A: PROPERTY_AUDIT — temperature-dependent curves, diffusivity, specific modulus
% MODE B: TIV_RESPONSE_COMPARISON — same geometry, same coating, run FEM per material
%
% INPUT:
%   params  — standard parameter struct
%   options — struct:
%     .mode         — 'PROPERTY_AUDIT' (default) | 'TIV_RESPONSE_COMPARISON'
%     .T_range      — temperature range for audit [T_min, T_max] (default: [200, 500])
%     .n_T_points   — number of temperature points (default: 50)
%     .material_ids — cell array of material IDs (default: verified metals only)

if nargin < 2, options = struct(); end

mode = 'PROPERTY_AUDIT';
if isfield(options, 'mode'), mode = options.mode; end

switch upper(mode)
    case 'PROPERTY_AUDIT'
        result = run_property_audit_v24(params, options);
    case 'TIV_RESPONSE_COMPARISON'
        result = run_tiv_comparison_v24(params, options);
    otherwise
        error('Unknown mode: %s', mode);
end
end

%% ══════════════════════════════════════════════════════════════════════════
function result = run_property_audit_v24(params, options)
% PROPERTY_AUDIT: temperature-dependent curves for verified materials

T_range = [200, 500];
if isfield(options, 'T_range'), T_range = options.T_range; end
n_T = 50;
if isfield(options, 'n_T_points'), n_T = options.n_T_points; end

% Default: verified metals only (no CFRP, no Be-Cu for ranking)
mat_defs = {
    'wang2022_304ss',    '304SS (Wang 2022)',    true;
    'liyan2014_ss',      'SS (Li & Yan 2014)',   true;
    'al6061_ref',        'Al-6061-T6',           true;
    'generic_cfrp_estimate', 'CFRP axial* (ESTIMATED)', false;
    'becu_unverified',   'Be-Cu (MISSING DATA)', false;
};
if isfield(options, 'material_ids')
    mat_defs = options.material_ids;
end
nM = size(mat_defs, 1);

T_grid = linspace(T_range(1), T_range(2), n_T);
T_ref = 293;
if isfield(options, 'T_ref'), T_ref = options.T_ref; end

% Pre-allocate
E_T = nan(nM, n_T); k_T = nan(nM, n_T); cp_T = nan(nM, n_T);
alpha_T = nan(nM, n_T); rho_v = nan(1, nM); nu_v = nan(1, nM);
a_T = nan(nM, n_T); sm_T = nan(nM, n_T);
valid_T = true(nM, n_T);  % within source range
extrapolated = false(nM, n_T);
mat_valid_range = nan(nM, 2);
mat_pub = false(1, nM);
mat_iso = true(1, nM);
mat_sources = cell(1, nM);
mat_status = cell(1, nM);

for im = 1:nM
    mat_id = mat_defs{im, 1};
    try
        mt0 = material_database_v24(mat_id, T_ref);
        rho_v(im) = mt0.rho;
        nu_v(im) = mt0.nu;
        mat_valid_range(im, :) = mt0.valid_T_range;
        mat_pub(im) = mt0.valid_for_publication;
        mat_iso(im) = mt0.is_isotropic;
        mat_sources{im} = mt0.data_source;
        mat_status{im} = mt0.validation_status;

        for it = 1:n_T
            Tq = T_grid(it);
            mt = material_database_v24(mat_id, Tq);
            E_T(im, it) = mt.E; k_T(im, it) = mt.k;
            alpha_T(im, it) = mt.alpha; cp_T(im, it) = mt.c;
            a_T(im, it) = mt.thermal_diffusivity;
            if ~isnan(mt.E) && ~isnan(mt.rho)
                sm_T(im, it) = mt.E / mt.rho;
            end
            % Check extrapolation
            if Tq < mt.valid_T_range(1) || Tq > mt.valid_T_range(2)
                extrapolated(im, it) = true;
            end
        end
    catch ME
        mat_status{im} = sprintf('ERROR: %s', ME.message);
    end
end

% Reference-point metrics
a_ref = a_T(:, find(T_grid >= T_ref, 1, 'first'));
sm_ref = sm_T(:, find(T_grid >= T_ref, 1, 'first'));
alpha_ref = alpha_T(:, find(T_grid >= T_ref, 1, 'first'));
k_ref = k_T(:, find(T_grid >= T_ref, 1, 'first'));

% Boley screening at T_ref (same geometry, same coating assumption)
tau_r_eff = params.heat_flux_rise_time;
if tau_r_eff < 0.1, tau_r_eff = 1; end
f1_v = nan(1, nM); tau_th_v = nan(1, nM); B_RSS_v = nan(1, nM);
DAF_v = nan(1, nM);

for im = 1:nM
    if mat_pub(im) && mat_iso(im)
        try
            pp = params;
            pp.E = E_T(im, find(T_grid >= T_ref, 1)); pp.rho = rho_v(im);
            pp.k = k_ref(im); pp.alpha = alpha_ref(im); pp.c = cp_T(im, find(T_grid >= T_ref, 1));
            mm = solve_structural_modes(pp);
            f1_v(im) = mm.frequencies(1);
            R = pp.d/2; sigma_SB = 5.67e-8;
            eps_use = 0.13;
            if isfield(params, 'epsilon'), eps_use = params.epsilon; end
            abs_use = 0.5;
            if isfield(params, 'absorptivity'), abs_use = params.absorptivity; end
            sin_theta = 0.866;
            if isfield(params, 'sin_theta'), sin_theta = params.sin_theta; end
            tau_cond = rho_v(im)*cp_T(im, find(T_grid >= T_ref, 1))*R^2/k_ref(im);
            T_ss = (abs_use*pp.heat_flux_max*sin_theta/(pi*eps_use*sigma_SB)+max(pp.T0,2.7)^4)^0.25;
            rad_c = 4*sigma_SB*eps_use*T_ss^3/(rho_v(im)*cp_T(im, find(T_grid >= T_ref, 1))*pp.thick);
            tau_th = tau_cond;
            if rad_c >= 1/tau_cond*0.1
                tau_th = 1/(1/tau_cond + rad_c);
            end
            tau_th_v(im) = tau_th;
            B_RSS_v(im) = 2*pi*f1_v(im)*hypot(tau_th, tau_r_eff);
            DAF_v(im) = 1+1/sqrt(1+B_RSS_v(im)^2);
        catch
        end
    end
end

%% ── Build table (15 columns, only verified metals for ranking) ─────────
all_idx = find(~isnan(rho_v));
n_rows = length(all_idx);
tbl = cell(n_rows, 15);
tbl_row = 0;
for j = 1:length(all_idx)
    i = all_idx(j);
    tbl_row = tbl_row + 1;
    tbl{tbl_row, 1}  = mat_defs{i, 2};                           % Material
    tbl{tbl_row, 2}  = mat_defs{i, 1};                           % Source ID
    tbl{tbl_row, 3}  = sprintf('%d', T_ref);                     % T(K)
    tbl{tbl_row, 4}  = iif_m24(~isnan(rho_v(i)), sprintf('%.0f', rho_v(i)), 'N/A');  % rho
    tbl{tbl_row, 5}  = iif_m24(~isnan(cp_T(i, find(T_grid>=T_ref,1))), sprintf('%.0f', cp_T(i, find(T_grid>=T_ref,1))), 'N/A');
    tbl{tbl_row, 6}  = iif_m24(~isnan(E_T(i, find(T_grid>=T_ref,1))), sprintf('%.0f', E_T(i, find(T_grid>=T_ref,1))/1e9), 'N/A');
    tbl{tbl_row, 7}  = iif_m24(~isnan(k_ref(i)), sprintf('%.1f', k_ref(i)), 'N/A');
    tbl{tbl_row, 8}  = iif_m24(~isnan(alpha_ref(i)), sprintf('%.1f', alpha_ref(i)*1e6), 'N/A');
    tbl{tbl_row, 9}  = iif_m24(~isnan(a_ref(i)), sprintf('%.2e', a_ref(i)), 'N/A');     % diffusivity
    tbl{tbl_row, 10} = iif_m24(~isnan(sm_ref(i)), sprintf('%.2e', sm_ref(i)/1e6), 'N/A');
    tbl{tbl_row, 11} = iif_m24(~isnan(f1_v(i)), sprintf('%.6f', f1_v(i)), 'N/A');
    tbl{tbl_row, 12} = iif_m24(~isnan(tau_th_v(i)), sprintf('%.2f', tau_th_v(i)), 'N/A');
    tbl{tbl_row, 13} = iif_m24(~isnan(B_RSS_v(i)), sprintf('%.2f', B_RSS_v(i)), 'N/A');
    tbl{tbl_row, 14} = mat_status{i};
    % Warning about extrapolation
    warn_str = '';
    if mat_pub(i) && any(extrapolated(i, :))
        warn_str = 'EXTRAPOLATED_OUTSIDE_SOURCE_RANGE';
    end
    if ~mat_pub(i)
        if strcmp(mat_defs{i,1}, 'becu_unverified')
            warn_str = 'MISSING_DATA';
        elseif strcmp(mat_defs{i,1}, 'generic_cfrp_estimate')
            warn_str = 'ESTIMATED — not for publication ranking';
        end
    end
    tbl{tbl_row, 15} = warn_str;
end

%% ── Summary ────────────────────────────────────────────────────────────
pub_idx = find(mat_pub & ~isnan(rho_v));
if ~isempty(pub_idx)
    [~, best_a] = max(a_ref(pub_idx)); [~, best_k] = min(k_ref(pub_idx));
    [~, best_alpha] = min(alpha_ref(pub_idx)); [~, best_sm] = max(sm_ref(pub_idx));
    [~, best_B] = min(B_RSS_v(pub_idx));
end

summary_cn = {
    '===== 材料属性审计总结 (v24 PROPERTY_AUDIT) ====='; '';
    sprintf('参考温度: %d K | 温度扫描: [%.0f, %.0f] K | %d 个温度点', T_ref, T_range(1), T_range(2), n_T); '';
    '--- 数据有效性 ---';
    '304SS (Wang 2022): 有效温区 348-398 K。T_ref=293 K 时数据外推 — 标记 EXTRAPOLATED。';
    'SS (Li & Yan 2014): 有效温区 200-500 K, T_ref=293 K 在有效范围内。';
    'Al-6061: ASM Handbook, 200-500 K 有效。标记 PARTIALLY_VERIFIED（非原始文献）。';
    'CFRP: 含估计属性 (E2,G12,alpha2,k2), 不参与金属排名, 移入 CLT 模块。';
    'Be-Cu: 文献数据缺失 — MISSING_DATA。'; '';
    '--- 热扩散率 a = k/(ρ·cp) ---';
    '高扩散率 → 截面温差小 → 热弯矩小 → TIV 倾向弱。';
    '但高 CTE 可能抵消低温度梯度效应。不可单独使用。'; '';
    '--- 比模量 E/ρ ---';
    '反映结构基频。高比模量 → 高 f1 → B 参数可能较低。'; '';
    '--- 重要提示 ---';
    '1. 单一指标（a, CTE, E/ρ, B_RSS）不能直接判断 TIV 强弱。';
    '2. 最终结论需相同几何、相同涂层、相同热环境下的瞬态 FEM 结果。';
    '3. 本模块状态: PROPERTY_SCREENING — 尚未运行真实 TIV 时域响应。';
    '4. CFRP 和 Be-Cu 不进入正式金属材料排名。';
};

%% ── Output ─────────────────────────────────────────────────────────────
result.mode = 'PROPERTY_AUDIT';
result.T_grid = T_grid;
result.T_ref = T_ref;
result.mat_defs = mat_defs;
result.E_T = E_T; result.k_T = k_T; result.cp_T = cp_T; result.alpha_T = alpha_T;
result.rho = rho_v; result.nu = nu_v;
result.a_T = a_T; result.sm_T = sm_T;
result.a_ref = a_ref; result.sm_ref = sm_ref;
result.alpha_ref = alpha_ref; result.k_ref = k_ref;
result.f1 = f1_v; result.tau_th = tau_th_v; result.B_RSS = B_RSS_v; result.DAF = DAF_v;
result.extrapolated = extrapolated;
result.mat_valid_range = mat_valid_range;
result.mat_pub = mat_pub; result.mat_iso = mat_iso;
result.mat_sources = mat_sources; result.mat_status = mat_status;
result.table = tbl;
result.summary_cn = summary_cn;
result.has_FEM = false;
result.status = 'PROPERTY_SCREENING';
end

%% ══════════════════════════════════════════════════════════════════════════
function result = run_tiv_comparison_v24(params, options)
% TIV_RESPONSE_COMPARISON: same geometry/coating, run FEM per material
default_ids = {'liyan2014_ss','wang2022_304ss','al6061_ref'};
material_ids = default_ids;
if isfield(options,'material_ids') && ~isempty(options.material_ids)
    material_ids = cellstr(string(options.material_ids));
end
T_eval = params.T0;
if isfield(options,'T_ref'), T_eval = options.T_ref; end
validateattributes(T_eval,{'numeric'},{'scalar','finite','positive'});

nM = numel(material_ids);
names = strings(nM,1);
valid = false(nM,1);
publication_valid = false(nM,1);
source_status = strings(nM,1);
errors = strings(nM,1);
f1 = nan(nM,1);
tau_cond = nan(nM,1);
peak_total = nan(nM,1);
peak_quasi_static = nan(nM,1);
peak_dynamic = nan(nM,1);
rms_dynamic = nan(nM,1);
DAF = nan(nM,1);
max_temperature = nan(nM,1);
elapsed_s = nan(nM,1);
peak_stress_Pa = nan(nM,1);
histories = cell(nM,1);
properties = cell(nM,1);

for i = 1:nM
    names(i) = string(material_ids{i});
    try
        mt = material_database_v24(material_ids{i},T_eval);
        properties{i} = mt;
        source_status(i) = string(mt.validation_status);
        publication_valid(i) = mt.valid_for_publication && ...
            T_eval >= mt.valid_T_range(1) && T_eval <= mt.valid_T_range(2);
        required = [mt.E,mt.rho,mt.nu,mt.c,mt.k,mt.alpha];
        if ~mt.is_isotropic || any(~isfinite(required))
            errors(i) = "无法验证：缺少各向同性瞬态求解所需参数。";
            continue;
        end

        pp = params;
        pp.E = mt.E;
        pp.rho = mt.rho;
        pp.nu = mt.nu;
        pp.G = mt.E/(2*(1+mt.nu));
        pp.c = mt.c;
        pp.k = mt.k;
        pp.alpha = mt.alpha;
        % Optical properties deliberately remain those of the current GUI
        % coating/environment so the comparison changes material only.
        pp.material_name = 'User';
        pp.use_temp_dependent = false;
        if isfield(options,'t_end')
            pp.t_end = options.t_end;
        end
        if isfield(options,'dt')
            pp.dt = options.dt;
        end

        tic;
        [t,u,T0,~,extra] = performThermalAnalysis_Enhanced(pp);
        elapsed_s(i) = toc;
        di = extra.displacement_info;
        modal = solve_structural_modes(pp);
        b = evaluate_boley(pp,modal);
        f1(i) = modal.frequencies(1);
        tau_cond(i) = b.tau_th_cond;
        peak_total(i) = max(abs(u(end-3,:)));
        peak_quasi_static(i) = max(abs(di.tip_quasi_static));
        peak_dynamic(i) = max(abs(di.tip_dynamic));
        rms_dynamic(i) = sqrt(mean(di.tip_dynamic.^2));
        DAF(i) = di.amplification_factor;
        max_temperature(i) = max(T0(:));
        histories{i} = struct('time_s',t(:),'tip_total_m',u(end-3,:).', ...
            'tip_quasi_static_m',di.tip_quasi_static(:), ...
            'tip_dynamic_m',di.tip_dynamic(:),'temperature_K',T0);
        valid(i) = all(isfinite([f1(i),tau_cond(i),peak_total(i), ...
            peak_quasi_static(i),peak_dynamic(i),rms_dynamic(i),DAF(i), ...
            max_temperature(i)]));
        % Stress recovery is not present in the current 1D solver; retain
        % NaN instead of fabricating a root-fiber stress.
        peak_stress_Pa(i) = NaN;
    catch ME
        errors(i) = string(sprintf('%s: %s',ME.identifier,ME.message));
    end
end

table_headers = {'MaterialID','T_eval_K','SourceStatus','PublicationValid', ...
    'f1_Hz','tau_cond_s','PeakTotal_m','PeakQuasiStatic_m', ...
    'PeakDynamic_m','RMSDynamic_m','DAF','MaxTemperature_K', ...
    'PeakStress_Pa','Elapsed_s','Valid','Error'};
tbl = cell(nM,numel(table_headers));
for i = 1:nM
    tbl(i,:) = {char(names(i)),T_eval,char(source_status(i)), ...
        publication_valid(i),f1(i),tau_cond(i),peak_total(i), ...
        peak_quasi_static(i),peak_dynamic(i),rms_dynamic(i),DAF(i), ...
        max_temperature(i),peak_stress_Pa(i),elapsed_s(i),valid(i), ...
        char(errors(i))};
end

result = struct();
result.mode = 'TIV_RESPONSE_COMPARISON';
result.status = 'TRANSIENT_FEM_COMPLETED_WITH_SOURCE_LIMITS';
result.has_FEM = any(valid);
result.valid = valid;
result.material_ids = material_ids;
result.material_names = names;
result.T_eval_K = T_eval;
result.properties = properties;
result.source_status = source_status;
result.publication_valid = publication_valid;
result.f1_Hz = f1;
result.tau_cond_s = tau_cond;
result.peak_total_m = peak_total;
result.peak_quasi_static_m = peak_quasi_static;
result.peak_dynamic_m = peak_dynamic;
result.rms_dynamic_m = rms_dynamic;
result.DAF = DAF;
result.max_temperature_K = max_temperature;
result.peak_stress_Pa = peak_stress_Pa;
result.elapsed_s = elapsed_s;
result.histories = histories;
result.table_headers = table_headers;
result.table = tbl;
result.errors = errors;
result.units = tiv_units_schema();
result.model_scope = ...
    'Same-geometry 1D beam transient comparison; identical optical coating; not laminate/3D FEM.';
result.summary_cn = {
    '【1. 功能目的】在相同几何、附件、涂层和热环境下逐材料运行真实一维瞬态热-结构求解。';
    sprintf('【2. 结果正确性与理论解释】已完成 %d/%d 个材料算例；频率、热时间尺度、总/准静态/动态位移均来自当前求解。',sum(valid),nM);
    sprintf('【3. 能否用于论文】源温区内且来源有效的算例数为 %d；其余仅可作方法演示。',sum(publication_valid & valid));
    '【4. 创新性、适用条件与风险提示】当前求解为一维等效梁；尚未实现应力恢复，PeakStress_Pa 保持 NaN，不能作为强度结论。';
    };
result.warning = ...
    'Peak stress is unavailable in the current solver and is intentionally NaN; source-temperature limits must be respected.';
end

function s = iif_m24(cond, t, f)
if cond, s = t; else, s = f; end
end
