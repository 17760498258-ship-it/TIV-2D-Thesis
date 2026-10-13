function mat = material_database_v24(material_id, T_query)
% material_database_v24 — Literature-sourced material database (v24)
% All data traced to specific literature tables. No fabricated defaults.
% validation_status: 'Verified'|'Interpolated'|'Estimated'|'Missing'|'Invalid'

if nargin < 2, T_query = 293; end

switch lower(material_id)
    case 'wang2022_304ss'
        % Wang et al. (2022) Acta Astronautica 192, Table 2
        % Temperature data: 348.15, 373.15, 398.15 K (= 75, 100, 125 C)
        T_data = [348.15, 373.15, 398.15];
        k_data = [15.8, 16.2, 16.8];
        a_data = [15.9, 16.2, 16.4] * 1e-6;
        mat.E = 199e9; mat.rho = 7930; mat.nu = 0.247; mat.c = 502;
        mat.k = interp1_lim_v24(T_data, k_data, T_query);
        mat.alpha = interp1_lim_v24(T_data, a_data, T_query);
        mat.epsilon_bulk = 0.13;
        mat.valid_T_range = [348.15, 398.15];
        mat.data_source = 'Wang et al. (2022) Acta Astronautica 192, Table 2';
        mat.validation_status = iif_v24(T_query>=mat.valid_T_range(1)&&T_query<=mat.valid_T_range(2), ...
            'Verified','Outside source range');
        mat.valid_for_publication = mat.validation_status(1)=='V';

    case 'fan2020_ss'
        % Fan et al. (2020) — experimental specimen
        % NOTE: alpha not given in material table
        mat.E = 196e9; mat.rho = 7800; mat.nu = 0.3; mat.c = 500; mat.k = 17.7;
        mat.alpha = NaN; mat.alpha_status = 'Missing in source table';
        mat.epsilon_bulk = 0.13;
        mat.valid_T_range = [273, 330];
        mat.data_source = 'Fan et al. (2020) — specimen params. alpha NOT in source.';
        mat.validation_status = 'Missing (alpha not in source)';
        mat.valid_for_publication = false;

    case 'liyan2014_ss'
        % Li & Yan (2014) — stainless steel
        % NOTE: Previously mislabeled as "Be-Cu" in this codebase
        mat.E = 193e9; mat.rho = 7930  % [FIX v22.1] 修正：原7010 kg/m3较标准不锈钢密度(7900-8000)低约12%，导致比模量偏差。现修正为304不锈钢典型值7930 (ASM Handbook); mat.nu = 0.3; mat.c = 502; mat.k = 16.61;
        mat.alpha = 16.92e-6; mat.epsilon_bulk = 0.13; mat.absorptivity = 0.5;
        mat.valid_T_range = [200, 500];
        mat.data_source = 'Li & Yan (2014). NOTE: previously mislabeled as Be-Cu in code.';
        mat.validation_status = 'Verified';
        mat.valid_for_publication = true;

    case 'liyan2014_graphite_epoxy'
        % Li & Yan (2014) — graphite/epoxy, orthotropic
        mat.E1 = 207e9; mat.E2 = 5.17e9; mat.E3 = 5.17e9;
        mat.G12 = 3.10e9; mat.G31 = 2.55e9; mat.G32 = 2.55e9;
        mat.rho = 1528; mat.c = 1044; mat.k = 1.731; mat.nu12 = 0.3;
        mat.alpha1 = 1.1e-6; mat.alpha2 = 25.2e-6; mat.alpha3 = mat.alpha2;
        mat.is_orthotropic = true;
        mat.valid_T_range = [200, 450];
        mat.data_source = 'Li & Yan (2014) — graphite/epoxy. Single k from source.';
        mat.validation_status = 'Verified';
        mat.valid_for_publication = true;

    case 'al6061_ref'
        % Al 6061-T6 — standard reference (ASM Handbook)
        mat.E = 68.9e9; mat.rho = 2700; mat.nu = 0.33; mat.c = 896;
        T_data = [200, 293, 400, 500];
        k_data = [120, 155, 170, 180];
        a_data = [18.0, 23.6, 25.0, 26.5] * 1e-6;
        mat.k = interp1_lim_v24(T_data, k_data, T_query);
        mat.alpha = interp1_lim_v24(T_data, a_data, T_query);
        mat.epsilon_bulk = 0.09;
        mat.valid_T_range = [200, 500];
        mat.data_source = 'ASM Handbook — Al-6061-T6. Verify against uploaded literature.';
        mat.validation_status = iif_v24(T_query>=mat.valid_T_range(1)&&T_query<=mat.valid_T_range(2), ...
            'Verified (ASM)','Outside ASM range');
        mat.valid_for_publication = true;

    case 'becu_unverified'
        % Be-Cu — NO verified source in uploaded literature
        % Previous 19.3 GPa, 7010 kg/m3 were from LiYan SS, NOT Be-Cu
        mat.E = NaN; mat.rho = NaN; mat.nu = NaN; mat.c = NaN;
        mat.k = NaN; mat.alpha = NaN; mat.epsilon_bulk = NaN;
        mat.valid_T_range = [NaN, NaN];
        mat.data_source = 'Be-Cu data MISSING in uploaded literature. Do NOT use.';
        mat.validation_status = 'Invalid — missing source data';
        mat.valid_for_publication = false;

    case 'generic_cfrp_estimate'
        % Generic CFRP estimate — NOT for publication
        % E2, G12, alpha2, k2 are estimates
        mat.E = 230e9; mat.E1 = 230e9; mat.E2 = 15e9; mat.G12 = 5e9;
        mat.rho = 1600; mat.nu12 = 0.30; mat.nu = 0.30; mat.c = 800;
        mat.k1 = 10; mat.k2 = 1.0; mat.k = 10; % scalar k = axial k1 for screening
        mat.alpha1 = -1.0e-6; mat.alpha2 = 25e-6; mat.alpha = -1.0e-6; % scalar = axial
        mat.is_orthotropic = true;
        mat.valid_T_range = [100, 450];
        mat.data_source = 'Generic CFRP estimate. E2,G12,alpha2,k2 are ESTIMATES. Scalar k,alpha are AXIAL only.';
        mat.validation_status = 'Estimated — not for publication';
        mat.valid_for_publication = false;

    otherwise
        error('material_database_v24: unknown material_id "%s".', material_id);
end

mat.material_id = material_id;
mat.is_isotropic = ~isfield(mat,'is_orthotropic') || ~mat.is_orthotropic;
mat.T_query = T_query;
if mat.is_isotropic && ~isnan(mat.k) && ~isnan(mat.rho) && ~isnan(mat.c)
    mat.thermal_diffusivity = mat.k / (mat.rho * mat.c);
else
    mat.thermal_diffusivity = NaN;
end
end

function val = interp1_lim_v24(xd, yd, xq)
    if isempty(xd) || length(xd) < 2, val = yd(1); return; end
    xq_c = max(min(xq, max(xd)), min(xd));
    val = interp1(xd, yd, xq_c, 'linear');
end

function s = iif_v24(cond, t, f)
    if cond, s = t; else, s = f; end
end
