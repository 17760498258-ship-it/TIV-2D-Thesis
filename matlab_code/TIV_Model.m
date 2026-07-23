function model = TIV_Model(model_type, varargin)
% TIV_Model — 统一热致振动分析模型接口
%
% 用法:
%   model = TIV_Model('1D_beam')               % 使用默认参数
%   model = TIV_Model('1D_beam', 'L', 10.0)    % 覆盖特定参数
%   model = TIV_Model('2D_plate')              % 占位接口 (未实现)
%
% 模型类型:
%   '1D_beam'   — 一维薄壁管/梁 (Timoshenko, 6 DOF/节点) [当前实现]
%   '2D_plate'  — 二维板/壳结构 [TODO]
%   '3D_truss'  — 三维桁架结构 [TODO]
%   '3D_frame'  — 三维框架结构 [TODO]
%
% 输出 model 结构体:
%   model.type        — 模型类型字符串
%   model.geometry    — 几何参数子结构体
%   model.material    — 材料参数子结构体
%   model.thermal     — 热学参数子结构体
%   model.boundary    — 边界条件子结构体
%   model.heat_flux   — 热流加载子结构体
%   model.solver      — 求解器参数子结构体
%
% 设计原则:
%   1. 当前仅完整实现 '1D_beam'，其他类型抛出描述性错误
%   2. 可通过 model_to_params() 转换为现有 params 格式以实现向后兼容
%   3. 未来 2D/3D 类型将在子结构体中添加对应字段
%
% 参见: TIV_solve, element_factory, TIV_Extension_Plan.md

%% ── 参数解析 ────────────────────────────────────────────────────────
p = inputParser;
p.addRequired('model_type', @(x) ischar(x) || isstring(x));
p.addParameter('L', 5.91);
p.addParameter('d', 0.02184);
p.addParameter('t', 0.000235);
p.addParameter('ne', 10);
p.addParameter('E', 193e9);
p.addParameter('rho', 7010);
p.addParameter('nu', 0.3);
p.addParameter('mu', 0.02);
p.addParameter('c', 502);
p.addParameter('k', 16.61);
p.addParameter('alpha_th', 1.613e-5);
p.addParameter('epsilon', 0.13);
p.addParameter('T0', 173);
p.addParameter('Mtip', 5);
p.addParameter('Jtip', 200);
p.addParameter('I_max', 1372);
p.addParameter('tau_r', 8.0);
p.addParameter('vsun', [1; 0; sqrt(3)]);
p.addParameter('dt', 0.1);
p.addParameter('t_end', 1000);
p.addParameter('coupled', true);
p.addParameter('gravity', false);
p.addParameter('g_value', 9.81);
p.addParameter('gravity_dir', [0; -1; 0]);
p.addParameter('heat_flux_mode', 'constant');
p.addParameter('analysis_type', '热致振动分析');
p.parse(model_type, varargin{:});
args = p.Results;

%% ── 模型类型 ────────────────────────────────────────────────────────
model.type = char(model_type);

%% ── 几何参数 (取决于模型类型) ───────────────────────────────────────
switch model.type
    case '1D_beam'
        model.geometry.L    = args.L;      % m, 管长
        model.geometry.d    = args.d;      % m, 外径
        model.geometry.t    = args.t;      % m, 壁厚
        model.geometry.ne   = args.ne;     % 单元数
        model.geometry.A    = pi * args.d * args.t;           % m², 截面积
        model.geometry.Iy   = pi * args.d^3 * args.t / 8;    % m⁴, 惯性矩
        model.geometry.Iz   = model.geometry.Iy;
        model.geometry.Ip   = model.geometry.Iy + model.geometry.Iz;
        model.geometry.R    = args.d / 2;                     % m, 截面半径

    case '2D_plate'
        % TODO: 二维板/壳几何参数
        % model.geometry.Lx = args.Lx;    % 板长 (m)
        % model.geometry.Ly = args.Ly;    % 板宽 (m)
        % model.geometry.t  = args.t;     % 板厚 (m)
        % model.geometry.nex = args.nex;  % x 方向单元数
        % model.geometry.ney = args.ney;  % y 方向单元数
        error(['TIV_Model: 2D_plate 尚未实现。\n' ...
               '参见 TIV_Extension_Plan.md 了解扩展方案。']);

    case '3D_truss'
        % TODO: 三维桁架几何参数
        error(['TIV_Model: 3D_truss 尚未实现。\n' ...
               '参见 TIV_Extension_Plan.md 了解扩展方案。']);

    case '3D_frame'
        % TODO: 三维框架几何参数
        error(['TIV_Model: 3D_frame 尚未实现。\n' ...
               '参见 TIV_Extension_Plan.md 了解扩展方案。']);

    otherwise
        error('TIV_Model: 未知模型类型 "%s"。支持: 1D_beam, 2D_plate, 3D_truss, 3D_frame', ...
              model.type);
end

%% ── 材料参数 (所有模型类型通用) ─────────────────────────────────────
model.material.E      = args.E;        % Pa, 弹性模量
model.material.rho    = args.rho;      % kg/m³, 密度
model.material.nu     = args.nu;       % 泊松比
model.material.mu     = args.mu;       % 阻尼系数
model.material.G      = args.E / (2 * (1 + args.nu));  % Pa, 剪切模量 (导出量)

%% ── 热学参数 (所有模型类型通用) ─────────────────────────────────────
model.thermal.c       = args.c;        % J/(kg·K), 比热容
model.thermal.k       = args.k;        % W/(m·K), 导热系数
model.thermal.alpha   = args.alpha_th; % /K, 热膨胀系数
model.thermal.epsilon = args.epsilon;  % 发射率 (无量纲)
model.thermal.T0      = args.T0;       % K, 初始温度/环境温度

%% ── 边界条件 (取决于模型类型) ───────────────────────────────────────
switch model.type
    case '1D_beam'
        model.boundary.Mtip     = args.Mtip;     % kg, 末端集中质量
        model.boundary.Jtip     = args.Jtip;     % kg·m², 末端转动惯量
        model.boundary.fixed_end = 'root';       % 悬臂梁: 根部固定
        model.boundary.free_end  = 'tip';        % 末端自由
        model.boundary.has_gravity = args.gravity;
        model.boundary.g_value  = args.g_value;
        model.boundary.gravity_dir = args.gravity_dir(:);

    case {'2D_plate', '3D_truss', '3D_frame'}
        % TODO: 定义各维度的边界条件
end

%% ── 热流加载 ────────────────────────────────────────────────────────
model.heat_flux.mode       = args.heat_flux_mode;  % constant|linear|sinusoidal|exponential
model.heat_flux.I_max      = args.I_max;           % W/m², 太阳常数
model.heat_flux.rise_time  = args.tau_r;           % s, 热流上升时间
model.heat_flux.start_time = 0;                    % s
model.heat_flux.cyclic     = false;
model.heat_flux.vsun       = args.vsun(:);         % 太阳方向向量

%% ── 求解器参数 ──────────────────────────────────────────────────────
model.solver.dt         = args.dt;         % s, 时间步长
model.solver.t_end      = args.t_end;      % s, 总仿真时间
model.solver.coupled    = args.coupled;    % 力热耦合/非耦合
model.solver.analysis   = args.analysis_type;
model.solver.newmark_beta  = 0.25;         % Newmark-β 参数
model.solver.newmark_gamma = 0.5;          % Newmark-γ 参数
model.solver.temp_theta    = 0;            % 温度场 θ 积分参数

end
% 注: model_to_params() 已提取为独立文件 matlab_code/model_to_params.m
