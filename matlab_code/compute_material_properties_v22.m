function result = compute_material_properties_v22(material_names, T_range, params, modal)
% compute_material_properties_v22 — Unified material analysis (v22)
%
% INPUT:  material_names — cell array of material names
%         T_range        — temperature vector [K]
%         params         — standard params (for Boley computation)
%         modal          — from solve_structural_modes (for Boley)
% OUTPUT: result with .material, .indices, .ranking, .summary, .figure_data

if nargin < 3, params = struct(); end
if nargin < 4, modal = []; end

n_mat = length(material_names);
n_T   = length(T_range);

%% Get properties for each material across temperature range
props = struct();
for im = 1:n_mat
    name = material_names{im};
    try
        mt = bulk_material_database_v22(name, 293);
    catch
        mt = extended_material_database_v22(name, 293);
    end
    props(im).name = name;
    props(im).rho = mt.rho;
    props(im).cp  = mt.c;
    props(im).nu  = mt.nu;
    props(im).epsilon = 0.13;
    if isfield(mt, 'epsilon_bulk'), props(im).epsilon = mt.epsilon_bulk; end

    % Temperature-dependent arrays
    props(im).E_T     = zeros(1, n_T);
    props(im).k_T     = zeros(1, n_T);
    props(im).alpha_T = zeros(1, n_T);

    for iT = 1:n_T
        try
            mt_T = bulk_material_database_v22(name, T_range(iT));
        catch
            mt_T = extended_material_database_v22(name, T_range(iT));
        end
        props(im).E_T(iT)     = mt_T.E;
        props(im).k_T(iT)     = mt_T.k;
        props(im).alpha_T(iT) = mt_T.alpha;
    end

    % Indices at reference temperature
    if ~isempty(params) && isfield(params, 'd')
        idx = compute_material_indices_v22(mt, params, modal);
        props(im).indices = idx;
    else
        props(im).indices = struct();
    end
end

%% Ranking (by thermal diffusivity, Boley, TEP, specific modulus)
ranks = struct();
for metric = {'a','B_RSS','TEP','specific_modulus'}
    m_name = metric{1};
    vals = nan(1, n_mat);
    for im = 1:n_mat
        if isfield(props(im).indices, m_name) && ~isnan(props(im).indices.(m_name))
            vals(im) = props(im).indices.(m_name);
        end
    end
    if all(isnan(vals)), continue; end
    % For Boley: lower = more dynamic (rank 1 = lowest B)
    if strcmp(m_name, 'B_RSS')
        [~, ranks.(m_name)] = sort(vals, 'ascend');
    else
        [~, ranks.(m_name)] = sort(vals, 'descend');
    end
end

%% Summary
summary = cell(n_mat, 1);
for im = 1:n_mat
    p = props(im);
    if isfield(p.indices, 'a')
        a_val = p.indices.a;
    else
        a_val = NaN;
    end
    summary{im} = sprintf('%s: a=%.2e m2/s, rho=%.0f kg/m3, E=%.0f GPa, B_RSS=%s', ...
        p.name, a_val, p.rho, p.E_T(1)/1e9, iif_ns(isfield(p.indices,'B_RSS')&&~isnan(p.indices.B_RSS), ...
        sprintf('%.1f',p.indices.B_RSS), 'N/A'));
end

%% Output
result.material = props;
result.indices = props;
result.ranking = ranks;
result.summary_text = summary;
result.figure_data = props;
end

function mt = extended_material_database_v22(name, T)
% Extended aerospace materials not in the standard bulk database
T = max(4, min(T, 2000));
switch lower(name)
    case {'ti-6al-4v', 'ti64', 'titanium'}
        mt.E = 113.8e9; mt.rho = 4430; mt.nu = 0.342; mt.c = 526; mt.alpha = 8.6e-6;
        mt.k = 6.7; mt.epsilon_bulk = 0.30;
        mt.valid_T_range = [100, 800]; mt.data_source = 'ASM Aerospace Specification Metals';
    case {'invar', 'invar36', 'fe-36ni'}
        mt.E = 141e9; mt.rho = 8050; mt.nu = 0.29; mt.c = 515; mt.alpha = 1.2e-6;
        mt.k = 10.5; mt.epsilon_bulk = 0.20;
        mt.valid_T_range = [100, 500]; mt.data_source = 'ASM Handbook';
    case {'al-li', 'al-li 2090', 'aluminum-lithium'}
        mt.E = 76e9; mt.rho = 2590; mt.nu = 0.34; mt.c = 950; mt.alpha = 23e-6;
        mt.k = 88; mt.epsilon_bulk = 0.10;
        mt.valid_T_range = [100, 450]; mt.data_source = 'ASM Aerospace Alloys';
    case {'c-c', 'carbon-carbon', 'carbon carbon'}
        mt.E = 95e9; mt.rho = 1650; mt.nu = 0.20; mt.c = 750; mt.alpha = 0.5e-6;
        mt.k = 40; mt.epsilon_bulk = 0.85;
        mt.valid_T_range = [100, 2500]; mt.data_source = 'NASA TPS Materials Database';
    case {'sic', 'silicon carbide'}
        mt.E = 410e9; mt.rho = 3210; mt.nu = 0.14; mt.c = 670; mt.alpha = 4.0e-6;
        mt.k = 120; mt.epsilon_bulk = 0.85;
        mt.valid_T_range = [100, 1800]; mt.data_source = 'Ceramic Materials Handbook';
    case {'kapton', 'polyimide film'}
        mt.E = 2.5e9; mt.rho = 1420; mt.nu = 0.34; mt.c = 1090; mt.alpha = 20e-6;
        mt.k = 0.12; mt.epsilon_bulk = 0.75;
        mt.valid_T_range = [4, 600]; mt.data_source = 'DuPont Kapton Datasheet';
    case {'solar_panel', 'solar panel composite'}
        % Representative: CFRP facesheet + honeycomb core equivalent
        mt.E = 40e9; mt.rho = 800; mt.nu = 0.30; mt.c = 900; mt.alpha = 2.0e-6;
        mt.k = 5.0; mt.epsilon_bulk = 0.85;
        mt.E1 = 100e9; mt.E2 = 40e9; mt.E3 = 5e9; mt.G12 = 4e9; mt.nu12 = 0.25;
        mt.alpha1 = 0.5e-6; mt.alpha2 = 15e-6; mt.alpha3 = 30e-6; mt.k1 = 8; mt.k2 = 2; mt.k3 = 0.5;
        mt.valid_T_range = [100, 450]; mt.data_source = 'Composite Spacecraft Structures Handbook';
    otherwise
        mt = struct(); mt.E = 193e9; mt.rho = 7010; mt.nu = 0.3; mt.c = 502; mt.alpha = 1.6e-5;
        mt.k = 16; mt.epsilon_bulk = 0.13;
        mt.valid_T_range = [100, 600]; mt.data_source = 'Default (unknown material)';
end
mt.name = name; mt.T_query = T;
mt.is_extrapolated = (T < mt.valid_T_range(1) || T > mt.valid_T_range(2));
end

function s = iif_ns(cond, t, f)
if cond, s = t; else, s = f; end
end
