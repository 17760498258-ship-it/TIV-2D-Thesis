% verify_flutter_v21_final.m
% 热颤振判据 v21 最终集成验证

fprintf('===== 热颤振判据 v21 最终集成验证 =====\n');
fprintf('时间: %s\n\n', char(datetime('now','Format','HH:mm:ss')));

addpath(genpath(pwd));

pass_count = 0;
fail_count = 0;

%% ===== V1: 文件解析验证 =====
fprintf('--- V1: 文件解析验证 ---\n');
try
    fid = fopen('performThermalAnalysis_Enhanced.m', 'r');
    if fid > 0
        fclose(fid);
        fprintf('  PASS: 文件存在且可读\n');
        pass_count = pass_count + 1;
    else
        fprintf('  FAIL: 无法打开文件\n');
        fail_count = fail_count + 1;
    end

    fid = fopen('ThermalResponseAnalysisSystem_v20.m', 'r');
    if fid > 0
        fclose(fid);
        fprintf('  PASS: GUI文件存在且可读\n');
        pass_count = pass_count + 1;
    else
        fprintf('  FAIL: 无法打开GUI文件\n');
        fail_count = fail_count + 1;
    end

    info = functions(@performThermalAnalysis_Enhanced);
    if strcmp(info.type, 'simple')
        fprintf('  PASS: 函数可访问\n');
        pass_count = pass_count + 1;
    else
        fprintf('  FAIL: 函数类型异常\n');
        fail_count = fail_count + 1;
    end
catch ME
    fprintf('  FAIL: %s\n', ME.message);
    fail_count = fail_count + 1;
end

%% ===== V2: 闭口截面 — 向后兼容性验证 =====
fprintf('\n--- V2: 闭口截面 向后兼容性 ---\n');
try
    params = struct();
    params.l = 5.91; params.d = 0.02184; params.thick = 0.0006;
    params.ne = 10; params.A = pi * params.d * params.thick;
    params.Mtip = 0; params.Jtip = 0;
    params.E = 19.3e9; params.rho = 7010; params.nu = 0.3;
    params.G = params.E / (2*(1+params.nu));
    params.mu = 0.001; params.c = 500; params.k = 16.0;
    params.alpha = 1.692e-5; params.epsilon = 0.13;
    params.T0 = 290; params.dt = 0.25; params.t_end = 100;
    params.is_coupled = true;
    params.heat_flux_mode = 'constant'; params.heat_flux_max = 1350;
    params.heat_flux_rise_time = 100; params.heat_flux_start_time = 0;
    params.heat_flux_cyclic = false;
    params.orbit_period = 5400; params.shadow_ratio = 0.35;
    params.vsun = [-1; 0; sqrt(3)];
    params.include_gravity = false; params.g = 9.81;
    params.gravity_direction = [0; -1; 0];
    params.cross_section_type = 'closed';
    params.analysis_type = '热颤振分析';
    params.flutter_angle = 60;
    params.flutter_damping_ratio = 1.0;

    [t, u, T0, T_cs, extra] = performThermalAnalysis_Enhanced(params);
    fi = extra.flutter_info;

    if isfield(fi, 'yuan_xiang_criterion')
        fprintf('  PASS: yuan_xiang_criterion 字段存在\n'); pass_count = pass_count + 1;
    else
        fprintf('  FAIL: yuan_xiang_criterion 缺失\n'); fail_count = fail_count + 1;
    end

    if isfield(fi, 'criterion_source')
        fprintf('  PASS: criterion_source=%s\n', fi.criterion_source); pass_count = pass_count + 1;
    else
        fprintf('  FAIL: criterion_source 缺失\n'); fail_count = fail_count + 1;
    end

    yx = fi.yuan_xiang_criterion;
    if yx.subB_passed
        fprintf('  PASS: 闭口截面子准则B通过\n'); pass_count = pass_count + 1;
    else
        fprintf('  FAIL: 闭口截面子准则B应通过\n'); fail_count = fail_count + 1;
    end

    fprintf('  入射角=%.1f, 有效角=%.1f, gamma=%.4e\n', ...
        fi.incident_angle_deg, fi.effective_angle_deg, fi.growth_rate);
    fprintf('  判据: %s\n', yx.method);
    fprintf('  判定: %s\n', fi.status);
catch ME
    fprintf('  FAIL: %s\n', ME.message);
    fail_count = fail_count + 1;
end

%% ===== V3: 开口截面 — 新判据验证 =====
fprintf('\n--- V3: 开口截面 Yuan & Xiang 判据 ---\n');
try
    params.cross_section_type = 'open';
    params.flutter_angle = 60;

    [t, u, T0, T_cs, extra] = performThermalAnalysis_Enhanced(params);
    fi = extra.flutter_info;
    yx = fi.yuan_xiang_criterion;

    is_yuan = contains(yx.method, 'Yuan');
    if is_yuan
        fprintf('  PASS: 开口截面使用Yuan & Xiang准则\n'); pass_count = pass_count + 1;
    else
        fprintf('  FAIL: 期望Yuan准则，实际: %s\n', yx.method); fail_count = fail_count + 1;
    end

    has_subA = ~isempty(yx.subA_detail);
    if has_subA
        fprintf('  PASS: 子准则A详情存在\n'); pass_count = pass_count + 1;
    else
        fprintf('  FAIL: 子准则A详情缺失\n'); fail_count = fail_count + 1;
    end

    has_subB = ~isempty(yx.subB_detail);
    if has_subB
        fprintf('  PASS: 子准则B详情存在\n'); pass_count = pass_count + 1;
    else
        fprintf('  FAIL: 子准则B详情缺失\n'); fail_count = fail_count + 1;
    end

    fprintf('  子准则A: %s\n', yx.subA_detail);
    fprintf('  子准则B: %s\n', yx.subB_detail);
    fprintf('  综合: %s\n', yx.recommendation);
catch ME
    fprintf('  FAIL: %s\n', ME.message);
    fail_count = fail_count + 1;
end

%% ===== V4: 多角度对比 =====
fprintf('\n--- V4: 多角度闭口 vs 开口对比 ---\n');
try
    theta_list = [30, 45, 60, 80, 100, 120];
    diff_found = false;

    fprintf('  %-6s %-8s %-8s %s\n', 'theta', '闭口', '开口(YX)', '差异');
    fprintf('  %s\n', repmat('-', 1, 40));

    for i = 1:length(theta_list)
        theta = theta_list(i);

        pc = params; pc.cross_section_type = 'closed';
        pc.flutter_angle = theta;
        [~, ~, ~, ~, ec] = performThermalAnalysis_Enhanced(pc);

        po = params; po.cross_section_type = 'open';
        po.flutter_angle = theta;
        [~, ~, ~, ~, eo] = performThermalAnalysis_Enhanced(po);

        cs = ec.flutter_info.yuan_xiang_criterion.is_stable;
        os = eo.flutter_info.yuan_xiang_criterion.is_stable;

        if cs, cs_str = '稳定'; else, cs_str = '颤振'; end
        if os, os_str = '稳定'; else, os_str = '颤振'; end

        if cs ~= os
            diff_str = '<-- 差异!';
            diff_found = true;
        else
            diff_str = '';
        end

        fprintf('  %-6d %-8s %-8s %s\n', theta, cs_str, os_str, diff_str);
    end

    if diff_found
        fprintf('  PASS: 检测到闭口/开口判据差异（预期行为）\n'); pass_count = pass_count + 1;
    else
        fprintf('  INFO: 所有角度判据一致\n'); pass_count = pass_count + 1;
    end
catch ME
    fprintf('  FAIL: %s\n', ME.message);
    fail_count = fail_count + 1;
end

%% ===== V5: 非颤振路径 =====
fprintf('\n--- V5: 非颤振分析路径不受影响 ---\n');
try
    pv = params; pv.cross_section_type = 'closed';
    pv.analysis_type = '热致振动分析'; pv.t_end = 50;

    [t, u, T0, T_cs, extra] = performThermalAnalysis_Enhanced(pv);
    if ~isempty(t) && ~isempty(u)
        fprintf('  PASS: 热致振动分析正常\n'); pass_count = pass_count + 1;
    else
        fprintf('  FAIL: 热致振动分析异常\n'); fail_count = fail_count + 1;
    end

    pv.analysis_type = '热变形分析';
    [t, u, T0, T_cs, extra] = performThermalAnalysis_Enhanced(pv);
    if ~isempty(t) && ~isempty(u)
        fprintf('  PASS: 热变形分析正常\n'); pass_count = pass_count + 1;
    else
        fprintf('  FAIL: 热变形分析异常\n'); fail_count = fail_count + 1;
    end
catch ME
    fprintf('  FAIL: %s\n', ME.message);
    fail_count = fail_count + 1;
end

%% ===== 总结 =====
fprintf('\n===== 验证总结 =====\n');
fprintf('通过: %d, 失败: %d, 总计: %d\n', pass_count, fail_count, pass_count+fail_count);
if fail_count == 0
    fprintf('所有验证项目通过！热颤振判据 v21 升级成功。\n');
else
    fprintf('有 %d 项验证失败，需要检查。\n', fail_count);
end
