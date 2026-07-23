function elem = element_factory(model_type)
% element_factory — 有限单元类型工厂
%
% 输入:
%   model_type — '1D_beam' | '2D_plate' | '3D_truss' | '3D_frame'
%
% 输出 elem 结构体:
%   elem.type           — 单元类型字符串
%   elem.nDOF_per_node  — 每个节点的自由度
%   elem.nDOF_per_elem  — 每个单元的自由度
%   elem.nTemp_per_node — 每个节点的平均温度数 (T0)
%   elem.nTemp_cs_per_node — 每个节点的截面温差 Fourier 模态数
%   elem.ndgs           — 全局自由度索引数组 (ne × nDOF_per_elem)
%   elem.ndgt1          — 节点平均温度索引 (ne × 2)
%   elem.ndgt2          — 截面温差 Fourier 模态索引 (ne × nTemp_cs_per_elem*2)
%   elem.assemble_stiffness  — 函数句柄: @(l,ne,ndgs,Mtip,Jtip,params) → [K,M]
%   elem.compute_thermal_load — 函数句柄
%   elem.compute_angle        — 函数句柄
%   elem.compute_heat_flux    — 函数句柄 (所有类型共用)
%
% 当前状态:
%   ✅ 1D_beam      — 完整实现 (Timoshenko 梁, 6 DOF/节点)
%   🔲 2D_plate     — 接口占位 (Kirchhoff/Mindlin-Reissner 板)
%   🔲 3D_truss     — 接口占位 (3D 杆单元, 3 DOF/节点)
%   🔲 3D_frame     — 接口占位 (3D 框架, 6 DOF/节点 + 扭转)
%
% 参见: TIV_Model, TIV_Extension_Plan.md

switch lower(model_type)

    case '1d_beam'
        %% ── 一维 Timoshenko 薄壁管/梁 ────────────────────────────
        elem.type            = '1D_beam';
        elem.nDOF_per_node   = 6;    % ux, uy, uz, θx, θy, θz
        elem.nDOF_per_elem   = 12;   % 2 node × 6 DOF
        elem.nTemp_per_node  = 1;    % 节点平均温度 T0
        elem.nTemp_cs_per_node = 4;  % 截面温差 Fourier 分量 (cos, sin, cos2θ, sin2θ)

        % build_ndof_indices 作为嵌套辅助
        elem.build_indices = @(ne) build_1D_indices(ne);

        % 复用现有核心函数
        elem.assemble_stiffness  = @assemble_stiffmass;
        elem.compute_thermal_load = @compute_thermal_load_with_flux;
        elem.compute_angle       = @compute_angle;
        elem.compute_heat_flux   = @compute_heat_flux_profile;
        elem.compute_damping     = @build_damping_matrix_unified;

        elem.note = '已完整实现，经过手稿 Table 10 验证';


    case '2d_plate'
        %% 🔲 二维板/壳 — 占位接口 ─────────────────────────────────
        elem.type            = '2D_plate';
        elem.nDOF_per_node   = 5;    % w, θx, θy (Kirchhoff) 或 +θz (Mindlin)
        elem.nDOF_per_elem   = 20;   % 4-node quadrilateral × 5 DOF
        elem.nTemp_per_node  = 1;
        elem.nTemp_cs_per_node = 4;

        elem.build_indices   = [];
        elem.assemble_stiffness  = [];
        elem.compute_thermal_load = [];
        elem.compute_angle       = [];
        elem.compute_heat_flux   = @compute_heat_flux_profile;  % 热流模型复用!

        elem.note = ['TODO: 板/壳单元待实现。' newline ...
                     '需要: Kirchhoff 薄板或 Mindlin-Reissner 厚板弯曲刚度矩阵。' newline ...
                     '参见 TIV_Extension_Plan.md §2.'];


    case '3d_truss'
        %% 🔲 三维桁架 — 占位接口 ─────────────────────────────────
        elem.type            = '3D_truss';
        elem.nDOF_per_node   = 3;    % ux, uy, uz (仅轴向, 无转动)
        elem.nDOF_per_elem   = 6;    % 2 node × 3 DOF
        elem.nTemp_per_node  = 1;
        elem.nTemp_cs_per_node = 0;  % 桁架构件无截面温差

        elem.build_indices   = [];
        elem.assemble_stiffness  = [];
        elem.compute_thermal_load = [];
        elem.compute_angle       = [];
        elem.compute_heat_flux   = @compute_heat_flux_profile;

        elem.note = ['TODO: 3D 桁架待实现。' newline ...
                     '需要: 3D 杆单元刚度矩阵 (仅轴向 EA/L)。' newline ...
                     '参见 TIV_Extension_Plan.md §3.'];


    case '3d_frame'
        %% 🔲 三维框架 — 占位接口 ─────────────────────────────────
        elem.type            = '3D_frame';
        elem.nDOF_per_node   = 6;    % ux, uy, uz, θx, θy, θz
        elem.nDOF_per_elem   = 12;   % 2 node × 6 DOF
        elem.nTemp_per_node  = 1;
        elem.nTemp_cs_per_node = 4;

        elem.build_indices   = [];
        elem.assemble_stiffness  = [];
        elem.compute_thermal_load = [];
        elem.compute_angle       = [];
        elem.compute_heat_flux   = @compute_heat_flux_profile;

        elem.note = ['TODO: 3D 框架待实现。' newline ...
                     '与 1D_beam 有最多 DOF 映射相似性，但需全 3D 旋转。' newline ...
                     '参见 TIV_Extension_Plan.md §4.'];


    otherwise
        error('element_factory: 未知单元类型 "%s"。支持: 1D_beam, 2D_plate, 3D_truss, 3D_frame', ...
              model_type);
end

end

%% ========================================================================
%% 辅助: 1D 梁单元自由度索引构建
%% ========================================================================

function [ndgs, ndgt1, ndgt2, n_total] = build_1D_indices(ne)
% build_1D_indices — 构建 1D 梁单元的全局自由度索引数组
%
% 输出:
%   ndgs    — 全局结构自由度索引 (ne × 12)
%   ndgt1   — 节点平均温度索引 (ne × 2)
%   ndgt2   — 截面温差 Fourier 索引 (ne × 8)
%   n_total — 结构总自由度数 = 6*(ne+1)

nfes = 12;
n_total = 6 * (ne + 1);

ndgs = zeros(ne, nfes);
for i = 1:ne
    ndgs(i,:) = [6*(i-1)+1:6*i, 6*i+1:6*(i+1)];
end

ndgt1 = zeros(ne, 2);
for i = 1:ne
    ndgt1(i,:) = [i, i+1];
end

ndgt2 = zeros(ne, 8);
for i = 1:ne
    ndgt2(i,:) = [4*(i-1)+1:4*i, 4*i+1:4*(i+1)];
end

end
