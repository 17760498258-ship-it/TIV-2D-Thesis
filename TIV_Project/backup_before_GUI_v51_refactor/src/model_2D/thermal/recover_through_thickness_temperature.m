%% recover_through_thickness_temperature.m — 板厚方向温度恢复模块
%  从顶面/底面温度恢复板厚方向温度分布
%  提取自: plate_solver_2D_robust.m

function [T_avg, T_diff, T_top, T_bot] = recover_through_thickness_temperature(T_top_in, T_bot_in, t_idx)
% recover_through_thickness_temperature — 恢复板厚温度场
%
% 输入:
%   T_top_in — 顶面温度 (nNodes × nSteps 或 nNodes × 1, K)
%   T_bot_in — 底面温度 (同上)
%   t_idx    — 时间索引 (可选, 默认取最后一列)
%
% 输出:
%   T_avg  — 平均温度 T_avg = (T_top + T_bot) / 2
%   T_diff — 板厚温差 T_diff = T_top − T_bot
%   T_top  — 顶面温度 (提取后)
%   T_bot  — 底面温度 (提取后)

if nargin < 3
    T_top = T_top_in;
    T_bot = T_bot_in;
else
    T_top = T_top_in(:, t_idx);
    T_bot = T_bot_in(:, t_idx);
end

T_avg  = (T_top + T_bot) / 2;
T_diff = T_top - T_bot;

fprintf('  [recover_thickness_T] T_avg: %.2f ~ %.2f K, ΔT: %.4f ~ %.4f K\n', ...
    min(T_avg), max(T_avg), min(T_diff), max(T_diff));
end

%% ── 辅助函数: 线性温度剖面 ──────────────────────────────────────────

function T_z = temperature_profile(z, T_top, T_bot, h)
% temperature_profile — 板厚方向线性温度插值
%
% 输入:
%   z      — 板厚方向坐标 (m), 0=中面, h/2=顶面, −h/2=底面
%   T_top  — 顶面温度 (K)
%   T_bot  — 底面温度 (K)
%   h      — 板厚 (m)
%
% 输出:
%   T_z — z 坐标处的温度 (K), 线性插值
%
% 公式: T(z) = T_avg + (ΔT/h) · z
%       其中 T_avg = (T_top + T_bot)/2, ΔT = T_top − T_bot

T_avg  = (T_top + T_bot) / 2;
T_diff = T_top - T_bot;
T_z = T_avg + (T_diff / h) * z;
end
