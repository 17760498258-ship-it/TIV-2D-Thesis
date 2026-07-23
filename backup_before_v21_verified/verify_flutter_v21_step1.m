% verify_flutter_v21_step1.m
% 验证热颤振判据升级 v21 — Step 1: 语法检查 + 基本功能测试

fprintf('===== 热颤振判据 v21 验证脚本 =====\n');
fprintf('时间: %s\n\n', char(datetime('now','Format','HH:mm:ss')));

addpath(genpath(pwd));

%% Test 1: 文件语法检查
fprintf('--- Test 1: 文件语法检查 ---\n');
try
    % 检查所有关键函数是否存在
    assert(exist('compute_flutter_criterion_yuan_xiang', 'file') > 0 || ...
           exist('compute_flutter_criterion_yuan_xiang') > 0, ...
           'FAIL: compute_flutter_criterion_yuan_xiang 未找到');
    fprintf('  ✓ compute_flutter_criterion_yuan_xiang 存在\n');

    assert(exist('performThermalAnalysis_Enhanced', 'file') > 0 || ...
           exist('performThermalAnalysis_Enhanced') > 0, ...
           'FAIL: performThermalAnalysis_Enhanced 未找到');
    fprintf('  ✓ performThermalAnalysis_Enhanced 存在\n');

    fprintf('PASS: Test 1 通过\n\n');
catch ME
    fprintf('FAIL: %s\n\n', ME.message);
end

%% Test 2: 闭口截面 — Graham 准则回归测试
fprintf('--- Test 2: 闭口截面回归测试 ---\n');
try
    params = create_test_params();
    params.cross_section_type = 'closed';
    params.analysis_type = '热颤振分析';
    params.flutter_angle = 60;  % β=60°, <90° → Graham判定可能颤振
    params.flutter_damping_ratio = 1.0;

    [t, u, T0, T_cs, extra] = performThermalAnalysis_Enhanced(params);
    flutter_info = extra.flutter_info;

    assert(isfield(flutter_info, 'yuan_xiang_criterion'), ...
        'FAIL: flutter_info 缺少 yuan_xiang_criterion 字段');
    fprintf('  ✓ flutter_info.yuan_xiang_criterion 字段存在\n');

    yx = flutter_info.yuan_xiang_criterion;
    assert(strcmp(yx.method(1:6), 'Graham'), ...
        'FAIL: 闭口截面应使用 Graham 准则');
    fprintf('  ✓ 闭口截面使用 Graham 准则: %s\n', yx.method);

    fprintf('  入射角 β=%.1f°, 有效角=%.1f°\n', ...
        flutter_info.incident_angle_deg, flutter_info.effective_angle_deg);
    fprintf('  Graham判定: %s\n', flutter_info.status);
    fprintf('  Yuan & Xiang: 子准则A=%s, 子准则B=%s\n', ...
        iif_str(yx.subA_passed, '通过', '违反'), ...
        iif_str(yx.subB_passed, '通过', '违反'));

    fprintf('PASS: Test 2 通过\n\n');
catch ME
    fprintf('FAIL: %s\n\n', ME.message);
    disp(getReport(ME, 'extended'));
end

%% Test 3: 开口截面 — Yuan & Xiang 准则测试
fprintf('--- Test 3: 开口截面 Yuan & Xiang 准则测试 ---\n');
try
    params = create_test_params();
    params.cross_section_type = 'open';
    params.analysis_type = '热颤振分析';
    params.flutter_angle = 60;  % β=60°
    params.flutter_damping_ratio = 1.0;

    [t, u, T0, T_cs, extra] = performThermalAnalysis_Enhanced(params);
    flutter_info = extra.flutter_info;

    yx = flutter_info.yuan_xiang_criterion;
    assert(strcmp(yx.method(1:4), 'Yuan'), ...
        'FAIL: 开口截面应使用 Yuan & Xiang 准则');
    fprintf('  ✓ 开口截面使用 Yuan & Xiang 准则\n');

    fprintf('  方法: %s\n', yx.method);
    fprintf('  子准则A (纯弯曲): %s\n', iif_str(yx.subA_passed, '✓ 通过', '✗ 违反'));
    fprintf('    %s\n', strrep(yx.subA_detail, '\n', '\n    '));
    fprintf('  子准则B (弯扭耦合): %s\n', iif_str(yx.subB_passed, '✓ 通过', '✗ 违反'));
    fprintf('    %s\n', strrep(yx.subB_detail, '\n', '\n    '));
    fprintf('  综合判定: %s\n', iif_str(yx.is_stable, '稳定', '⚠ 颤振风险'));
    fprintf('  建议: %s\n', yx.recommendation);
    fprintf('  增长率: γ=%.4e /s\n', flutter_info.growth_rate);
    fprintf('  Boley数: B=%.4f\n', flutter_info.boley_number);

    assert(isfield(flutter_info, 'criterion_source'), ...
        'FAIL: flutter_info 缺少 criterion_source 字段');
    fprintf('  ✓ 判据来源: %s\n', flutter_info.criterion_source);

    fprintf('PASS: Test 3 通过\n\n');
catch ME
    fprintf('FAIL: %s\n\n', ME.message);
    disp(getReport(ME, 'extended'));
end

%% Test 4: 闭口 vs 开口对比
fprintf('--- Test 4: 闭口 vs 开口对比 ---\n');
try
    theta_list = [30, 60, 80, 100, 120];

    fprintf('  %-8s %-12s %-12s %-20s\n', 'θ(°)', '闭口判定', '开口判定', '判据差异');
    fprintf('  %s\n', repmat('-', 1, 60));

    for i = 1:length(theta_list)
        theta = theta_list(i);

        % 闭口
        params_c = create_test_params();
        params_c.cross_section_type = 'closed';
        params_c.analysis_type = '热颤振分析';
        params_c.flutter_angle = theta;
        params_c.flutter_damping_ratio = 1.0;
        [~, ~, ~, ~, extra_c] = performThermalAnalysis_Enhanced(params_c);

        % 开口
        params_o = create_test_params();
        params_o.cross_section_type = 'open';
        params_o.analysis_type = '热颤振分析';
        params_o.flutter_angle = theta;
        params_o.flutter_damping_ratio = 1.0;
        [~, ~, ~, ~, extra_o] = performThermalAnalysis_Enhanced(params_o);

        closed_stable = extra_c.flutter_info.yuan_xiang_criterion.is_stable;
        open_stable = extra_o.flutter_info.yuan_xiang_criterion.is_stable;

        if closed_stable ~= open_stable
            diff_note = '⚠ 判据结论不一致!';
        else
            diff_note = '一致';
        end

        fprintf('  %-8d %-12s %-12s %-20s\n', theta, ...
            iif_str(closed_stable, '稳定', '颤振'), ...
            iif_str(open_stable, '稳定', '颤振'), ...
            diff_note);
    end

    fprintf('PASS: Test 4 通过\n\n');
catch ME
    fprintf('FAIL: %s\n\n', ME.message);
    disp(getReport(ME, 'extended'));
end

fprintf('===== 验证完成 =====\n');

%% ===== 辅助函数 =====
function params = create_test_params()
    params = struct();
    params.l = 5.91;
    params.d = 0.02184;
    params.thick = 0.0006;
    params.ne = 10;
    params.A = pi * params.d * params.thick;
    params.Mtip = 0;
    params.Jtip = 0;
    params.E = 19.3e9;    % Pa
    params.rho = 7010;     % kg/m³
    params.nu = 0.3;
    params.G = params.E / (2 * (1 + params.nu));
    params.mu = 0.001;
    params.c = 500;        % J/(kg·K)
    params.k = 16.0;       % W/(m·K)
    params.alpha = 1.692e-5; % /K
    params.epsilon = 0.13;
    params.T0 = 290;
    params.dt = 0.25;
    params.t_end = 600;
    params.is_coupled = true;
    params.heat_flux_mode = 'constant';
    params.heat_flux_max = 1350;
    params.heat_flux_rise_time = 100;
    params.heat_flux_start_time = 0;
    params.heat_flux_cyclic = false;
    params.orbit_period = 5400;
    params.shadow_ratio = 0.35;
    params.vsun = [-1; 0; sqrt(3)];
    params.include_gravity = false;
    params.g = 9.81;
    params.gravity_direction = [0; -1; 0];
end

function s = iif_str(cond, t, f)
    if cond, s = t; else, s = f; end
end
