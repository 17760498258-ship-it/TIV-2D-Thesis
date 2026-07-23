function demo_flutter_criterion_v21()
% DEMO_FLUTTER_CRITERION_V21  演示热颤振判据 v21 升级
%   Yuan & Xiang (2018) vs Graham (1970) 对比演示
%
%   使用方法:
%       cd('D:\CC——matlab\TIV_manuscript_Code\matlab_code')
%       demo_flutter_criterion_v21

fprintf('\n');
fprintf('╔══════════════════════════════════════════════════════════════╗\n');
fprintf('║     热颤振稳定性判据升级 v21 — 功能演示                      ║\n');
fprintf('║     Yuan & Xiang (2018) CJA — 开口薄壁梁双准则               ║\n');
fprintf('╚══════════════════════════════════════════════════════════════╝\n');

%% 1. 构建测试参数
fprintf('\n【1】测试件参数 (Yuan & Xiang 2018, Table 1)\n');
fprintf('    开口薄壁圆截面悬臂梁: L=5.91m, R=10.92mm, h=0.6mm\n\n');

p = test_params();

%% 2. 多角度扫描
fprintf('【2】稳定性扫描: Graham(闭口) vs Yuan-Xiang(开口)\n');
fprintf('    %-6s %-10s %-10s %-10s %-10s %s\n', ...
    'θ°', 'Graham', 'YX-子A', 'YX-子B', 'YX-综合', '差异');
fprintf('    %s\n', repmat('-', 1, 65));

theta_scan = [20, 40, 60, 80, 90, 100, 110, 130, 150];
cS = zeros(1,9); oS = zeros(1,9); oA = zeros(1,9); oB = zeros(1,9);

for i = 1:length(theta_scan)
    th = theta_scan(i);

    pc = p; pc.cross_section_type = 'closed'; pc.flutter_angle = th;
    [~,~,~,~,ec] = performThermalAnalysis_Enhanced(pc);
    cS(i) = ec.flutter_info.yuan_xiang_criterion.is_stable;

    po = p; po.cross_section_type = 'open'; po.flutter_angle = th;
    [~,~,~,~,eo] = performThermalAnalysis_Enhanced(po);
    yx = eo.flutter_info.yuan_xiang_criterion;
    oS(i) = yx.is_stable;
    oA(i) = yx.subA_passed;
    oB(i) = yx.subB_passed;

    cs_str = iif_str(cS(i), '稳定', '颤振');
    os_str = iif_str(oS(i), '稳定', '颤振');
    sa_str = iif_str(oA(i), '通过', '违反');
    sb_str = iif_str(oB(i), '通过', '违反');
    diff_str = iif_str(cS(i)~=oS(i), '◀ 差异!', '一致');

    fprintf('    %-6d %-10s %-10s %-10s %-10s %s\n', ...
        th, cs_str, sa_str, sb_str, os_str, diff_str);
end

%% 3. 关键发现
fprintf('\n【3】关键发现\n');
diff_angles = theta_scan(cS ~= oS);
if ~isempty(diff_angles)
    da_str = sprintf('%d°, ', diff_angles);
    da_str = da_str(1:end-2);
    fprintf('    ⚠ θ = %s 时 Graham 与 Yuan-Xiang 判据结论不同!\n', da_str);
    fprintf('    原因: 开口截面扭转刚度极低, Graham仅考虑纯弯曲,\n');
    fprintf('          忽略弯扭耦合, 给出过度乐观的预测。\n');
    fprintf('    → 参考: Yuan & Xiang (2018) Figure 6 稳定性地图\n');
end

%% 4. 单工况详解 (θ=100°)
fprintf('\n【4】典型工况详解: θ=100°, 开口截面\n');

pd = p; pd.cross_section_type = 'open'; pd.flutter_angle = 100;
[~,~,~,~,ed] = performThermalAnalysis_Enhanced(pd);
fi = ed.flutter_info; yx = fi.yuan_xiang_criterion;

fprintf('    β=%.1f°, φ=%.4f°, β-φ=%.1f°\n', ...
    fi.incident_angle_deg, fi.deflection_angle_deg, fi.effective_angle_deg);
fprintf('    Graham:  β-φ=%.1f° > 90° → 稳定 ✓\n', fi.effective_angle_deg);
fprintf('    YX-子A:  h₀+hzi → %s (%s)\n', ...
    iif_str(yx.subA_passed,'通过','违反'), yx.subA_detail);
fprintf('    YX-子B:  弯扭耦合 → %s (γ=%.4e)\n', ...
    iif_str(yx.subB_passed,'通过','违反'), fi.growth_rate);
fprintf('    ★ 综合:  %s\n', iif_str(yx.is_stable,'稳定','⚠ 热颤振风险'));
fprintf('    → %s\n', yx.recommendation);

%% 5. 稳定性对比图
fprintf('\n【5】生成稳定性对比图...\n');

figure('Position', [100, 100, 900, 380], ...
    'Name', '热颤振稳定性判据 v21 — Graham vs Yuan & Xiang');

subplot(1,2,1);
plot(theta_scan, cS, 'bo-', 'LineWidth', 2, 'MarkerSize', 8); hold on;
plot(theta_scan, oS, 'rx--', 'LineWidth', 2, 'MarkerSize', 8);
xline(90, 'k--', 'LineWidth', 1); yline(0.5, 'k:', 'Alpha', 0.3);
xlabel('入射角 θ (°)'); ylabel('稳定性 (1=稳定 / 0=颤振)');
title('Graham vs Yuan & Xiang');
legend({'Graham(闭口)', 'Yuan-Xiang(开口)', 'θ=90°'}, 'Location', 'sw');
ylim([-0.1, 1.1]); grid on;

subplot(1,2,2);
yyaxis left;
b = bar(theta_scan, [oA; oB]', 'grouped');
ylabel('子准则状态 (1=通过)'); ylim([-0.1, 1.2]);
yyaxis right;
plot(theta_scan, cS-oS, 'ko-', 'LineWidth', 2, 'MarkerSize', 8, ...
    'MarkerFaceColor', 'r');
ylabel('判据差异 (Graham - YX)');
xlabel('入射角 θ (°)');
title('Yuan & Xiang 子准则分解');
legend({'子准则A', '子准则B', '差异'}, 'Location', 'best');
grid on;

fprintf('    (见图窗)\n\n');
fprintf('╔══════════════════════════════════════════════════════════════╗\n');
fprintf('║  使用说明:                                                   ║\n');
fprintf('║    params.cross_section_type = ''closed''  → Graham 准则       ║\n');
fprintf('║    params.cross_section_type = ''open''    → Y-X 双准则        ║\n');
fprintf('║  GUI中默认使用闭口截面, 在 getAnalysisParameters() 中修改。  ║\n');
fprintf('╚══════════════════════════════════════════════════════════════╝\n');
end

%% ===== 局部函数 =====
function p = test_params()
p = struct();
p.l = 5.91; p.d = 0.02184; p.thick = 0.0006;
p.ne = 10; p.A = pi*p.d*p.thick;
p.Mtip = 0; p.Jtip = 0;
p.E = 19.3e9; p.rho = 7010; p.nu = 0.3;
p.G = p.E/(2*(1+p.nu));
p.mu = 0.001; p.c = 500; p.k = 16.0;
p.alpha = 1.692e-5; p.epsilon = 0.13;
p.T0 = 290; p.dt = 0.25; p.t_end = 200;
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
end

function s = iif_str(cond, t, f)
if cond; s = t; else; s = f; end
end
