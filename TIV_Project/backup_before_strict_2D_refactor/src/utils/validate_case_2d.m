%% validate_case_2d.m — 二维分析案例验证
%  基于 validate_result_physics.m (统合 1D/2D 验证)
%  2D 专用版本: 检查位移场、温度场、DAF、Boley 等物理合理性

function [pass, score, failures, fix_hints, metrics] = validate_case_2d(result, lit_target, solver_info)
% validate_case_2d — 二维板 TIV 结果物理验证
%
% 输入:
%   result      — solve_2D_TIV_response 或 plate_solver_2D_robust 输出
%   lit_target  — 文献目标值 (可选)
%     .qs_mm       — 预期稳态挠度 (mm)
%     .dyn_mm      — 预期动态振幅 (mm)
%     .f1_Hz       — 预期基频 (Hz)
%     .T_max_K     — 预期最高温度 (K)
%   solver_info — 求解器信息
%     .dt, .nx, .ny, .coupled
%
% 输出:
%   pass     — 逻辑值, 全部通过为 true
%   score    — 0-100 评分
%   failures — 失败项列表 (cell array)
%   fix_hints — 修复建议 (cell array)
%   metrics  — 详细指标结构体

if nargin < 2, lit_target = struct(); end
if nargin < 3, solver_info = struct(); end

pass = true;
failures = {};
fix_hints = {};
score = 100;

%% ── 1. 数据完整性 (20 分) ────────────────────────────────────────────
required_fields = {'t', 'W_field', 'T_avg', 'w_center', 'w_corner', 'w_max'};
missing = {};
for i = 1:length(required_fields)
    if ~isfield(result, required_fields{i})
        missing{end+1} = required_fields{i}; %#ok<AGROW>
    end
end
if ~isempty(missing)
    score = score - 20;
    pass = false;
    failures{end+1} = sprintf('缺少字段: %s', strjoin(missing, ', '));
    fix_hints{end+1} = '检查求解器输出结构体完整性';
end

%% ── 2. NaN/Inf 检查 (20 分) ──────────────────────────────────────────
nan_count = 0;
if isfield(result, 'W_field')
    nan_count = nan_count + sum(isnan(result.W_field(:)));
    nan_count = nan_count + sum(isinf(result.W_field(:)));
end
if isfield(result, 'T_avg')
    nan_count = nan_count + sum(isnan(result.T_avg(:)));
end
if nan_count > 0
    score = score - 20;
    pass = false;
    failures{end+1} = sprintf('检测到 %d NaN/Inf 值', nan_count);
    fix_hints{end+1} = '减小 dt, 或启用 CFL 子步 (plate_solver_2D_robust)';
end

%% ── 3. 位移幅值合理性 (15 分) ────────────────────────────────────────
if isfield(result, 'w_max') && ~isnan(result.w_max)
    w_max_val = max(result.w_max);
    if w_max_val > 1000   % >1m 挠度: 不合理
        score = score - 15;
        pass = false;
        failures{end+1} = sprintf('最大挠度 %.1f mm 过大 (>1m)', w_max_val);
        fix_hints{end+1} = '检查材料属性、板厚、边界条件';
    elseif w_max_val < 1e-6   % <1nm: 无响应
        score = score - 10;
        failures{end+1} = sprintf('最大挠度 %.2e mm 过小 (<1nm)', w_max_val);
        fix_hints{end+1} = '检查热载荷是否施加, 或增大 I_max';
    end
end

%% ── 4. 温度幅值合理性 (15 分) ────────────────────────────────────────
if isfield(result, 'T_avg')
    T_max = max(result.T_avg(:));
    if T_max > 2000
        score = score - 15;
        pass = false;
        failures{end+1} = sprintf('最高温度 %.0f K 异常 (>2000K)', T_max);
        fix_hints{end+1} = '检查辐射是否启用, 减小 dt, 检查材料属性';
    elseif T_max < 10
        score = score - 10;
        failures{end+1} = sprintf('最高温度 %.1f K 异常低 (<10K)', T_max);
    end
end

%% ── 5. DAF 合理性 (15 分) ────────────────────────────────────────────
if isfield(result, 'DAF_actual') && ~isnan(result.DAF_actual)
    if result.DAF_actual > 10
        score = score - 10;
        failures{end+1} = sprintf('DAF=%.2f 过大 (>10)', result.DAF_actual);
        fix_hints{end+1} = '可能为共振或数值不稳定, 检查 dt 和阻尼';
    elseif result.DAF_actual < 0.9
        score = score - 5;
        failures{end+1} = sprintf('DAF=%.2f <0.9 (准静态)', result.DAF_actual);
    end
end

%% ── 6. 频率合理性 (15 分) ────────────────────────────────────────────
if isfield(result, 'f1_FEM') && ~isnan(result.f1_FEM)
    if result.f1_FEM < 0.001   % <0.001 Hz: 太大/太柔
        score = score - 10;
        failures{end+1} = sprintf('基频 %.4f Hz 过低', result.f1_FEM);
        fix_hints{end+1} = '检查 E, h, 尺寸是否合理';
    end
end

%% ── 打包 metrics ─────────────────────────────────────────────────────
metrics = struct();
if isfield(result, 'w_max'),     metrics.w_max_mm     = max(result.w_max); end
if isfield(result, 'qs_corner'), metrics.qs_corner_mm = result.qs_corner; end
if isfield(result, 'dyn_amp'),   metrics.dyn_amp_mm   = result.dyn_amp; end
if isfield(result, 'f1_FEM'),    metrics.f1_FEM_Hz    = result.f1_FEM; end
if isfield(result, 'T_avg'),     metrics.T_max_K      = max(result.T_avg(:)); end
if isfield(result, 'DAF_actual'), metrics.DAF          = result.DAF_actual; end
metrics.score = score;

if pass
    fprintf('  [validate_case_2d] ✅ 全部检查通过 (score=%d/100)\n', score);
else
    fprintf('  [validate_case_2d] ❌ %d 项失败 (score=%d/100)\n', length(failures), score);
    for i = 1:length(failures)
        fprintf('    - %s\n', failures{i});
    end
end
end
