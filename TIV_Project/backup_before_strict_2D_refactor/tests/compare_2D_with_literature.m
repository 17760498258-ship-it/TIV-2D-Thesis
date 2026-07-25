%% compare_2D_with_literature.m — 二维板 TIV 与文献对标分析
%  对比案例:
%    Case A: paper_case_01 (HST 太阳毯 3.7×2.5m, Al, cantilever)
%    Case B: 文献趋势 (Hamza-Cherif 40m 面板 −0.46m)
%    Case C: 不同边界条件 (cantilever vs simply_supported vs clamped)
%    Case D: 不同材料 (Al vs 不锈钢-like)
clear; clc;
scriptDir = fileparts(mfilename('fullpath'));
if isempty(scriptDir), scriptDir = pwd; end
projectRoot = fullfile(scriptDir, '..');
addpath(genpath(fullfile(projectRoot, 'src')));
addpath(genpath(fullfile(projectRoot, 'matlab_code')));

outDir = fullfile(projectRoot, 'results', '对比分析结果');
if ~exist(outDir,'dir'), mkdir(outDir); end

fprintf('╔══════════════════════════════════════════════════════════╗\n');
fprintf('║   二维板 TIV — 文献对标分析                              ║\n');
fprintf('╚══════════════════════════════════════════════════════════╝\n\n');

%% ── Case A: paper_case_01 (基准) ─────────────────────────────────────
fprintf('[Case A] paper_case_01 (HST solar blanket 3.7×2.5m Al)\n');
pA.geometry.Lx=3.7; pA.geometry.Ly=2.5; pA.geometry.h=0.002;
pA.geometry.nx=14; pA.geometry.ny=10; pA.geometry.BC='cantilever';
pA.material.E=70e9; pA.material.rho=2700; pA.material.nu=0.33;
pA.material.alpha=23.6e-6; pA.material.k=237; pA.material.c=900;
pA.material.epsilon=0.1; pA.material.zeta=0.02;
pA.thermal.heat_mode='step'; pA.thermal.I_max=1350; pA.thermal.tau_r=0.01;
pA.thermal.sun_angle=60; pA.thermal.T0=293;
pA.solver.dt=0.01; pA.solver.t_end=50; pA.solver.coupled=true;
RA = solve_2D_TIV_response(pA);
fprintf('  qs=%.2f mm, dyn=%.2f mm, max=%.2f mm, f=%.4f Hz, Tmax=%.1f K\n',...
    RA.steady_deflection, RA.dynamic_amplitude, RA.total_displacement_max,...
    RA.frequency, RA.T_max);

%% ── Case B: 不同板长缩放 (验证 L² 关系) ─────────────────────────────
fprintf('\n[Case B] 板长缩放验证 (Hamza-Cherif 40m → 缩放)\n');
Lvals = [1, 2, 3.7, 5, 8];
qsVals = zeros(size(Lvals));
freqVals = zeros(size(Lvals));
for iL = 1:length(Lvals)
    pB = pA; pB.geometry.Lx = Lvals(iL); pB.geometry.Ly = Lvals(iL)*0.68;
    pB.geometry.nx = max(6, round(Lvals(iL)*4));
    pB.geometry.ny = max(3, round(Lvals(iL)*2.7));
    pB.solver.t_end = min(50, Lvals(iL)*15);
    try
        RB = solve_2D_TIV_response(pB);
        qsVals(iL) = RB.steady_deflection;
        freqVals(iL) = RB.frequency;
        fprintf('  L=%.1f m: qs=%.1f mm, f=%.4f Hz\n', Lvals(iL), qsVals(iL), freqVals(iL));
    catch
        qsVals(iL) = NaN;
    end
end

%% ── Case C: 不同边界条件 ────────────────────────────────────────────
fprintf('\n[Case C] 边界条件对比\n');
bcList = {'cantilever', 'simply_supported', 'clamped'};
bcNames = {'Cantilever', 'Simply-Sup', 'Clamped'};
bcColors = {[0 0.45 0.74], [0.85 0.33 0.1], [0 0.62 0.45]};
pC = pA; pC.geometry.Lx=2; pC.geometry.Ly=1; pC.geometry.nx=10; pC.geometry.ny=5;
pC.solver.t_end=20;
bc_qs = zeros(1,3); bc_w = cell(1,3); bc_t = cell(1,3);
for ib = 1:3
    pC.geometry.BC = bcList{ib};
    try
        RC = solve_2D_TIV_response(pC);
        bc_qs(ib) = RC.steady_deflection;
        bc_w{ib} = RC.w_corner;
        bc_t{ib} = RC.time;
        fprintf('  %s: qs=%.3f mm\n', bcNames{ib}, bc_qs(ib));
    catch
        bc_qs(ib) = NaN;
    end
end

%% ── Case D: 不同材料 ────────────────────────────────────────────────
fprintf('\n[Case D] 材料对比\n');
materials = {
    struct('name','Al (baseline)','E',70e9,'rho',2700,'k',237,'c',900,'alpha',23.6e-6);
    struct('name','Stainless-like','E',193e9,'rho',8000,'k',16,'c',500,'alpha',16e-6);
    struct('name','CFRP-like','E',50e9,'rho',1600,'k',5,'c',800,'alpha',1e-6);
};
pD = pA; pD.geometry.Lx=2; pD.geometry.Ly=1; pD.geometry.nx=8; pD.geometry.ny=4;
pD.solver.t_end=20; pD.solver.dt=0.02;
mat_qs = zeros(1,3); mat_w = cell(1,3); mat_t = cell(1,3);
for im = 1:3
    m = materials{im};
    pD.material.E=m.E; pD.material.rho=m.rho; pD.material.k=m.k;
    pD.material.c=m.c; pD.material.alpha=m.alpha;
    try
        RD = solve_2D_TIV_response(pD);
        mat_qs(im) = RD.steady_deflection;
        mat_w{im} = RD.w_corner;
        mat_t{im} = RD.time;
        fprintf('  %s: qs=%.3f mm, Tmax=%.1f K\n', m.name, mat_qs(im), RD.T_max);
    catch
        mat_qs(im) = NaN;
    end
end

%% ═══════════════════════════════════════════════════════════════════
%% 生成对标图表
%% ═══════════════════════════════════════════════════════════════════
fprintf('\n[Plot] 生成对标图表...\n');

% Figure L1: 板长缩放 + 文献对比
figL1 = figure('Visible','off','Position',[50 50 1200 500],'Color','w');
subplot(1,2,1);
loglog(Lvals, qsVals, 'b-o', 'LineWidth', 2, 'MarkerSize', 10, 'MarkerFaceColor', 'b');
hold on;
% Hamza-Cherif [40] data point: 40m, -460mm (absolute)
plot(40, 460, 'rs', 'MarkerSize', 14, 'MarkerFaceColor', 'r', 'DisplayName', 'Hamza-Cherif[40] 40m -0.46m');
% L² reference line
Lref = [1 40]; qsRef = qsVals(1) * (Lref/1).^2;
plot(Lref, qsRef, 'k--', 'LineWidth', 1, 'DisplayName', 'L^2 scaling');
hold off;
xlabel('Plate Length L (m)', 'FontSize', 14, 'FontName', 'Times New Roman');
ylabel('Steady Deflection (mm)', 'FontSize', 14, 'FontName', 'Times New Roman');
title('Deflection vs Plate Length (Literature Comparison)', 'FontSize', 15, 'FontWeight', 'bold', 'FontName', 'Times New Roman');
legend('Location', 'best', 'FontSize', 11, 'FontName', 'Times New Roman');
set(gca, 'FontSize', 13, 'FontName', 'Times New Roman', 'Box', 'on'); grid off;
text(1.5, qsVals(1)*3, sprintf('w ∝ L^{%.1f}', log(qsVals(end)/qsVals(1))/log(Lvals(end)/Lvals(1))),...
    'FontSize', 12, 'FontName', 'Times New Roman');

subplot(1,2,2);
loglog(Lvals, freqVals, 'r-s', 'LineWidth', 2, 'MarkerSize', 10, 'MarkerFaceColor', 'r');
hold on;
fRef = freqVals(1) * (Lref(1)./Lref).^2;
plot(Lref, fRef, 'k--', 'LineWidth', 1, 'DisplayName', 'L^{-2} scaling');
hold off;
xlabel('Plate Length L (m)', 'FontSize', 14, 'FontName', 'Times New Roman');
ylabel('Frequency (Hz)', 'FontSize', 14, 'FontName', 'Times New Roman');
title('Frequency vs Plate Length', 'FontSize', 15, 'FontWeight', 'bold', 'FontName', 'Times New Roman');
legend('Location', 'best', 'FontSize', 11, 'FontName', 'Times New Roman');
set(gca, 'FontSize', 13, 'FontName', 'Times New Roman', 'Box', 'on'); grid off;
exportgraphics(figL1, fullfile(outDir, 'L1_length_scaling.png'), 'Resolution', 300);
exportgraphics(figL1, fullfile(outDir, 'L1_length_scaling.tif'), 'Resolution', 600);
close(figL1);

% Figure L2: 边界条件对比
figL2 = figure('Visible','off','Position',[50 50 800 400],'Color','w');
hold on;
for ib = 1:3
    if ~isempty(bc_w{ib})
        plot(bc_t{ib}, bc_w{ib}, 'Color', bcColors{ib}, 'LineWidth', 2, 'DisplayName', bcNames{ib});
    end
end
hold off;
xlabel('Time (s)', 'FontSize', 14, 'FontName', 'Times New Roman');
ylabel('Corner Displacement (mm)', 'FontSize', 14, 'FontName', 'Times New Roman');
title(sprintf('Boundary Condition Effect (qs: %.1f, %.3f, %.3f mm)', bc_qs(1), bc_qs(2), bc_qs(3)),...
    'FontSize', 14, 'FontWeight', 'bold', 'FontName', 'Times New Roman');
legend('Location', 'best', 'FontSize', 12, 'FontName', 'Times New Roman');
set(gca, 'FontSize', 13, 'FontName', 'Times New Roman', 'Box', 'on'); grid off;
exportgraphics(figL2, fullfile(outDir, 'L2_BC_comparison.png'), 'Resolution', 300);
exportgraphics(figL2, fullfile(outDir, 'L2_BC_comparison.tif'), 'Resolution', 600);
close(figL2);

% Figure L3: 材料对比
figL3 = figure('Visible','off','Position',[50 50 800 400],'Color','w');
matColors = {[0 0.45 0.74], [0.85 0.33 0.1], [0 0.62 0.45]};
hold on;
for im = 1:3
    if ~isempty(mat_w{im})
        plot(mat_t{im}, mat_w{im}, 'Color', matColors{im}, 'LineWidth', 2,...
            'DisplayName', sprintf('%s (qs=%.2f mm)', materials{im}.name, mat_qs(im)));
    end
end
hold off;
xlabel('Time (s)', 'FontSize', 14, 'FontName', 'Times New Roman');
ylabel('Corner Displacement (mm)', 'FontSize', 14, 'FontName', 'Times New Roman');
title('Material Effect on TIV Response', 'FontSize', 15, 'FontWeight', 'bold', 'FontName', 'Times New Roman');
legend('Location', 'best', 'FontSize', 11, 'FontName', 'Times New Roman');
set(gca, 'FontSize', 13, 'FontName', 'Times New Roman', 'Box', 'on'); grid off;
exportgraphics(figL3, fullfile(outDir, 'L3_material_comparison.png'), 'Resolution', 300);
exportgraphics(figL3, fullfile(outDir, 'L3_material_comparison.tif'), 'Resolution', 600);
close(figL3);

%% ═══════════════════════════════════════════════════════════════════
%% 对标报告 (markdown → 可转 docx)
%% ═══════════════════════════════════════════════════════════════════
fprintf('[Report] 生成对标报告...\n');
fid = fopen(fullfile(outDir, 'literature_comparison_report.md'), 'w', 'n', 'UTF-8');
fprintf(fid, '# 二维板 TIV — 文献对标分析报告\n\n');
fprintf(fid, '> 生成日期: %s\n\n', datestr(now));
fprintf(fid, '## 1. 基准案例 (paper_case_01)\n\n');
fprintf(fid, '| 参数 | 值 |\n');
fprintf(fid, '|------|----|\n');
fprintf(fid, '| 板尺寸 | %.1f × %.1f m, h=%.1f mm |\n', pA.geometry.Lx, pA.geometry.Ly, pA.geometry.h*1000);
fprintf(fid, '| 材料 | Al (E=%.0f GPa, k=%.0f W/m·K) |\n', pA.material.E/1e9, pA.material.k);
fprintf(fid, '| 边界条件 | %s |\n', pA.geometry.BC);
fprintf(fid, '| 热流 | I_max=%.0f W/m², step |\n', pA.thermal.I_max);
fprintf(fid, '| 稳态挠度 | **%.2f mm** |\n', RA.steady_deflection);
fprintf(fid, '| 动态振幅 | %.3f mm |\n', RA.dynamic_amplitude);
fprintf(fid, '| 最大总位移 | %.2f mm |\n', RA.total_displacement_max);
fprintf(fid, '| FFT 主频 | %.4f Hz |\n\n', RA.frequency);

fprintf(fid, '## 2. 板长缩放 — 与 Hamza-Cherif [40] 对标\n\n');
fprintf(fid, 'Hamza-Cherif & Houmat (2012) 对 40m 长铝蜂窝太阳板计算得到总位移 −0.46 m (460 mm)。\n\n');
fprintf(fid, '本代码在 3.7m 板上得到 %.1f mm, 按 L² 缩放至 40m 应得 %.0f mm。\n\n', ...
    RA.steady_deflection, RA.steady_deflection*(40/3.7)^2);
fprintf(fid, '| L (m) | qs (mm) | 缩放至 40m (mm) | Hamza-Cherif (mm) | 偏差 |\n');
fprintf(fid, '|-------|----------|-----------------|-------------------|------|\n');
for iL = 1:length(Lvals)
    scaled = qsVals(iL)*(40/Lvals(iL))^2;
    dev = abs(scaled - 460)/460*100;
    fprintf(fid, '| %.0f | %.1f | %.0f | 460 | %.1f%% |\n', Lvals(iL), qsVals(iL), scaled, dev);
end
fprintf(fid, '\n**注意**: Hamza-Cherif 使用的是蜂窝夹层板 + p-FEM, 本代码使用梁网格法 + 实心板。方法不同, 仅比较数量级趋势。\n\n');

fprintf(fid, '## 3. 边界条件影响\n\n');
fprintf(fid, '| BC | qs (mm) | 相对悬臂 |\n');
fprintf(fid, '|----|----------|----------|\n');
for ib = 1:3
    fprintf(fid, '| %s | %.3f | %.1f%% |\n', bcNames{ib}, bc_qs(ib), bc_qs(ib)/max(bc_qs(1),1e-6)*100);
end
fprintf(fid, '\n');

fprintf(fid, '## 4. 材料影响\n\n');
fprintf(fid, '| 材料 | qs (mm) | Tmax (K) | 相对 Al |\n');
fprintf(fid, '|------|----------|----------|----------|\n');
fprintf(fid, '| Al | %.3f | %.1f | 100%% |\n', mat_qs(1), RA.T_max);
fprintf(fid, '| 不锈钢-like | %.3f | — | %.0f%% |\n', mat_qs(2), mat_qs(2)/max(mat_qs(1),1e-6)*100);
fprintf(fid, '| CFRP-like | %.3f | — | %.0f%% |\n', mat_qs(3), mat_qs(3)/max(mat_qs(1),1e-6)*100);
fprintf(fid, '\n## 5. 模型假设与限制\n\n');
fprintf(fid, '1. 梁网格法 (grillage) 近似板弯曲, 刚度偏刚 ~2-3×\n');
fprintf(fid, '2. 无面内热传导 → 温度场均匀\n');
fprintf(fid, '3. 单向热-结构耦合 (温度→位移)\n');
fprintf(fid, '4. 薄金属板 (h<5mm) 的板厚温差本征较小\n');
fprintf(fid, '5. 与文献对标仅比较数量级趋势, 非精确复现\n');
fclose(fid);

%% ── 汇总 ─────────────────────────────────────────────────────────────
fprintf('\n╔══════════════════════════════════════════════════════════╗\n');
fprintf('║  ✓ 文献对标分析完成                                      ║\n');
fprintf('║  输出: results/对比分析结果/                              ║\n');
fprintf('║    L1_length_scaling.png/tif                              ║\n');
fprintf('║    L2_BC_comparison.png/tif                               ║\n');
fprintf('║    L3_material_comparison.png/tif                          ║\n');
fprintf('║    literature_comparison_report.md                         ║\n');
fprintf('╚══════════════════════════════════════════════════════════╝\n');
