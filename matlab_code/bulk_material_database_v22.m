function mat = bulk_material_database_v22(material_name, T_query)
% bulk_material_database_v22 — Bulk mechanical/thermal properties (v22)
% Separated from surface optical properties per aerospace engineering practice.
%
% Each material entry includes valid temperature range and data source.
% Extrapolation beyond valid range triggers a warning.
%
% REFERENCE:
%   304SS: Wang et al. (2022) Acta Astronautica, Table 2
%   Be-Cu: Yuan & Xiang (2018) CJA, Table 1
%   Al-6061: standard aerospace aluminum (ASM Handbook)
%   CFRP M60J: Wu Jianchen (2021), Pandey & Pradyumna (2017)
%
% INPUT:  material_name — '304SS','Be-Cu','Al-6061','CFRP','User'
%         T_query — temperature [K] (default: 293)
% OUTPUT: mat struct with SI units, valid_T_range, data_source

if nargin < 2, T_query = 293; end
T_query = max(4, min(T_query, 2000));

switch lower(material_name)
    case {'304ss', '304不锈钢'}
        mat = mat_304SS(T_query);
    case {'be-cu', '铍青铜', 'becu'}
        mat = mat_BeCu(T_query);
    case {'al-6061', '铝合金', 'al6061'}
        mat = mat_Al6061(T_query);
    case {'cfrp', '碳纤维', 'm60j'}; mat = mat_CFRP(T_query); case {'ti-6al-4v', 'ti64', 'titanium'}; mat = mat_Ti64(T_query); case {'invar', 'invar36'}; mat = mat_Invar(T_query); case {'al-li', 'al-li 2090'}; mat = mat_AlLi(T_query); case {'c-c', 'carbon-carbon'}; mat = mat_CarbonCarbon(T_query); case {'sic', 'silicon carbide'}; mat = mat_SiC(T_query); case {'kapton', 'polyimide film'}; mat = mat_Kapton(T_query); case {'solar_panel', 'solar panel composite'}; mat = mat_SolarPanel(T_query); case {'user', '用户自定义'}
        mat = mat_CFRP(T_query);
    case {'user', '用户自定义'}
        mat = mat_User(T_query);
    otherwise
        warning('bulk_material_database_v22: unknown material "%s". Using User defaults.', material_name);
        mat = mat_User(T_query);
end

mat.name = material_name;
mat.T_query = T_query;
mat.thermal_diffusivity = mat.k / (mat.rho * mat.c);  % [m²/s]
end

%% 304 Stainless Steel — Wang et al. (2022) Table 2
function mat = mat_304SS(T)
mat.E       = 199e9;        % Pa — weakly temperature-dependent
mat.rho     = 7930;         % kg/m³
mat.nu      = 0.247;
mat.c       = 502;          % J/(kg·K)
mat.epsilon_bulk = 0.13;    % bare metal emissivity (surface coating may differ)
% Temperature-dependent k and alpha
T_data = [348, 373, 398];   % K
k_data = [15.8, 16.2, 16.8];       % W/(m·K)
a_data = [15.9, 16.2, 16.4]*1e-6;  % /K
mat.k     = interp1_lim(T_data, k_data, T);
mat.alpha = interp1_lim(T_data, a_data, T);
mat.valid_T_range = [348, 398];
mat.data_source = 'Wang et al. (2022) Acta Astronautica 192, Table 2';
mat.is_extrapolated = (T < mat.valid_T_range(1) || T > mat.valid_T_range(2));
mat.warning = '';
if mat.is_extrapolated
    mat.warning = sprintf('T=%.0f K outside valid range [%.0f, %.0f] K for 304SS. Using clamped values.', ...
        T, mat.valid_T_range(1), mat.valid_T_range(2));
end
end

%% Be-Cu — Yuan & Xiang (2018) Table 1
function mat = mat_BeCu(T)
mat.E       = 19.3e9;       % Pa — NOTE: verify 19.3e9 not 19.3e10
mat.rho     = 7010;         % kg/m³
mat.nu      = 0.3;
mat.k       = 16.0;         % W/(m·K) — no T-dependence in literature
mat.c       = 500;          % J/(kg·K)
mat.alpha   = 1.692e-5;     % /K
mat.epsilon_bulk = 0.13;
mat.valid_T_range = [200, 500];  % estimated
mat.data_source = 'Yuan & Xiang (2018) CJA, Table 1. NOTE: Verify E=19.3e9 Pa (not 19.3e10).';
mat.is_extrapolated = (T < mat.valid_T_range(1) || T > mat.valid_T_range(2));
mat.warning = '';
if mat.is_extrapolated
    mat.warning = sprintf('T=%.0f K outside estimated valid range [%.0f, %.0f] K.', ...
        T, mat.valid_T_range(1), mat.valid_T_range(2));
end
end

%% Al-6061-T6
function mat = mat_Al6061(T)
mat.E       = 68.9e9;       % Pa
mat.rho     = 2700;         % kg/m³
mat.nu      = 0.33;
mat.c       = 896;          % J/(kg·K)
T_data = [200, 293, 400, 500];
k_data = [120, 155, 170, 180];
a_data = [18.0, 23.6, 25.0, 26.5]*1e-6;
mat.k     = interp1_lim(T_data, k_data, T);
mat.alpha = interp1_lim(T_data, a_data, T);
mat.epsilon_bulk = 0.09;
mat.valid_T_range = [200, 500];
mat.data_source = 'Standard Al-6061-T6 (ASM Handbook)';
mat.is_extrapolated = (T < mat.valid_T_range(1) || T > mat.valid_T_range(2));
mat.warning = '';
if mat.is_extrapolated
    mat.warning = sprintf('T=%.0f K outside valid range.', T);
end
end

%% CFRP M60J — orthotropic
function mat = mat_CFRP(T)
mat.E       = 230e9;        % Pa — AXIAL (fiber direction). Transverse ~15 GPa
mat.E1      = 230e9;        % Pa — fiber direction
mat.E2      = 15e9;         % Pa — transverse
mat.G12     = 5e9;          % Pa — in-plane shear
mat.nu12    = 0.30;
mat.rho     = 1600;         % kg/m³
mat.nu      = 0.30;
mat.k       = 10.0;         % W/(m·K) — axial (k2~1.0 transverse)
mat.k1      = 10.0;         % axial
mat.k2      = 1.0;          % transverse (estimate)
mat.c       = 800;          % J/(kg·K)
mat.alpha   = -1.0e-6;      % /K — AXIAL (near-zero, slightly negative for M60J)
mat.alpha1  = -1.0e-6;      % /K — fiber direction
mat.alpha2  = 25e-6;        % /K — transverse (estimate)
mat.epsilon_bulk = 0.80;
mat.valid_T_range = [100, 450];
mat.data_source = 'Wu Jianchen (2021); Pandey & Pradyumna (2017). E2, G12, alpha2 are ESTIMATES.';
mat.is_extrapolated = (T < mat.valid_T_range(1) || T > mat.valid_T_range(2));
mat.warning = 'CFRP orthotropic: E2, G12, alpha2, k2 are engineering estimates. Verify before quantitative use.';
end

%% User — default aerospace structure parameters
function mat = mat_User(T)
mat.E       = 193e9;        % Pa — typical steel
mat.rho     = 7010;         % kg/m³
mat.nu      = 0.3;
mat.k       = 16.61;        % W/(m·K)
mat.c       = 502;          % J/(kg·K)
mat.alpha   = 1.613e-5;     % /K
mat.epsilon_bulk = 0.13;
mat.valid_T_range = [100, 600];
mat.data_source = 'User-defined (defaults). NOT validated against specific material datasheet.';
mat.is_extrapolated = false;
mat.warning = 'User-defined properties — not traced to a specific material datasheet.';
end

%% Linear interpolation with limit clamping
function val = interp1_lim(x_data, y_data, xq)
if isempty(x_data) || length(x_data) < 2
    val = y_data(1); return;
end
xq_c = max(min(xq, max(x_data)), min(x_data));
val = interp1(x_data, y_data, xq_c, 'linear');
end
