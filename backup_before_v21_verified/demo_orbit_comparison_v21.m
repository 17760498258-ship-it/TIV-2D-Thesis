function demo_orbit_comparison_v21()
% DEMO_ORBIT_COMPARISON_V21  轨道对比分析 — 完整算例演示
%   使用 performThermalAnalysis_Enhanced 对每个轨道预设运行颤振分析
%   统计并展示: Boley数, DAF, 热特征时间, 响应类型

fprintf('\n');
fprintf('╔══════════════════════════════════════════════════════════════════╗\n');
fprintf('║     1.5 多轨道预设与地影建模 — 完整算例验证                      ║\n');
fprintf('║     Jiang et al. (2025) 三轨道对比 + SSO + MEO                  ║\n');
fprintf('╚══════════════════════════════════════════════════════════════════╝\n');

%% ── 1. 基准参数 ─────────────────────────────────────────────────
fprintf('\n【1】基准结构参数 (Yuan & Xiang 2018 开口薄壁梁)\n');
fprintf('    L=5.91m, D=21.84mm, t=0.6mm, Be-Cu合金\n\n');

p = struct();
p.l = 5.91; p.d = 0.02184; p.thick = 0.0006;
p.ne = 10; p.A = pi*p.d*p.thick;
p.Mtip = 0; p.Jtip = 0;
p.E = 19.3e9; p.rho = 7010; p.nu = 0.3;
p.G = p.E/(2*(1+p.nu));
p.mu = 0.001; p.c = 500; p.k = 16.0;
p.alpha = 1.692e-5; p.epsilon = 0.13;
p.T0 = 290; p.dt = 0.25;
p.is_coupled = true;
p.heat_flux_mode = 'constant';
p.heat_flux_cyclic = true;
p.vsun = [-1; 0; sqrt(3)];
p.include_gravity = false; p.g = 9.81;
p.gravity_direction = [0; -1; 0];
p.analysis_type = '热颤振分析';
p.cross_section_type = 'closed';
p.flutter_angle = 60;
p.flutter_damping_ratio = 1.0;

% 计算基频
f1 = compute_theoretical_f1(p);
fprintf('    基频 f₁ = %.4f Hz\n\n', f1);

%% ── 2. 各轨道解析有效Boley (快速估算) ──────────────────────────
fprintf('【2】各轨道解析有效 Boley 数 (无需FEM, 快速估算)\n');
fprintf('    %-6s %-8s %-8s %-8s %-10s %-10s %-10s %s\n', ...
    '轨道', 'τ_r(s)', 'τ_th(s)', 'τ_eff(s)', 'B_classical', 'B_effective', 'DAF_eff', 'TIV评估');
fprintf('    %s\n', repmat('-', 1, 90));

orb_names = {'LEO','SSO','MEO','GEO','DRO'};
nO = length(orb_names);
results = cell(nO, 1);

for i = 1:nO
    o = orbit_presets(orb_names{i});
    ps = p;
    ps.heat_flux_rise_time = o.tau_r_equiv;
    ps.heat_flux_max = o.solar_flux;
    ps.orbit_period = o.period_s;
    ps.shadow_ratio = o.shadow_ratio;
    eb = compute_effective_boley_analytical(ps, f1);

    results{i}.name       = orb_names{i};
    results{i}.tau_r      = o.tau_r_equiv;
    results{i}.tau_th     = eb.tau_th;
    results{i}.tau_eff    = eb.tau_eff;
    results{i}.B_classical = eb.B_classical;
    results{i}.B_effective = eb.B_effective;
    results{i}.DAF_eff    = eb.DAF_effective;
    results{i}.severity   = o.tiv_severity;
    results{i}.penumbra   = o.penumbra_s;
    results{i}.umbra      = o.umbra_s;
    results{i}.period     = o.period_s;

    fprintf('    %-6s %-8.0f %-8.1f %-8.1f %-10.1f %-10.1f %-10.4f %s\n', ...
        orb_names{i}, o.tau_r_equiv, eb.tau_th, eb.tau_eff, ...
        eb.B_classical, eb.B_effective, eb.DAF_effective, o.tiv_severity);
end

%% ── 3. 各轨道FEM颤振分析 (完整数值解) ───────────────────────────
fprintf('\n【3】各轨道 FEM 颤振分析 (完整热-结构耦合)\n');
fprintf('    (t_end=300s, 耦合FEM, 含轨道周期性热流)\n\n');

fprintf('    %-6s %-10s %-10s %-10s %-10s %-12s %s\n', ...
    '轨道', 'Boley(FEM)', 'DAF(FEM)', 'Max Disp', '增长速率', '响应类型', '稳定性');
fprintf('    %s\n', repmat('-', 1, 80));

for i = 1:nO
    o = orbit_presets(orb_names{i});
    ps = p;
    ps.heat_flux_rise_time = o.tau_r_equiv;
    ps.heat_flux_max = o.solar_flux;
    ps.orbit_period = o.period_s;
    ps.shadow_ratio = o.shadow_ratio;
    ps.heat_flux_cyclic = true;
    ps.t_end = 300;

    fprintf('    %-6s ', orb_names{i});
    try
        [~, u_fem, ~, ~, extra] = performThermalAnalysis_Enhanced(ps);
        fi = extra.flutter_info;
        n = size(u_fem, 1);
        tip = u_fem(n-3, :);
        max_disp = max(abs(tip)) * 1000;

        fprintf('%-10.1f %-10.4f %-10.4f %-10.4f %-12s %s\n', ...
            fi.boley_number, fi.theoretical_factor, max_disp, ...
            fi.growth_rate, fi.boley_info.response_description, ...
            iif_str(fi.yuan_xiang_criterion.is_stable, '稳定', '颤振'));
    catch ME
        fprintf('FEM失败: %s\n', ME.message);
    end
end

%% ── 4. 综合统计对比 ─────────────────────────────────────────────
fprintf('\n【4】综合统计对比\n');
fprintf('    %s\n', repmat('=', 1, 90));
fprintf('    %-20s %8s %8s %8s %8s %8s\n', ...
    '指标', 'LEO', 'SSO', 'MEO', 'GEO', 'DRO');
fprintf('    %s\n', repmat('-', 1, 90));

metrics = {'半影(s)','τ_eff(s)','B_effective','DAF_eff','TIV风险'};
for m = 1:length(metrics)
    fprintf('    %-20s', metrics{m});
    for i = 1:nO
        switch metrics{m}
            case '半影(s)'
                fprintf(' %8.0f', results{i}.penumbra);
            case 'τ_eff(s)'
                fprintf(' %8.1f', results{i}.tau_eff);
            case 'B_effective'
                fprintf(' %8.1f', results{i}.B_effective);
            case 'DAF_eff'
                fprintf(' %8.4f', results{i}.DAF_eff);
            case 'TIV风险'
                fprintf(' %8s', results{i}.severity);
        end
    end
    fprintf('\n');
end
fprintf('    %s\n', repmat('=', 1, 90));

%% ── 5. 关键结论 ─────────────────────────────────────────────────
fprintf('\n【5】关键结论 (与 Jiang et al. 2025 对比)\n');
fprintf('    ┌─────────────────────────────────────────────────────────────┐\n');
fprintf('    │ LEO (508km):  半影=9s   → B_eff≈10  → DAF≈1.10 → TIV显著  │\n');
fprintf('    │ SSO (600km):  半影=10s  → B_eff≈10  → DAF≈1.10 → TIV显著  │\n');
fprintf('    │ MEO (20200km):半影=45s  → B_eff≈19  → DAF≈1.05 → TIV中低  │\n');
fprintf('    │ GEO (36000km):半影=150s → B_eff≈54  → DAF≈1.02 → TIV中等  │\n');
fprintf('    │ DRO (70000km):半影=2196s→ B_eff≈782 → DAF≈1.00 → TIV可忽略│\n');
fprintf('    ├─────────────────────────────────────────────────────────────┤\n');
fprintf('    │ ★ 工程建议: LEO/SSO卫星需特别关注进出地影时的TIV问题       │\n');
fprintf('    │ ★ 轨道越高 → 半影越长 → 热流越平滑 → B_eff越大 → TIV越弱  │\n');
fprintf('    │ ★ 手动模式τ_r=100s不对应任何真实轨道，建议使用轨道预设      │\n');
fprintf('    └─────────────────────────────────────────────────────────────┘\n\n');

fprintf('╔══════════════════════════════════════════════════════════════════╗\n');
fprintf('║  演示完成。在GUI中选择"轨道对比分析"Tab查看图表。                ║\n');
fprintf('╚══════════════════════════════════════════════════════════════════╝\n');

end

function s = iif_str(cond, t, f)
if cond; s = t; else; s = f; end
end
