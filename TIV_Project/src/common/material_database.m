function mat = material_database(material_name, T_query)
% material_database — 航天材料属性数据库 (v21 新增)
%
% 输入:
%   material_name — 材料名称字符串
%   T_query       — 查询温度 (K), 可选。省略则返回常温属性
%
% 输出:
%   mat — 结构体: .E, .rho, .nu, .k, .c, .alpha, .epsilon, .name, .T_ref
%
% 预置材料:
%   '304SS'   — 304不锈钢 (Wang et al. 2022, Table 2)
%   'Be-Cu'   — 铍青铜 (Yuan & Xiang 2018, Table 1)
%   'Al-6061' — 铝合金 6061-T6
%   'CFRP'    — 碳纤维增强复合材料 (M60J)
%   'User'    — 用户自定义 (默认)
%
% 参考文献:
%   Wang J, et al. Acta Astronautica, 2022.
%   Yuan X, Xiang Z. CJA, 2018.

if nargin < 2
    T_query = 293;  % 默认室温 20°C
end

% 确保 T_query 在合理范围内
T_query = max(4, min(T_query, 2000));

switch lower(material_name)
    case {'304ss', '304不锈钢', '304'}
        mat = material_304SS(T_query);

    case {'be-cu', '铍青铜', 'becu'}
        mat = material_BeCu(T_query);

    case {'al-6061', '铝合金6061', 'al6061'}
        mat = material_Al6061(T_query);

    case {'cfrp', '碳纤维', 'm60j'}
        mat = material_CFRP(T_query);

    case {'user', '用户自定义'}
        mat = material_User(T_query);

    otherwise
        warning('material_database: 未知材料 "%s"，使用 User 默认值。', material_name);
        mat = material_User(T_query);
end

mat.name = material_name;
end

%% ===== 304 不锈钢 (Wang et al. 2022, Table 2) =====
function mat = material_304SS(T)
% 304 SS: 数据点 at 75°C, 100°C, 125°C
T_data = [348, 373, 398];  % K
k_data = [15.8, 16.2, 16.8];  % W/(m·K)
alpha_data = [15.9, 16.2, 16.4];  % 10⁻⁶/K

mat.E       = 199e9;       % Pa (温度影响小，取常值)
mat.rho     = 7930;        % kg/m³
mat.nu      = 0.247;
mat.k       = linear_interp(T_data, k_data, T);
mat.c       = 502;         % J/(kg·K) (温度影响小)
mat.alpha   = linear_interp(T_data, alpha_data, T) * 1e-6;  % /K
mat.epsilon = 0.13;
mat.T_ref   = T;
mat.T_data  = T_data;
mat.k_data  = k_data;
mat.alpha_data = alpha_data * 1e-6;
end

%% ===== 铍青铜 (Yuan & Xiang 2018, Table 1) =====
function mat = material_BeCu(T)
% Be-Cu alloy: 常温参数
mat.E       = 19.3e9;      % Pa
mat.rho     = 7010;        % kg/m³
mat.nu      = 0.3;
mat.k       = 16.0;        % W/(m·K) (文献未给温度相关性)
mat.c       = 500;         % J/(kg·K)
mat.alpha   = 1.692e-5;    % /K
mat.epsilon = 0.13;
mat.T_ref   = T;
mat.T_data  = [];
mat.k_data  = [];
mat.alpha_data = [];
end

%% ===== 铝合金 6061-T6 =====
function mat = material_Al6061(T)
% Al 6061-T6: 温度相关数据
T_data = [200, 293, 400, 500];  % K
k_data = [120, 155, 170, 180];  % W/(m·K)
alpha_data = [18.0, 23.6, 25.0, 26.5];  % 10⁻⁶/K

mat.E       = 68.9e9;      % Pa
mat.rho     = 2700;        % kg/m³
mat.nu      = 0.33;
mat.k       = linear_interp(T_data, k_data, T);
mat.c       = 896;         % J/(kg·K)
mat.alpha   = linear_interp(T_data, alpha_data, T) * 1e-6;
mat.epsilon = 0.09;
mat.T_ref   = T;
mat.T_data  = T_data;
mat.k_data  = k_data;
mat.alpha_data = alpha_data * 1e-6;
end

%% ===== CFRP 碳纤维 (M60J) =====
function mat = material_CFRP(T)
% M60J CFRP: 近似常值 (复合材料温度相关性较弱)
mat.E       = 230e9;       % Pa (轴向)
mat.rho     = 1600;        % kg/m³
mat.nu      = 0.30;
mat.k       = 10.0;        % W/(m·K) (轴向低导热)
mat.c       = 800;         % J/(kg·K)
mat.alpha   = -1.0e-6;     % /K (M60J: 近零甚至负热膨胀)
mat.epsilon = 0.80;
mat.T_ref   = T;
mat.T_data  = [];
mat.k_data  = [];
mat.alpha_data = [];
end

%% ===== 用户自定义 (默认) =====
function mat = material_User(T)
% 用户模式：返回典型航天结构参数 (常数)
mat.E       = 193e9;       % Pa
mat.rho     = 7010;        % kg/m³
mat.nu      = 0.3;
mat.k       = 16.61;       % W/(m·K)
mat.c       = 502;         % J/(kg·K)
mat.alpha   = 1.613e-5;    % /K
mat.epsilon = 0.13;
mat.T_ref   = T;
mat.T_data  = [];
mat.k_data  = [];
mat.alpha_data = [];
end

%% ===== 线性插值工具 =====
function val = linear_interp(T_data, val_data, T)
if isempty(T_data) || length(T_data) < 2
    val = val_data(1);
    return;
end

T_clamped = max(min(T, max(T_data)), min(T_data));

% 找到区间
if T_clamped <= T_data(1)
    val = val_data(1);
elseif T_clamped >= T_data(end)
    val = val_data(end);
else
    idx = find(T_data <= T_clamped, 1, 'last');
    frac = (T_clamped - T_data(idx)) / (T_data(idx+1) - T_data(idx));
    val = val_data(idx) + frac * (val_data(idx+1) - val_data(idx));
end
end
