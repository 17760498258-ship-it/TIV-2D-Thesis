function [t, u, T_avg, T_cs, extra] = TIV_solve(model)
% TIV_solve — 统一热致振动分析求解入口
%
% 用法:
%   model = TIV_Model('1D_beam');            % 构建模型
%   [t, u, T_avg, T_cs, extra] = TIV_solve(model);  % 求解
%
% 输入:
%   model — TIV_Model 返回的统一模型结构体 (或兼容的旧版 params 结构体)
%
% 输出 (与 performThermalAnalysis_Enhanced 完全兼容):
%   t     — 时间向量 (s)
%   u     — 位移矩阵 (n_DOF × n_timesteps) (m)
%   T_avg — 节点平均温度矩阵 (n_timesteps × ne+1) (K)
%   T_cs  — 截面温差 Fourier 分量矩阵 (n_timesteps × 4*(ne+1)) (K)
%   extra — 附加结果结构体 (.displacement_info, .frequency_info, .heat_flux_info, ...)
%
% 分派逻辑:
%   model.type = '1D_beam'  → 调用 performThermalAnalysis_Enhanced (已验证)
%   model.type = '2D_plate' → TODO (调用 plate_solver, 待实现)
%   model.type = '3D_truss' → TODO (调用 truss_solver, 待实现)
%   model.type = '3D_frame' → TODO (调用 frame_solver, 待实现)
%
% 向后兼容:
%   如果传入旧版 params 扁平结构体 (无 .type 字段), 直接调用 performThermalAnalysis_Enhanced
%
% 参见: TIV_Model, element_factory, performThermalAnalysis_Enhanced, TIV_Extension_Plan.md

%% ── 向后兼容: 检测旧版 params 结构体 ────────────────────────────────
if ~isfield(model, 'type')
    % 旧版扁平 params 结构体 — 直接调用现有求解器
    [t, u, T_avg, T_cs, extra] = performThermalAnalysis_Enhanced(model);
    return;
end

%% ── 统一接口: 基于 model.type 分派 ──────────────────────────────────
switch lower(model.type)

    case '1d_beam'
        %% ✅ 一维梁 — 当前完整实现 ────────────────────────────────
        % 验证模型
        model = validate_model_1D(model);

        % 转换为 params 格式 (向后兼容)
        params = model_to_params(model);

        % 调用现有核心求解器
        [t, u, T_avg, T_cs, extra] = performThermalAnalysis_Enhanced(params);

        % 补充 model 信息到 extra
        extra.model = model;

    case '2d_plate'
        %% 🔲 二维板 — 待实现 ──────────────────────────────────────
        error(['TIV_solve: 2D_plate 求解器尚未实现。\n' ...
               '计划使用 Kirchhoff/Mindlin 板单元 + 2D 热传导。\n' ...
               '参见 TIV_Extension_Plan.md §2。']);

    case '3d_truss'
        %% 🔲 三维桁架 — 待实现 ────────────────────────────────────
        error(['TIV_solve: 3D_truss 求解器尚未实现。\n' ...
               '计划使用 3D 杆单元 (仅轴向) + 辐射热流遮蔽计算。\n' ...
               '参见 TIV_Extension_Plan.md §3。']);

    case '3d_frame'
        %% 🔲 三维框架 — 待实现 ────────────────────────────────────
        error(['TIV_solve: 3D_frame 求解器尚未实现。\n' ...
               '计划使用 3D 框架单元 (6DOF/节点) + 全耦合热-结构。\n' ...
               '参见 TIV_Extension_Plan.md §4。']);

    otherwise
        error('TIV_solve: 未知模型类型 "%s"。', model.type);
end

end

%% ========================================================================
%% 1D 模型验证
%% ========================================================================

function model = validate_model_1D(model)
% validate_model_1D — 验证 1D 梁模型的参数完整性

req_fields = {'geometry', 'material', 'thermal', 'boundary', 'heat_flux', 'solver'};
for i = 1:length(req_fields)
    if ~isfield(model, req_fields{i})
        error('validate_model_1D: 缺少必需字段 model.%s', req_fields{i});
    end
end

g = model.geometry;
if g.t >= g.d/2
    error('validate_model_1D: 壁厚 t (%.6f) 必须小于半径 d/2 (%.6f)。', g.t, g.d/2);
end
if g.ne < 2
    error('validate_model_1D: 单元数 ne (%d) 至少为 2。', g.ne);
end

s = model.solver;
if s.dt <= 0 || s.t_end <= 0 || s.dt >= s.t_end
    error('validate_model_1D: 时间参数无效 (dt=%.4f, t_end=%.1f)。', s.dt, s.t_end);
end

% 验证通过后计算导出量
model.geometry.A  = pi * g.d * g.t;
model.geometry.Iy = pi * g.d^3 * g.t / 8;
model.geometry.Iz = model.geometry.Iy;
model.geometry.Ip = model.geometry.Iy + model.geometry.Iz;
model.geometry.R  = g.d / 2;
model.material.G  = model.material.E / (2 * (1 + model.material.nu));

end
