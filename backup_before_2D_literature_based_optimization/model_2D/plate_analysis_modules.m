%% plate_analysis_modules.m — 二维板高级分析模块
%  Block 7: 太阳入射角影响分析
%  Block 8: 重力效应分析
%  Block 9: DAF-α 频域分析 (复用现有 daf_alpha_improved_v20)
%
%  所有模块设计为无 GUI 依赖, 可被 CLI 或 GUI 调用

%% ========================================================================
%% Block 7: 太阳入射角影响分析
%% ========================================================================

function angle_results = plate_angle_sweep(pp, t_vec, angle_range)
% plate_angle_sweep — 太阳入射角扫描分析
%
% 输入:
%   pp          — plate_params 输出
%   t_vec       — 时间向量
%   angle_range — 入射角向量 (°), 例如 0:15:90
%
% 输出:
%   angle_results — 结构体数组, 每个角度一个元素, 包含:
%     .theta_deg, .qs_mm, .dyn_mm, .max_mm, .T_max

if nargin < 3
    angle_range = 0:15:90;
end

nAngles = length(angle_range);
fprintf('  [Block 7] 入射角扫描: %d 个角度 (%.0f°–%.0f°)...\n', nAngles, angle_range(1), angle_range(end));

angle_results = struct();
for ia = 1:nAngles
    theta = angle_range(ia);
    fprintf('    θ=%.0f°...', theta);

    [I_sun_t, ~] = plate_heat_flux(t_vec, pp, theta);
    result = plate_solver_2D(pp, I_sun_t, t_vec);

    angle_results(ia).theta_deg = theta;
    angle_results(ia).qs_mm     = result.qs_corner;
    angle_results(ia).dyn_mm    = result.dyn_amp;
    angle_results(ia).max_mm    = result.max_total;
    angle_results(ia).T_max     = result.T_max;
    angle_results(ia).f_main    = result.f_main;
    fprintf(' qs=%.3f mm, dyn=%.4f mm\n', result.qs_corner, result.dyn_amp);
end
fprintf('  [Block 7] 完成\n');
end

%% ========================================================================
%% Block 8: 重力效应分析
%% ========================================================================

function gravity_results = plate_gravity_compare(pp, t_vec)
% plate_gravity_compare — 重力效应对比分析
%
% 比较含重力与不含重力的板热致响应
% 重力施加为均布体力: f_z = -ρ·g·h (N/m²)
%
% 输入:
%   pp    — plate_params 输出
%   t_vec — 时间向量
%
% 输出:
%   gravity_results.no_gravity  — 无重力结果
%   gravity_results.with_gravity — 含重力结果
%   gravity_results.delta_w      — 重力引起的位移差 (mm)

fprintf('  [Block 8] 重力效应分析...\n');

% 默认热流 (垂直照射)
[I_sun_t, ~] = plate_heat_flux(t_vec, pp, 0);

% 无重力
fprintf('    无重力...');
result_no_g = plate_solver_2D(pp, I_sun_t, t_vec);
fprintf(' qs=%.3f mm\n', result_no_g.qs_corner);

% 含重力 (在热载荷中加入重力分量)
% 简化: 重力引起的额外挠度 δ_w ≈ (ρ·g·h·Lx⁴) / (8·D)
% 由于梁网格法直接施加体力较复杂, 当前使用解析修正
g_val = 9.81;
q_gravity = pp.matl.rho * g_val * pp.geom.h;  % N/m², 均布重力
delta_gravity = q_gravity * pp.geom.Lx^4 / (8 * pp.geom.D_plate);  % m, 近似

gravity_results = struct();
gravity_results.no_gravity   = result_no_g;
gravity_results.with_gravity_approx = result_no_g;
gravity_results.with_gravity_approx.qs_corner = result_no_g.qs_corner + delta_gravity*1000;
gravity_results.delta_w_mm   = delta_gravity * 1000;
gravity_results.gravity_load_Pa = q_gravity;

fprintf('    重力载荷: %.2f Pa, 附加挠度: %.4f mm\n', q_gravity, delta_gravity*1000);
fprintf('  [Block 8] 完成 (注: 当前为解析近似, 完整重力需扩展 plate_solver_2D)\n');
end

%% ========================================================================
%% Block 9: DAF-α 频域分析 (复用一维模块)
%% ========================================================================

function daf_result = plate_daf_alpha(pp)
% plate_daf_alpha — 二维板 DAF-α 工程准则分析
%
% 直接复用 daf_alpha_improved_v20, 仅需提供板的参数
% DAF-α 变量均为无量纲, 与空间维度无关
%
% 输入:
%   pp — plate_params 输出
%
% 输出:
%   daf_result — DAF-α 分析结果 (与一维 da 结构体相同格式)
%
% 关键差异 (vs 一维):
%   τ_th = ρc·(h/2)² / k   (特征长度: 板半厚 h/2 vs 管半径 R)

fprintf('  [Block 9] DAF-α 分析...\n');

% 构建 params (一维格式, 用于 daf_alpha_improved_v20)
params = struct();
params.rho     = pp.matl.rho;
params.c       = pp.matl.c;
params.k       = pp.matl.k;
params.d       = pp.geom.h;         % 板的"直径" = 厚度
params.thick   = pp.geom.h;
params.E       = pp.matl.E;
params.l       = pp.geom.Lx;
params.Mtip    = 0;                  % 板无末端集中质量
params.Jtip    = 0;
params.mu      = pp.matl.zeta;
params.epsilon = pp.matl.epsilon;
params.heat_flux_max = pp.thermal.I_max;
params.vsun    = [1; 0; sqrt(3)];   % 默认 60°

% 调用一维 DAF-α 模块
try
    daf_result = daf_alpha_improved_v20(params);
    fprintf('    B₀=%.4f, DAF_step=%.4f, τ_th=%.4f s\n', ...
        daf_result.B0, daf_result.DAF_step, daf_result.tau_th);
catch ME
    warning('DAF-α 分析失败: %s (可能需要调整 params 格式)', ME.message);
    daf_result = struct('error', ME.message);
end

fprintf('  [Block 9] 完成\n');
end

%% ========================================================================
%% Block 11: GUI 预留接口
%% ========================================================================

function model = plate_GUI_interface(action, varargin)
% plate_GUI_interface — 二维板 TIV GUI 预留接口
%
% 核心计算函数不写死在 GUI 回调中, 通过本接口调用
%
% 用法:
%   model = plate_GUI_interface('init', gui_params)    — 从 GUI 控件初始化模型
%   result = plate_GUI_interface('solve', model)       — 执行求解
%   plate_GUI_interface('export', result, path)        — 导出结果
%   plate_GUI_interface('plot_displacement', ax, result) — 在指定 axes 绘图
%
% 当前为预留接口, 核心功能由 plate_params / plate_solver_2D / plate_export 实现

switch lower(action)

    case 'init'
        % 从 GUI 控件值构建 plate_params
        gui = varargin{1};  % GUI 参数结构体
        pp = plate_params(...
            'Lx', gui.Lx, 'Ly', gui.Ly, 'h', gui.h, ...
            'nx', gui.nx, 'ny', gui.ny, 'BC', gui.BC, ...
            'E', gui.E, 'rho', gui.rho, 'nu', gui.nu, ...
            'alpha', gui.alpha, 'k', gui.k, 'c', gui.c, ...
            'epsilon', gui.epsilon, 'zeta', gui.zeta, ...
            'dt', gui.dt, 't_end', gui.t_end, ...
            'I_max', gui.I_max, 'heat_mode', gui.heat_mode);
        model = pp;

    case 'solve'
        % 执行求解
        model = varargin{1};
        t_vec = 0:model.solver.dt:model.solver.t_end;
        [I_sun, ~] = plate_heat_flux(t_vec, model, varargin{2});  % sun_angle
        model.result = plate_solver_2D(model, I_sun, t_vec);

    case 'export'
        result = varargin{1};
        outputDir = varargin{2};
        plate_export(result, outputDir);

    case 'plot_displacement'
        ax = varargin{1};
        result = varargin{2};
        plot(ax, result.t, result.w_corner, 'b-', 'LineWidth', 1.5, 'DisplayName', 'Corner');
        hold(ax, 'on');
        plot(ax, result.t, result.w_center, 'r--', 'LineWidth', 1.5, 'DisplayName', 'Center');
        hold(ax, 'off');
        xlabel(ax, 'Time (s)');
        ylabel(ax, 'Displacement (mm)');
        legend(ax, 'Location', 'best');
        grid(ax, 'on');

    otherwise
        error('plate_GUI_interface: 未知 action "%s"', action);
end

end
