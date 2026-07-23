function result = compute_boley_scan_v23(params, tau_r_list)
% compute_boley_scan_v23 — Pure Boley scan computation (v23)
% No GUI, no plotting, no table writing. Returns unified result struct.

modal = solve_structural_modes(params);
f1 = modal.frequencies(1);
omega1 = modal.omega(1);

% Classical thermal time
b0 = evaluate_boley(params, modal);
tau_th = b0.tau_th_classical;
B_classical = omega1 * tau_th;
DAF_classical = 1 + 1/sqrt(1 + B_classical^2);

n = length(tau_r_list);
tau_RSS = zeros(1,n); B_RSS = zeros(1,n); DAF_RSS = zeros(1,n);

for i = 1:n
    tau_RSS(i) = hypot(tau_th, tau_r_list(i));
    B_RSS(i) = omega1 * tau_RSS(i);
    DAF_RSS(i) = 1 + 1/sqrt(1 + B_RSS(i)^2);
end

% Monotonicity checks
if any(diff(tau_RSS) < -1e-12)
    error('compute_boley_scan_v23: tau_RSS not monotonic non-decreasing.');
end
if any(diff(B_RSS) < -1e-12)
    error('compute_boley_scan_v23: B_RSS not monotonic non-decreasing.');
end
if any(diff(DAF_RSS) > 1e-12)
    error('compute_boley_scan_v23: DAF_RSS not monotonic non-increasing.');
end
if any(B_RSS < B_classical - 1e-10)
    error('compute_boley_scan_v23: B_RSS < B_classical.');
end

% Regions
regions = cell(1,n);
for i = 1:n
    if B_RSS(i) < 1; regions{i} = 'Strong-dynamic';
    elseif B_RSS(i) < 10; regions{i} = 'Transition';
    else; regions{i} = 'Quasi-static'; end
end

% Table
tbl = cell(n, 8);
for i = 1:n
    tbl{i,1} = tau_r_list(i);
    tbl{i,2} = tau_th;
    tbl{i,3} = tau_RSS(i);
    tbl{i,4} = B_classical;
    tbl{i,5} = B_RSS(i);
    tbl{i,6} = DAF_classical;
    tbl{i,7} = DAF_RSS(i);
    tbl{i,8} = regions{i};
end

% Auto-generate Chinese summary
if B_classical < 1; reg_cla = '强动态区';
elseif B_classical < 10; reg_cla = '过渡区';
else; reg_cla = '准静态主导区'; end

reg_changes = false;
for i = 2:n
    if ~strcmp(regions{i}, regions{i-1}); reg_changes = true; break; end
end

summary_cn = {
    sprintf('一、解析概述：当前结构经典热特征时间 tau_th = %.2f s，经典Boley数 B_classical = %.2f，属于%s。', tau_th, B_classical, reg_cla); '';
    sprintf('二、趋势分析：在 tau_r = [%.0f, %.0f] s 扫描范围内，', tau_r_list(1), tau_r_list(end));
    sprintf('   tau_RSS 从 %.2f s 增加至 %.2f s，', tau_RSS(1), tau_RSS(end));
    sprintf('   B_RSS 从 %.2f 增加至 %.2f，', B_RSS(1), B_RSS(end));
    sprintf('   DAF_RSS 从 %.4f 下降至 %.4f。', DAF_RSS(1), DAF_RSS(end));
    '';
    '三、工程意义：当热流上升时间较短时（tau_r < tau_th），结构处于过渡区，惯性效应不可忽略，';
    '建议采用力热耦合瞬态FEM进行分析。当热流上升时间远大于热特征时间时（tau_r >> tau_th），';
    '响应趋于准静态，可考虑解耦分析方法。';
    '';
    '四、方法说明：当前结果采用RSS工程近似（tau_RSS = sqrt(tau_th^2 + tau_r^2)），';
    '尚未进行FEM瞬态温度场验证。RSS公式是一种工程估计，不代表Wang等文献中的统计有效热时间。';
    '后续需通过FEM瞬态温度场提取截面温差时程，计算63.2%上升时间或指数拟合有效热时间，';
    '以完成FEM验证并得到 tau_FEM、B_FEM 和 DAF_FEM。';
    sprintf('当前扫描工况热流模式为：%s。', params.heat_flux_mode);
};

% Output
result.f1 = f1;
result.omega1 = omega1;
result.tau_r = tau_r_list;
result.tau_classical = tau_th;
result.tau_RSS = tau_RSS;
result.tau_FEM = nan(1,n);
result.B_classical = B_classical;
result.B_RSS = B_RSS;
result.B_FEM = nan(1,n);
result.DAF_classical = DAF_classical;
result.DAF_RSS = DAF_RSS;
result.DAF_FEM = nan(1,n);
result.error_B_percent = nan(1,n);
result.error_DAF_percent = nan(1,n);
result.regions = regions;
result.has_FEM = false;
result.valid = true;
result.warning = '';
result.summary_cn = summary_cn;
result.table = tbl;
end
