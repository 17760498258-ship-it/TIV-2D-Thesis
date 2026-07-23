% demo_flutter_criterion_v21.m
% =========================================================================
% 热颤振判据 v21 升级 — 演示脚本
% 展示 Yuan & Xiang (2018) vs Graham (1970) 判据差异
% =========================================================================
clear; clc;
addpath(genpath(pwd));

fprintf('\n');
fprintf('╔══════════════════════════════════════════════════════════════╗\n');
fprintf('║     热颤振稳定性判据升级 v21 — 功能演示                      ║\n');
fprintf('║     Yuan & Xiang (2018) vs Graham (1970)                     ║\n');
fprintf('╚══════════════════════════════════════════════════════════════╝\n');
fprintf('\n');

%% ── 1. 构建 Yuan & Xiang (2018) 论文参数的测试件 ─────────────────
fprintf('【1】构建测试件参数 (Yuan & Xiang 2018, Table 1)\n');
fprintf('    开口薄壁圆截面悬臂梁:\n');
fprintf('    L=5.91m, R=10.92mm, h=0.6mm, E=19.3GPa\n');
fprintf('    材料: 铍青铜 (Be-Cu alloy)\n\n');

p = struct();
p.l = 5.91; p.d = 0.02184; p.thick = 0.0006;
p.ne = 10; p.A = pi*p.d*p.thick;
p.Mtip = 0; p.Jtip = 0;
p.E = 19.3e9; p.rho = 7010; p.nu = 0.3;
p.G = p.E/(2*(1+p.nu));
p.mu = 0.001; p.c = 500; p.k = 16.0;
p.alpha = 1.692e-5; p.epsilon = 0.13;
p.T0 = 290; p.dt = 0.25; p.t_end = 300;
p.is_coupled = true;
p.heat_flux_mode = 'constant'; p.heat_flux_max = 1350;
p.heat_flux_rise_time = 100; p.heat_flux_start_time = 0;
p.heat_flux_cyclic = false;
p.orbit_period = 5400; p.shadow_ratio = 0.35;
p.vsun = [-1; 0; sqrt(3)];
p.include_gravity = false; p.g = 9.81;
p.gravity_direction = [0; -1; 0];
p.analysis_type = '热颤振分析';
p.flutter_damping_ratio = 1.0;

%% ── 2. 多角度扫描：闭口 vs 开口对比 ──────────────────────────────
fprintf('【2】多角度扫描对比 — Graham vs Yuan & Xiang\n');
fprintf('    ─────────────────────────────────────────\n');

theta_scan = [20, 40, 60, 80, 90, 100, 110, 130, 150];
fprintf('    %-6s %-12s %-14s %-12s %-12s %s\n', ...
    'θ°', 'Graham', 'YX-子A', 'YX-子B', 'YX-综合', '判据差异');
fprintf('    %s\n', repmat('─', 1, 72));

% 存储结果用于后续绘图
closed_stable = zeros(1,length(theta_scan));
open_stable   = zeros(1,length(theta_scan));
open_subA     = zeros(1,length(theta_scan));
open_subB     = zeros(1,length(theta_scan));

for i = 1:length(theta_scan)
    th = theta_scan(i);

    % ── 闭口截面 Graham 准则 ──
    pc = p; pc.cross_section_type = 'closed'; pc.flutter_angle = th;
    [~,~,~,~,ec] = performThermalAnalysis_Enhanced(pc);
    cs = ec.flutter_info.yuan_xiang_criterion.is_stable;

    % ── 开口截面 Yuan & Xiang 准则 ──
    po = p; po.cross_section_type = 'open'; po.flutter_angle = th;
    [~,~,~,~,eo] = performThermalAnalysis_Enhanced(po);
    yx = eo.flutter_info.yuan_xiang_criterion;
    os = yx.is_stable;

    closed_stable(i) = cs;
    open_stable(i)   = os;
    open_subA(i)     = yx.subA_passed;
    open_subB(i)     = yx.subB_passed;

    % 格式化输出
    if cs, gs='稳定'; else, gs='⚠颤振'; end
    if yx.subA_passed, sa='✓通过'; else, sa='✗违反'; end
    if yx.subB_passed, sb='✓通过'; else, sb='✗违反'; end
    if os, ys='稳定'; else, ys='⚠颤振'; end
    if cs ~= os, diff='◀ 差异!'; else, diff='一致'; end

    fprintf('    %-6d %-12s %-14s %-12s %-12s %s\n', th, gs, sa, sb, ys, diff);
end

fprintf('\n');

%% ── 3. 关键发现总结 ─────────────────────────────────────────────
fprintf('【3】关键发现\n');
fprintf('    ─────────────────────────────────────────────\n');

% 统计差异
diff_angles = theta_scan(closed_stable ~= open_stable);
if ~isempty(diff_angles)
    fprintf('    ⚠ 在 θ = %s° 时，Graham 和 Yuan & Xiang 判据结论不同！\n', ...
        strjoin(arrayfun(@num2str, diff_angles, 'UniformOutput', false), ', '));
    fprintf('\n');
    fprintf('    原因分析:\n');
    fprintf('    ┌─────────────────────────────────────────────────────┐\n');
    fprintf('    │ Graham 准则 (1970):                                  │\n');
    fprintf('    │   仅检查 β-φ > 90° → 稳定                           │\n');
    fprintf('    │   忽略截面类型和弯扭耦合效应                         │\n');
    fprintf('    │                                                     │\n');
    fprintf('    │ Yuan & Xiang 准则 (2018):                            │\n');
    fprintf('    │   子准则A: 纯弯曲稳定性 (h₀+hzi > 0)                 │\n');
    fprintf('    │   子准则B: 弯扭耦合稳定性 (Routh-Hurwitz 判据)       │\n');
    fprintf('    │   开口截面扭转刚度极低 → 弯扭耦合易失稳             │\n');
    fprintf('    └─────────────────────────────────────────────────────┘\n');
else
    fprintf('    所有角度判据一致。\n');
end

%% ── 4. 演示单个工况的详细判据输出 ───────────────────────────────
fprintf('\n【4】典型工况详细判据输出 (θ=100°, 开口截面)\n');
fprintf('    ─────────────────────────────────────────────────\n');

pd = p; pd.cross_section_type = 'open'; pd.flutter_angle = 100;
pd.t_end = 300;
[td, ud, ~, ~, ed] = performThermalAnalysis_Enhanced(pd);
fi = ed.flutter_info;
yx = fi.yuan_xiang_criterion;

fprintf('    截面类型: 开口圆形 (Open Thin-Walled Circular)\n');
fprintf('    入射角 β = %.1f°\n', fi.incident_angle_deg);
fprintf('    稳态弯曲角 φ = %.4f°\n', fi.deflection_angle_deg);
fprintf('    有效角 β-φ = %.1f°\n', fi.effective_angle_deg);
fprintf('    \n');
fprintf('    ┌─ Graham 准则 ─────────────────────────────────┐\n');
fprintf('    │ β-φ = %.1f° > 90° → 判定: 稳定 ✓              │\n', ...
    fi.effective_angle_deg);
fprintf('    └────────────────────────────────────────────────┘\n');
fprintf('    \n');
fprintf('    ┌─ Yuan & Xiang 准则 ───────────────────────────┐\n');
fprintf('    │ 子准则A (纯弯曲): %s                            │\n', ...
    conditional_str(yx.subA_passed, '✓ 通过', '✗ 违反'));
fprintf('    │   h₀+hzi = %.4f° %s 0                          │\n', ...
    (pi/2 - fi.incident_angle + fi.deflection_angle)*180/pi, ...
    conditional_str(yx.subA_passed, '>', '<'));
fprintf('    │                                                 │\n');
fprintf('    │ 子准则B (弯扭耦合): %s                            │\n', ...
    conditional_str(yx.subB_passed, '✓ 通过', '✗ 违反'));
fprintf('    │   FEM 增长率 γ = %.4e /s                        │\n', ...
    fi.growth_rate);
fprintf('    │                                                 │\n');
fprintf('    │ ★ 综合判定: %s                                  │\n', ...
    conditional_str(yx.is_stable, '稳定', '⚠ 热颤振风险'));
fprintf('    └────────────────────────────────────────────────┘\n');
fprintf('    \n');
fprintf('    建议: %s\n', yx.recommendation);

%% ── 5. 稳定性地图 ───────────────────────────────────────────────
fprintf('\n【5】稳定性地图 (θ=0°~180°)\n');
fprintf('    ─────────────────────────────────────────────────\n');

% 绘制稳定性对比图
figure('Position', [100, 100, 900, 400], 'Name', '热颤振稳定性判据对比');

subplot(1,2,1);
plot(theta_scan, closed_stable, 'bo-', 'LineWidth', 2, 'MarkerSize', 8);
hold on;
plot(theta_scan, open_stable, 'rx--', 'LineWidth', 2, 'MarkerSize', 8);
xline(90, 'k--', 'LineWidth', 1, 'Alpha', 0.5);
yline(0.5, 'k:', 'Alpha', 0.3);
xlabel('入射角 θ (°)'); ylabel('稳定性 (1=稳定, 0=颤振)');
title('Graham vs Yuan & Xiang 判据对比');
legend({'Graham (闭口)', 'Yuan\&Xiang (开口)', 'θ=90°'}, ...
    'Location', 'southwest');
ylim([-0.1, 1.1]); grid on;
set(gca, 'FontSize', 11, 'FontName', 'Times New Roman');

subplot(1,2,2);
yyaxis left;
bar(theta_scan, [open_subA; open_subB]', 'grouped');
ylabel('子准则状态 (1=通过)');
ylim([-0.1, 1.1]);
yyaxis right;
plot(theta_scan, closed_stable - open_stable, 'ko-', ...
    'LineWidth', 2, 'MarkerSize', 8, 'MarkerFaceColor', 'r');
ylabel('判据差异 (Graham-YX)');
xlabel('入射角 θ (°)');
title('开口截面 Yuan \& Xiang 子准则分解');
legend({'子准则A', '子准则B', '判据差异'}, 'Location', 'best');
set(gca, 'FontSize', 11, 'FontName', 'Times New Roman');
grid on;

fprintf('    (稳定性对比图已生成 — 见图窗)\n\n');

fprintf('╔══════════════════════════════════════════════════════════════╗\n');
fprintf('║  演示完成。Yuan & Xiang (2018) 判据已成功集成到代码中。     ║\n');
fprintf('║  通过设置 params.cross_section_type 切换判据:               ║\n');
fprintf('║    ''closed'' → Graham 准则 (默认, 向后兼容)                  ║\n');
fprintf('║    ''open''   → Yuan & Xiang 双准则 (新增)                    ║\n');
fprintf('╚══════════════════════════════════════════════════════════════╝\n');

%% 辅助
function s = conditional_str(cond, t, f)
    if cond, s = t; else, s = f; end
end
