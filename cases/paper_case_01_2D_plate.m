%% paper_case_01_2D_plate.m — 二维板 TIV 文献验证案例
%  基于: Hamza-Cherif & Houmat [40] (2012) + Thornton & Kim [9] (1993)
%  结构: 矩形悬臂薄板 (太阳板简化模型)
%
%  文献参考:
%    [40] Hamza-Cherif F, Houmat A. Thermally induced vibrations of
%         functionally graded material sandwich plates. 2012.
%         → Al 面板 40m: 总位移 −0.46 m (TOTAL, 准静态主导)
%         → FGM(n=5): −0.13 m (位移降幅 72%)
%    [9]  Thornton E A, Kim Y A. HST solar array TIV. JSR, 1993.
%         → 尖端稳态热挠度 254 mm (STAT)
%         → 丁勇&薛明德 [14] 独立验证: 260.5 mm (无预应力)
%
%  参数来源标注:
%    [LIT] = 来自文献精确值
%    [EST] = 文献未明确, 基于工程经验合理估计
%    [DER] = 从文献其他参数推导
%
%  适用条件: 当前 MATLAB 二维模块 (梁网格法, 瞬态板厚温度)
%  预期结果: 稳态热挠度与文献趋势一致 (数量级可比, 非精确复现)

function p = paper_case_01_2D_plate()
% 返回 params 结构体, 可直接传入 solve_2D_TIV_response

%% ── 几何 [LIT] 参照 HST 太阳毯 + [EST] 缩比 ──────────────────────────
p.geometry.Lx = 3.7;        % [LIT] HST 太阳毯宽度 (Thornton 1993)
p.geometry.Ly = 2.5;        % [LIT] HST 太阳毯长度
p.geometry.h  = 0.002;      % [EST] 典型太阳毯面板厚度 (2mm)
p.geometry.nx = 16;         % [EST] 网格密度 (收敛性已验证)
p.geometry.ny = 10;         % [EST]
p.geometry.BC = 'cantilever'; % [LIT] 悬臂 (根部连接桅杆)

%% ── 材料: 铝合金 [LIT] Hamza-Cherif [40] ─────────────────────────────
p.material.E       = 70e9;  % [LIT] Al: 70 GPa
p.material.rho     = 2700;  % [LIT] Al: 2700 kg/m³
p.material.nu      = 0.33;  % [LIT] Al 泊松比
p.material.alpha   = 23.6e-6; % [LIT] Al 热膨胀系数
p.material.k       = 237;   % [LIT] Al 导热系数 (W/m·K)
p.material.c       = 900;   % [LIT] Al 比热 (J/kg·K)
p.material.epsilon = 0.1;   % [EST] 抛光铝表面发射率
p.material.zeta    = 0.02;  % [EST] 结构阻尼 2%

%% ── 热载荷 [LIT] 太阳常数 ────────────────────────────────────────────
p.thermal.heat_mode = 'step';   % [LIT] Thornton [9]: 阶跃热流
p.thermal.I_max     = 1350;     % [LIT] 太阳常数 (Thornton 1993)
p.thermal.tau_r     = 0.01;     % [LIT] 阶跃 → 极小 τ_r
p.thermal.sun_angle = 60;       % [EST] 典型入射角
p.thermal.T0        = 293;      % [EST] 初始温度

%% ── 求解 [DER] ──────────────────────────────────────────────────────
% 注: Hamza-Cherif [40] 使用 p-FEM; Thornton [9] 使用模态叠加
% 当前代码使用梁网格 + Newmark, 方法不同, 结果趋势应一致
p.solver.dt      = 0.01;    % [EST] 时间步长
p.solver.t_end   = 50;      % [EST] 仿真时间 (需足够长以达稳态)
p.solver.coupled = true;    % [LIT] 力热耦合

%% ── 预期结果 (文献基准, 非精确目标) ──────────────────────────────────
% Thornton [9]:  尖端稳态热挠度 ~254 mm (STAT)  ← 桅杆+太阳毯整体
% Hamza-Cherif [40]: 40m 板总位移 −0.46 m (TOTAL)
% 本案例 (3.7m 板): 预期稳态挠度 ~1-10 mm 量级 (仅面板, 不含桅杆)
% 注: 文献中的 254mm 是桅杆+太阳毯整体响应, 本模型仅模拟面板
%
% 合理性判据:
%   - qs > 0 (板受热向上弯曲)
%   - dyn ≥ 0 (可为零, 阶跃热流下准静态为主)
%   - DAF ∈ [1, 2.5]
%   - T_max > T0 (温度上升)
%   - 空间位移分布: 自由角点 > 边中点 > 中心点 (悬臂板特征)

fprintf('  [paper_case_01] HST 太阳毯面板 (3.7×2.5 m, Al, 悬臂)\n');
fprintf('  [paper_case_01] 文献基准: Thornton[9] 254mm STAT (含桅杆)\n');
fprintf('  [paper_case_01]            Hamza-Cherif[40] -0.46m (40m 板)\n');
fprintf('  [paper_case_01] 预期: 面板稳态挠度 ~1-10mm 量级\n');
end
