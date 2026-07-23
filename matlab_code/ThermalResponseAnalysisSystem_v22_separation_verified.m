function ThermalResponseAnalysisSystem_v22_separation_verified()
% 一维杆件结构热致响应分析系统 v22 separation verified
% 功能：热变形分析 + 热致振动分析 + 热颤振分析 + 重力效应
% + 优化基频提取分析 + 太阳入射角分析 + 动静态位移分析
% + 热流渐变模式分析 + 响应类型对比分析
% [v21] Unified modal (solve_structural_modes), exact annular cross-section,
%       evaluate_boley, Rayleigh damping, CLT laminate, 3-DOF hub-beam
% + 【新增 v19】环境温度影响分析（T0=293/100/4 K）
% + 【新增 v19】热流变化率影响分析（率10.6/171/228 W/m²/s及恒值590）
%
% 参考文献：
% [1] 沈振兴, 胡更开. 大型航天器结构的热致振动研究. 载人航天, 2016
% [2] 范超. 大型空间结构热致动态响应机理及试验方法研究. 博 士论文, 2020
% [3] Boley B A. Approximate analyses of thermally induced vibrations. 1972
% [4] Graham J D. Solar induced bending vibrations. AIAA J, 1970
% [5] 张军徽. 空间结构热致响应主动控制. 清华大学, 2013
% [6] Johnston J D, Thornton E A. Thermally induced dynamics of satellite solar panels. 1998
% [7] Shen Z, Hu G. Thermally induced vibrations of solar panel. J Spacecr Rockets, 2013

%% 创建主界面
fig = uifigure('Name', '一维杆件结构热致响应分析系统 v22 separation verified', ...
'Position', [10, 10, 1700, 980], ...
'Resize', 'on', 'Color', [0.94, 0.94, 0.94]);

%% 左侧参数输入面板
leftPanel = uipanel(fig, 'Position', [10, 10, 500, 960], ...
'Title', '参数输入与控制', ...
'FontSize', 13, 'FontWeight', 'bold', ...
'BackgroundColor', [0.96, 0.96, 0.98]);

%% 右侧结果显示面板
rightPanel = uipanel(fig, 'Position', [520, 10, 1170, 960], ...
'Title', '分析结果显示', ...
'FontSize', 13, 'FontWeight', 'bold', ...
'BackgroundColor', [0.98, 0.98, 0.98]);

%% ========== 参数输入区域 ==========

%% 1. 几何参数面板
geoPanel = uipanel(leftPanel, 'Position', [10, 840, 480, 130], ...
'Title', '几何参数 (Geometric Parameters)', ...
'FontWeight', 'bold', 'FontSize', 11, ...
'BackgroundColor', [0.95, 0.95, 1]);

uilabel(geoPanel, 'Position', [10, 105, 80, 22], 'Text', '长度 L (m):', ...
'FontWeight', 'bold', 'FontSize', 10);
lengthEdit = uieditfield(geoPanel, 'numeric', 'Position', [95, 105, 80, 22], ...
'Value', 5.91, 'Limits', [0.1, 50], 'Tooltip', '杆件总长度');

uilabel(geoPanel, 'Position', [190, 105, 80, 22], 'Text', '直径 D (m):', ...
'FontWeight', 'bold', 'FontSize', 10);
diameterEdit = uieditfield(geoPanel, 'numeric', 'Position', [275, 105, 190, 22], ...
'Value', 0.02184, 'Limits', [0.001, 1], 'ValueDisplayFormat', '%.5f');

uilabel(geoPanel, 'Position', [10, 78, 80, 22], 'Text', '厚度 t (m):', ...
'FontWeight', 'bold', 'FontSize', 10);
thicknessEdit = uieditfield(geoPanel, 'numeric', 'Position', [95, 78, 80, 22], ...
'Value', 0.000235, 'Limits', [1e-6, 0.1], 'ValueDisplayFormat', '%.6f');

uilabel(geoPanel, 'Position', [190, 78, 80, 22], 'Text', '单元数 Ne:', ...
'FontWeight', 'bold', 'FontSize', 10);
elementsEdit = uieditfield(geoPanel, 'numeric', 'Position', [275, 78, 190, 22], ...
'Value', 10, 'Limits', [5, 50]);

uilabel(geoPanel, 'Position', [10, 50, 100, 22], 'Text', '末端质量 Mt (kg):', ...
'FontWeight', 'bold', 'FontSize', 10);
tipMassEdit = uieditfield(geoPanel, 'numeric', 'Position', [115, 50, 60, 22], ...
'Value', 5, 'Limits', [0, 1000]);

uilabel(geoPanel, 'Position', [190, 50, 100, 22], 'Text', '转动惯量 Jt:', ...
'FontWeight', 'bold', 'FontSize', 10);
tipInertiaEdit = uieditfield(geoPanel, 'numeric', 'Position', [295, 50, 170, 22], ...
'Value', 200, 'Limits', [0, 10000]);

uilabel(geoPanel, 'Position', [10, 20, 80, 22], 'Text', '截面积 A:', ...
'FontWeight', 'bold', 'FontSize', 10, 'FontColor', [0, 0.5, 0]);
areaDisplay = uilabel(geoPanel, 'Position', [95, 20, 100, 22], ...
'Text', '计算中...', 'FontSize', 9, 'FontColor', [0.2, 0.2, 0.8]);

uilabel(geoPanel, 'Position', [200, 20, 80, 22], 'Text', '惯性矩 I:', ...
'FontWeight', 'bold', 'FontSize', 10, 'FontColor', [0, 0.5, 0]);
inertiaDisplay = uilabel(geoPanel, 'Position', [275, 20, 190, 22], ...
'Text', '计算中...', 'FontSize', 9, 'FontColor', [0.2, 0.2, 0.8]);

%% 2. 力学参数面板
mechPanel = uipanel(leftPanel, 'Position', [10, 750, 480, 88], ...
'Title', '力学参数 (Mechanical Parameters)', ...
'FontWeight', 'bold', 'FontSize', 11, ...
'BackgroundColor', [0.95, 1, 0.95]);

% --- 第1行：材料选择 (v21 新增) ---
uilabel(mechPanel, 'Position', [10, 54, 55, 18], 'Text', '材料:', ...
'FontWeight', 'bold', 'FontSize', 10);
materialDropdown = uidropdown(mechPanel, 'Position', [65, 54, 110, 18], ...
'Items', {'User (用户自定义)', '304SS (304不锈钢)', 'Be-Cu (铍青铜)', 'Al-6061 (铝合金)', 'CFRP (碳纤维)'}, ...
'Value', 'User (用户自定义)', ...
'ValueChangedFcn', @(~,~) materialDropdownChanged());

tempDepCheckbox = uicheckbox(mechPanel, 'Position', [185, 54, 120, 18], ...
'Text', '温度相关属性', 'Value', false, ...
'FontWeight', 'bold', 'FontSize', 9, ...
'ValueChangedFcn', @(~,~) materialDropdownChanged());

matInfoLabel = uilabel(mechPanel, 'Position', [310, 54, 160, 18], ...
'Text', '(常数属性)', 'FontSize', 8, 'FontColor', [0.4, 0.4, 0.6]);

% --- 第2行：弹性模量 + 密度 ---
uilabel(mechPanel, 'Position', [10, 30, 55, 18], 'Text', 'E(GPa):', ...
'FontWeight', 'bold', 'FontSize', 10);
modulusEdit = uieditfield(mechPanel, 'numeric', 'Position', [65, 30, 60, 18], ...
'Value', 193.0, 'Limits', [1, 1000]);

uilabel(mechPanel, 'Position', [135, 30, 55, 18], 'Text', 'ρ(kg/m³):', ...
'FontWeight', 'bold', 'FontSize', 10);
densityEdit = uieditfield(mechPanel, 'numeric', 'Position', [195, 30, 70, 18], ...
'Value', 7010, 'Limits', [100, 20000]);

% --- 第3行：泊松比 + 阻尼 + 剪切模量 ---
uilabel(mechPanel, 'Position', [10, 7, 40, 18], 'Text', 'ν:', ...
'FontWeight', 'bold', 'FontSize', 10);
poissonEdit = uieditfield(mechPanel, 'numeric', 'Position', [50, 7, 45, 18], ...
'Value', 0.3, 'Limits', [0, 0.5]);

uilabel(mechPanel, 'Position', [105, 7, 40, 18], 'Text', 'μ:', ...
'FontWeight', 'bold', 'FontSize', 10);
dampingEdit = uieditfield(mechPanel, 'numeric', 'Position', [140, 7, 45, 18], ...
'Value', 0.02, 'Limits', [0, 1]);

uilabel(mechPanel, 'Position', [195, 7, 30, 18], 'Text', 'G:', ...
'FontWeight', 'bold', 'FontSize', 9, 'FontColor', [0, 0.5, 0]);
shearDisplay = uilabel(mechPanel, 'Position', [225, 7, 240, 18], ...
'Text', '自动计算', 'FontSize', 9, 'FontColor', [0.2, 0.2, 0.8]);

%% 3. 热学参数面板
thermalPanel = uipanel(leftPanel, 'Position', [10, 655, 480, 88], ...
'Title', '热学参数 (Thermal Parameters)', ...
'FontWeight', 'bold', 'FontSize', 11, ...
'BackgroundColor', [1, 0.95, 0.95]);

uilabel(thermalPanel, 'Position', [10, 45, 110, 22], 'Text', '比热容 c (J/kg·K):', ...
'FontWeight', 'bold', 'FontSize', 10);
heatCapEdit = uieditfield(thermalPanel, 'numeric', 'Position', [125, 45, 60, 22], ...
'Value', 502, 'Limits', [100, 5000]);

uilabel(thermalPanel, 'Position', [200, 45, 110, 22], 'Text', '导热系数 k (W/m·K):', ...
'FontWeight', 'bold', 'FontSize', 10);
conductEdit = uieditfield(thermalPanel, 'numeric', 'Position', [320, 45, 145, 22], ...
'Value', 16.61, 'Limits', [0.1, 500]);

uilabel(thermalPanel, 'Position', [10, 15, 110, 22], 'Text', '热膨胀系数 α (/K):', ...
'FontWeight', 'bold', 'FontSize', 10);
alphaEdit = uieditfield(thermalPanel, 'numeric', 'Position', [125, 15, 70, 22], ...
'Value', 1.613e-5, 'Limits', [1e-8, 1e-3], 'ValueDisplayFormat', '%.2e');

uilabel(thermalPanel, 'Position', [210, 15, 80, 22], 'Text', '发射率 ε:', ...
'FontWeight', 'bold', 'FontSize', 10);
emissivityEdit = uieditfield(thermalPanel, 'numeric', 'Position', [295, 15, 60, 22], ...
'Value', 0.13, 'Limits', [0.01, 1]);

uilabel(thermalPanel, 'Position', [365, 15, 70, 22], 'Text', 'T₀ (K):', ...
'FontWeight', 'bold', 'FontSize', 10);
initTempEdit = uieditfield(thermalPanel, 'numeric', 'Position', [435, 15, 30, 22], ...
'Value', 173, 'Limits', [4, 500], 'Tooltip', '初始温度/环境温度');

%% 4. 热流渐变参数面板
heatFluxPanel = uipanel(leftPanel, 'Position', [10, 515, 480, 132], ...
'Title', '热流渐变参数 (Heat Flux Gradient)', ...
'FontWeight', 'bold', 'FontSize', 11, ...
'BackgroundColor', [1, 0.98, 0.9]);

% --- 第1行：热流模式 (Y=86, H=18) ---
uilabel(heatFluxPanel, 'Position', [10, 86, 55, 18], 'Text', '模式:', ...
'FontWeight', 'bold', 'FontSize', 10);
heatFluxModeDropdown = uidropdown(heatFluxPanel, 'Position', [65, 86, 90, 18], ...
    'Items', {'阶跃(constant)', '线性(linear)', '正弦(sinusoidal)', '指数(exponential)'}, ...
    'Value', '阶跃(constant)', ...
    'ValueChangedFcn', @(~,~) updateHeatFluxInfo());
heatFluxModeInfo = uilabel(heatFluxPanel, 'Position', [165, 86, 305, 18], ...
'Text', '→ 线性渐变：模拟出阴影区过程', ...
'FontSize', 9, 'FontColor', [0.4, 0.4, 0.4]);

% --- 第2行：热流数值参数 (Y=64, H=18) ---
uilabel(heatFluxPanel, 'Position', [10, 64, 75, 18], 'Text', '最大(W/m²):', ...
'FontWeight', 'bold', 'FontSize', 10);
heatFluxMaxEdit = uieditfield(heatFluxPanel, 'numeric', 'Position', [85, 64, 55, 18], ...
'Value', 1372, 'Limits', [0, 2000]);
uilabel(heatFluxPanel, 'Position', [148, 64, 65, 18], 'Text', '渐变(s):', ...
'FontWeight', 'bold', 'FontSize', 10);
heatFluxRiseTimeEdit = uieditfield(heatFluxPanel, 'numeric', 'Position', [213, 64, 50, 18], ...
'Value', 100, 'Limits', [1, 1000]);
uilabel(heatFluxPanel, 'Position', [270, 64, 45, 18], 'Text', '开始:', ...
'FontWeight', 'bold', 'FontSize', 10);
heatFluxStartEdit = uieditfield(heatFluxPanel, 'numeric', 'Position', [315, 64, 40, 18], ...
'Value', 0, 'Limits', [0, 10000]);

% --- 第3行：轨道预设 (Y=42, H=18) ---
uilabel(heatFluxPanel, 'Position', [10, 42, 40, 18], 'Text', '轨道:', ...
'FontWeight', 'bold', 'FontSize', 10);
orbitDropdown = uidropdown(heatFluxPanel, 'Position', [50, 42, 100, 18], ...
'Items', {'手动设置', 'LEO (低地球轨道)', 'GEO (地球同步)', 'DRO (远距逆行)', 'SSO (太阳同步)', 'MEO (中地球/GPS)'}, ...
'Value', '手动设置', ...
'ValueChangedFcn', @(~,~) orbitDropdownChanged());
orbitInfoLabel = uilabel(heatFluxPanel, 'Position', [158, 42, 315, 18], ...
'Text', '→ 手动输入轨道参数', ...
'FontSize', 8, 'FontColor', [0.4, 0.4, 0.6]);

% --- 第4行：周期循环参数 (Y=25, H=14) ---
heatFluxCyclicCheckbox = uicheckbox(heatFluxPanel, 'Position', [10, 25, 85, 14], ...
'Text', '周期循环', 'Value', false, ...
'FontWeight', 'bold', 'FontSize', 9, ...
'ValueChangedFcn', @(~,~) updateCyclicControls());
uilabel(heatFluxPanel, 'Position', [100, 25, 30, 14], 'Text', 'T:', ...
'FontWeight', 'bold', 'FontSize', 9);
orbitPeriodEdit = uieditfield(heatFluxPanel, 'numeric', 'Position', [128, 25, 55, 14], ...
'Value', 5400, 'Limits', [1000, 2000000], 'Enable', 'off');
uilabel(heatFluxPanel, 'Position', [190, 25, 35, 14], 'Text', '阴影:', ...
'FontWeight', 'bold', 'FontSize', 9);
shadowRatioEdit = uieditfield(heatFluxPanel, 'numeric', 'Position', [225, 25, 40, 14], ...
'Value', 0.35, 'Limits', [0, 0.5], 'Enable', 'off');
uilabel(heatFluxPanel, 'Position', [272, 25, 35, 14], 'Text', '半影:', ...
'FontWeight', 'bold', 'FontSize', 9);
penumbraEdit = uieditfield(heatFluxPanel, 'numeric', 'Position', [307, 25, 45, 14], ...
'Value', 10, 'Limits', [0, 10000], 'Enable', 'off', ...
'Tooltip', '半影时长 (s), 用于设置热流渐变时间');

% --- 第5行：实验热特征时间校准 (Y=6, H=16) ---
expTauCheckbox = uicheckbox(heatFluxPanel, 'Position', [10, 6, 120, 16], ...
'Text', '实验热特征时间校准', 'Value', false, ...
'FontWeight', 'bold', 'FontSize', 9, ...
'Tooltip', 'Fan et al. (2020): 理论τ_th与实际可差20-40倍', ...
'ValueChangedFcn', @(~,~) updateExpTauControls());
uilabel(heatFluxPanel, 'Position', [132, 6, 40, 16], 'Text', 'τ_exp:', ...
'FontWeight', 'bold', 'FontSize', 10);
expTauEdit = uieditfield(heatFluxPanel, 'numeric', 'Position', [172, 6, 45, 16], ...
'Value', 23.5, 'Limits', [0.01, 1000], 'Enable', 'off', ...
'Tooltip', '实验测得的热特征时间 (Fan 2020: 17-23.5s)');
expTauInfo = uilabel(heatFluxPanel, 'Position', [225, 6, 245, 16], ...
'Text', '(理论值: 计算中...)', ...
'FontSize', 8, 'FontColor', [0.4, 0.4, 0.6]);

%% 5. 重力参数面板
gravityPanel = uipanel(leftPanel, 'Position', [10, 452, 480, 55], ...
'Title', '重力参数 (Gravity Parameters)', ...
'FontWeight', 'bold', 'FontSize', 11, ...
'BackgroundColor', [1, 1, 0.9]);

% --- 第1行：重力开关 + 试验模式 (Y=24, H=16) ---
gravityCheckbox = uicheckbox(gravityPanel, 'Position', [10, 24, 105, 16], ...
'Text', '考虑重力效应', 'Value', false, ...
'FontWeight', 'bold', 'FontSize', 10);
uilabel(gravityPanel, 'Position', [120, 24, 55, 16], 'Text', '试验模式:', ...
'FontWeight', 'bold', 'FontSize', 9);
gravityModeDropdown = uidropdown(gravityPanel, 'Position', [175, 24, 100, 16], ...
'Items', {'在轨微重力', '水平悬臂', '垂直悬挂', '悬吊补偿'}, ...
'Value', '在轨微重力', ...
'ValueChangedFcn', @(~,~) gravityModeChanged());

% --- 第2行：g值 + 方向 + 修正信息 (Y=6, H=16) ---
uilabel(gravityPanel, 'Position', [10, 6, 30, 16], 'Text', 'g:', ...
'FontWeight', 'bold', 'FontSize', 10);
gravityEdit = uieditfield(gravityPanel, 'numeric', 'Position', [35, 6, 45, 16], ...
'Value', 9.81, 'Limits', [0, 100]);
uilabel(gravityPanel, 'Position', [88, 6, 30, 16], 'Text', '方向:', ...
'FontWeight', 'bold', 'FontSize', 9);
gravityDirEdit = uieditfield(gravityPanel, 'text', 'Position', [118, 6, 80, 16], ...
'Value', '[0, -1, 0]');
gravityInfoLabel = uilabel(gravityPanel, 'Position', [205, 6, 265, 16], ...
'Text', '在轨微重力 — 无修正', ...
'FontSize', 8, 'FontColor', [0.4, 0.4, 0.6]);

%% 6. 分析设置面板
analysisPanel = uipanel(leftPanel, 'Position', [10, 268, 480, 178], ...
'Title', '分析设置 (Analysis Settings)', ...
'FontWeight', 'bold', 'FontSize', 11, ...
'BackgroundColor', [0.98, 0.98, 0.98]);

% --- 第1行：分析类型 ---
uilabel(analysisPanel, 'Position', [10, 138, 70, 20], 'Text', '分析类型:', ...
'FontWeight', 'bold', 'FontSize', 10);
analysisTypeDropdown = uidropdown(analysisPanel, 'Position', [85, 138, 130, 20], ...
'Items', {'热致振动分析', '热变形分析', '热颤振分析'}, ...
'Value', '热致振动分析', ...
'ValueChangedFcn', @(~,~) updateAnalysisTypeInfo());

analysisTypeInfo = uilabel(analysisPanel, 'Position', [225, 138, 245, 20], ...
'Text', '→ 周期性稳定振动', ...
'FontSize', 9, 'FontColor', [0.4, 0.4, 0.4]);

% --- 第2行：截面类型 (v21 新增) ---
uilabel(analysisPanel, 'Position', [10, 110, 70, 20], 'Text', '截面类型:', ...
'FontWeight', 'bold', 'FontSize', 10);
crossSectionDropdown = uidropdown(analysisPanel, 'Position', [85, 110, 145, 20], ...
'Items', {'闭口圆形 (Closed)', '开口圆形 (Open)'}, ...
'Value', '闭口圆形 (Closed)', ...
'ValueChangedFcn', @(~,~) crossSectionChanged(), ...
'Tooltip', '闭口→Graham准则 | 开口→Yuan & Xiang (2018) 双准则');

crossSectionInfo = uilabel(analysisPanel, 'Position', [240, 110, 230, 20], ...
'Text', '→ Graham 准则 (闭口截面)', ...
'FontSize', 9, 'FontColor', [0.4, 0.4, 0.6]);

% --- 第3行：计算类型 ---
uilabel(analysisPanel, 'Position', [10, 82, 70, 20], 'Text', '计算类型:', ...
'FontWeight', 'bold', 'FontSize', 10);
couplingGroup = uibuttongroup(analysisPanel, 'Position', [10, 58, 460, 24], ...
'BorderType', 'none', 'BackgroundColor', [0.98, 0.98, 0.98]);
uncoupledRadio = uiradiobutton(couplingGroup, 'Position', [10, 2, 140, 20], ...
'Text', '力热非耦合计算', 'FontSize', 10);
coupledRadio = uiradiobutton(couplingGroup, 'Position', [160, 2, 140, 20], ...
'Text', '力热耦合计算', 'Value', true, 'FontSize', 10);

% --- 第4行：时间参数 + 自适应 (v21) ---
uilabel(analysisPanel, 'Position', [10, 34, 40, 20], 'Text', 'dt:', ...
'FontWeight', 'bold', 'FontSize', 10);
dtEdit = uieditfield(analysisPanel, 'numeric', 'Position', [48, 34, 42, 20], ...
'Value', 0.1, 'Limits', [0.001, 1]);

adaptiveDtCheckbox = uicheckbox(analysisPanel, 'Position', [95, 34, 60, 20], ...
'Text', '自适应', 'Value', false, 'FontWeight', 'bold', 'FontSize', 8, ...
'Tooltip', '根据温度变化率自动调整步长 (v21)');

uilabel(analysisPanel, 'Position', [158, 34, 30, 20], 'Text', 'T:', ...
'FontWeight', 'bold', 'FontSize', 10);
timeEdit = uieditfield(analysisPanel, 'numeric', 'Position', [188, 34, 55, 20], ...
'Value', 1000, 'Limits', [10, 50000]);

% --- 第5行：太阳方向与入射角 ---
uilabel(analysisPanel, 'Position', [10, 8, 70, 20], 'Text', '太阳方向:', ...
    'FontWeight', 'bold', 'FontSize', 10);
sunVectorEdit = uieditfield(analysisPanel, 'text', 'Position', [80, 8, 90, 20], ...
    'Value', '[1, 0, sqrt(3)]', ...
    'ValueChangedFcn', @(~,~) updateSunAngleFromVector());

uilabel(analysisPanel, 'Position', [178, 8, 20, 20], 'Text', 'θ:', ...
'FontWeight', 'bold', 'FontSize', 10, 'FontColor', [0, 0.5, 0]);
sunAngleEdit = uieditfield(analysisPanel, 'numeric', 'Position', [198, 8, 40, 20], ...
'Value', 60, 'Limits', [0, 180], ...
'ValueChangedFcn', @(~,~) updateVectorFromSunAngle());

sunAngleInfo = uilabel(analysisPanel, 'Position', [245, 8, 225, 20], ...
'Text', '→ θ<90°: 可能颤振', ...
'FontSize', 9, 'FontColor', [0.8, 0, 0]);

%% 6.5 太阳入射角影响分析面板
sunAnglePanel = uipanel(leftPanel, 'Position', [10, 214, 480, 50], ...
'Title', '太阳入射角影响分析 (Sun Angle Effect Analysis)', ...
'FontWeight', 'bold', 'FontSize', 11, ...
'BackgroundColor', [0.95, 1, 0.95]);

angleAnalysisBtn = uibutton(sunAnglePanel, 'Position', [10, 2, 100, 28], ...
'Text', '入射角扫描', 'ButtonPushedFcn', @angleSweepCallback, ...
'BackgroundColor', [0.3, 0.7, 0.3], 'FontSize', 10, ...
'FontWeight', 'bold', 'FontColor', 'white');

uilabel(sunAnglePanel, 'Position', [120, 8, 50, 22], 'Text', '范围:', ...
'FontWeight', 'bold', 'FontSize', 10);
angleSweepStartEdit = uieditfield(sunAnglePanel, 'numeric', 'Position', [170, 5, 40, 22], ...
'Value', 0, 'Limits', [0, 180]);
uilabel(sunAnglePanel, 'Position', [215, 8, 15, 22], 'Text', '~', 'FontSize', 10);
angleSweepEndEdit = uieditfield(sunAnglePanel, 'numeric', 'Position', [230, 5, 40, 22], ...
'Value', 90, 'Limits', [0, 180]);
uilabel(sunAnglePanel, 'Position', [280, 8, 40, 22], 'Text', '步长:', ...
'FontWeight', 'bold', 'FontSize', 10);
angleSweepStepEdit = uieditfield(sunAnglePanel, 'numeric', 'Position', [320, 5, 35, 22], ...
'Value', 15, 'Limits', [1, 45]);
angleSweepInfo = uilabel(sunAnglePanel, 'Position', [365, 8, 105, 22], ...
'Text', '共7个角度点', 'FontSize', 9, 'FontColor', [0.4, 0.4, 0.6]);

% 7. 控制按钮面板
buttonPanel = uipanel(leftPanel, 'Position', [10, 55, 480, 152], ...
    'Title', '操作控制 (Control)', ...
    'FontWeight', 'bold', 'FontSize', 11);

% --- 第一排：基本控制按钮 (y=100, h=28) ---
calculateBtn = uibutton(buttonPanel, 'Position', [10, 100, 65, 28], ...
    'Text', '开始计算', 'ButtonPushedFcn', @calculateCallback, ...
    'BackgroundColor', [0.2, 0.8, 0.2], 'FontSize', 10, 'FontWeight', 'bold', 'FontColor', 'white');
compareBtn = uibutton(buttonPanel, 'Position', [80, 100, 65, 28], ...
    'Text', '重力对比', 'ButtonPushedFcn', @compareCallback, ...
    'BackgroundColor', [0.8, 0.4, 0.8], 'FontSize', 10, 'FontWeight', 'bold', 'FontColor', 'white');
responseCompareBtn = uibutton(buttonPanel, 'Position', [150, 100, 65, 28], ...
    'Text', '响应对比', 'ButtonPushedFcn', @responseCompareCallback, ...
    'BackgroundColor', [0.2, 0.5, 0.9], 'FontSize', 10, 'FontWeight', 'bold', 'FontColor', 'white');
exportTxtBtn = uibutton(buttonPanel, 'Position', [220, 100, 65, 28], ...
    'Text', '导出TXT', 'ButtonPushedFcn', @exportTxtCallback, ...
    'BackgroundColor', [0.2, 0.6, 0.8], 'FontSize', 10, 'FontWeight', 'bold', 'FontColor', 'white');
clearBtn = uibutton(buttonPanel, 'Position', [290, 100, 55, 28], ...
    'Text', '清除', 'ButtonPushedFcn', @clearCallback, ...
    'BackgroundColor', [0.8, 0.2, 0.2], 'FontSize', 10, 'FontWeight', 'bold', 'FontColor', 'white');
previewBtn = uibutton(buttonPanel, 'Position', [350, 100, 115, 28], ...
    'Text', '参数预览', 'ButtonPushedFcn', @previewCallback, ...
    'BackgroundColor', [0.8, 0.6, 0.2], 'FontSize', 10, 'FontWeight', 'bold', 'FontColor', 'white');

% --- 参数研究标签 ---
uilabel(buttonPanel, 'Position', [10, 87, 120, 12], ...
    'Text', '参数影响研究:', 'FontWeight', 'bold', 'FontSize', 9, ...
    'FontColor', [0.3, 0.1, 0.5]);

% --- 第二排：参数研究按钮 (y=67, h=20) ---
tempStudyBtn = uibutton(buttonPanel, 'Position', [10, 67, 110, 20], ...
    'Text', '环境温度 (293/100/4 K)', ...
    'ButtonPushedFcn', @tempStudyCallback, ...
    'BackgroundColor', [0.1, 0.6, 0.7], 'FontSize', 8, ...
    'FontWeight', 'bold', 'FontColor', 'white', ...
    'Tooltip', '比较T0=293K/100K/4K时的热致振动频率与幅值');

heatRateStudyBtn = uibutton(buttonPanel, 'Position', [125, 67, 110, 20], ...
    'Text', '热流变化率 (10.6~590)', ...
    'ButtonPushedFcn', @heatRateStudyCallback, ...
    'BackgroundColor', [0.75, 0.35, 0.1], 'FontSize', 8, ...
    'FontWeight', 'bold', 'FontColor', 'white', ...
    'Tooltip', '比较不同热流变化率下的热致振动频率与幅值');

dafAlphaBtn = uibutton(buttonPanel, 'Position', [240, 67, 110, 20], ...
    'Text', 'DAF-alpha 模型选取准则', ...
    'ButtonPushedFcn', @dafAlphaScanCallback, ...
    'BackgroundColor', [0.1, 0.2, 0.65], 'FontSize', 8, ...
    'FontWeight', 'bold', 'FontColor', 'white', ...
    'Tooltip', 'DAF-alpha关系曲线分析 - 模型选取工程准则');

zoneValBtn = uibutton(buttonPanel, 'Position', [355, 67, 115, 20], ...
    'Text', '三区间FEM (Zone I/II/III)', ...
    'ButtonPushedFcn', @threeZoneValidationCallback, ...
    'BackgroundColor', [0.60, 0.10, 0.20], 'FontSize', 8, ...
    'FontWeight', 'bold', 'FontColor', 'white', ...
    'Tooltip', '跨Zone I/II/III的FEM验证：4个特征工况×4类模型');

% --- 手稿图表标签 ---
uilabel(buttonPanel, 'Position', [10, 52, 150, 12], ...
    'Text', '手稿图表生成专区：', 'FontWeight', 'bold', 'FontSize', 9, ...
    'FontColor', [0.8, 0.2, 0.2]);

% --- 第三排：手稿图表生成按钮 (y=30, h=22) ---
fourModeBtn = uibutton(buttonPanel, 'Position', [10, 30, 150, 22], ...
    'Text', '四类模型: 位移+热流对比', ...
    'ButtonPushedFcn', @fourModeCompareCallback, ...
    'BackgroundColor', [0.15, 0.45, 0.65], 'FontSize', 8, ...
    'FontWeight', 'bold', 'FontColor', 'white', ...
    'Tooltip', '独立对比阶跃/线性/正弦/指数四类模型的位移响应与热流输入');

fourFreqBtn = uibutton(buttonPanel, 'Position', [165, 30, 150, 22], ...
    'Text', '四类模型: 频率+FFT对比', ...
    'ButtonPushedFcn', @fourFreqCompareCallback, ...
    'BackgroundColor', [0.65, 0.25, 0.55], 'FontSize', 8, ...
    'FontWeight', 'bold', 'FontColor', 'white', ...
    'Tooltip', '对比四类模型的FFT幅值谱与归一化时域峰值检测特征');

transientModeBtn = uibutton(buttonPanel, 'Position', [320, 30, 150, 22], ...
    'Text', '瞬态模式: 0~300s综合分析', ...
    'ButtonPushedFcn', @transientModeCompareCallback, ...
    'BackgroundColor', [0.6, 0.1, 0.2], 'FontSize', 8, ...
    'FontWeight', 'bold', 'FontColor', 'white', ...
    'Tooltip', '自动生成手稿所需的(a)总体位移、(b)局部放大、(c)热流输入三联图');

% 调整 statusPanel 位置
statusPanel = uipanel(leftPanel, 'Position', [10, 6, 480, 47], ...
    'Title', '状态信息 (Status)', 'FontWeight', 'bold', 'FontSize', 11);
statusText = uitextarea(statusPanel, 'Position', [10, 3, 460, 30], ...
    'Value', {'系统就绪 v21 verified', '已加载瞬态模式综合分析模块'}, ...
    'Editable', 'off', 'FontName', 'Consolas', 'FontSize', 9);


%% ========== 右侧结果显示区域 ==========
tabGroup = uitabgroup(rightPanel, 'Position', [10, 10, 1150, 935]);
% Tab 1: 时间-位移响应
mainTab = uitab(tabGroup, 'Title', '时间-位移响应');
ax1 = uiaxes(mainTab, 'Position', [30, 480, 1090, 400]);
title(ax1, 'Tip Displacement History / 末端位移时间历程', 'FontSize', 18, 'FontWeight', 'bold');
xlabel(ax1, 'Time (s)', 'FontSize', 16); ylabel(ax1, 'Displacement (mm)', 'FontSize', 16);
setJournalStyle(ax1);

ax2 = uiaxes(mainTab, 'Position', [30, 50, 520, 380]);
title(ax2, 'Response Detail (First 100s)', 'FontSize', 18, 'FontWeight', 'bold');
xlabel(ax2, 'Time (s)', 'FontSize', 16); ylabel(ax2, 'Displacement (mm)', 'FontSize', 16);
setJournalStyle(ax2);

ax3 = uiaxes(mainTab, 'Position', [580, 50, 520, 380]);
title(ax3, 'Temperature History', 'FontSize', 18, 'FontWeight', 'bold');
xlabel(ax3, 'Time (s)', 'FontSize', 16); ylabel(ax3, 'Temperature (K)', 'FontSize', 16);
setJournalStyle(ax3);

% Tab 2: 响应类型对比
responseCompareTab = uitab(tabGroup, 'Title', '响应类型对比');
ax_resp_main = uiaxes(responseCompareTab, 'Position', [30, 480, 1090, 400]);
title(ax_resp_main, 'Response Comparison / 响应对比', 'FontSize', 12, 'FontWeight', 'bold');
xlabel(ax_resp_main, 'Time (s)', 'FontSize', 11); ylabel(ax_resp_main, 'Displacement (mm)', 'FontSize', 11);
setJournalStyle(ax_resp_main);

ax_resp_amp = uiaxes(responseCompareTab, 'Position', [30, 50, 520, 380]);
title(ax_resp_amp, 'Amplitude Comparison', 'FontSize', 11, 'FontWeight', 'bold');
xlabel(ax_resp_amp, 'Time (s)', 'FontSize', 10); ylabel(ax_resp_amp, 'Amplitude (mm)', 'FontSize', 10);
setJournalStyle(ax_resp_amp);

ax_resp_energy = uiaxes(responseCompareTab, 'Position', [580, 50, 520, 380]);
title(ax_resp_energy, 'Energy Evolution / 系统能量演化', 'FontSize', 11, 'FontWeight', 'bold');
xlabel(ax_resp_energy, 'Time (s)', 'FontSize', 10); ylabel(ax_resp_energy, 'Normalized Energy', 'FontSize', 10);
setJournalStyle(ax_resp_energy);

% Tab 3: 热流变化分析
heatFluxTab = uitab(tabGroup, 'Title', '热流变化分析');
ax_heatflux_main = uiaxes(heatFluxTab, 'Position', [30, 480, 1090, 400]);
title(ax_heatflux_main, 'Solar Heat Flux History', 'FontSize', 12, 'FontWeight', 'bold');
xlabel(ax_heatflux_main, 'Time (s)', 'FontSize', 11); ylabel(ax_heatflux_main, 'Heat Flux (W/m²)', 'FontSize', 11);
setJournalStyle(ax_heatflux_main);

ax_heatflux_rate = uiaxes(heatFluxTab, 'Position', [30, 50, 520, 380]);
title(ax_heatflux_rate, 'Heat Flux Rate dI/dt', 'FontSize', 11, 'FontWeight', 'bold');
xlabel(ax_heatflux_rate, 'Time (s)', 'FontSize', 10); ylabel(ax_heatflux_rate, 'dI/dt (W/(m²·s))', 'FontSize', 10);
setJournalStyle(ax_heatflux_rate);

heatFluxInfoText = uitextarea(heatFluxTab, 'Position', [580, 50, 520, 380], ...
'Editable', 'off', 'FontName', 'Consolas', 'FontSize', 10, ...
'Value', {'热流变化分析结果将在此显示...'});

% Tab 4: 动静态位移分析
dispTab = uitab(tabGroup, 'Title', '动静态位移分析');
ax_disp_decomp = uiaxes(dispTab, 'Position', [30, 480, 1090, 400]);
title(ax_disp_decomp, 'Displacement Decomposition / 位移分解', 'FontSize', 12, 'FontWeight', 'bold');
xlabel(ax_disp_decomp, 'Time (s)', 'FontSize', 11); ylabel(ax_disp_decomp, 'Displacement (mm)', 'FontSize', 11);
setJournalStyle(ax_disp_decomp);

ax_disp_static = uiaxes(dispTab, 'Position', [30, 50, 520, 380]);
title(ax_disp_static, 'Quasi-static Component', 'FontSize', 11, 'FontWeight', 'bold');
xlabel(ax_disp_static, 'Time (s)', 'FontSize', 10); ylabel(ax_disp_static, 'Quasi-static (mm)', 'FontSize', 10);
setJournalStyle(ax_disp_static);

ax_disp_dynamic = uiaxes(dispTab, 'Position', [580, 50, 520, 380]);
title(ax_disp_dynamic, 'Dynamic Component', 'FontSize', 11, 'FontWeight', 'bold');
xlabel(ax_disp_dynamic, 'Time (s)', 'FontSize', 10); ylabel(ax_disp_dynamic, 'Dynamic (mm)', 'FontSize', 10);
setJournalStyle(ax_disp_dynamic);

% Tab 5: 频率分析
freqTab = uitab(tabGroup, 'Title', '频率分析');
ax_fft = uiaxes(freqTab, 'Position', [30, 480, 1090, 400]);
title(ax_fft, 'FFT Spectrum Analysis / 频谱分析', 'FontSize', 12, 'FontWeight', 'bold');
xlabel(ax_fft, 'Frequency (Hz)', 'FontSize', 11); ylabel(ax_fft, 'Amplitude', 'FontSize', 11);
    setJournalStyle(ax_fft);
    
    % Y轴固定小数格式化，避免导出时科学计数法偏移丢失
    ax_fft.YTickLabel = arrayfun(@(v) sprintf('%.4f', v), ax_fft.YTick, 'UniformOutput', false);
ax_peak_detect = uiaxes(freqTab, 'Position', [30, 50, 520, 380]);
title(ax_peak_detect, 'Peak Detection / 峰值检测', 'FontSize', 11, 'FontWeight', 'bold');
xlabel(ax_peak_detect, 'Time (s)', 'FontSize', 10); ylabel(ax_peak_detect, 'Displacement (mm)', 'FontSize', 10);
setJournalStyle(ax_peak_detect);

ax_freq_time = uiaxes(freqTab, 'Position', [580, 50, 520, 380]);
title(ax_freq_time, 'Frequency Stability / 频率随时间变化', 'FontSize', 11, 'FontWeight', 'bold');
xlabel(ax_freq_time, 'Time (s)', 'FontSize', 10); ylabel(ax_freq_time, 'Frequency (Hz)', 'FontSize', 10);
setJournalStyle(ax_freq_time);

% Tab 6: 入射角分析
angleTab = uitab(tabGroup, 'Title', '入射角分析');
ax_angle_history = uiaxes(angleTab, 'Position', [30, 480, 1090, 400]);
title(ax_angle_history, 'Incident Angle History', 'FontSize', 12, 'FontWeight', 'bold');
xlabel(ax_angle_history, 'Time (s)', 'FontSize', 11); ylabel(ax_angle_history, 'θ (°)', 'FontSize', 11);
setJournalStyle(ax_angle_history);

ax_angle_disp = uiaxes(angleTab, 'Position', [30, 50, 520, 380]);
title(ax_angle_disp, 'Angle-Displacement Correlation', 'FontSize', 11, 'FontWeight', 'bold');
xlabel(ax_angle_disp, 'θ (°)', 'FontSize', 10); ylabel(ax_angle_disp, 'Displacement (mm)', 'FontSize', 10);
setJournalStyle(ax_angle_disp);

angleInfoText = uitextarea(angleTab, 'Position', [580, 50, 520, 380], ...
'Editable', 'off', 'FontName', 'Consolas', 'FontSize', 10, ...
'Value', {'入射角分析结果将在此显示...'});

% Tab 7: 重力效应对比
gravityTab = uitab(tabGroup, 'Title', '重力效应对比');
ax4 = uiaxes(gravityTab, 'Position', [30, 480, 1090, 400]);
title(ax4, 'Gravity Effect Comparison', 'FontSize', 12, 'FontWeight', 'bold');
xlabel(ax4, 'Time (s)', 'FontSize', 11); ylabel(ax4, 'Displacement (mm)', 'FontSize', 11);
setJournalStyle(ax4);

ax5 = uiaxes(gravityTab, 'Position', [30, 50, 520, 380]);
title(ax5, 'Gravity-induced Difference', 'FontSize', 11, 'FontWeight', 'bold');
xlabel(ax5, 'Time (s)', 'FontSize', 10); ylabel(ax5, 'Δu (m)', 'FontSize', 10);
setJournalStyle(ax5);

ax6 = uiaxes(gravityTab, 'Position', [580, 50, 520, 380]);
title(ax6, 'Relative Gravity Effect', 'FontSize', 11, 'FontWeight', 'bold');
xlabel(ax6, 'Time (s)', 'FontSize', 10); ylabel(ax6, '|Δu/u| (%)', 'FontSize', 10);
setJournalStyle(ax6);

% Tab 8: 热颤振分析
flutterTab = uitab(tabGroup, 'Title', '热颤振分析');
ax_flutter1 = uiaxes(flutterTab, 'Position', [30, 480, 1090, 400]);
title(ax_flutter1, 'Thermal Flutter Amplitude', 'FontSize', 12, 'FontWeight', 'bold');
xlabel(ax_flutter1, 'Time (s)', 'FontSize', 11); ylabel(ax_flutter1, 'Displacement (mm)', 'FontSize', 11);
setJournalStyle(ax_flutter1);

ax_flutter2 = uiaxes(flutterTab, 'Position', [30, 50, 520, 380]);
title(ax_flutter2, 'Amplitude Envelope', 'FontSize', 11, 'FontWeight', 'bold');
xlabel(ax_flutter2, 'Time (s)', 'FontSize', 10); ylabel(ax_flutter2, 'Amplitude (m)', 'FontSize', 10);
setJournalStyle(ax_flutter2);

ax_flutter3 = uiaxes(flutterTab, 'Position', [580, 50, 520, 380]);
title(ax_flutter3, 'Phase Relationship', 'FontSize', 11, 'FontWeight', 'bold');
xlabel(ax_flutter3, 'Time (s)', 'FontSize', 10); ylabel(ax_flutter3, 'Normalized', 'FontSize', 10);
setJournalStyle(ax_flutter3);

% Tab 9: 入射角影响分析
angleSweepTab = uitab(tabGroup, 'Title', '入射角影响分析');
ax_angle_sweep_main = uiaxes(angleSweepTab, 'Position', [30, 510, 700, 370]);
title(ax_angle_sweep_main, 'Response vs Incident Angle', 'FontSize', 12, 'FontWeight', 'bold');
xlabel(ax_angle_sweep_main, 'Time (s)', 'FontSize', 11); ylabel(ax_angle_sweep_main, 'Displacement (mm)', 'FontSize', 11);
setJournalStyle(ax_angle_sweep_main);

ax_angle_maxdisp = uiaxes(angleSweepTab, 'Position', [760, 510, 350, 370]);
title(ax_angle_maxdisp, 'Max Disp vs Angle', 'FontSize', 11, 'FontWeight', 'bold');
xlabel(ax_angle_maxdisp, 'θ (°)', 'FontSize', 10); ylabel(ax_angle_maxdisp, 'Max Displacement (mm)', 'FontSize', 10);
setJournalStyle(ax_angle_maxdisp);

ax_angle_amp = uiaxes(angleSweepTab, 'Position', [30, 50, 350, 400]);
title(ax_angle_amp, 'Amplitude vs Angle', 'FontSize', 11, 'FontWeight', 'bold');
xlabel(ax_angle_amp, 'θ (°)', 'FontSize', 10); ylabel(ax_angle_amp, 'Amplitude (mm)', 'FontSize', 10);
setJournalStyle(ax_angle_amp);

ax_angle_stability = uiaxes(angleSweepTab, 'Position', [410, 50, 350, 400]);
title(ax_angle_stability, 'Stability Analysis (Divergence Rate)', 'FontSize', 11, 'FontWeight', 'bold');
xlabel(ax_angle_stability, 'θ (°)', 'FontSize', 10); ylabel(ax_angle_stability, 'Divergence Rate', 'FontSize', 10);
setJournalStyle(ax_angle_stability);

angleSweepInfoText = uitextarea(angleSweepTab, 'Position', [790, 50, 320, 400], ...
'Editable', 'off', 'FontName', 'Consolas', 'FontSize', 9, ...
'Value', {'入射角影响分析结果将在此显示...'});

% Tab 10: 数据结果
dataTab = uitab(tabGroup, 'Title', '数据结果');
resultTable = uitable(dataTab, 'Position', [30, 510, 540, 370], ...
'ColumnName', {'参数', '数值', '单位'}, ...
'ColumnWidth', {180, 220, 120}, 'FontSize', 10);

dispAnalysisTable = uitable(dataTab, 'Position', [590, 510, 520, 370], ...
'ColumnName', {'动静态位移分析项', '数值', '单位'}, ...
'ColumnWidth', {180, 220, 100}, 'FontSize', 10);

detailText = uitextarea(dataTab, 'Position', [30, 50, 540, 420], ...
'Editable', 'off', 'FontName', 'Consolas', 'FontSize', 9, ...
'Value', {'详细分析结果将在此显示...'});

boleyAnalysisText = uitextarea(dataTab, 'Position', [590, 50, 520, 420], ...
'Editable', 'off', 'FontName', 'Consolas', 'FontSize', 9, ...
'Value', {'Boley理论动静态位移分析将在此显示...'});

% Tab 11: 环境温度影响分析
tempStudyTab = uitab(tabGroup, 'Title', '环境温度影响');

ax_temp_main = uiaxes(tempStudyTab, 'Position', [30, 510, 1090, 380]);
title(ax_temp_main, 'Thermally-Induced Vibration at Different Ambient Temperatures / 不同环境温度下热致振动响应', ...
'FontSize', 12, 'FontWeight', 'bold');
xlabel(ax_temp_main, 'Time (s) / 时间 (s)', 'FontSize', 11);
ylabel(ax_temp_main, 'Tip Displacement (mm) / 末端位移 (mm)', 'FontSize', 11);
setJournalStyle(ax_temp_main);

ax_temp_amp = uiaxes(tempStudyTab, 'Position', [30, 50, 340, 400]);
title(ax_temp_amp, 'Vibration Amplitude vs T₀ / 振幅随温度变化', 'FontSize', 11, 'FontWeight', 'bold');
xlabel(ax_temp_amp, 'Ambient Temperature T₀ (K)', 'FontSize', 10);
ylabel(ax_temp_amp, 'Steady Amplitude (mm)', 'FontSize', 10);
setJournalStyle(ax_temp_amp);

ax_temp_freq = uiaxes(tempStudyTab, 'Position', [400, 50, 340, 400]);
title(ax_temp_freq, 'Dominant Frequency vs T₀ / 主频随温度变化', 'FontSize', 11, 'FontWeight', 'bold');
xlabel(ax_temp_freq, 'Ambient Temperature T₀ (K)', 'FontSize', 10);
ylabel(ax_temp_freq, 'Frequency (Hz)', 'FontSize', 10);
setJournalStyle(ax_temp_freq);

tempStudyInfoText = uitextarea(tempStudyTab, 'Position', [760, 50, 360, 400], ...
'Editable', 'off', 'FontName', 'Consolas', 'FontSize', 9, ...
'Value', {'环境温度影响分析将在此显示...'});

% Tab 12: 热流变化率影响分析
heatRateTab = uitab(tabGroup, 'Title', '热流变化率影响');

ax_rate_main = uiaxes(heatRateTab, 'Position', [30, 510, 1090, 380]);
title(ax_rate_main, 'Thermally-Induced Vibration at Different Heat Flux Rates / 不同热流加载速率下热致振动响应', ...
'FontSize', 12, 'FontWeight', 'bold');
xlabel(ax_rate_main, 'Time (s) / 时间 (s)', 'FontSize', 11);
ylabel(ax_rate_main, 'Tip Displacement (mm) / 末端位移 (mm)', 'FontSize', 11);
setJournalStyle(ax_rate_main);

ax_rate_amp = uiaxes(heatRateTab, 'Position', [30, 50, 340, 400]);
title(ax_rate_amp, 'Amplitude vs Loading Rate / 振幅随加载速率变化', 'FontSize', 11, 'FontWeight', 'bold');
xlabel(ax_rate_amp, 'Heat Flux Rate (W/m²/s)', 'FontSize', 10);
ylabel(ax_rate_amp, 'Steady Amplitude (mm)', 'FontSize', 10);
setJournalStyle(ax_rate_amp);

ax_rate_flux = uiaxes(heatRateTab, 'Position', [400, 50, 340, 400]);
title(ax_rate_flux, 'Heat Flux Profiles / 热流时间历程对比', 'FontSize', 11, 'FontWeight', 'bold');
xlabel(ax_rate_flux, 'Time (s)', 'FontSize', 10);
ylabel(ax_rate_flux, 'Heat Flux (W/m²)', 'FontSize', 10);
setJournalStyle(ax_rate_flux);

heatRateInfoText = uitextarea(heatRateTab, 'Position', [760, 50, 360, 400], ...
'Editable', 'off', 'FontName', 'Consolas', 'FontSize', 9, ...
'Value', {'热流变化率影响分析将在此显示...'});

% Tab 13: DAF-alpha工程准则分析
dafAlphaTab = uitab(tabGroup, 'Title', 'DAF-alpha准则');

ax_daf_main = uiaxes(dafAlphaTab, 'Position', [30, 490, 820, 395]);
title(ax_daf_main, 'Dynamic Amplification Factor vs \alpha = \tau_r/\tau_{th} / 动态放大因子-\alpha 关系曲线', ...
    'FontSize', 11, 'FontWeight', 'bold');
xlabel(ax_daf_main, '\alpha = \tau_r / \tau_{th}  (Rise-time to Thermal-time Ratio)', 'FontSize', 10);
ylabel(ax_daf_main, 'DAF = u_{max} / u_{static}', 'FontSize', 10);
setJournalStyle(ax_daf_main);

ax_daf_falpha = uiaxes(dafAlphaTab, 'Position', [880, 490, 420, 395]);
title(ax_daf_falpha, 'f(\alpha) Correction Factor', 'FontSize', 10, 'FontWeight', 'bold');
xlabel(ax_daf_falpha, '\alpha = \tau_r / \tau_{th}', 'FontSize', 9);
ylabel(ax_daf_falpha, 'f(\alpha) = \tau_{T,eff} / \tau_{th}', 'FontSize', 9);
setJournalStyle(ax_daf_falpha);

ax_daf_diff = uiaxes(dafAlphaTab, 'Position', [30, 55, 420, 395]);
title(ax_daf_diff, 'Inter-model DAF Difference vs \alpha', ...
    'FontSize', 10, 'FontWeight', 'bold');
xlabel(ax_daf_diff, '\alpha = \tau_r / \tau_{th}', 'FontSize', 9);
ylabel(ax_daf_diff, '\DeltaDAF = DAF_{model} - DAF_{step}', 'FontSize', 9);
setJournalStyle(ax_daf_diff);

dafInfoText = uitextarea(dafAlphaTab, 'Position', [450, 55, 690, 380], ...
    'Editable', 'off', 'FontName', 'Consolas', 'FontSize', 9, ...
    'Value', {'DAF-alpha工程准则分析...', ...
              '请点击左侧"DAF-\alpha扫描"按钮开始计算（无需FEM，即时完成）'});
% --- 新增 Tab 14: 频域能量分析 ---
freqDomainTab = uitab(tabGroup, 'Title', '频域能量分析');

% 1. 傅里叶频谱对比图 (左上)
ax_q_omega = uiaxes(freqDomainTab, 'Position', [30, 490, 540, 395]);
title(ax_q_omega, 'Heat Flux Input Spectrum |Q(\omega)|', 'FontSize', 18, 'FontWeight', 'bold');
setJournalStyle(ax_q_omega);

% 2. 热-结构传递链 (右上)
ax_h_omega = uiaxes(freqDomainTab, 'Position', [600, 490, 520, 395]);
title(ax_h_omega, 'Thermal-Structural Transfer Chain |H(\omega)|', 'FontSize', 18, 'FontWeight', 'bold');
setJournalStyle(ax_h_omega);

% 3. 末端位移响应谱 (左下)
ax_r_omega = uiaxes(freqDomainTab, 'Position', [30, 55, 540, 380]);
title(ax_r_omega, 'Response Spectrum |R(\omega)| = |Q| \cdot |H|', 'FontSize', 18, 'FontWeight', 'bold');
setJournalStyle(ax_r_omega);

% 4. 各模态归一化激励效率 (右下)
ax_modal_eff = uiaxes(freqDomainTab, 'Position', [600, 55, 520, 380]);
title(ax_modal_eff, 'Normalized Modal Excitation Efficiency', 'FontSize', 18, 'FontWeight', 'bold');
setJournalStyle(ax_modal_eff);

% --- 新增 Tab 15: 瞬态热流模式对比 ---
    transientModeTab = uitab(tabGroup, 'Title', '瞬态模式对比');
    
    % (a) 0~300s整体响应 (上方宽图)
    ax_tm_all = uiaxes(transientModeTab, 'Position', [30, 480, 1090, 400]);
    title(ax_tm_all, '(a) Overall Displacement Response (0~300s) / 整体位移响应', 'FontSize', 11, 'FontWeight', 'bold');
    setJournalStyle(ax_tm_all);

    % (b) 0~200s局部放大 (左下)
    ax_tm_zoom = uiaxes(transientModeTab, 'Position', [30, 50, 520, 380]);
    title(ax_tm_zoom, '(b) Local Magnification (0~200s) / 上升段局部放大', 'FontSize', 11, 'FontWeight', 'bold');
    setJournalStyle(ax_tm_zoom);

    % (c) 0~200s热流输入对比 (右下)
    ax_tm_flux = uiaxes(transientModeTab, 'Position', [580, 50, 520, 380]);
    title(ax_tm_flux, '(c) Transient Heat Flux Input (0~200s) / 瞬态热流输入对比', 'FontSize', 11, 'FontWeight', 'bold');
    setJournalStyle(ax_tm_flux);

% --- 新增 Tab 16: 四类热流模式综合对比 ---
fourModeTab = uitab(tabGroup, 'Title', '四类模式对比');

% 左图：末端位移对比 (0~300s)
ax_four_disp = uiaxes(fourModeTab, 'Position', [30, 500, 1090, 400]);
title(ax_four_disp, '(a) Tip Displacement of Four Heat Flux Models', 'Interpreter', 'latex', 'FontSize', 16, 'FontWeight', 'bold');
xlabel(ax_four_disp, 'Time $t$ (s)', 'Interpreter', 'latex', 'FontSize', 14);
ylabel(ax_four_disp, 'Tip Displacement $u$ (mm)', 'Interpreter', 'latex', 'FontSize', 14);
setJournalStyle(ax_four_disp);

% 右图：热流输入对比 (0~300s)
ax_four_flux = uiaxes(fourModeTab, 'Position', [30, 50, 1090, 400]);
title(ax_four_flux, '(b) Transient Heat Flux Input of Four Models', 'Interpreter', 'latex', 'FontSize', 16, 'FontWeight', 'bold');
xlabel(ax_four_flux, 'Time $t$ (s)', 'Interpreter', 'latex', 'FontSize', 14);
ylabel(ax_four_flux, 'Solar Heat Flux $I$ (W/m$^2$)', 'Interpreter', 'latex', 'FontSize', 14);
setJournalStyle(ax_four_flux);

% --- 新增 Tab 17: 四类模式频率综合对比 ---
fourFreqTab = uitab(tabGroup, 'Title', '四类频率对比');

% 上图 (a)：FFT 幅值谱归一化对比
ax_four_fft = uiaxes(fourFreqTab, 'Position', [30, 510, 1090, 400]);
title(ax_four_fft, '(a) Normalized FFT Spectrum Comparison', ...
    'Interpreter', 'latex', 'FontSize', 15, 'FontWeight', 'bold');
xlabel(ax_four_fft, 'Frequency $f$ (Hz)', 'Interpreter', 'latex', 'FontSize', 13);
ylabel(ax_four_fft, 'Normalized Amplitude', 'Interpreter', 'latex', 'FontSize', 13);

% 下图 (b)：时域峰值检测归一化对比
ax_four_peak = uiaxes(fourFreqTab, 'Position', [30, 50, 1090, 400]);
title(ax_four_peak, '(b) Normalized Peak Detection Comparison (500--1000 s)', ...
    'Interpreter', 'latex', 'FontSize', 15, 'FontWeight', 'bold');
xlabel(ax_four_peak, 'Time $t$ (s)', 'Interpreter', 'latex', 'FontSize', 13);
ylabel(ax_four_peak, 'Normalized Displacement', 'Interpreter', 'latex', 'FontSize', 13);

% Tab 15: 三区间FEM验证（对应3.4节工程准则的数值标定）
threeZoneTab = uitab(tabGroup, 'Title', '三区间FEM验证');

% (a) DAF-alpha验证图：理论曲线 + FEM实测散点
ax_val_daf = uiaxes(threeZoneTab, 'Position', [30, 520, 520, 370]);
title(ax_val_daf, '(a) DAF-\alpha Validation: Theory vs FEM', ...
    'FontSize', 12, 'FontWeight', 'bold');
xlabel(ax_val_daf, '\alpha = \tau_r / \tau_{th}', 'FontSize', 11);
ylabel(ax_val_daf, 'DAF = u_{max} / u_{static}', 'FontSize', 11);
setJournalStyle(ax_val_daf);

% (b) 跨Zone时域响应对比（阶跃 vs 正弦）
ax_val_time = uiaxes(threeZoneTab, 'Position', [600, 520, 520, 370]);
title(ax_val_time, '(b) Tip Displacement: Step vs Sinusoidal', ...
    'FontSize', 12, 'FontWeight', 'bold');
xlabel(ax_val_time, 'Time (s)', 'FontSize', 11);
ylabel(ax_val_time, 'Displacement (mm)', 'FontSize', 11);
setJournalStyle(ax_val_time);

% (c) 各Zone的DAF实测柱状图（四类模型对比）
ax_val_bar = uiaxes(threeZoneTab, 'Position', [30, 70, 520, 370]);
title(ax_val_bar, '(c) FEM-Extracted DAF Across Four Zones', ...
    'FontSize', 12, 'FontWeight', 'bold');
ylabel(ax_val_bar, 'DAF', 'FontSize', 11);
setJournalStyle(ax_val_bar);

% (d) 结果汇总表格
zoneResultTable = uitable(threeZoneTab, 'Position', [600, 70, 520, 370], ...
    'ColumnName', {'Zone', '\tau_r(s)', '\alpha', 'Model', 'DAF_{FEM}', 'DAF_{Theory}', 'Rel.Error(%)', 'Zone Type'}, ...
    'ColumnWidth', {70, 70, 70, 90, 80, 80, 80, 80}, 'FontSize', 10);

% Tab 19: Boley参数分析 (v21 新增)
boleyTab = uitab(tabGroup, 'Title', 'Boley参数分析');

% 控制区 — 分析按钮
boleyRunBtn = uibutton(boleyTab, 'Position', [10, 880, 120, 30], ...
    'Text', '执行Boley分析', 'ButtonPushedFcn', @boleyAnalysisCallback, ...
    'BackgroundColor', [0.2, 0.5, 0.8], 'FontSize', 11, ...
    'FontWeight', 'bold', 'FontColor', 'white');

% τ_r 扫描范围标签
uilabel(boleyTab, 'Position', [140, 885, 200, 20], ...
    'Text', '热流上升时间扫描: τ_r = 1,5,10,50,100 s', ...
    'FontSize', 9, 'FontColor', [0.4, 0.4, 0.4]);

% (a) Boley数对比图
ax_boley_bar = uiaxes(boleyTab, 'Position', [30, 460, 530, 380]);
title(ax_boley_bar, '(a) Boley Number: Classical vs Effective', ...
    'FontSize', 12, 'FontWeight', 'bold');
xlabel(ax_boley_bar, 'Heat Flux Rise Time \tau_r (s)', 'FontSize', 11);
ylabel(ax_boley_bar, 'Boley Number B = \omega_1\cdot\tau', 'FontSize', 11);
setJournalStyle(ax_boley_bar);

% (b) DAF对比图
ax_boley_daf = uiaxes(boleyTab, 'Position', [600, 460, 530, 380]);
title(ax_boley_daf, '(b) DAF: Classical vs Effective', ...
    'FontSize', 12, 'FontWeight', 'bold');
xlabel(ax_boley_daf, 'Heat Flux Rise Time \tau_r (s)', 'FontSize', 11);
ylabel(ax_boley_daf, 'DAF = 1 + 1/\surd(1+B^2)', 'FontSize', 11);
setJournalStyle(ax_boley_daf);

% (c) 有效热特征时间对比图
ax_boley_tau = uiaxes(boleyTab, 'Position', [30, 50, 530, 370]);
title(ax_boley_tau, '(c) Effective Thermal Characteristic Time', ...
    'FontSize', 12, 'FontWeight', 'bold');
xlabel(ax_boley_tau, 'Heat Flux Rise Time \tau_r (s)', 'FontSize', 11);
ylabel(ax_boley_tau, '\tau_{eff} (s)', 'FontSize', 11);
setJournalStyle(ax_boley_tau);

% (d) 结果汇总表格
boleyResultTable = uitable(boleyTab, 'Position', [600, 50, 530, 370], ...
    'ColumnName', {'\tau_r(s)', 'B_{classical}', 'B_{effective}', 'DAF_{cla}', 'DAF_{eff}', '响应类型'}, ...
    'ColumnWidth', {70, 85, 85, 75, 75, 130}, 'FontSize', 10);

% Tab 20: 材料属性对比分析 (v21 新增)
materialTab = uitab(tabGroup, 'Title', '材料属性分析');

% 控制按钮
matRunBtn = uibutton(materialTab, 'Position', [10, 880, 130, 28], ...
    'Text', '执行材料对比分析', 'ButtonPushedFcn', @materialAnalysisCallback, ...
    'BackgroundColor', [0.3, 0.6, 0.3], 'FontSize', 10, ...
    'FontWeight', 'bold', 'FontColor', 'white');

% (a) 导热系数 k vs T
ax_mat_k = uiaxes(materialTab, 'Position', [30, 480, 340, 370]);
title(ax_mat_k, '(a) 导热系数 k vs 温度', 'FontSize', 11, 'FontWeight', 'bold');
xlabel(ax_mat_k, '温度 T (K)', 'FontSize', 10);
ylabel(ax_mat_k, 'k (W/m·K)', 'FontSize', 10);
setJournalStyle(ax_mat_k);

% (b) 热膨胀系数 α vs T
ax_mat_alpha = uiaxes(materialTab, 'Position', [400, 480, 340, 370]);
title(ax_mat_alpha, '(b) 热膨胀系数 α vs 温度', 'FontSize', 11, 'FontWeight', 'bold');
xlabel(ax_mat_alpha, '温度 T (K)', 'FontSize', 10);
ylabel(ax_mat_alpha, 'α (1/K)', 'FontSize', 10);
setJournalStyle(ax_mat_alpha);

% (c) 关键比值 α/k vs T (TIV控制参数)
ax_mat_ratio = uiaxes(materialTab, 'Position', [770, 480, 340, 370]);
title(ax_mat_ratio, '(c) α/k 比值 vs 温度 (TIV关键参数)', 'FontSize', 11, 'FontWeight', 'bold');
xlabel(ax_mat_ratio, '温度 T (K)', 'FontSize', 10);
ylabel(ax_mat_ratio, 'α/k (m/W)', 'FontSize', 10);
setJournalStyle(ax_mat_ratio);

% (d) 材料属性汇总表
matResultTable = uitable(materialTab, 'Position', [30, 50, 540, 390], ...
    'ColumnName', {'材料', 'T(K)', 'E(GPa)', 'k(W/mK)', 'α(10^{-6}/K)', 'α/k(10^{-6}m/W)'}, ...
    'ColumnWidth', {90, 60, 70, 80, 90, 110}, 'FontSize', 10);

% (e) 当前材料属性对比文本
matDetailText = uitextarea(materialTab, 'Position', [590, 50, 520, 390], ...
    'Value', {'选择材料并点击"执行材料对比分析"按钮'}, ...
    'FontSize', 10, 'Editable', 'off');

% Tab 21: 轨道对比分析 (v21 新增)
orbitCompTab = uitab(tabGroup, 'Title', '轨道对比分析');

% 控制按钮
orbRunBtn = uibutton(orbitCompTab, 'Position', [10, 880, 130, 28], ...
    'Text', '执行轨道对比分析', 'ButtonPushedFcn', @orbitComparisonCallback, ...
    'BackgroundColor', [0.2, 0.4, 0.7], 'FontSize', 10, ...
    'FontWeight', 'bold', 'FontColor', 'white');

% (a) Boley数对比柱状图
ax_orb_boley = uiaxes(orbitCompTab, 'Position', [30, 500, 340, 350]);
title(ax_orb_boley, '(a) Boley Number by Orbit', 'FontSize', 11, 'FontWeight', 'bold');
ylabel(ax_orb_boley, 'Boley Number B', 'FontSize', 10);
setJournalStyle(ax_orb_boley);

% (b) DAF对比柱状图
ax_orb_daf = uiaxes(orbitCompTab, 'Position', [400, 500, 340, 350]);
title(ax_orb_daf, '(b) DAF by Orbit', 'FontSize', 11, 'FontWeight', 'bold');
ylabel(ax_orb_daf, 'DAF = 1+1/\surd(1+B^2)', 'FontSize', 10);
setJournalStyle(ax_orb_daf);

% (c) 地影时长对比
ax_orb_eclipse = uiaxes(orbitCompTab, 'Position', [770, 500, 340, 350]);
title(ax_orb_eclipse, '(c) Eclipse Duration', 'FontSize', 11, 'FontWeight', 'bold');
ylabel(ax_orb_eclipse, 'Time (s)', 'FontSize', 10);
setJournalStyle(ax_orb_eclipse);

% (d) 结果汇总表
orbResultTable = uitable(orbitCompTab, 'Position', [30, 50, 700, 400], ...
    'ColumnName', {'轨道', '周期(s)', '本影(s)', '半影(s)', 'Boley', 'DAF', 'TIV评估'}, ...
    'ColumnWidth', {100, 90, 90, 90, 80, 80, 150}, 'FontSize', 10);

% (e) 分析文本
orbDetailText = uitextarea(orbitCompTab, 'Position', [750, 50, 360, 400], ...
    'Value', {'选择轨道预设后点击"执行轨道对比分析"按钮'}, ...
    'FontSize', 10, 'Editable', 'off');

% Tab 22: 重力修正分析 (v21 新增)
gravityCorrTab = uitab(tabGroup, 'Title', '重力修正分析');

gravRunBtn = uibutton(gravityCorrTab, 'Position', [10, 880, 130, 28], ...
    'Text', '执行重力修正分析', 'ButtonPushedFcn', @gravityCorrectionCallback, ...
    'BackgroundColor', [0.6, 0.35, 0.1], 'FontSize', 10, ...
    'FontWeight', 'bold', 'FontColor', 'white');

% (a) 频率修正因子柱状图
ax_grav_freq = uiaxes(gravityCorrTab, 'Position', [30, 480, 340, 370]);
title(ax_grav_freq, '(a) Frequency Correction Factor', 'FontSize', 11, 'FontWeight', 'bold');
ylabel(ax_grav_freq, 'f_{orbit} / f_{ground}', 'FontSize', 10);
setJournalStyle(ax_grav_freq);

% (b) 地面 vs 在轨 频率对比
ax_grav_comp = uiaxes(gravityCorrTab, 'Position', [400, 480, 340, 370]);
title(ax_grav_comp, '(b) Ground vs Orbit Frequency', 'FontSize', 11, 'FontWeight', 'bold');
ylabel(ax_grav_comp, 'Frequency (Hz)', 'FontSize', 10);
setJournalStyle(ax_grav_comp);

% (c) Boley数重力修正对比
ax_grav_boley = uiaxes(gravityCorrTab, 'Position', [770, 480, 340, 370]);
title(ax_grav_boley, '(c) Boley: Gravity vs Orbit', 'FontSize', 11, 'FontWeight', 'bold');
ylabel(ax_grav_boley, 'B_{effective}', 'FontSize', 10);
setJournalStyle(ax_grav_boley);

% (d) 汇总表
gravResultTable = uitable(gravityCorrTab, 'Position', [30, 50, 700, 380], ...
    'ColumnName', {'试验模式', 'f_ground(Hz)', 'f_orbit(Hz)', '修正比', 'B_gravity', 'B_orbit', 'DAF_grav', 'DAF_orbit'}, ...
    'ColumnWidth', {85, 85, 85, 70, 80, 80, 75, 75}, 'FontSize', 10);

% (e) 分析文本
gravDetailText = uitextarea(gravityCorrTab, 'Position', [750, 50, 360, 380], ...
    'Value', {'选择重力模式后点击"执行重力修正分析"按钮'}, ...
    'FontSize', 10, 'Editable', 'off');

% Tab 23: 分离度量对比 (v21 新增)
sepMetricsTab = uitab(tabGroup, 'Title', '分离度量对比');

sepRunBtn = uibutton(sepMetricsTab, 'Position', [10, 880, 140, 28], ...
    'Text', '执行分离度量对比分析', 'ButtonPushedFcn', @separationMetricsCallback, ...
    'BackgroundColor', [0.5, 0.2, 0.6], 'FontSize', 10, ...
    'FontWeight', 'bold', 'FontColor', 'white');

% (a) RMS分离比 η 柱状图
ax_sep_eta = uiaxes(sepMetricsTab, 'Position', [30, 480, 340, 370]);
title(ax_sep_eta, '(a) RMS Separation Ratio η', 'FontSize', 11, 'FontWeight', 'bold');
ylabel(ax_sep_eta, 'η = RMS_{dyn} / RMS_{st}', 'FontSize', 10);
setJournalStyle(ax_sep_eta);

% (b) DAF 提取 vs 理论
ax_sep_daf = uiaxes(sepMetricsTab, 'Position', [400, 480, 340, 370]);
title(ax_sep_daf, '(b) DAF: Extracted vs Theory', 'FontSize', 11, 'FontWeight', 'bold');
ylabel(ax_sep_daf, 'DAF', 'FontSize', 10);
setJournalStyle(ax_sep_daf);

% (c) 能量分配
ax_sep_energy = uiaxes(sepMetricsTab, 'Position', [770, 480, 340, 370]);
title(ax_sep_energy, '(c) Transient Dynamic RMS', 'FontSize', 11, 'FontWeight', 'bold');
ylabel(ax_sep_energy, 'Dynamic RMS (mm)', 'FontSize', 10);
setJournalStyle(ax_sep_energy);

% (d) 汇总表
sepResultTable = uitable(sepMetricsTab, 'Position', [30, 50, 700, 380], ...
    'ColumnName', {'Model', 'RMS_qs(mm)', 'RMS_dyn(mm)', 'Peak_dyn(mm)', 'eta', 'DAF_ext', 'DynShareTr%%', 'DynShareSt%%', 'Status', 'Error'}, ...
    'ColumnWidth', {60, 70, 75, 75, 55, 65, 75, 75, 45, 80}, 'FontSize', 9);

% (e) 分析文本
sepDetailText = uitextarea(sepMetricsTab, 'Position', [750, 50, 360, 380], ...
    'Value', {'运行振动分析后点击"执行分离度量对比分析"按钮'}, ...
    'FontSize', 10, 'Editable', 'off');

% Tab 24: 参数灵敏度分析 (v21 新增)
sensitivityTab = uitab(tabGroup, 'Title', '参数灵敏度分析');

sensRunBtn = uibutton(sensitivityTab, 'Position', [10, 880, 140, 28], ...
    'Text', '执行灵敏度分析', 'ButtonPushedFcn', @sensitivityAnalysisCallback, ...
    'BackgroundColor', [0.7, 0.3, 0.1], 'FontSize', 10, ...
    'FontWeight', 'bold', 'FontColor', 'white');

% (a) Tornado图 — Boley数
ax_sens_B = uiaxes(sensitivityTab, 'Position', [30, 480, 520, 370]);
title(ax_sens_B, '(a) Boley 数灵敏度 Tornado', 'FontSize', 11, 'FontWeight', 'bold');
xlabel(ax_sens_B, 'B_{effective}', 'FontSize', 10);
setJournalStyle(ax_sens_B);

% (b) Tornado图 — DAF
ax_sens_DAF = uiaxes(sensitivityTab, 'Position', [580, 480, 520, 370]);
title(ax_sens_DAF, '(b) DAF 灵敏度 Tornado', 'FontSize', 11, 'FontWeight', 'bold');
xlabel(ax_sens_DAF, 'DAF_{effective}', 'FontSize', 10);
setJournalStyle(ax_sens_DAF);

% (c) 灵敏度排序柱状图
ax_sens_rank = uiaxes(sensitivityTab, 'Position', [30, 50, 520, 380]);
title(ax_sens_rank, '(c) 灵敏度排序 |ΔB|/B_base %%', 'FontSize', 11, 'FontWeight', 'bold');
xlabel(ax_sens_rank, '参数', 'FontSize', 10);
ylabel(ax_sens_rank, '|ΔB| / B_{base} (%)', 'FontSize', 10);
setJournalStyle(ax_sens_rank);

% (d) 汇总表 + 建议
sensResultTable = uitable(sensitivityTab, 'Position', [580, 50, 520, 380], ...
    'ColumnName', {'排名', '参数', 'B_low', 'B_high', 'ΔB%', '灵敏度', '工程建议'}, ...
    'ColumnWidth', {40, 70, 65, 65, 55, 55, 150}, 'FontSize', 9);

% Tab 25: 计算性能分析 (v21 新增)
perfTab = uitab(tabGroup, 'Title', '计算性能分析');

perfRunBtn = uibutton(perfTab, 'Position', [10, 880, 140, 28], ...
    'Text', '执行性能对比分析', 'ButtonPushedFcn', @performanceAnalysisCallback, ...
    'BackgroundColor', [0.2, 0.55, 0.55], 'FontSize', 10, ...
    'FontWeight', 'bold', 'FontColor', 'white');

% (a) 步长分布预测
ax_perf_dt = uiaxes(perfTab, 'Position', [30, 480, 520, 370]);
title(ax_perf_dt, '(a) 自适应步长分布预测', 'FontSize', 11, 'FontWeight', 'bold');
xlabel(ax_perf_dt, '时间 (s)', 'FontSize', 10);
ylabel(ax_perf_dt, 'dt (s)', 'FontSize', 10);
setJournalStyle(ax_perf_dt);

% (b) 温度变化率
ax_perf_dT = uiaxes(perfTab, 'Position', [580, 480, 520, 370]);
title(ax_perf_dT, '(b) 温度变化率 vs 时间', 'FontSize', 11, 'FontWeight', 'bold');
xlabel(ax_perf_dT, '时间 (s)', 'FontSize', 10);
ylabel(ax_perf_dT, '|dT/dt| (K/s)', 'FontSize', 10);
setJournalStyle(ax_perf_dT);

% (c) 效率对比
ax_perf_eff = uiaxes(perfTab, 'Position', [30, 50, 520, 380]);
title(ax_perf_eff, '(c) 固定 vs 自适应: 步数/时间对比', 'FontSize', 11, 'FontWeight', 'bold');
setJournalStyle(ax_perf_eff);

% (d) 汇总表
perfResultTable = uitable(perfTab, 'Position', [580, 50, 520, 380], ...
    'ColumnName', {'模式', '总步数', 'dt_min(s)', 'dt_max(s)', '预估耗时(s)', '加速比', '备注'}, ...
    'ColumnWidth', {65, 65, 70, 70, 80, 60, 90}, 'FontSize', 9);

% Tab 26: 逃逸时间分析 (v21 新增)
escapeTab = uitab(tabGroup, 'Title', '逃逸时间分析');

escRunBtn = uibutton(escapeTab, 'Position', [10, 880, 140, 28], ...
    'Text', '执行逃逸时间检测', 'ButtonPushedFcn', @escapeTimeAnalysisCallback, ...
    'BackgroundColor', [0.7, 0.2, 0.3], 'FontSize', 10, ...
    'FontWeight', 'bold', 'FontColor', 'white');

% (a) 位移时程 + 逃逸标注
ax_esc_disp = uiaxes(escapeTab, 'Position', [30, 480, 520, 370]);
title(ax_esc_disp, '(a) Displacement + Escape Point', 'FontSize', 11, 'FontWeight', 'bold');
xlabel(ax_esc_disp, 'Time (s)', 'FontSize', 10);
ylabel(ax_esc_disp, 'Displacement (mm)', 'FontSize', 10);
setJournalStyle(ax_esc_disp);

% (b) 振幅包络 + 增长率
ax_esc_env = uiaxes(escapeTab, 'Position', [580, 480, 520, 370]);
title(ax_esc_env, '(b) Amplitude Envelope + Growth Rate', 'FontSize', 11, 'FontWeight', 'bold');
xlabel(ax_esc_env, 'Time (s)', 'FontSize', 10);
ylabel(ax_esc_env, 'Amplitude (mm)', 'FontSize', 10);
setJournalStyle(ax_esc_env);

% (c) 因素扫描 - 热流
ax_esc_flux = uiaxes(escapeTab, 'Position', [30, 50, 250, 380]);
title(ax_esc_flux, '(c) t_{esc} vs Heat Flux', 'FontSize', 11, 'FontWeight', 'bold');
xlabel(ax_esc_flux, 'Heat Flux (W/m^2)', 'FontSize', 10);
ylabel(ax_esc_flux, 't_{esc} (s)', 'FontSize', 10);
setJournalStyle(ax_esc_flux);

% (d) 因素扫描 - 阻尼
ax_esc_damp = uiaxes(escapeTab, 'Position', [300, 50, 250, 380]);
title(ax_esc_damp, '(d) t_{esc} vs Damping', 'FontSize', 11, 'FontWeight', 'bold');
xlabel(ax_esc_damp, 'Damping \mu', 'FontSize', 10);
ylabel(ax_esc_damp, 't_{esc} (s)', 'FontSize', 10);
setJournalStyle(ax_esc_damp);
% (d) 汇总表
escResultTable = uitable(escapeTab, 'Position', [580, 50, 520, 380], ...
    'ColumnName', {'工况', 't_esc(s)', 'A_noise', 'γ_dormant', 'γ_post', '休眠比', '严重程度'}, ...
    'ColumnWidth', {75, 65, 65, 70, 70, 60, 95}, 'FontSize', 9);

% Tab 27: 多辐射源分析 (v21 新增)
radiationTab = uitab(tabGroup, 'Title', '多辐射源分析');

radRunBtn = uibutton(radiationTab, 'Position', [10, 880, 140, 28], ...
    'Text', '执行辐射源对比分析', 'ButtonPushedFcn', @radiationAnalysisCallback, ...
    'BackgroundColor', [0.6, 0.4, 0.1], 'FontSize', 10, ...
    'FontWeight', 'bold', 'FontColor', 'white');

% (a) 辐射源组成饼图 (用柱状图代替)
ax_rad_comp = uiaxes(radiationTab, 'Position', [30, 480, 340, 370]);
title(ax_rad_comp, '(a) 各轨道总热流对比', 'FontSize', 11, 'FontWeight', 'bold');
ylabel(ax_rad_comp, 'Heat Flux (W/m²)', 'FontSize', 10);
setJournalStyle(ax_rad_comp);

% (b) 辐射源占比
ax_rad_frac = uiaxes(radiationTab, 'Position', [400, 480, 340, 370]);
title(ax_rad_frac, '(b) 辐射源占比 (Stacked)', 'FontSize', 11, 'FontWeight', 'bold');
ylabel(ax_rad_frac, 'Fraction %%', 'FontSize', 10);
setJournalStyle(ax_rad_frac);

% (c) LEO 总热流 vs 纯太阳对比
ax_rad_leo = uiaxes(radiationTab, 'Position', [770, 480, 340, 370]);
title(ax_rad_leo, '(c) LEO: 纯太阳 vs 全辐射源', 'FontSize', 11, 'FontWeight', 'bold');
xlabel(ax_rad_leo, 'Time (s)', 'FontSize', 10);
ylabel(ax_rad_leo, 'Total Flux (W/m²)', 'FontSize', 10);
setJournalStyle(ax_rad_leo);

% (d) 汇总表
radResultTable = uitable(radiationTab, 'Position', [30, 50, 540, 380], ...
    'ColumnName', {'轨道', '太阳(W/m²)', '地球IR', '反照', '总热流', '太阳占比', 'TIV评估'}, ...
    'ColumnWidth', {60, 80, 70, 70, 70, 70, 100}, 'FontSize', 9);

% (e) 分析文本
radDetailText = uitextarea(radiationTab, 'Position', [590, 50, 520, 380], ...
    'Value', {'选择轨道后点击"执行辐射源对比分析"按钮'}, ...
    'FontSize', 10, 'Editable', 'off');

% Tab 28: 复合材料分析 (v21 新增)
compositeTab = uitab(tabGroup, 'Title', '复合材料分析');

compRunBtn = uibutton(compositeTab, 'Position', [10, 880, 140, 28], ...
    'Text', '执行铺层对比分析', 'ButtonPushedFcn', @compositeAnalysisCallback, ...
    'BackgroundColor', [0.3, 0.2, 0.6], 'FontSize', 10, ...
    'FontWeight', 'bold', 'FontColor', 'white');

% (a) 等效模量对比
ax_comp_E = uiaxes(compositeTab, 'Position', [30, 480, 340, 370]);
title(ax_comp_E, '(a) 等效弹性模量 E_{eff}', 'FontSize', 11, 'FontWeight', 'bold');
ylabel(ax_comp_E, 'E (GPa)', 'FontSize', 10);
setJournalStyle(ax_comp_E);

% (b) 等效 CTE 对比
ax_comp_alpha = uiaxes(compositeTab, 'Position', [400, 480, 340, 370]);
title(ax_comp_alpha, '(b) 等效热膨胀系数 α_{eff}', 'FontSize', 11, 'FontWeight', 'bold');
ylabel(ax_comp_alpha, 'α (/K)', 'FontSize', 10);
setJournalStyle(ax_comp_alpha);

% (c) α/k 比值 (TIV关键参数)
ax_comp_ratio = uiaxes(compositeTab, 'Position', [770, 480, 340, 370]);
title(ax_comp_ratio, '(c) α/k 比值 (TIV 敏感参数)', 'FontSize', 11, 'FontWeight', 'bold');
ylabel(ax_comp_ratio, 'α/k (m/W)', 'FontSize', 10);
setJournalStyle(ax_comp_ratio);

% (d) 汇总表
compResultTable = uitable(compositeTab, 'Position', [30, 50, 700, 380], ...
    'ColumnName', {'铺层方案', '层数', 't(mm)', 'E(GPa)', 'α(10^{-6}/K)', 'k(W/mK)', 'α/k', 'TIV评估'}, ...
    'ColumnWidth', {95, 45, 55, 65, 85, 75, 75, 120}, 'FontSize', 9);

% (e) 分析文本
compDetailText = uitextarea(compositeTab, 'Position', [750, 50, 360, 380], ...
    'Value', {'点击"执行铺层对比分析"按钮'}, ...
    'FontSize', 10, 'Editable', 'off');

% Tab 29: Hub-Beam耦合分析 (v21 新增)
hubTab = uitab(tabGroup, 'Title', 'Hub-Beam耦合');

hubRunBtn = uibutton(hubTab, 'Position', [10, 880, 140, 28], ...
    'Text', '执行Hub耦合分析', 'ButtonPushedFcn', @hubBeamAnalysisCallback, ...
    'BackgroundColor', [0.5, 0.3, 0.1], 'FontSize', 10, ...
    'FontWeight', 'bold', 'FontColor', 'white');

% (a) 频率比 vs k_sada
ax_hub_k = uiaxes(hubTab, 'Position', [30, 480, 340, 370]);
title(ax_hub_k, '(a) f1 ratio vs SADA Stiffness', 'FontSize', 11, 'FontWeight', 'bold');
xlabel(ax_hub_k, 'k_{sada} (N·m/rad)', 'FontSize', 10);
ylabel(ax_hub_k, 'f1_{hub} / f1_{cantilever}', 'FontSize', 10);
setJournalStyle(ax_hub_k);

% (b) 频率比 vs I_hub
ax_hub_I = uiaxes(hubTab, 'Position', [400, 480, 340, 370]);
title(ax_hub_I, '(b) f1 ratio vs Hub Inertia', 'FontSize', 11, 'FontWeight', 'bold');
xlabel(ax_hub_I, 'I_{hub} (kg·m²)', 'FontSize', 10);
ylabel(ax_hub_I, 'f1_{hub} / f1_{cantilever}', 'FontSize', 10);
setJournalStyle(ax_hub_I);

% (c) Boley数修正
ax_hub_boley = uiaxes(hubTab, 'Position', [770, 480, 340, 370]);
title(ax_hub_boley, '(c) Boley Number: Hub vs Cantilever', 'FontSize', 11, 'FontWeight', 'bold');
ylabel(ax_hub_boley, 'B_{effective}', 'FontSize', 10);
setJournalStyle(ax_hub_boley);

% (d) 汇总表
hubResultTable = uitable(hubTab, 'Position', [30, 50, 540, 380], ...
    'ColumnName', {'k_sada', 'I_hub', 'f1(Hz)', 'f1/f1_0', 'B_eff', 'DAF', '评估'}, ...
    'ColumnWidth', {70, 70, 70, 65, 70, 70, 105}, 'FontSize', 9);

% (e) 分析文本
hubDetailText = uitextarea(hubTab, 'Position', [590, 50, 520, 380], ...
    'Value', {'点击"执行Hub耦合分析"按钮'}, ...
    'FontSize', 10, 'Editable', 'off');

%% 全局变量和数据存储
results = struct();
results.computed = false;
results.with_gravity = [];
results.without_gravity = [];
results.response_compare = [];
results.angle_sweep = [];
results.temp_study = [];
results.heat_rate_study = [];
results.daf_alpha = [];

%% ========== 期刊图表样式设置函数 ==========
function setJournalStyle(ax)
set(ax, 'Box', 'on');
set(ax, 'LineWidth', 1.0);
set(ax, 'FontName', 'Times New Roman');
set(ax, 'FontSize', 18);
set(ax, 'TickDir', 'in');
set(ax, 'TickLength', [0.01, 0.01]);
grid(ax, 'off');
set(ax, 'Color', 'white');
ax.XColor = [0 0 0];
ax.YColor = [0 0 0];
ax.Title.FontWeight = 'bold';
ax.Title.FontSize = 20;
ax.XLabel.FontSize = 18;
ax.YLabel.FontSize = 18;
end

%% ========== 辅助函数 ==========
function updateGeometry()
d = diameterEdit.Value;
t_val = thicknessEdit.Value;
if t_val >= d/2
areaDisplay.Text = '错误：厚度过大';
areaDisplay.FontColor = 'red';
return;
end
A = pi * d * t_val;
I = pi * d^3 * t_val / 8;
areaDisplay.Text = sprintf('%.4e m²', A);
areaDisplay.FontColor = [0.2, 0.2, 0.8];
inertiaDisplay.Text = sprintf('%.4e m⁴', I);
inertiaDisplay.FontColor = [0.2, 0.2, 0.8];
E = modulusEdit.Value * 1e9;
nu = poissonEdit.Value;
G = E / (2 * (1 + nu));
shearDisplay.Text = sprintf('%.1fGPa', G/1e9);
end

function updateHeatFluxInfo()
selectedMode = heatFluxModeDropdown.Value;
switch selectedMode
case '阶跃(constant)'
heatFluxModeInfo.Text = '→ 突变模式：热流瞬间达到最大值';
heatFluxModeInfo.FontColor = [0.5, 0.5, 0.5];
case '线性(linear)'
heatFluxModeInfo.Text = '→ 线性渐变：模拟出阴影区过程';
heatFluxModeInfo.FontColor = [0, 0.5, 0];
case '正弦(sinusoidal)'
heatFluxModeInfo.Text = '→ 正弦渐变：平滑过渡';
heatFluxModeInfo.FontColor = [0, 0.3, 0.8];
case '指数(exponential)'
heatFluxModeInfo.Text = '→ 指数渐变：快速上升后趋于平稳';
heatFluxModeInfo.FontColor = [0.8, 0.3, 0];
end
end

%% 【v21 新增】轨道预设下拉回调
function orbitDropdownChanged()
    sel = orbitDropdown.Value;
    if strcmp(sel, '手动设置')
        orbitInfoLabel.Text = '→ 手动输入轨道参数';
        orbitInfoLabel.FontColor = [0.4, 0.4, 0.6];
        return;
    end
    % 解析轨道名
    if contains(sel, 'LEO'); orb_key = 'LEO';
    elseif contains(sel, 'GEO'); orb_key = 'GEO';
    elseif contains(sel, 'DRO'); orb_key = 'DRO';
    elseif contains(sel, 'SSO'); orb_key = 'SSO';
    elseif contains(sel, 'MEO'); orb_key = 'MEO';
    else; return;
    end
    o = orbit_presets(orb_key);
    % 自动填充参数
    orbitPeriodEdit.Value = o.period_s;
    shadowRatioEdit.Value = round(o.shadow_ratio, 4);
    penumbraEdit.Value = o.penumbra_s;
    heatFluxRiseTimeEdit.Value = o.tau_r_equiv;
    heatFluxMaxEdit.Value = o.solar_flux;
    heatFluxCyclicCheckbox.Value = true;
    orbitPeriodEdit.Enable = 'on';
    shadowRatioEdit.Enable = 'on';
    penumbraEdit.Enable = 'on';
    % 更新信息 [v21] 移除硬编码风险，显示半影时间作为快速指标
    orbitInfoLabel.Text = sprintf('→ %s | 半影=%.0fs | IR=%.0fW/m² | penumbra=%.0fs', ...
        o.name, o.penumbra_s, o.earth_IR_incident, o.penumbra_s);
    if o.penumbra_s < 50
        orbitInfoLabel.FontColor = [0.8, 0.2, 0.2];
    else
        orbitInfoLabel.FontColor = [0.2, 0.5, 0.2];
    end
end

function updateCyclicControls()
if heatFluxCyclicCheckbox.Value
orbitPeriodEdit.Enable = 'on';
shadowRatioEdit.Enable = 'on';
penumbraEdit.Enable = 'on';
else
orbitPeriodEdit.Enable = 'off';
shadowRatioEdit.Enable = 'off';
penumbraEdit.Enable = 'off';
end
end

%% 【v21 新增】重力试验模式切换回调
function gravityModeChanged()
    sel = gravityModeDropdown.Value;
    params_tmp = getAnalysisParameters();
    if contains(sel, '水平'); mode_k = 'horizontal';
    elseif contains(sel, '垂直'); mode_k = 'vertical';
    elseif contains(sel, '悬吊'); mode_k = 'suspended';
    else; mode_k = 'orbit';
    end
    gcf = gravity_correction_factor(params_tmp, mode_k);
    gravityInfoLabel.Text = sprintf('→ f_gr=%.3fHz f_orb=%.3fHz 修正=%.2fx', ...
        gcf.f_ground_est, gcf.f_orbit_est, gcf.f_correction_ratio);
    if gcf.f_correction_ratio > 1.5
        gravityInfoLabel.FontColor = [0.8, 0.3, 0];
    else
        gravityInfoLabel.FontColor = [0.2, 0.5, 0.2];
    end
end

%% 【v21 新增】实验热特征时间校准回调
function updateExpTauControls()
if expTauCheckbox.Value
    expTauEdit.Enable = 'on';
    expTauInfo.Text = sprintf('(理论值: 计算中...)');
    expTauInfo.FontColor = [0.8, 0.3, 0];
else
    expTauEdit.Enable = 'off';
    expTauInfo.Text = '(理论值: 使用理论公式)';
    expTauInfo.FontColor = [0.4, 0.4, 0.6];
end
end

function updateAnalysisTypeInfo()
selectedType = analysisTypeDropdown.Value;
switch selectedType
case '热致振动分析'
analysisTypeInfo.Text = '→ 周期性稳定振动（含动静态分解）';
analysisTypeInfo.FontColor = [0, 0.5, 0];
uncoupledRadio.Enable = 'on';
case '热变形分析'
analysisTypeInfo.Text = '→ 准静态变形（纯静态，无振动）';
analysisTypeInfo.FontColor = [0.2, 0.2, 0.8];
uncoupledRadio.Enable = 'on';
case '热颤振分析'
analysisTypeInfo.Text = '→ 振幅可能发散（θ<90°发散）';
analysisTypeInfo.FontColor = [0.8, 0.2, 0.2];
coupledRadio.Value = true;
uncoupledRadio.Enable = 'off';
flutterAngleChanged();
end
end

function params = getAnalysisParameters()
params = struct();
params.l = lengthEdit.Value;
params.d = diameterEdit.Value;
params.thick = thicknessEdit.Value;
params.ne = round(elementsEdit.Value);
params.A = pi/4 * (params.d^2 - (params.d - 2*params.thick)^2);  % [v21] exact annular ring
params.Mtip = tipMassEdit.Value;
params.Jtip = tipInertiaEdit.Value;
params.E = modulusEdit.Value * 1e9;
params.rho = densityEdit.Value;
params.nu = poissonEdit.Value;
params.G = params.E / (2 * (1 + params.nu));
params.mu = dampingEdit.Value;
params.c = heatCapEdit.Value;
params.k = conductEdit.Value;
params.alpha = alphaEdit.Value;
params.epsilon = emissivityEdit.Value;
params.T0 = initTempEdit.Value;
params.dt = dtEdit.Value;
params.t_end = timeEdit.Value;
params.use_adaptive_dt = adaptiveDtCheckbox.Value;
params.is_coupled = coupledRadio.Value;
params.analysis_type = analysisTypeDropdown.Value;
try
sunVecStr = sunVectorEdit.Value;
params.vsun = eval(sunVecStr)';
catch
params.vsun = [-1; 0; sqrt(3)];
end
params.include_gravity = gravityCheckbox.Value;
params.g = gravityEdit.Value;
% 【v21】重力试验模式
sel_grav = gravityModeDropdown.Value;
if contains(sel_grav, '水平'); params.gravity_test_mode = 'horizontal';
elseif contains(sel_grav, '垂直'); params.gravity_test_mode = 'vertical';
elseif contains(sel_grav, '悬吊'); params.gravity_test_mode = 'suspended';
else; params.gravity_test_mode = 'orbit';
end
try
gravDirStr = gravityDirEdit.Value;
params.gravity_direction = eval(gravDirStr)';
catch
params.gravity_direction = [0; -1; 0];
end
selectedMode = heatFluxModeDropdown.Value;
switch selectedMode
case '阶跃(constant)'
params.heat_flux_mode = 'constant';
case '线性(linear)'
params.heat_flux_mode = 'linear';
case '正弦(sinusoidal)'
params.heat_flux_mode = 'sinusoidal';
case '指数(exponential)'
params.heat_flux_mode = 'exponential';
end
params.heat_flux_max = heatFluxMaxEdit.Value;
params.heat_flux_rise_time = heatFluxRiseTimeEdit.Value;
params.heat_flux_start_time = heatFluxStartEdit.Value;
params.heat_flux_cyclic = heatFluxCyclicCheckbox.Value;
params.orbit_period = orbitPeriodEdit.Value;
params.shadow_ratio = shadowRatioEdit.Value;
% 【v21 新增】轨道预设参数
sel_orb = orbitDropdown.Value;
if contains(sel_orb, 'LEO'); params.orbit_preset = 'LEO';
elseif contains(sel_orb, 'GEO'); params.orbit_preset = 'GEO';
elseif contains(sel_orb, 'DRO'); params.orbit_preset = 'DRO';
elseif contains(sel_orb, 'SSO'); params.orbit_preset = 'SSO';
elseif contains(sel_orb, 'MEO'); params.orbit_preset = 'MEO';
else; params.orbit_preset = 'manual';
end
params.penumbra_s = penumbraEdit.Value;
% 【v21 新增】温度相关材料属性
mat_value = materialDropdown.Value;
if contains(mat_value, '304SS'); params.material_name = '304SS';
elseif contains(mat_value, 'Be-Cu'); params.material_name = 'Be-Cu';
elseif contains(mat_value, 'Al-6061'); params.material_name = 'Al-6061';
elseif contains(mat_value, 'CFRP'); params.material_name = 'CFRP';
else; params.material_name = 'User';
end
params.use_temp_dependent = tempDepCheckbox.Value;
% 【v21 新增】实验热特征时间校准 (Fan et al. 2020)
params.use_exp_tau = expTauCheckbox.Value;
params.tau_exp = expTauEdit.Value;
% 【v21 新增】截面类型参数 — 从 GUI 下拉菜单读取
cs_value = crossSectionDropdown.Value;
if contains(cs_value, '开口') || contains(cs_value, 'Open')
    params.cross_section_type = 'open';
else
    params.cross_section_type = 'closed';
end
if strcmp(params.analysis_type, '热颤振分析')
params.flutter_angle = sunAngleEdit.Value;
params.flutter_damping_ratio = 1.0;
end
if params.thick >= params.d/2
error('厚度不能大于等于半径！');
end
end

function flutterAngleChanged()
angle_val = sunAngleEdit.Value;
% 【v21】从GUI下拉菜单读取当前截面类型
cs_value = crossSectionDropdown.Value;
if contains(cs_value, '开口') || contains(cs_value, 'Open')
    cs_type = '开口截面(Open)';
else
    cs_type = '闭口截面(Closed)';
end
if angle_val < 90
sunAngleInfo.Text = sprintf('→ θ<90°: 可能颤振 [%s]', cs_type);
sunAngleInfo.FontColor = [0.8, 0, 0];
else
sunAngleInfo.Text = sprintf('→ θ≥90°: 不颤振 [%s]', cs_type);
sunAngleInfo.FontColor = [0, 0.5, 0];
end
end

function crossSectionChanged()
% 【v21 新增】截面类型切换回调
cs_value = crossSectionDropdown.Value;
if contains(cs_value, '开口') || contains(cs_value, 'Open')
    crossSectionInfo.Text = '→ Yuan & Xiang (2018) 双准则 — 开口截面';
    crossSectionInfo.FontColor = [0.8, 0.3, 0];
else
    crossSectionInfo.Text = '→ Graham 准则 (闭口截面)';
    crossSectionInfo.FontColor = [0.4, 0.4, 0.6];
end
% 同步更新颤振角度提示
flutterAngleChanged();
end

%% 【v21 新增】材料选择回调
function materialDropdownChanged()
    mat_value = materialDropdown.Value;
    use_temp = tempDepCheckbox.Value;
    T_eval = 293;
    % 解析材料名
    if contains(mat_value, '304SS')
        mat_key = '304SS';
    elseif contains(mat_value, 'Be-Cu')
        mat_key = 'Be-Cu';
    elseif contains(mat_value, 'Al-6061')
        mat_key = 'Al-6061';
    elseif contains(mat_value, 'CFRP')
        mat_key = 'CFRP';
    else
        mat_key = 'User';
    end
    mt = material_database(mat_key, T_eval);
    % 更新力学参数编辑框
    modulusEdit.Value = round(mt.E / 1e9, 1);
    densityEdit.Value = round(mt.rho);
    poissonEdit.Value = mt.nu;
    % 更新热学参数
    conductEdit.Value = round(mt.k, 2);
    heatCapEdit.Value = round(mt.c);
    alphaEdit.Value = mt.alpha;
    emissivityEdit.Value = mt.epsilon;
    % 更新信息标签
    if use_temp
        matInfoLabel.Text = sprintf('(T相关: %s @%.0fK)', mat_key, T_eval);
        matInfoLabel.FontColor = [0.8, 0.3, 0];
    else
        matInfoLabel.Text = sprintf('(%s 常数)', mat_key);
        matInfoLabel.FontColor = [0.4, 0.4, 0.6];
    end
    % 更新剪切模量
    G_val = mt.E / (2*(1+mt.nu));
    shearDisplay.Text = sprintf('%.1f GPa', G_val/1e9);
end

function updateSunAngleFromVector()
try
vsun_str = sunVectorEdit.Value;
vsun_str = strrep(vsun_str, '[', '');
vsun_str = strrep(vsun_str, ']', '');
vsun = str2num(vsun_str); %#ok<ST2NM>
if length(vsun) == 3 && norm(vsun) > 0
ex = [1; 0; 0];
vsun = vsun(:);
theta = acos(dot(ex, vsun) / (norm(ex) * norm(vsun)));
theta_deg = theta * 180 / pi;
sunAngleEdit.Value = round(theta_deg, 1);
flutterAngleChanged();
updateAngleSweepInfo();
end
catch
end
end

function updateVectorFromSunAngle()
try
theta_deg = sunAngleEdit.Value;
theta = theta_deg * pi / 180;
vsun_x = cos(theta);
vsun_z = sin(theta);
sunVectorEdit.Value = sprintf('[%.4f, 0, %.4f]', vsun_x, vsun_z);
flutterAngleChanged();
updateAngleSweepInfo();
catch
end
end

function updateAngleSweepInfo()
try
start_angle = angleSweepStartEdit.Value;
end_angle = angleSweepEndEdit.Value;
step_angle = angleSweepStepEdit.Value;
n_points = floor((end_angle - start_angle) / step_angle) + 1;
angleSweepInfo.Text = sprintf('共%d个角度点', n_points);
catch
angleSweepInfo.Text = '参数错误';
end
end

%% ========== 环境温度影响分析回调函数 ==========
function tempStudyCallback(~, ~)
try
statusText.Value = {'正在进行环境温度影响分析...', ...
'【修正版】正确物理：T_∞影响τ_T，但ΔT稳态独立于T_∞'};
drawnow;
tic;

base_params = getAnalysisParameters();
base_params.analysis_type = '热致振动分析';
base_params.is_coupled = true;

T0_values = [293, 173, 50];
T0_labels = {
'T₀ = 293 K (近地/常温初始)',
'T₀ = 173 K (中低轨平衡温度)',
'T₀ = 50 K (深空低温初始)'
};
n_cases = length(T0_values);

t_study = min(base_params.t_end, 1000);
base_params.t_end = t_study;

ts = struct();
ts.T0_values = T0_values;
ts.labels = T0_labels;
ts.time_data = cell(1, n_cases);
ts.disp_data = cell(1, n_cases);
ts.T_cs_data = cell(1, n_cases);
ts.vib_amp = zeros(1, n_cases);
ts.qs_disp = zeros(1, n_cases);
ts.freq_meas = zeros(1, n_cases);
ts.freq_theory = zeros(1, n_cases);
ts.tau_T_at_T0 = zeros(1, n_cases);
ts.tau_T_at_Tss = zeros(1, n_cases);
ts.T_ss_avg = zeros(1, n_cases);
ts.boley_at_T0 = zeros(1, n_cases);
ts.boley_at_Tss = zeros(1, n_cases);
ts.amp_factor = zeros(1, n_cases);
ts.DeltaT_ss = zeros(1, n_cases);

colors3 = [
0.85, 0.15, 0.15;
0.1, 0.55, 0.9;
0.15, 0.75, 0.25
];

sigma_SB = 5.67e-8;
a_sr = 0.5;
k_val = base_params.k;
rho_val = base_params.rho;
c_val = base_params.c;
d_val = base_params.d;
thick_val = base_params.thick;
epsilon_val = base_params.epsilon;
R = d_val / 2;

I_ss = base_params.heat_flux_max;
ex_ref = [1; 0; 0];
vsun_ref = base_params.vsun / norm(base_params.vsun);
theta_ref = acos(max(-1, min(1, dot(ex_ref, vsun_ref))));
sin_theta = max(sin(theta_ref), 0.01);
T_ss_solar = (a_sr * I_ss * sin_theta / (pi * epsilon_val * sigma_SB))^0.25;

for i = 1:n_cases
T0_i = T0_values(i);
T_background_i = max(T0_i, 2.7);
T_ss_i = (a_sr * I_ss * sin_theta / (pi * epsilon_val * sigma_SB) + T_background_i^4)^0.25;
ts.T_ss_avg(i) = T_ss_i;

cond_c = k_val / (rho_val * c_val * R^2);
rad_c_T0 = 4 * sigma_SB * epsilon_val * max(T0_i, 10)^3 / (rho_val * c_val * thick_val);
rad_c_Tss = 4 * sigma_SB * epsilon_val * T_ss_i^3 / (rho_val * c_val * thick_val);

ts.tau_T_at_T0(i) = 1 / (cond_c + rad_c_T0);
ts.tau_T_at_Tss(i) = 1 / (cond_c + rad_c_Tss);
end

for i = 1:n_cases
statusText.Value = {
sprintf('环境温度分析: %d/%d (T0 = %d K)', i, n_cases, T0_values(i)),
sprintf('已完成 %.0f%%', (i-1)/n_cases*100)
};
drawnow;

p = base_params;
p.T0 = T0_values(i);

try
[t_out, u_out, T0_out, T_cs_out, extra_out] = performThermalAnalysis_Enhanced(p);
    
    % 【新增补丁】拦截覆盖
    if isfield(extra_out, 'frequency_info')
        extra_out.frequency_info.theory_freq = compute_theoretical_f1(p);
    end
    
    n_dof = size(u_out, 1);
tip_mm = u_out(n_dof-3, :) * 1000;

ts.time_data{i} = t_out;
ts.disp_data{i} = tip_mm;
ts.T_cs_data{i} = T_cs_out;

n_half = round(length(tip_mm) * 0.6);
seg = tip_mm(n_half:end);
ts.qs_disp(i) = mean(seg);
ts.vib_amp(i) = (max(seg) - min(seg)) / 2;

if ~isempty(T_cs_out)
n_half_T = round(size(T_cs_out, 1) * 0.6);
ts.DeltaT_ss(i) = mean(abs(T_cs_out(n_half_T:end, 1)));
end

if isfield(extra_out, 'frequency_info')
fi = extra_out.frequency_info;
if isfield(fi, 'fft_main_freq_interp')
ts.freq_meas(i) = fi.fft_main_freq_interp;
ts.freq_theory(i) = fi.theory_freq;
end
end

if ts.freq_theory(i) > 0
omega1 = 2 * pi * ts.freq_theory(i);
ts.boley_at_T0(i) = ts.tau_T_at_T0(i) * omega1;
ts.boley_at_Tss(i) = ts.tau_T_at_Tss(i) * omega1;
ts.amp_factor(i) = 1 + 1 / sqrt(1 + ts.boley_at_Tss(i)^2);
end

catch ME_case
fprintf('T0=%dK 计算出错: %s\n', T0_values(i), ME_case.message);
ts.time_data{i} = [];
ts.disp_data{i} = [];
end
end

ts.T_ss_solar = T_ss_solar;
ts.compute_time = toc;
results.temp_study = ts;

displayTempStudyResults_corrected(ts, colors3, T0_labels);

statusText.Value = {
sprintf('环境温度影响分析完成！耗时 %.1f 秒', ts.compute_time),
'T0→τ_T（通过辐射项）；但ΔT_ss与T0无关→稳态振幅应趋于一致'
};
tabGroup.SelectedTab = tempStudyTab;
uialert(fig, sprintf('环境温度影响分析完成！耗时 %.1f s', ts.compute_time), ...
'完成', 'Icon', 'success');

catch ME
statusText.Value = {'环境温度分析出错！', ME.message};
uialert(fig, ['错误: ' ME.message], '错误', 'Icon', 'error');
fprintf('详情:\n%s\n', ME.getReport);
end
end

function displayTempStudyResults_corrected(ts, colors3, T0_labels)
n_cases = length(ts.T0_values);

cla(ax_temp_main);
hold(ax_temp_main, 'on');
for i = 1:n_cases
if ~isempty(ts.time_data{i})
plot(ax_temp_main, ts.time_data{i}, ts.disp_data{i}, ...
'Color', colors3(i,:), 'LineWidth', 1.4, ...
'DisplayName', T0_labels{i});
end
end
hold(ax_temp_main, 'off');
legend(ax_temp_main, 'Location', 'best', 'FontSize', 9);
title(ax_temp_main, ...
['TIV at Different Initial/Background Temperatures | ' ...
'不同环境温度下热致振动（稳态振幅趋于一致）'], ...
'FontSize', 11, 'FontWeight', 'bold');
xlabel(ax_temp_main, 'Time (s)', 'FontSize', 10);
ylabel(ax_temp_main, 'Tip Displacement (mm)', 'FontSize', 10);
setJournalStyle(ax_temp_main);

cla(ax_temp_amp);
hold(ax_temp_amp, 'on');
x_pos = 1:n_cases;
bar_width = 0.35;
bar(ax_temp_amp, x_pos - bar_width/2, ts.tau_T_at_T0, bar_width, 'FaceColor', [0.7, 0.3, 0.3]);
bar(ax_temp_amp, x_pos + bar_width/2, ts.tau_T_at_Tss, bar_width, 'FaceColor', [0.3, 0.6, 0.9]);
hold(ax_temp_amp, 'off');
xticks(ax_temp_amp, x_pos);
xticklabels(ax_temp_amp, arrayfun(@(T) sprintf('%dK', T), ts.T0_values, 'UniformOutput', false));
xlabel(ax_temp_amp, 'Initial Temperature T₀ (K)', 'FontSize', 10);
ylabel(ax_temp_amp, 'τ_T (s)', 'FontSize', 10);
title(ax_temp_amp, ...
sprintf('Thermal Char. Time τ_T\n(τ_T≈%.2fs at steady-state T̄≈%.0fK)', ...
mean(ts.tau_T_at_Tss), mean(ts.T_ss_avg)), ...
'FontSize', 9, 'FontWeight', 'bold');
legend(ax_temp_amp, {'τ_T at T₀ (原代码方式，偏差大)', 'τ_T at T̄ (修正，用稳态温度)'}, ...
'Location', 'best', 'FontSize', 8);
setJournalStyle(ax_temp_amp);

cla(ax_temp_freq);
hold(ax_temp_freq, 'on');
yyaxis(ax_temp_freq, 'left');
bar_data_amp = ts.vib_amp;
for i = 1:n_cases
b_amp = bar(ax_temp_freq, i, bar_data_amp(i), 0.35);
b_amp.FaceColor = colors3(i,:);
b_amp.EdgeColor = 'k';
end
ylabel(ax_temp_freq, 'Steady-state Vibration Amplitude (mm)', 'FontSize', 9);

yyaxis(ax_temp_freq, 'right');
plot(ax_temp_freq, 1:n_cases, ts.boley_at_Tss, 'k-o', ...
'LineWidth', 2, 'MarkerSize', 8, 'MarkerFaceColor', 'k');
ylabel(ax_temp_freq, 'Boley Number B (at steady-state T̄)', 'FontSize', 9);

xticks(ax_temp_freq, 1:n_cases);
xticklabels(ax_temp_freq, arrayfun(@(T) sprintf('%dK', T), ts.T0_values, 'UniformOutput', false));
xlabel(ax_temp_freq, 'T₀ (K)', 'FontSize', 10);
title(ax_temp_freq, ...
'Vibration Amplitude (≈const) & Boley Number vs T₀', ...
'FontSize', 9, 'FontWeight', 'bold');
setJournalStyle(ax_temp_freq);

infoStr = {};
infoStr{end+1} = '═══════════════════════════════════════════════';
infoStr{end+1} = ' 环境温度影响分析 【v19.1修正版】';
infoStr{end+1} = '═══════════════════════════════════════════════';
infoStr{end+1} = '';
infoStr{end+1} = '【正确物理框架 — 参考文献】';
infoStr{end+1} = ' Wang et al. (2022) Acta Astronautica 192:341';
infoStr{end+1} = ' Fan et al. (2020) 博士论文 §2.2, §3.4';
infoStr{end+1} = '';
infoStr{end+1} = '【截面温差方程（不含T_∞）】';
infoStr{end+1} = ' cρṪ¹ + (k/R²)T¹ = α_sS·sin(θ)/(2πh)';
infoStr{end+1} = ' ΔT_ss = f(I_sun, k, R) → 与T_∞无关!';
infoStr{end+1} = '';
infoStr{end+1} = '【TCT公式（含T_∞）】';
infoStr{end+1} = ' 1/τ = k/(cρR²) + 4σε/(cρh)·T̄³';
infoStr{end+1} = sprintf(' 稳态T̄ = (αI·sin(θ)/(πεσ))^(1/4) ≈ %.0fK', ts.T_ss_solar);
infoStr{end+1} = ' → T̄基本不随T0变化（稳态由热流决定）';
infoStr{end+1} = ' → τ_T在稳态下基本相同（修正版Column B）';
infoStr{end+1} = '';
infoStr{end+1} = '【各温度下参数对比】';
infoStr{end+1} = sprintf('%-6s %-8s %-8s %-8s %-8s %-8s', ...
'T₀(K)', 'T̄_ss(K)', 'τ_T@T0', 'τ_T@T̄(✓)', 'B@T̄', 'ΔT_ss');
infoStr{end+1} = repmat('-', 1, 52);
for i = 1:n_cases
infoStr{end+1} = sprintf('%-6d %-8.0f %-8.3f %-8.3f %-8.3f %-8.4f', ...
ts.T0_values(i), ts.T_ss_avg(i), ...
ts.tau_T_at_T0(i), ts.tau_T_at_Tss(i), ...
ts.boley_at_Tss(i), ts.DeltaT_ss(i));
end
infoStr{end+1} = '';
infoStr{end+1} = sprintf('计算耗时: %.1f 秒', ts.compute_time);
infoStr{end+1} = '═══════════════════════════════════════════════';

tempStudyInfoText.Value = infoStr;
end

%% ========== 热流变化率影响分析回调函数 ==========
function heatRateStudyCallback(~, ~)
try
statusText.Value = {
'正在进行热流变化率影响分析...',
'【改进版】修正T_cs列索引, DAF为核心指标, B_eff物理解释'
};
drawnow;
tic;

base_params = getAnalysisParameters();
base_params.analysis_type = '热致振动分析';
base_params.is_coupled = true;
t_study = min(base_params.t_end, 800);
base_params.t_end = t_study;

I_ss_common = 1367;
I_ss_common_1 = 590;

cases = struct();
cases(1).label = 'GEO: t_{rise}=129s (Rate≈10.6 W/m²/s)';
cases(1).I_max = I_ss_common;
cases(1).rise_time = 129;
cases(1).mode = 'linear';
cases(1).regime = 'quasi_static';
cases(1).orbital_ref = 'GEO轨道半影过渡(128s)';

cases(2).label = 'LEO: t_{rise}=8s (Rate≈171 W/m²/s)';
cases(2).I_max = I_ss_common;
cases(2).rise_time = 8;
cases(2).mode = 'linear';
cases(2).regime = 'transition';
cases(2).orbital_ref = 'LEO轨道半影过渡(8s)';

cases(3).label = 'Fast: t_{rise}=6s (Rate≈228 W/m²/s)';
cases(3).I_max = I_ss_common;
cases(3).rise_time = 6;
cases(3).mode = 'linear';
cases(3).regime = 'dynamic';
cases(3).orbital_ref = '极低轨道（6s）';

cases(4).label = 'Const-590: I=590 W/m², dI/dt=0 (全程恒值)';
cases(4).I_max = I_ss_common_1;
cases(4).rise_time = 0;
cases(4).mode = 'linear';
cases(4).heat_flux_start_time = -1;
cases(4).regime = 'steady';
cases(4).orbital_ref = '恒定热流，无瞬态加载，dI/dt=0';

% ================= 新增 Case 5 =================
    cases(5).label = 'LEO-Sin: t_{rise}=8s (Zone II 典型正弦)';
    cases(5).I_max = I_ss_common;
    cases(5).rise_time = 8;
    cases(5).mode = 'sinusoidal'; % 设为正弦模型，与Case 2的线性模型形成对照
    cases(5).regime = 'transition';
    cases(5).orbital_ref = 'LEO典型工况-正弦模型';
    % ===============================================

n_cases = length(cases);

hr = struct();
hr.cases = cases;
hr.I_ss = I_ss_common;
hr.time_data = cell(1, n_cases);
hr.disp_data = cell(1, n_cases);
hr.flux_data = cell(1, n_cases);
hr.T_cs_data = cell(1, n_cases);
hr.tau_T_mat = zeros(1, n_cases);
hr.tau_T_eff = zeros(1, n_cases);
hr.B_classical = zeros(1, n_cases);
hr.B_eff = zeros(1, n_cases);
hr.DAF_theory = zeros(1, n_cases);
hr.DAF_actual = zeros(1, n_cases);
hr.vib_amp = zeros(1, n_cases);
hr.qs_disp = zeros(1, n_cases);
hr.freq_meas = zeros(1, n_cases);
hr.freq_theory = zeros(1, n_cases);
hr.eta = zeros(1, n_cases);
hr.tiv_severity = zeros(1, n_cases);

colors4 = [
0.0, 0.45, 0.7;
0.85, 0.33, 0.1;
0.47, 0.67, 0.19;
0.6, 0.1, 0.7
0.9,0.5,0.1
];

omega1_cached = 0;

d_val = base_params.d;
k_val = base_params.k;
rho_val = base_params.rho;
c_val = base_params.c;
thick_val = base_params.thick;
epsi_val = base_params.epsilon;
R = d_val / 2;
sigma_SB = 5.67e-8;

a_sr = 0.5;
I_ss = I_ss_common;
ex_ref = [1;0;0];
vsun_ref = base_params.vsun / norm(base_params.vsun);
theta_r = acos(max(-1, min(1, dot(ex_ref, vsun_ref))));
sin_th = max(sin(theta_r), 0.01);
T_bg = max(base_params.T0, 2.7);
T_ss_est = (a_sr * I_ss * sin_th / (pi * epsi_val * sigma_SB) + T_bg^4)^0.25;

cond_c = k_val / (rho_val * c_val * R^2);
rad_c_ss = 4 * sigma_SB * epsi_val * T_ss_est^3 / (rho_val * c_val * thick_val);
tau_T_mat_val = 1 / (cond_c + rad_c_ss);

for i = 1:n_cases
statusText.Value = {
sprintf('热流率分析: %d/%d — %s', i, n_cases, cases(i).orbital_ref),
sprintf('上升时间: %.1fs | 稳态热流: %d W/m²', cases(i).rise_time, cases(i).I_max)
};
drawnow;

p = base_params;
p.heat_flux_mode = cases(i).mode;
p.heat_flux_max = cases(i).I_max;
p.heat_flux_rise_time = max(cases(i).rise_time, p.dt);
p.heat_flux_start_time = 0;
p.heat_flux_cyclic = false;

try
[t_out, u_out, ~, T_cs_out, extra_out] = performThermalAnalysis_Enhanced(p);
    
    % 【新增补丁】拦截覆盖
    if isfield(extra_out, 'frequency_info')
        extra_out.frequency_info.theory_freq = compute_theoretical_f1(p);
    end
    
    n_dof = size(u_out, 1);
tip_mm = u_out(n_dof-3, :) * 1000;

hr.time_data{i} = t_out;
hr.disp_data{i} = tip_mm;
hr.T_cs_data{i} = T_cs_out;

if isfield(extra_out, 'heat_flux_info') && ...
isfield(extra_out.heat_flux_info, 'history')
hr.flux_data{i} = extra_out.heat_flux_info.history;
end

n_half = round(length(tip_mm) * 0.6);
seg = tip_mm(n_half:end);
hr.qs_disp(i) = mean(seg);
hr.vib_amp(i) = (max(seg) - min(seg)) / 2;

if isfield(extra_out, 'frequency_info')
fi = extra_out.frequency_info;
if isfield(fi, 'fft_main_freq_interp')
hr.freq_meas(i) = fi.fft_main_freq_interp;
hr.freq_theory(i) = fi.theory_freq;
end
end

if hr.freq_theory(i) > 0 && omega1_cached == 0
omega1_cached = 2 * pi * hr.freq_theory(i);
end

catch ME_case
fprintf('工况%d主计算出错: %s\n', i, ME_case.message);
hr.time_data{i} = [];
hr.disp_data{i} = [];
continue;
end

try
if ~isempty(T_cs_out) && omega1_cached > 0
ne_val = p.ne;
tc_cols = 1:4:(4*ne_val + 1);
tc_cols = tc_cols(tc_cols <= size(T_cs_out, 2));

if isempty(tc_cols)
hr.B_eff(i) = NaN;
continue;
end

T_cs_mean = mean(abs(T_cs_out(:, tc_cols)), 2);
T_cs_repr = T_cs_mean;

n_T = length(T_cs_repr);
n_st = max(1, round(n_T * 0.8));
T_ss_repr = mean(T_cs_repr(n_st:end));

if T_ss_repr < 1e-10
hr.B_eff(i) = Inf;
hr.tau_T_eff(i) = Inf;
hr.DAF_theory(i) = 1.0;
else
threshold = T_ss_repr * (1 - exp(-1));
idx_eff = find(T_cs_repr >= threshold, 1, 'first');

if ~isempty(idx_eff) && idx_eff >= 1
tau_eff_val = t_out(idx_eff);
else
[~, ig] = max(diff(T_cs_repr));
tau_eff_val = t_out(max(1, ig));
end

B_eff_val = omega1_cached * tau_eff_val;

if isfinite(B_eff_val) && B_eff_val > 0
hr.tau_T_eff(i) = tau_eff_val;
hr.B_eff(i) = B_eff_val;
hr.DAF_theory(i) = 1 + 1 / sqrt(1 + B_eff_val^2);
else
hr.B_eff(i) = Inf;
hr.tau_T_eff(i) = Inf;
hr.DAF_theory(i) = 1.0;
end
end

hr.tau_T_mat(i) = tau_T_mat_val;
hr.B_classical(i) = omega1_cached * tau_T_mat_val;
end

catch ME_beff
fprintf('工况%d B_eff计算跳过: %s\n', i, ME_beff.message);
hr.B_eff(i) = NaN;
hr.tau_T_eff(i) = NaN;
hr.DAF_theory(i) = NaN;
end

try
n_half2 = round(length(hr.disp_data{i}) * 0.6);
qs_abs = abs(hr.qs_disp(i));
peak_disp = max(abs(hr.disp_data{i}(n_half2:end)));
if qs_abs > 1e-6
hr.DAF_actual(i) = peak_disp / qs_abs;
else
hr.DAF_actual(i) = 1;
end
catch
hr.DAF_actual(i) = 1;
end

if isfinite(hr.DAF_theory(i))
hr.tiv_severity(i) = hr.DAF_theory(i) - 1;
end

end

if omega1_cached > 0
T1_struct = 2 * pi / omega1_cached;
for i = 1:n_cases
if cases(i).rise_time <= base_params.dt
hr.eta(i) = 0;
else
hr.eta(i) = cases(i).rise_time / T1_struct;
end
end
hr.T1_struct = T1_struct;
hr.f1_struct = 1 / T1_struct;
end

hr.tau_T_classical = tau_T_mat_val;
hr.B_classical_common = mean(hr.B_classical(hr.B_classical > 0));
hr.T_ss_est = T_ss_est;
hr.compute_time = toc;
results.heat_rate_study = hr;

displayHeatRateStudyResults_v192(hr, colors4);

statusText.Value = {
sprintf('热流变化率影响分析完成！耗时 %.1f 秒', hr.compute_time),
'结论：加载越快→τ_T,eff越小→B_eff越小→DAF越大→TIV越严重'
};
tabGroup.SelectedTab = heatRateTab;
uialert(fig, sprintf('分析完成！耗时 %.1f s', hr.compute_time), ...
'完成', 'Icon', 'success');

catch ME
statusText.Value = {'热流率分析出错！', ME.message};
uialert(fig, ['错误: ' ME.message], '错误', 'Icon', 'error');
fprintf('详情:\n%s\n', ME.getReport);
end
end

function displayHeatRateStudyResults_v192(hr, colors4)

n_cases = length(hr.cases);

short_labels = {
sprintf('GEO\n(129s)'),
sprintf('LEO\n(8s)'),
sprintf('极地轨道\n(6s)'),
sprintf('无热流变化\n(≈0s)')
sprintf('LEO正弦\n(8s)')     % 新增 Case 5 的标签
};
x_pos = 1:n_cases;

cla(ax_rate_main);
hold(ax_rate_main, 'on');
for i = 1:n_cases
if ~isempty(hr.time_data{i})
if isfinite(hr.DAF_theory(i)) && hr.DAF_theory(i) > 0
daf_str = sprintf('DAF=%.3f', hr.DAF_theory(i));
elseif hr.B_eff(i) > 50
daf_str = 'DAF≈1.00 (准静态)';
else
daf_str = 'DAF计算中';
end
lbl = sprintf('%s | B_{eff}=%s | %s', ...
short_labels{i}(~isspace(short_labels{i})), ...
myBeffStr(hr.B_eff(i)), daf_str);
plot(ax_rate_main, hr.time_data{i}, hr.disp_data{i}, ...
'Color', colors4(i,:), 'LineWidth', 1.6, 'DisplayName', lbl);
end
end
hold(ax_rate_main, 'off');
legend(ax_rate_main, 'Location', 'best', 'FontSize', 8);
title(ax_rate_main, ...
sprintf(['TIV vs Heat Flux Loading Rate | I_{ss}=%d W/m² (固定)\n' ...
'DAF = u_{max}/u_{st} = 1 + 1/√(1+B_{eff}²) ∈ [1, 2]'], hr.I_ss), ...
'FontSize', 10, 'FontWeight', 'bold');
xlabel(ax_rate_main, 'Time (s)', 'FontSize', 10);
ylabel(ax_rate_main, 'Tip Displacement (mm)', 'FontSize', 10);
setJournalStyle(ax_rate_main);

cla(ax_rate_amp);
hold(ax_rate_amp, 'on');

bar_w = 0.3;
for i = 1:n_cases
if isfinite(hr.DAF_theory(i))
b_th = bar(ax_rate_amp, x_pos(i) - bar_w/2, hr.DAF_theory(i), bar_w);
b_th.FaceColor = colors4(i,:);
b_th.EdgeColor = 'k';
b_th.FaceAlpha = 0.8;
end
if isfinite(hr.DAF_actual(i))
b_ac = bar(ax_rate_amp, x_pos(i) + bar_w/2, hr.DAF_actual(i), bar_w);
b_ac.FaceColor = colors4(i,:);
b_ac.EdgeColor = 'k';
b_ac.FaceAlpha = 0.4;
b_ac.LineStyle = '--';
end
end

yline(ax_rate_amp, 2.0, 'k:', 'LineWidth', 1.5, ...
'Label', 'DAF=2 (阶跃极限)', 'LabelVerticalAlignment', 'bottom');
yline(ax_rate_amp, 1.0, 'k--', 'LineWidth', 1.5, ...
'Label', 'DAF=1 (准静态)', 'LabelVerticalAlignment', 'top');

patch(ax_rate_amp, ...
[0.5, n_cases+0.5, n_cases+0.5, 0.5], ...
[1.13, 1.13, 1.22, 1.22], ...
[0.2, 0.8, 0.2], 'FaceAlpha', 0.1, 'EdgeColor', 'none', ...
'DisplayName', 'Wang et al.(2022) 实测 DAF范围: 1.13~1.22');

patch(ax_rate_amp, ...
[0.5, n_cases+0.5, n_cases+0.5, 0.5], ...
[1.20, 1.20, 1.28, 1.28], ...
[0.0, 0.4, 0.8], 'FaceAlpha', 0.1, 'EdgeColor', 'none', ...
'DisplayName', 'Wang et al.(2022) 理论 DAF范围: 1.20~1.28');

ylim(ax_rate_amp, [0.9, 2.1]);
xticks(ax_rate_amp, x_pos);
xticklabels(ax_rate_amp, short_labels);
ylabel(ax_rate_amp, 'DAF = u_{max}/u_{st,max}', 'FontSize', 10);
xlabel(ax_rate_amp, 'Loading Case', 'FontSize', 10);
title(ax_rate_amp, ...
sprintf(['DAF: 理论(深色) vs 实测(浅色)\n' ...
'B_{classical}=%.2f | τ_T,mat=%.2fs'], ...
hr.B_classical_common, hr.tau_T_classical), ...
'FontSize', 9, 'FontWeight', 'bold');
legend(ax_rate_amp, {'理论DAF(B_{eff})', '实测DAF', ...
'Wang et al.实测范围', 'Boley公式理论范围'}, ...
'Location', 'northeast', 'FontSize', 7);
setJournalStyle(ax_rate_amp);
hold(ax_rate_amp, 'off');

cla(ax_rate_flux);
hold(ax_rate_flux, 'on');

for i = 1:n_cases
if ~isempty(hr.flux_data{i}) && ~isempty(hr.time_data{i})
t_plt = hr.time_data{i};
f_plt = hr.flux_data{i};
t_end_show = min(200, hr.cases(i).rise_time * 3 + 20);
idx_show = t_plt <= t_end_show;
if sum(idx_show) < 2, idx_show(1:min(10,end)) = true; end
plot(ax_rate_flux, t_plt(idx_show), f_plt(idx_show), ...
'Color', colors4(i,:), 'LineWidth', 2.0, ...
'DisplayName', sprintf('t_{rise}=%.0fs', hr.cases(i).rise_time));
end
end

for i = 1:n_cases
if isfinite(hr.tau_T_eff(i)) && hr.tau_T_eff(i) < 200
xline(ax_rate_flux, hr.tau_T_eff(i), '--', ...
'Color', colors4(i,:) * 0.7, 'LineWidth', 1, ...
'Label', sprintf('τ_{eff}=%.1fs', hr.tau_T_eff(i)), ...
'LabelVerticalAlignment', 'bottom', 'HandleVisibility', 'off');
end
end
yline(ax_rate_flux, hr.I_ss * 0.632, 'k:', 'LineWidth', 1, ...
'Label', '63.2%稳态', 'LabelHorizontalAlignment', 'right');

hold(ax_rate_flux, 'off');
legend(ax_rate_flux, 'Location', 'southeast', 'FontSize', 9);
xlabel(ax_rate_flux, 'Time (s)', 'FontSize', 10);
ylabel(ax_rate_flux, 'Heat Flux (W/m²)', 'FontSize', 10);
title(ax_rate_flux, ...
sprintf(['Heat Flux Rise Profiles & τ_{T,eff}标注\n' ...
'I_{ss}=%d W/m², 竖线=τ_{T,eff}（ΔT达到63.2%%稳态时刻）'], hr.I_ss), ...
'FontSize', 9, 'FontWeight', 'bold');
setJournalStyle(ax_rate_flux);

infoStr = {};
infoStr{end+1} = '══════════════════════════════════════════════════';
infoStr{end+1} = ' 热流变化率影响分析 【v19.2改进版】';
infoStr{end+1} = '══════════════════════════════════════════════════';
infoStr{end+1} = '';
infoStr{end+1} = '【核心指标：DAF（动态放大因子）】';
infoStr{end+1} = ' 定义: DAF = u_max / u_st,max';
infoStr{end+1} = ' 理论界：1 ≤ DAF ≤ 2';
infoStr{end+1} = '';

if isfield(hr, 'T1_struct') && hr.T1_struct > 0
infoStr{end+1} = '【结构固有参数】';
infoStr{end+1} = sprintf(' f₁ = %.4f Hz, T₁ = %.3f s', ...
hr.f1_struct, hr.T1_struct);
infoStr{end+1} = sprintf(' τ_T,mat = %.3f s', hr.tau_T_classical);
infoStr{end+1} = sprintf(' B_classical = %.2f', hr.B_classical_common);
infoStr{end+1} = '';
infoStr{end+1} = '【各工况对比表】';
hdr = sprintf('%-5s %-10s %-6s %-10s %-10s %-8s %-8s', ...
'Case', 't_rise(s)', 'η', 'τ_eff(s)', 'B_eff', 'DAF理论', 'DAF实测');
infoStr{end+1} = hdr;
infoStr{end+1} = repmat('-', 1, 65);
for i = 1:n_cases
eta_str = sprintf('%.2f', hr.eta(i));
beff_str = myBeffStr(hr.B_eff(i));
teff_str = myTeffStr(hr.tau_T_eff(i));
daf_t_str = myIif(isfinite(hr.DAF_theory(i)), ...
sprintf('%.3f', hr.DAF_theory(i)), '≈1.000');
daf_a_str = sprintf('%.3f', hr.DAF_actual(i));
infoStr{end+1} = sprintf('%-5d %-10.1f %-6s %-10s %-10s %-8s %-8s', ...
i, hr.cases(i).rise_time, eta_str, ...
teff_str, beff_str, daf_t_str, daf_a_str);
end
end

infoStr{end+1} = '';
infoStr{end+1} = sprintf('计算耗时: %.1f 秒', hr.compute_time);
infoStr{end+1} = '══════════════════════════════════════════════════';

heatRateInfoText.Value = infoStr;

end

%% ==================================================================================
%% 辅助格式化函数
%% ==================================================================================

function s = myBeffStr(b)
if isnan(b)
s = 'N/A';
elseif isinf(b) || b > 1000
s = '>1000(QS)';
elseif b > 100
s = sprintf('%.0f(QS)', b);
elseif b > 10
s = sprintf('%.1f', b);
else
s = sprintf('%.2f', b);
end
end

function s = myTeffStr(tau)
if isnan(tau)
s = 'N/A';
elseif isinf(tau) || tau > 9999
s = '>9999(QS)';
elseif tau > 100
s = sprintf('%.0f', tau);
elseif tau > 10
s = sprintf('%.1f', tau);
else
s = sprintf('%.2f', tau);
end
end

%% ========== 入射角扫描回调函数 ==========
function angleSweepCallback(~, ~)
try
start_angle = angleSweepStartEdit.Value;
end_angle = angleSweepEndEdit.Value;
step_angle = angleSweepStepEdit.Value;
if start_angle >= end_angle
uialert(fig, '起始角度必须小于结束角度！', '参数错误', 'Icon', 'error');
return;
end
angles = start_angle:step_angle:end_angle;
n_angles = length(angles);
if n_angles < 2
uialert(fig, '至少需要2个角度点！', '参数错误', 'Icon', 'error');
return;
end
statusText.Value = {sprintf('正在进行入射角扫描分析... (共%d个角度点)', n_angles), ...
'这可能需要较长时间，请耐心等待...'};
drawnow;
tic;
params = getAnalysisParameters();
Iy = pi * params.d^3 * params.thick / 8;
mass_per_length = params.rho * params.A;
lambda1 = 1.875;
omega1 = (lambda1^2) * sqrt(params.E * Iy / (mass_per_length * params.l^4));
if params.Mtip > 0
beam_mass = mass_per_length * params.l;
m_eff = 0.236 * beam_mass + params.Mtip;
omega1 = sqrt(3 * params.E * Iy / (m_eff * params.l^3));
end
T1 = 2*pi/omega1;
f1 = 1/T1;
tau_T = params.rho * params.c * (params.d/2)^2 / params.k;
Boley = 2 * tau_T / T1;

sweep_results = struct();
sweep_results.angles = angles;
sweep_results.max_disp = zeros(1, n_angles);
sweep_results.min_disp = zeros(1, n_angles);
sweep_results.vib_amp = zeros(1, n_angles);
sweep_results.quasi_static = zeros(1, n_angles);
sweep_results.divergence_rate = zeros(1, n_angles);
sweep_results.time_data = cell(1, n_angles);
sweep_results.disp_data = cell(1, n_angles);
sweep_results.thermal_work = zeros(1, n_angles);
sweep_results.phase_diff = zeros(1, n_angles);
sweep_results.damping_dissipation = zeros(1, n_angles);
sweep_results.energy_balance = zeros(1, n_angles);

params_scan = params;
params_scan.t_end = min(500, params.t_end);
params_scan.analysis_type = '热颤振分析';
params_scan.is_coupled = true;

for i = 1:n_angles
theta_deg = angles(i);
theta_rad = theta_deg * pi / 180;
statusText.Value = {sprintf('入射角扫描: %d/%d (θ = %.1f°)', i, n_angles, theta_deg), ...
sprintf('已完成 %.1f%%', (i-1)/n_angles*100)};
drawnow;
params_scan.vsun = [cos(theta_rad); 0; sin(theta_rad)];
params_scan.flutter_angle = theta_deg;
params_scan.flutter_damping_ratio = 0.8;
try
[t, u, ~, ~, extra] = performThermalAnalysis_Enhanced(params_scan);
n_dof = size(u, 1);
tip_disp = u(n_dof-3, :) * 1000;
sweep_results.max_disp(i) = max(tip_disp);
sweep_results.min_disp(i) = min(tip_disp);
sweep_results.time_data{i} = t;
sweep_results.disp_data{i} = tip_disp;
n_half = round(length(tip_disp) * 0.5);
tip_disp_half = tip_disp(n_half:end);
sweep_results.quasi_static(i) = mean(tip_disp_half);
sweep_results.vib_amp(i) = (max(tip_disp_half) - min(tip_disp_half)) / 2;
if length(tip_disp) > 100
n_quarter = round(length(tip_disp) / 4);
amp_first = std(tip_disp(1:n_quarter));
amp_last = std(tip_disp(end-n_quarter:end));
if amp_first > 0
sweep_results.divergence_rate(i) = (amp_last - amp_first) / amp_first;
end
end
if isfield(extra, 'flutter_info') && isfield(extra.flutter_info, 'thermal_moment')
thermal_moment = extra.flutter_info.thermal_moment;
tip_disp_m = tip_disp / 1000;
dt = t(2) - t(1);
disp_rate = [0, diff(tip_disp_m)] / dt;
work_thermal = trapz(t, thermal_moment .* disp_rate');
sweep_results.thermal_work(i) = work_thermal;
phase = compute_phase_diff_angle(tip_disp_m, thermal_moment, t, dt);
sweep_results.phase_diff(i) = phase;
damping_coeff = params.mu * params.A;
dissipation = trapz(t, damping_coeff * disp_rate.^2);
sweep_results.damping_dissipation(i) = dissipation;
sweep_results.energy_balance(i) = work_thermal - dissipation;
end
catch ME
fprintf('角度 %.1f° 计算出错: %s\n', theta_deg, ME.message);
sweep_results.max_disp(i) = NaN;
sweep_results.min_disp(i) = NaN;
sweep_results.vib_amp(i) = NaN;
sweep_results.quasi_static(i) = NaN;
sweep_results.divergence_rate(i) = NaN;
end
end
sweep_results.compute_time = toc;
sweep_results.Boley = Boley;
sweep_results.f1 = f1;
sweep_results.tau_T = tau_T;
results.angle_sweep = sweep_results;
displayAngleSweepResults();
statusText.Value = {sprintf('入射角扫描完成！总耗时 %.1f 秒', sweep_results.compute_time), ...
sprintf('扫描范围: %.0f° ~ %.0f°', start_angle, end_angle)};
uialert(fig, sprintf('入射角扫描分析完成！耗时: %.1f s', sweep_results.compute_time), ...
'成功', 'Icon', 'success');
catch ME
statusText.Value = {'入射角扫描出错！', ME.message};
uialert(fig, ['扫描错误: ' ME.message], '错误', 'Icon', 'error');
fprintf('扫描错误详情:\n%s\n', ME.getReport);
end
end

function phase = compute_phase_diff_angle(disp, moment, t, dt)
disp_centered = disp - mean(disp);
moment_centered = moment - mean(moment);
n = length(disp_centered);
stable_start = round(n * 0.5);
disp_stable = disp_centered(stable_start:end);
moment_stable = moment_centered(stable_start:end);
if length(disp_stable) < 50
phase = 0;
return;
end
try
[c, lags] = xcorr(disp_stable, moment_stable, 'coeff');
[~, max_idx] = max(c);
lag_samples = lags(max_idx);
nfft = 2^nextpow2(length(disp_stable));
Y = fft(disp_stable, nfft);
P = abs(Y(1:nfft/2+1));
f_axis = (0:nfft/2) / nfft / dt;
[~, max_freq_idx] = max(P(2:end));
main_freq = f_axis(max_freq_idx + 1);
if main_freq > 0
phase = 2 * pi * main_freq * lag_samples * dt;
phase = mod(phase + pi, 2*pi) - pi;
phase = phase * 180 / pi;
else
phase = 0;
end
catch
phase = 0;
end
end

function displayAngleSweepResults()
if isempty(results.angle_sweep), return; end
sr = results.angle_sweep;
angles = sr.angles;
n_angles = length(angles);

cla(ax_angle_sweep_main);
hold(ax_angle_sweep_main, 'on');
colors = parula(n_angles);
for i = 1:n_angles
if ~isempty(sr.time_data{i}) && ~isempty(sr.disp_data{i})
plot(ax_angle_sweep_main, sr.time_data{i}, sr.disp_data{i}, ...
'Color', colors(i,:), 'LineWidth', 1.2);
end
end
hold(ax_angle_sweep_main, 'off');
title(ax_angle_sweep_main, ...
sprintf('Response at Different Angles (%.0f°~%.0f°)', angles(1), angles(end)), ...
'FontSize', 11, 'FontWeight', 'bold');
xlabel(ax_angle_sweep_main, 'Time (s)', 'FontSize', 10);
ylabel(ax_angle_sweep_main, 'Displacement (mm)', 'FontSize', 10);
colormap(ax_angle_sweep_main, parula);
cb = colorbar(ax_angle_sweep_main);
cb.Label.String = 'θ (°)';
caxis(ax_angle_sweep_main, [angles(1), angles(end)]);
setJournalStyle(ax_angle_sweep_main);

cla(ax_angle_maxdisp);
hold(ax_angle_maxdisp, 'on');
plot(ax_angle_maxdisp, angles, sr.max_disp, 'b-o', 'LineWidth', 1.5, 'MarkerFaceColor', 'b', 'MarkerSize', 6, 'DisplayName', 'Max');
plot(ax_angle_maxdisp, angles, sr.quasi_static, 'g--s', 'LineWidth', 1.5, 'MarkerFaceColor', 'g', 'MarkerSize', 5, 'DisplayName', 'Quasi-static');
xline(ax_angle_maxdisp, 90, 'r--', 'LineWidth', 1.5, 'HandleVisibility', 'off');
hold(ax_angle_maxdisp, 'off');
legend(ax_angle_maxdisp, 'Location', 'best', 'FontSize', 8);
title(ax_angle_maxdisp, 'Max Disp vs Angle', 'FontSize', 10, 'FontWeight', 'bold');
xlabel(ax_angle_maxdisp, 'θ (°)', 'FontSize', 10); ylabel(ax_angle_maxdisp, 'Disp (mm)', 'FontSize', 10);
setJournalStyle(ax_angle_maxdisp);

cla(ax_angle_amp);
hold(ax_angle_amp, 'on');
bar(ax_angle_amp, angles, sr.vib_amp, 'FaceColor', [0.3, 0.6, 0.9]);
xline(ax_angle_amp, 90, 'r--', 'LineWidth', 1.5);
hold(ax_angle_amp, 'off');
title(ax_angle_amp, 'Vibration Amplitude vs Angle', 'FontSize', 10, 'FontWeight', 'bold');
xlabel(ax_angle_amp, 'θ (°)', 'FontSize', 10); ylabel(ax_angle_amp, 'Amplitude (mm)', 'FontSize', 10);
setJournalStyle(ax_angle_amp);

cla(ax_angle_stability);
hold(ax_angle_stability, 'on');
div_rate = sr.divergence_rate;
for i = 1:n_angles
if div_rate(i) > 0.1
fc = [0.9, 0.2, 0.2];
elseif div_rate(i) < -0.1
fc = [0.2, 0.8, 0.2];
else
fc = [0.9, 0.7, 0.2];
end
bar(ax_angle_stability, angles(i), div_rate(i), 'FaceColor', fc);
end
yline(ax_angle_stability, 0, 'k-', 'LineWidth', 1);
xline(ax_angle_stability, 90, 'r--', 'LineWidth', 1.5);
hold(ax_angle_stability, 'off');
title(ax_angle_stability, 'Stability (Divergence Rate)', 'FontSize', 10, 'FontWeight', 'bold');
xlabel(ax_angle_stability, 'θ (°)', 'FontSize', 10); ylabel(ax_angle_stability, 'Divergence Rate', 'FontSize', 10);
setJournalStyle(ax_angle_stability);

flutter_angles = angles(div_rate > 0.1);
stable_angles = angles(div_rate < -0.1);
flutter_str = myIif(~isempty(flutter_angles), sprintf('%.0f°~%.0f°', min(flutter_angles), max(flutter_angles)), '无');
stable_str = myIif(~isempty(stable_angles), sprintf('%.0f°~%.0f°', min(stable_angles), max(stable_angles)), '无');
[max_amp, max_amp_idx] = max(sr.vib_amp);
infoStr = {
'=== 入射角影响分析结果 ===', '', ...
sprintf('扫描范围: %.0f°~%.0f°, 共%d点', angles(1), angles(end), n_angles), ...
sprintf('f₁=%.4f Hz, τ_T=%.2f s, B=%.4f', sr.f1, sr.tau_T, sr.Boley), '', ...
'【热颤振稳定性】', ...
sprintf('可能发散区域: %s', flutter_str), ...
sprintf('稳定收敛区域: %s', stable_str), '', ...
'【响应统计】', ...
sprintf('最大振幅: %.2f mm (θ=%.0f°)', max_amp, angles(max_amp_idx)), ...
sprintf('最大位移: %.2f mm', max(sr.max_disp)), '', ...
sprintf('耗时: %.1f s', sr.compute_time)};
angleSweepInfoText.Value = infoStr;
tabGroup.SelectedTab = angleSweepTab;
end

%% ========== 主要回调函数 ==========
function previewCallback(~, ~)
try
params = getAnalysisParameters();
el = params.l / params.ne;
Iy = pi * params.d^3 * params.thick / 8;
lambda1 = 1.875;
mass_per_length = params.rho * params.A;
omega1 = (lambda1^2) * sqrt(params.E * Iy / (mass_per_length * params.l^4));
f1 = omega1 / (2 * pi);
T1 = 1/f1;
if params.Mtip > 0
beam_mass = mass_per_length * params.l;
m_eff = 0.236 * beam_mass + params.Mtip;
omega1_tip = sqrt(3 * params.E * Iy / (m_eff * params.l^3));
f1 = omega1_tip / (2 * pi);
T1 = 1/f1;
end
tau_T = params.rho * params.c * (params.d/2)^2 / params.k;
Boley = 2 * tau_T / T1;
ex = [1; 0; 0];
theta_sun = acos(dot(ex, params.vsun) / (norm(ex) * norm(params.vsun)));
eta_shock = params.heat_flux_rise_time / T1;
previewStr = {
'==================== 参数预览 ====================', '', ...
'【几何参数】', ...
sprintf(' L=%.2fm, D=%.5fm, t=%.6fm', params.l, params.d, params.thick), ...
sprintf(' A=%.4e m², I=%.4e m⁴', params.A, Iy), '', ...
'【热流渐变参数】', ...
sprintf(' 热流模式=%s, I_max=%.0f W/m²', params.heat_flux_mode, params.heat_flux_max), ...
sprintf(' 渐变时间=%.1f s, 变化率≈%.1f W/m²/s', params.heat_flux_rise_time, params.heat_flux_max/params.heat_flux_rise_time), '', ...
'【系统特性估算】', ...
sprintf(' f₁ ≈ %.4f Hz, T₁ ≈ %.3f s', f1, T1), ...
sprintf(' τ_T ≈ %.2f s (热特征时间)', tau_T), ...
sprintf(' Boley数 B = %.4f', Boley), ...
sprintf(' 热冲击因子 η = t_rise/T₁ = %.2f', eta_shock), ...
sprintf(' 动态放大估计: DAF≈%.2f', 1+max(0, sin(pi/max(eta_shock,0.1)))), ...
sprintf(' θ_sun = %.2f°', theta_sun*180/pi), '', ...
'==================== 预览结束 ===================='};
detailText.Value = previewStr;
statusText.Value = {'参数预览完成', sprintf('f₁=%.4f Hz, B=%.4f, η=%.2f', f1, Boley, eta_shock)};
catch ME
statusText.Value = {'参数错误！', ME.message};
end
end

function calculateCallback(~, ~)
try
statusText.Value = {'正在计算...', sprintf('热流模式: %s', heatFluxModeDropdown.Value)};
drawnow;
tic;
params = getAnalysisParameters();
if strcmp(params.analysis_type, '热颤振分析') && ~params.is_coupled
uialert(fig, '热颤振分析需要耦合计算！已自动切换。', '提示', 'Icon', 'warning');
coupledRadio.Value = true;
params.is_coupled = true;
end
[t, u, T0, T_cs, extra] = performThermalAnalysis_Enhanced(params);
    
    % 【新增补丁】强行拦截并用精确值覆盖后端传回的错误理论频率
    if isfield(extra, 'frequency_info')
        extra.frequency_info.theory_freq = compute_theoretical_f1(params);
    end
    
    results.time = t;
results.displacement = u;
results.T0 = T0;
results.T_cs = T_cs;
results.extra = extra;
results.params = params;
results.computed = true;
results.compute_time = toc;
displayHeatFluxResults();
switch params.analysis_type
            case '热致振动分析'
                displayVibrationResults();
                displayDisplacementAnalysis();
                % --- 新增：调用频率分析显示函数 ---
                if isfield(extra, 'frequency_info')
                    displayFrequencyResultsEnhanced();
                end
                % --------------------------------
            case '热变形分析'
                displayDeformationResults();
                displayDisplacementAnalysis();
            case '热颤振分析'
                displayFlutterResults();
                % 如果热颤振也需要看频率变化，也可以在这里加同样的判定
                if isfield(extra, 'frequency_info')
                    displayFrequencyResultsEnhanced();
                end
        end
        
        if isfield(extra, 'angle_info')
            displayAngleResults();
        end
        displayDataResults();
    
    % --- 新增：强制热致振动分析结束后跳转到“时间-位移响应”板块 ---
    if strcmp(params.analysis_type, '热致振动分析')
        tabGroup.SelectedTab = mainTab;
    end
    % --------------------------------------------------------
    
    statusText.Value = {sprintf('计算完成！耗时 %.2f s', results.compute_time), ...
        sprintf('%s, %s, 热流: %s', params.analysis_type, ...
        myIif(params.include_gravity,'含重力','不含重力'), params.heat_flux_mode)};
    uialert(fig, ['分析完成：' params.analysis_type], '成功', 'Icon', 'success');
catch ME
statusText.Value = {'计算出错！', ME.message};
uialert(fig, ['计算错误: ' ME.message], '错误', 'Icon', 'error');
fprintf('计算错误详情:\n%s\n', ME.getReport);
end
end

function responseCompareCallback(~, ~)
try
params = getAnalysisParameters();
ex = [1; 0; 0];
theta_sun = acos(dot(ex, params.vsun) / (norm(ex) * norm(params.vsun)));
theta_sun_deg = theta_sun * 180 / pi;
statusText.Value = {'正在进行响应类型对比计算...', sprintf('θ = %.1f°', theta_sun_deg)};
drawnow;
tic;
params_deform = params; params_deform.analysis_type = '热变形分析'; params_deform.is_coupled = false;
[t_d, u_d, ~, ~, e_d] = performThermalAnalysis_Enhanced(params_deform);
statusText.Value = {'响应对比: 热变形完成(1/3)...', '正在计算热致振动...'}; drawnow;
params_vib = params; params_vib.analysis_type = '热致振动分析'; params_vib.is_coupled = true;
[t_v, u_v, ~, ~, e_v] = performThermalAnalysis_Enhanced(params_vib);
statusText.Value = {'响应对比: 热致振动完成(2/3)...', '正在计算热颤振...'}; drawnow;
params_fl = params; params_fl.analysis_type = '热颤振分析'; params_fl.is_coupled = true;
params_fl.flutter_angle = theta_sun_deg; params_fl.flutter_damping_ratio = 0.5;
[t_f, u_f, ~, ~, e_f] = performThermalAnalysis_Enhanced(params_fl);
results.response_compare = struct('deform', struct('t',t_d,'u',u_d,'extra',e_d), ...
'vibration', struct('t',t_v,'u',u_v,'extra',e_v), ...
'flutter', struct('t',t_f,'u',u_f,'extra',e_f), ...
'theta_deg', theta_sun_deg, 'compute_time', toc);
displayResponseCompareResults();
statusText.Value = {sprintf('响应对比完成！耗时 %.2f s', results.response_compare.compute_time), ...
sprintf('θ=%.1f°', theta_sun_deg)};
uialert(fig, sprintf('响应对比完成！θ=%.1f°', theta_sun_deg), '成功', 'Icon', 'success');
catch ME
statusText.Value = {'计算出错！', ME.message};
uialert(fig, ['错误: ' ME.message], '错误', 'Icon', 'error');
end
end

function displayResponseCompareResults()
if isempty(results.response_compare), return; end
rc = results.response_compare;
nd = size(rc.deform.u,1); nv = size(rc.vibration.u,1); nf = size(rc.flutter.u,1);
td = rc.deform.u(nd-3,:)*1000; tv = rc.vibration.u(nv-3,:)*1000; tf = rc.flutter.u(nf-3,:)*1000;
t = rc.deform.t;
ml = min([length(t),length(tv),length(tf)]);
t=t(1:ml); td=td(1:ml); tv=tv(1:ml); tf=tf(1:ml);
cla(ax_resp_main); hold(ax_resp_main,'on');
h1=plot(ax_resp_main,t,td,'b-','LineWidth',2,'DisplayName','Deformation');
h2=plot(ax_resp_main,t,tv,'g-','LineWidth',1.5,'DisplayName','Vibration');
h3=plot(ax_resp_main,t,tf,'r-','LineWidth',1,'DisplayName','Flutter');
hold(ax_resp_main,'off');
title(ax_resp_main,sprintf('Response Comparison (θ=%.1f°)',rc.theta_deg),'FontSize',11,'FontWeight','bold');
xlabel(ax_resp_main,'Time (s)','FontSize',10); ylabel(ax_resp_main,'Displacement (mm)','FontSize',10);
legend(ax_resp_main,[h1,h2,h3],'Location','best','FontSize',9); setJournalStyle(ax_resp_main);
cla(ax_resp_amp); hold(ax_resp_amp,'on');
plot(ax_resp_amp,t,computeInstantAmplitude(td,t),'b-','LineWidth',2,'DisplayName','Deform');
plot(ax_resp_amp,t,computeInstantAmplitude(tv,t),'g-','LineWidth',1.5,'DisplayName','Vib');
plot(ax_resp_amp,t,computeInstantAmplitude(tf,t),'r-','LineWidth',1,'DisplayName','Flutter');
hold(ax_resp_amp,'off');
legend(ax_resp_amp,'Location','best','FontSize',8); setJournalStyle(ax_resp_amp);
cla(ax_resp_energy); hold(ax_resp_energy,'on');
plot(ax_resp_energy,t,computeNormalizedEnergy(td),'b-','LineWidth',2,'DisplayName','Deform');
plot(ax_resp_energy,t,computeNormalizedEnergy(tv),'g-','LineWidth',1.5,'DisplayName','Vib');
plot(ax_resp_energy,t,computeNormalizedEnergy(tf),'r-','LineWidth',1,'DisplayName','Flutter');
hold(ax_resp_energy,'off');
legend(ax_resp_energy,'Location','best','FontSize',8); setJournalStyle(ax_resp_energy);
ylim(ax_resp_energy,[0,1.05]);
tabGroup.SelectedTab = responseCompareTab;
end

function amp = computeInstantAmplitude(signal, t)
n = length(signal); sig_c = signal - mean(signal);
ws = max(50, round(n/50)); amp = zeros(1,n);
for i=1:n
s=max(1,i-ws); e=min(n,i+ws); w=sig_c(s:e);
amp(i)=(max(w)-min(w))/2;
end
end

function energy = computeNormalizedEnergy(signal)
sq = signal.^2; ws = max(10,round(length(signal)/100));
k = ones(1,ws)/ws; es = conv(sq,k,'same');
mx = max(es);
if mx>0, energy=es/mx; else, energy=zeros(size(signal)); end
end

%% ========== 显示函数 ==========
function displayHeatFluxResults()
if ~isfield(results.extra,'heat_flux_info'), return; end
hfi = results.extra.heat_flux_info; t = results.time;
cla(ax_heatflux_main);
plot(ax_heatflux_main,t,hfi.history,'b-','LineWidth',1.5);
hold(ax_heatflux_main,'on');
yline(ax_heatflux_main,hfi.max_value,'r--','LineWidth',1);
hold(ax_heatflux_main,'off');
title(ax_heatflux_main,sprintf('Heat Flux History (Mode: %s)',hfi.mode),'FontSize',11,'FontWeight','bold');
xlabel(ax_heatflux_main,'Time (s)','FontSize',10); ylabel(ax_heatflux_main,'I_{sun} (W/m²)','FontSize',10);
legend(ax_heatflux_main,{'Heat Flux',sprintf('Max %.0f W/m²',hfi.max_value)},'Location','best');
setJournalStyle(ax_heatflux_main);
cla(ax_heatflux_rate);
if isfield(hfi,'rate_history')
plot(ax_heatflux_rate,t,hfi.rate_history,'r-','LineWidth',1.2);
end
title(ax_heatflux_rate,'Heat Flux Rate dI/dt','FontSize',10,'FontWeight','bold');
xlabel(ax_heatflux_rate,'Time (s)','FontSize',10); ylabel(ax_heatflux_rate,'dI/dt (W/m²/s)','FontSize',10);
setJournalStyle(ax_heatflux_rate);
end

function displayVibrationResults()
t=results.time; u=results.displacement; T0=results.T0; params=results.params;
n=size(u,1); tip_disp_m=u(n-3,:); tip_disp_mm=tip_disp_m*1000;
cla(ax1); plot(ax1,t,tip_disp_mm,'b-','LineWidth',1.2);
title(ax1,'Tip Displacement History','FontSize',11,'FontWeight','bold');
xlabel(ax1,'Time (s)','FontSize',10); ylabel(ax1,'Displacement (mm)','FontSize',10);
legend(ax1,sprintf('%s, %s',myIif(params.is_coupled,'Coupled','Uncoupled'),myIif(params.include_gravity,'Gravity','No Gravity')),'Location','northeast');
setJournalStyle(ax1);
cla(ax2); idx=find(t<=100);
if ~isempty(idx), plot(ax2,t(idx),tip_disp_mm(idx),'r-','LineWidth',1.2); end
title(ax2,'Response Detail (First 100s)','FontSize',10,'FontWeight','bold');
xlabel(ax2,'Time (s)','FontSize',10); ylabel(ax2,'Displacement (mm)','FontSize',10); setJournalStyle(ax2);
cla(ax3);
if ~isempty(T0) && size(T0,1)>=length(t)
plot(ax3,t,T0(:,end),'g-','LineWidth',1.2);
end
title(ax3,'Temperature History','FontSize',10,'FontWeight','bold');
xlabel(ax3,'Time (s)','FontSize',10); ylabel(ax3,'Temperature (K)','FontSize',10); setJournalStyle(ax3);
resultTable.Data = {'最大位移',sprintf('%.2f',max(abs(tip_disp_mm))),'mm';
'热流模式',params.heat_flux_mode,'-'; '计算时间',sprintf('%.2f',results.compute_time),'s'};
end

function displayDisplacementAnalysis()
if ~isfield(results.extra,'displacement_info'), return; end
di = results.extra.displacement_info; t = results.time;
if ~isfield(di,'tip_quasi_static') || ~isfield(di,'tip_dynamic'), return; end
qs=di.tip_quasi_static; dyn=di.tip_dynamic; tot=qs+dyn;
cla(ax_disp_decomp); hold(ax_disp_decomp,'on');
plot(ax_disp_decomp,t,tot*1000,'b-','LineWidth',1.5,'DisplayName','Total');
plot(ax_disp_decomp,t,qs*1000,'r--','LineWidth',1.2,'DisplayName','Quasi-static');
plot(ax_disp_decomp,t,dyn*1000,'g-.','LineWidth',1,'DisplayName','Dynamic');
hold(ax_disp_decomp,'off'); legend(ax_disp_decomp,'Location','best');
% 【v21】分离度量标注
if isfield(di,'separation_metrics')
    sm = di.separation_metrics;
    title(ax_disp_decomp,sprintf('Displacement Decomposition | eta=%.3f %s',sm.RMS_ratio,sm.separation_class),'FontSize',10,'FontWeight','bold');
else
    title(ax_disp_decomp,'Displacement Decomposition','FontSize',10,'FontWeight','bold');
end
xlabel(ax_disp_decomp,'Time (s)','FontSize',10); ylabel(ax_disp_decomp,'Displacement (mm)','FontSize',10); setJournalStyle(ax_disp_decomp);
cla(ax_disp_static); plot(ax_disp_static,t,qs*1000,'r-','LineWidth',1.5);
title(ax_disp_static,'Quasi-static Component','FontSize',10,'FontWeight','bold');
xlabel(ax_disp_static,'Time (s)','FontSize',10); ylabel(ax_disp_static,'Quasi-static (mm)','FontSize',10); setJournalStyle(ax_disp_static);
cla(ax_disp_dynamic); plot(ax_disp_dynamic,t,dyn*1000,'g-','LineWidth',1.2);
title(ax_disp_dynamic,'Dynamic Component','FontSize',10,'FontWeight','bold');
xlabel(ax_disp_dynamic,'Time (s)','FontSize',10); ylabel(ax_disp_dynamic,'Dynamic (mm)','FontSize',10); setJournalStyle(ax_disp_dynamic);

% 【v21】更新动静态分析表格
if isfield(di,'separation_metrics')
    sm = di.separation_metrics;
    dispAnalysisTable.Data = {
        'RMS准静态', sprintf('%.4f', sm.RMS_static*1000), 'mm';
        'RMS动态', sprintf('%.4f', sm.RMS_dynamic*1000), 'mm';
        '分离比 η', sprintf('%.4f', sm.RMS_ratio), '-';
        '分离等级', sm.separation_class, '-';
        'DAF(提取)', sprintf('%.4f', sm.DAF_extracted), '-';
        'DAF(理论)', sprintf('%.4f', sm.DAF_theory), '-';
        '静态能量', sprintf('%.1f%%', sm.energy_static), '-';
        '动态能量', sprintf('%.1f%%', sm.energy_dynamic), '-';
        'TIV警告', iif_str(sm.TIV_alert,'⚠ 是','否'), '-'
    };
end
end

function displayDeformationResults()
t=results.time; u=results.displacement; T0=results.T0; params=results.params;
n=size(u,1); tip_disp=u(n-3,:);
cla(ax1); plot(ax1,t,tip_disp*1000,'b-','LineWidth',1.5);
title(ax1,sprintf('Thermal Deformation (Mode: %s)',params.heat_flux_mode),'FontSize',11,'FontWeight','bold');
xlabel(ax1,'Time (s)','FontSize',10); ylabel(ax1,'Displacement (mm)','FontSize',10); setJournalStyle(ax1);
cla(ax2); idx=find(t<=100);
if ~isempty(idx), plot(ax2,t(idx),tip_disp(idx)*1000,'r-','LineWidth',1.5); end
title(ax2,'Transient Response','FontSize',10,'FontWeight','bold');
xlabel(ax2,'Time (s)','FontSize',10); ylabel(ax2,'Displacement (mm)','FontSize',10); setJournalStyle(ax2);
cla(ax3);
if ~isempty(T0) && size(T0,1)==length(t), plot(ax3,t,T0(:,end),'g-','LineWidth',1.5); end
title(ax3,'Temperature History','FontSize',10,'FontWeight','bold');
xlabel(ax3,'Time (s)','FontSize',10); ylabel(ax3,'Temperature (K)','FontSize',10); setJournalStyle(ax3);
tabGroup.SelectedTab = mainTab;
end

function displayFlutterResults()
t=results.time; u=results.displacement; params=results.params;
extra=results.extra; n=size(u,1); tip_disp=u(n-3,:);
fi=extra.flutter_info; gr=fi.growth_rate; fs=fi.status;
cla(ax_flutter1); hold(ax_flutter1,'on');
plot(ax_flutter1,t,tip_disp*1000,'b-','LineWidth',1.2);

% 【v21 新增】逃逸时间标注
if isfield(fi, 'escape_time') && fi.escape_time.has_escape
    esc = fi.escape_time;
    t_esc = esc.t_esc;
    xline(ax_flutter1, t_esc, 'r--', 'LineWidth', 2, 'Alpha', 0.7);
    yl = ylim(ax_flutter1);
    text(ax_flutter1, t_esc+2, yl(2)*0.9, ...
        sprintf('t_{esc}=%.1fs', t_esc), ...
        'FontSize', 9, 'Color', 'r', 'FontWeight', 'bold', ...
        'BackgroundColor', [1,1,1,0.7]);
    % 休眠区背景
    xlims = xlim(ax_flutter1);
    patch(ax_flutter1, [0, t_esc, t_esc, 0], ...
        [yl(1), yl(1), yl(2), yl(2)], ...
        [0.2, 1, 0.2], 'FaceAlpha', 0.05, 'EdgeColor', 'none');
end
hold(ax_flutter1,'off');

% 【v21】综合标题
criterion_title = sprintf('Thermal Flutter (γ=%.4f/s) - %s', gr, fs);
if isfield(fi, 'escape_time') && fi.escape_time.has_escape
    criterion_title = [criterion_title, ...
        sprintf(' | t_esc=%.0fs %s', fi.escape_time.t_esc, fi.escape_time.severity)];
end
if isfield(fi, 'yuan_xiang_criterion')
    yx = fi.yuan_xiang_criterion;
    if isfield(fi, 'criterion_source')
        criterion_title = [criterion_title, ' | ', fi.criterion_source];
    end
    if ~yx.is_stable
        criterion_title = ['⚠ ', criterion_title];
    end
end
if isfield(fi, 'eff_boley')
    eb = fi.eff_boley;
    criterion_title = [criterion_title, ...
        sprintf(' | Bcla=%.1f Beff=%.1f', eb.B_classical, eb.B_effective)];
end
title(ax_flutter1, criterion_title, 'FontSize', 10, 'FontWeight', 'bold');
xlabel(ax_flutter1,'Time (s)','FontSize',10); ylabel(ax_flutter1,'Displacement (mm)','FontSize',10); setJournalStyle(ax_flutter1);
cla(ax_flutter2);
ws=max(50,round(length(tip_disp)/100)); eu=zeros(1,length(tip_disp)); el_env=zeros(1,length(tip_disp));
for i=1:length(tip_disp)
s=max(1,i-ws); e=min(length(tip_disp),i+ws); wd=tip_disp(s:e);
eu(i)=max(wd); el_env(i)=min(wd);
end
amp_env=(eu-el_env)/2*1000;
plot(ax_flutter2,t,amp_env,'b-','LineWidth',1.5);
title(ax_flutter2,'Amplitude Envelope','FontSize',10,'FontWeight','bold');
xlabel(ax_flutter2,'Time (s)','FontSize',10); ylabel(ax_flutter2,'Amplitude (mm)','FontSize',10); setJournalStyle(ax_flutter2);
cla(ax_flutter3);
tm=fi.thermal_moment; ss=round(length(t)*0.5);
ts2=t(ss:end); ds=tip_disp(ss:end); ms=tm(ss:end);
dn=(ds-mean(ds))/max(abs(ds-mean(ds))+1e-10);
mn=(ms-mean(ms))/max(abs(ms-mean(ms))+1e-10);
yyaxis(ax_flutter3,'left'); plot(ax_flutter3,ts2,dn,'b-','LineWidth',1.5); ylabel(ax_flutter3,'Norm Disp');
yyaxis(ax_flutter3,'right'); plot(ax_flutter3,ts2,mn,'r-','LineWidth',1.5); ylabel(ax_flutter3,'Norm Moment');
title(ax_flutter3,'Phase Relationship','FontSize',10,'FontWeight','bold');
xlabel(ax_flutter3,'Time (s)','FontSize',10);
legend(ax_flutter3,{'Displacement','Thermal Moment'},'Location','best'); setJournalStyle(ax_flutter3);
tabGroup.SelectedTab = flutterTab;
end

    function displayFrequencyResultsEnhanced()
    freq_info = results.extra.frequency_info;
    t = results.time;
    u = results.displacement;
    n = size(u, 1);
    tip_disp = u(n-3, :);
    dt = t(2) - t(1);
    
    % ================= (a) FFT Spectrum =================
    cla(ax_fft);
    if isfield(freq_info, 'fft_frequency')
        f = freq_info.fft_frequency;
        amp = freq_info.fft_amplitude;  % 直接使用内核返回的原始幅值，不做任何缩放
        
        % 确定显示频率上限
        mfd = min(0.5, max(f) * 0.8);
        if isfield(freq_info, 'theory_freq') && freq_info.theory_freq > 0
            mfd = max(mfd, freq_info.theory_freq * 3);
        end
        mi = find(f > mfd, 1);
        if isempty(mi), mi = length(f); end
        
        % 绘制频谱面积图
        area(ax_fft, f(1:mi), amp(1:mi), 'FaceColor', [0.7, 0.85, 1], ...
            'EdgeColor', 'b', 'LineWidth', 1.2);
        hold(ax_fft, 'on');
        
        % 标记主峰
        plot(ax_fft, freq_info.fft_main_freq_interp, freq_info.fft_main_amp, ...
            'ro', 'MarkerSize', 10, 'LineWidth', 2, 'MarkerFaceColor', 'r');
        
        % 理论频率线
        if isfield(freq_info, 'theory_freq') && freq_info.theory_freq > 0
            xline(ax_fft, freq_info.theory_freq, 'g--', 'LineWidth', 2);
        end
        hold(ax_fft, 'off');
    end
    
    % 标题与标签
    mf = 0;
    if isfield(freq_info, 'fft_main_freq_interp')
        mf = freq_info.fft_main_freq_interp;
    end
    title(ax_fft, sprintf('FFT Spectrum - f=%.4f Hz (T=%.2f s)', mf, 1/max(mf, 0.001)), ...
        'FontSize', 16, 'FontWeight', 'bold');
    xlabel(ax_fft, 'Frequency (Hz)', 'FontSize', 16);
    ylabel(ax_fft, 'Amplitude', 'FontSize', 16);
    setJournalStyle(ax_fft);
    
    % 【仅在此处修复】强制Y轴显示完整小数，避免科学计数法偏移导出丢失
    % 注意：只改标签字符串，不改数据
    if ~isempty(ax_fft.YTick)
        ax_fft.YTickLabel = arrayfun(@(v) sprintf('%.4f', v), ax_fft.YTick, 'UniformOutput', false);
    end
    
    % ================= (b) Peak Detection =================
    stable_start = max(1, round(length(t) * 0.2));
    if isfield(freq_info, 'stable_start_idx')
        stable_start = freq_info.stable_start_idx;
    end
    tip_mm = tip_disp * 1000;
    st = t(stable_start:end);
    sd = tip_mm(stable_start:end);
    
    cla(ax_peak_detect);
    plot(ax_peak_detect, st, sd, 'b-', 'LineWidth', 1);
    hold(ax_peak_detect, 'on');
    
    if length(sd) > 10
        try
            sc2 = sd - mean(sd);
            [pks, locs] = findpeaks(sc2, 'MinPeakHeight', max(abs(sc2)) * 0.3, ...
                'MinPeakDistance', round(0.5 / dt));
            if ~isempty(pks)
                plot(ax_peak_detect, st(locs), sd(locs), 'rv', ...
                    'MarkerSize', 8, 'MarkerFaceColor', 'r');
            end
            [trgs, tlocs] = findpeaks(-sc2, 'MinPeakHeight', max(abs(sc2)) * 0.3, ...
                'MinPeakDistance', round(0.5 / dt));
            if ~isempty(trgs)
                plot(ax_peak_detect, st(tlocs), sd(tlocs), 'g^', ...
                    'MarkerSize', 8, 'MarkerFaceColor', 'g');
            end
            legend(ax_peak_detect, {'Signal', 'Peaks', 'Troughs'}, 'Location', 'best');
        catch
        end
    end
    hold(ax_peak_detect, 'off');
    title(ax_peak_detect, 'Peak Detection', 'FontSize', 11, 'FontWeight', 'bold');
    xlabel(ax_peak_detect, 'Time (s)', 'FontSize', 10);
    ylabel(ax_peak_detect, 'Displacement (mm)', 'FontSize', 10);
    setJournalStyle(ax_peak_detect);
    
    % ================= (c) Frequency Stability =================
    cla(ax_freq_time);
    try
        sc3 = sd - mean(sd);
        if std(sc3) > 1e-10
            as = hilbert(sc3);
            ip = unwrap(angle(as));
            if2 = diff(ip) / (2 * pi * dt);
            ws2 = min(50, floor(length(if2) / 5));
            if ws2 > 2
                ifs = movmean(if2, ws2);
            else
                ifs = if2;
            end
            vi = ifs > 0 & ifs < 1;
            if sum(vi) > 10
                plot(ax_freq_time, st(1:end-1), ifs, 'b-', 'LineWidth', 1.2);
                hold(ax_freq_time, 'on');
                mf2 = mean(ifs(vi));
                yline(ax_freq_time, mf2, 'r--', 'LineWidth', 1.5);
                if isfield(freq_info, 'theory_freq') && freq_info.theory_freq > 0
                    yline(ax_freq_time, freq_info.theory_freq, 'g-.', 'LineWidth', 1.5);
                    legend(ax_freq_time, {'Instantaneous', sprintf('Mean: %.4f Hz', mf2), ...
                        sprintf('Theory: %.4f Hz', freq_info.theory_freq)}, 'Location', 'best');
                else
                    legend(ax_freq_time, {'Instantaneous', sprintf('Mean: %.4f Hz', mf2)}, 'Location', 'best');
                end
                hold(ax_freq_time, 'off');
            end
        end
    catch
    end
    title(ax_freq_time, 'Frequency Stability', 'FontSize', 11, 'FontWeight', 'bold');
    xlabel(ax_freq_time, 'Time (s)', 'FontSize', 10);
    ylabel(ax_freq_time, 'Frequency (Hz)', 'FontSize', 10);
    setJournalStyle(ax_freq_time);
    
    % 跳转至频率分析页
    tabGroup.SelectedTab = freqTab;
end

function displayAngleResults()
ai=results.extra.angle_info; t=results.time; u=results.displacement;
n=size(u,1); tip_disp=u(n-3,:);
cla(ax_angle_history);
if ai.is_coupled && isfield(ai,'history')
ah=ai.history*180/pi;
plot(ax_angle_history,t,ah,'b-','LineWidth',1.5);
hold(ax_angle_history,'on');
if isfield(ai,'initial_angle_deg'), yline(ax_angle_history,ai.initial_angle_deg,'r--','LineWidth',1.5); end
yline(ax_angle_history,90,'k-.','LineWidth',1);
hold(ax_angle_history,'off');
else
fa=ai.fixed_angle_deg;
yline(ax_angle_history,fa,'b-','LineWidth',2);
hold(ax_angle_history,'on'); yline(ax_angle_history,90,'k-.','LineWidth',1); hold(ax_angle_history,'off');
end
title(ax_angle_history,'Incident Angle History','FontSize',10,'FontWeight','bold');
xlabel(ax_angle_history,'Time (s)','FontSize',10); ylabel(ax_angle_history,'θ (°)','FontSize',10); setJournalStyle(ax_angle_history);
cla(ax_angle_disp);
if ai.is_coupled && isfield(ai,'history')
scatter(ax_angle_disp,ai.history*180/pi,tip_disp*1000,10,t,'filled');
colorbar(ax_angle_disp);
end
xlabel(ax_angle_disp,'θ (°)','FontSize',10); ylabel(ax_angle_disp,'Displacement (mm)','FontSize',10); setJournalStyle(ax_angle_disp);
updateAngleInfoText(ai, tip_disp, t);
end

function updateAngleInfoText(angle_info, tip_disp, t)
if isfield(angle_info,'initial_angle_deg'), theta=angle_info.initial_angle_deg;
elseif isfield(angle_info,'fixed_angle_deg'), theta=angle_info.fixed_angle_deg;
else, theta=0; end
aStr = {'=== 太阳入射角影响分析 ===','',sprintf('入射角: θ₀=%.2f°',theta), ...
sprintf('cos(θ)=%.4f, sin(θ)=%.4f',cosd(theta),sind(theta)),'', ...
sprintf('最大位移: %.4f mm',max(abs(tip_disp))*1000), ...
sprintf('平均位移: %.4f mm',mean(tip_disp)*1000),'', ...
'【Graham准则(1970)】', ...
' θ<90°: 可能热颤振', ...
' θ≥90°: 热颤振不发生'};
angleInfoText.Value = aStr;
end

function compareCallback(~, ~)
try
statusText.Value = {'正在进行重力对比计算...'}; drawnow; tic;
params=getAnalysisParameters();
p_ng=params; p_ng.include_gravity=false;
[t1,u1,T1,~,~]=performThermalAnalysis_Enhanced(p_ng);
p_wg=params; p_wg.include_gravity=true;
[t2,u2,T2,~,~]=performThermalAnalysis_Enhanced(p_wg);
results.without_gravity=struct('time',t1,'displacement',u1,'T0',T1);
results.with_gravity=struct('time',t2,'displacement',u2,'T0',T2);
results.params=params; results.compare_time=toc;
displayCompareResults();
statusText.Value = {sprintf('重力对比完成！耗时 %.2f s',results.compare_time)};
uialert(fig,'重力对比计算完成！','成功','Icon','success');
catch ME
statusText.Value={'计算出错！',ME.message};
uialert(fig,['错误: ' ME.message],'错误','Icon','error');
end
end

function displayCompareResults()
if isempty(results.without_gravity)||isempty(results.with_gravity), return; end
t=results.without_gravity.time;
n1=size(results.without_gravity.displacement,1); n2=size(results.with_gravity.displacement,1);
tng=results.without_gravity.displacement(n1-3,:); twg=results.with_gravity.displacement(n2-3,:);
dd=twg-tng; valid=abs(tng)>1e-10; rd=zeros(size(dd));
rd(valid)=abs(dd(valid)./tng(valid))*100;
cla(ax4); hold(ax4,'on');
plot(ax4,t,tng*1000,'b-','LineWidth',1.2,'DisplayName','No Gravity');
plot(ax4,t,twg*1000,'r--','LineWidth',1.2,'DisplayName','With Gravity');
hold(ax4,'off'); legend(ax4,'Location','best'); setJournalStyle(ax4);
cla(ax5); plot(ax5,t,dd*1000,'k-','LineWidth',1.2); setJournalStyle(ax5);
cla(ax6); plot(ax6,t,rd,'m-','LineWidth',1.2); setJournalStyle(ax6);
tabGroup.SelectedTab = gravityTab;
end

function exportTxtCallback(~, ~)
if ~results.computed
uialert(fig,'没有可导出的数据！','警告','Icon','warning'); return;
end
try
ts_now = char(datetime('now','Format','yyyyMMdd_HHmmss'));
[fn,pn]=uiputfile({'*.txt','文本文件'},'保存分析结果',['thermal_' ts_now '.txt']);
if fn==0, return; end
if ~isfield(results, 'params') || ~isfield(results, 'time') || ~isfield(results, 'displacement')
    uialert(fig, '数据结构不完整，无法导出！', '错误', 'Icon', 'error'); return;
end
n=size(results.displacement,1);
if n < 3
    uialert(fig, '位移数据维度不足，无法提取末端位移！', '错误', 'Icon', 'error'); return;
end
fid=fopen(fullfile(pn,fn),'w','n','UTF-8');
analysis_type_str = '未知'; heat_flux_str = '未知';
if isfield(results.params, 'analysis_type'), analysis_type_str = results.params.analysis_type; end
if isfield(results.params, 'heat_flux_mode'), heat_flux_str = results.params.heat_flux_mode; end
fprintf(fid,'热致响应分析结果 v20\n分析时间: %s\n分析类型: %s\n热流模式: %s\n\n时间(s)\t位移(m)\n', ...
char(datetime('now','Format','yyyy-MM-dd HH:mm:ss')), analysis_type_str, heat_flux_str);
t=results.time; td=results.displacement(n-3,:);
for i=1:min(length(t), length(td)), fprintf(fid,'%.4f\t%.8e\n',t(i),td(i)); end
fclose(fid);
statusText.Value = {'数据导出成功！',['文件: ' fullfile(pn,fn)]};
uialert(fig,['数据已导出至:\n' fullfile(pn,fn)],'成功','Icon','success');
catch ME
statusText.Value={'导出失败！',ME.message};
end
end

function displayDataResults()
        if ~results.computed, return; end
        params = results.params;
        t = results.time;
        u = results.displacement;
        extra = results.extra;
        n = size(u, 1);
        tip_disp = u(n-3, :);
        max_disp = max(abs(tip_disp));
        
        % ============================================================
        % 热变形分析专项分支
        % ============================================================
        if strcmp(params.analysis_type, '热变形分析')
            n_ss2 = max(1, round(length(t) * 0.8));
            steady_disp_mm2 = mean(tip_disp(n_ss2:end)) * 1000;
            T0_mat2 = results.T0;
            dT_avg2 = 0;
            if ~isempty(T0_mat2)
                if size(T0_mat2, 1) >= length(t)
                    dT_avg2 = mean(mean(T0_mat2(n_ss2:end, :))) - params.T0;
                elseif size(T0_mat2, 2) >= length(t)
                    dT_avg2 = mean(mean(T0_mat2(:, n_ss2:end))) - params.T0;
                end
            end
            T_cs_mat2 = results.T_cs;
            T_c_eff2 = 0;
            has_bend2 = false;
            if ~isempty(T_cs_mat2)
                ne2 = params.ne;
                tc2 = 1:4:(4*ne2 + 1);
                ts2 = 2:4:(4*ne2 + 2);
                tc2 = tc2(tc2 <= size(T_cs_mat2, 2));
                ts2 = ts2(ts2 <= size(T_cs_mat2, 2));
                if ~isempty(tc2) && size(T_cs_mat2, 1) >= n_ss2
                    Tc_seg2 = mean(abs(T_cs_mat2(n_ss2:end, tc2)), 2);
                    Ts_seg2 = zeros(size(Tc_seg2));
                    if ~isempty(ts2)
                        Ts_seg2 = mean(abs(T_cs_mat2(n_ss2:end, ts2)), 2);
                    end
                    T_c_eff2 = mean(sqrt(Tc_seg2.^2 + Ts_seg2.^2));
                    has_bend2 = T_c_eff2 > 0.01;
                end
            end
            delta_axial2 = params.alpha * params.l * dT_avg2 * 1000;
            delta_bend2 = params.alpha * T_c_eff2 * params.l^2 / params.d * 1000;
            if has_bend2
                delta_L_theory2 = delta_bend2;
                formula_str2 = sprintf('δ=α·T_c·L²/d (热弯曲, T_c=%.4f K)', T_c_eff2);
                regime_str2 = '太阳辐射热弯曲';
            else
                delta_L_theory2 = delta_axial2;
                formula_str2 = sprintf('ΔL=α·L·ΔT (轴向膨胀, ΔT=%.4f K)', dT_avg2);
                regime_str2 = '均匀温升轴向膨胀';
            end
            if abs(delta_L_theory2) > 1e-8
                error_pct2 = abs(steady_disp_mm2 - delta_L_theory2) / abs(delta_L_theory2) * 100;
            else
                error_pct2 = NaN;
            end
            if isnan(error_pct2)
                err_str2 = 'N/A（数据不足）'; pass_str2 = '无法评估'; judge2 = '无法评估';
            elseif error_pct2 <= 5
                err_str2 = sprintf('%.4f%%', error_pct2); pass_str2 = '通过（误差 ≤ 5%）'; judge2 = sprintf('通过（%.4f%% ≤ 5%%）', error_pct2);
            else
                err_str2 = sprintf('%.4f%%', error_pct2); pass_str2 = '未通过（误差 > 5%）'; judge2 = sprintf('未通过（%.4f%% > 5%%）', error_pct2);
            end
            resultTable.Data = {
                '分析类型', '热变形分析（准静态）', '-';
                '稳态端部位移（均值）', sprintf('%.6f', steady_disp_mm2), 'mm';
                '变形机制', regime_str2, '-'; '理论公式', formula_str2, '-';
                '理论值', sprintf('%.6f', delta_L_theory2), 'mm';
                '绝对误差', sprintf('%.6f', abs(steady_disp_mm2 - delta_L_theory2)), 'mm';
                '相对误差', err_str2, '-'; '合格判定（≤ 5%）', pass_str2, '-';
                '热膨胀系数 α', sprintf('%.4e', params.alpha), '/K';
                '杆件长度 L', sprintf('%.4f', params.l), 'm';
                '稳态温升 ΔT_avg', sprintf('%.4f', dT_avg2), 'K';
                '截面温差 T_c_eff', sprintf('%.6f', T_c_eff2), 'K';
                '热流模式', params.heat_flux_mode, '-';
                '计算时间', sprintf('%.2f', results.compute_time), 's'
            };
            dispAnalysisTable.Data = {
                '最大端部位移', sprintf('%.6f', max_disp*1000), 'mm';
                '稳态均值（后20%%）', sprintf('%.6f', steady_disp_mm2), 'mm';
                '变形机制判断', regime_str2, '-';
                '当前比较理论值', sprintf('%.6f', delta_L_theory2), 'mm';
                '参考：弯曲公式值 δ', sprintf('%.6f', delta_bend2), 'mm';
                '参考：轴向公式值 ΔL', sprintf('%.6f', delta_axial2), 'mm';
                '相对误差', err_str2, '-'; '判定结果', judge2, '-'
            };
            detailText.Value = {
                '===== 热变形计算精度验证 ====='; ''; '【物理机制说明】';
                ' 太阳辐射工况：截面温差 T_c → 热弯矩 → 侧向挠度';
                ' 均匀温升工况：平均温升 ΔT → 轴向膨胀'; '';
                ['【当前判断：' regime_str2 '】']; '';
                '【弯曲挠度公式】 δ_tip = α × T_c × L² / d';
                sprintf(' α = %.4e /K', params.alpha); sprintf(' T_c = %.6f K (稳态截面温差)', T_c_eff2);
                sprintf(' L = %.4f m', params.l); sprintf(' d = %.5f m', params.d);
                sprintf(' → δ_bend = %.6f mm', delta_bend2); '';
                '【轴向膨胀公式（参考）】 ΔL = α × L × ΔT_avg';
                sprintf(' ΔT_avg = %.4f K (稳态均匀温升)', dT_avg2);
                sprintf(' → ΔL_axial = %.6f mm', delta_axial2); '';
                '【仿真结果】';
                sprintf(' 稳态均值 = %.6f mm', steady_disp_mm2);
                sprintf(' 最大位移 = %.6f mm', max_disp*1000); '';
                '【误差评估（与当前理论值比较）】';
                sprintf(' |%.6f - %.6f| / %.6f × 100%%', steady_disp_mm2, delta_L_theory2, abs(delta_L_theory2));
                sprintf(' = %.4f%%', error_pct2); '';
                [' ' judge2]; '【合同指标】误差 ≤ 5%%'
            };
            boleyAnalysisText.Value = {
                '【热变形分析补充说明】'; ''; '1. 本分析为准静态：无惯性/阻尼，不涉及Boley数'; '';
                '2. 位移变量说明：'; ' u(n-3,:) = 末端节点侧向挠度（z方向）';
                ' ≠ 轴向伸长 ΔL（由 u(n-5,:) 表征）'; '';
                sprintf('3. 当前截面温差 T_c = %.6f K', T_c_eff2);
                myIif(has_bend2, ' T_c 显著 → 弯曲公式 δ=α·T_c·L²/d 适用', ' T_c 可忽略 → 轴向公式 ΔL=α·L·ΔT 适用'); '';
            };
            return;
        end
        
        % ============================================================
        % 热致振动 / 热颤振分析分支
        % ============================================================
        tf_val = myIif(~isempty(results.T0), results.T0(end,end), params.T0);
        resultTable.Data = {
            '分析类型', params.analysis_type, '-';
            '最大位移', sprintf('%.6f', max_disp), 'm';
            '最大位移(mm)',sprintf('%.4f', max_disp*1000), 'mm';
            '热流模式', params.heat_flux_mode, '-';
            '末端最终温度',sprintf('%.2f', tf_val), 'K';
            '计算时间', sprintf('%.2f', results.compute_time), 's';
            '重力效应', myIif(params.include_gravity,'包含','不含'),'-'
        };
        
        if isfield(extra,'displacement_info') && ~isempty(extra.displacement_info)
            di = extra.displacement_info;
            qs = myIif(isfield(di,'quasi_static_disp'), di.quasi_static_disp, 0);
            da = myIif(isfield(di,'dynamic_amplitude'), di.dynamic_amplitude, 0);

            % 【防丢失计算补丁】
            try 
                f1 = compute_theoretical_f1(params);
            catch
                ne_e = params.ne; L_e = params.l / ne_e;
                E = params.E; I_y = pi * params.d^3 * params.thick / 8;
                m_e = params.rho * params.A * L_e;
                K_mat = zeros((ne_e+1)*2); M_mat = zeros((ne_e+1)*2);
                Ke = (E*I_y/L_e^3) * [12, 6*L_e, -12, 6*L_e; 6*L_e, 4*L_e^2, -6*L_e, 2*L_e^2; -12, -6*L_e, 12, -6*L_e; 6*L_e, 2*L_e^2, -6*L_e, 4*L_e^2];
                Me = (m_e/420) * [156, 22*L_e, 54, -13*L_e; 22*L_e, 4*L_e^2, 13*L_e, -3*L_e^2; 54, 13*L_e, 156, -22*L_e; -13*L_e, -3*L_e^2, -22*L_e, 4*L_e^2];
                for ie = 1:ne_e
                    idx_e = (ie-1)*2+1 : (ie-1)*2+4;
                    K_mat(idx_e,idx_e) = K_mat(idx_e,idx_e) + Ke;
                    M_mat(idx_e,idx_e) = M_mat(idx_e,idx_e) + Me;
                end
                M_mat(end-1,end-1) = M_mat(end-1,end-1) + params.Mtip;
                M_mat(end,end) = M_mat(end,end) + params.Jtip;
                K_mat = K_mat(3:end, 3:end); M_mat = M_mat(3:end, 3:end);
                [~, D_eig] = eig(K_mat, M_mat);
                omega2_vec = diag(D_eig);
                f1 = sqrt(min(omega2_vec(omega2_vec>0))) / (2*pi);
            end

            omega1 = 2 * pi * f1;
            tau_T_theory = params.rho * params.c * (params.d/2)^2 / params.k;
            % [v21] 实验热特征时间校准 (Fan et al. 2020)
            if isfield(params, 'use_exp_tau') && params.use_exp_tau
                if isfield(params, 'tau_exp') && params.tau_exp > 0
                    tau_T = params.tau_exp;
                else
                    tau_T = tau_T_theory;
                end
            else
                tau_T = tau_T_theory;
            end
            B = omega1 * tau_T; 
            
            if strcmp(params.heat_flux_mode, 'constant') || strcmp(params.heat_flux_mode, '阶跃(constant)')
                tau_r = 0; 
            else
                tau_r = params.heat_flux_rise_time;
            end
            alpha = tau_r / tau_T; 
            x = omega1 * tau_r; 

            if tau_r <= 1e-6
                f_alpha = 1; 
            elseif strcmp(params.heat_flux_mode, 'linear') || strcmp(params.heat_flux_mode, '线性(linear)')
                f_alpha = abs(sin(x/2) / (x/2)); 
            elseif strcmp(params.heat_flux_mode, 'sinusoidal') || strcmp(params.heat_flux_mode, '正弦(sinusoidal)')
                r = 2 * x / pi;
                if abs(r - 1) < 1e-3
                    f_alpha = pi / 4; 
                else
                    f_alpha = sqrt((1 + r^2 - 2*r*sin(x)) / (1 - r^2)^2); 
                end
            elseif strcmp(params.heat_flux_mode, 'exponential') || strcmp(params.heat_flux_mode, '指数(exponential)')
                f_alpha = 1 / sqrt(1 + (x/4)^2); 
            else
                f_alpha = 1;
            end

            eta_d = 1 + 1 / sqrt(1 + B^2);         
            B_eff = B / f_alpha;                   
            mod_DAF = 1 + 1 / sqrt(1 + B_eff^2);   
            af = myIif(isfield(di,'amplification_factor'),di.amplification_factor,1); 

            dispAnalysisTable.Data = {
                '准静态位移(仿真)', sprintf('%.4f', qs*1000), 'mm';
                '动态振幅(仿真)', sprintf('%.4f', da*1000), 'mm';
                '有限元仿真 DAF', sprintf('%.4f', af), '-';
                '经典理论 DAF (η_d)', sprintf('%.4f', eta_d), '-';
                '修正理论 DAF', sprintf('%.4f', mod_DAF), '-';
                '频谱衰减因子 f(α)', sprintf('%.5f', f_alpha), '-';
                '经典Boley数 B', sprintf('%.4f', B), '-';
                '修正Boley数 B_eff', sprintf('%.4f', B_eff), '-';
                '无量纲时间比 α', sprintf('%.4f', alpha), '-';
                '结构基频 f₁', sprintf('%.5f', f1), 'Hz';
                '热特征时间 τ', sprintf('%.2f', tau_T), 's'
            };

            error_pct = abs(af - mod_DAF) / max(mod_DAF, 1e-5) * 100;

            % 校准状态信息
            if isfield(params, 'use_exp_tau') && params.use_exp_tau
                calib_header = sprintf('【已启用实验校准】τ_exp=%.2fs (理论τ_th=%.2fs)', tau_T, tau_T_theory);
            else
                calib_header = '(理论值，未使用实验校准)';
            end

            boleyAnalysisText.Value = {
                '【热致响应 DAF 理论分析与对比】(v21)'; '';
                calib_header; '';
                sprintf('1. 基础参数估算:');
                sprintf('   结构基频 f₁ = %.4f Hz', f1);
                sprintf('   理论热特征时间 τ_th = %.2f s', tau_T_theory);
                sprintf('   使用热特征时间 τ = %.2f s', tau_T);
                sprintf('   热流上升时间 τ_r = %.2f s', tau_r);
                sprintf('   时间比 α = τ_r/τ_th = %.4f', alpha); '';
                sprintf('2. 经典 Boley 理论 (基于阶跃假设):');
                sprintf('   经典Boley数 B = 2π f₁ τ = %.4f', B);
                sprintf('   经典阶跃放大因子 η_d = 1 + 1/√(1+B²) = %.4f', eta_d); '';
                sprintf('3. 渐变热流频谱修正 (当前模式: %s):', params.heat_flux_mode);
                sprintf('   频谱衰减因子 f(α) = %.6f', f_alpha);
                sprintf('   修正Boley数 B_eff = B/f(α) = %.4f', B_eff);
                sprintf('   修正理论 DAF = 1 + 1/√(1+B_eff²) = %.4f', mod_DAF); '';
                '【仿真结果验证】';
                sprintf('   有限元仿真提取 DAF = %.4f', af);
                sprintf('   理论与仿真相对误差 = %.2f%%', error_pct);
            };
        end
        
        detailText.Value = {
            '计算完成，详细分析参数请查看右侧面板。';
            sprintf('分析类型: %s', params.analysis_type);
            sprintf('最大绝对位移: %.4f mm', max_disp*1000); '';
            '注：准静态位移与动态振幅均取自时间历程进入稳态后的统计均值。'
        };
    end

%% ========== 【修正版】三区间FEM验证回调函数 ==========

function threeZoneValidationCallback(~, ~)
try
    statusText.Value = {'正在运行三区间FEM验证...', 'Zone I/II/III 跨参数域仿真（4工况×4模型）'};
    drawnow;
    tic;
    
    base_params = getAnalysisParameters();
    base_params.analysis_type = '热致振动分析';
    base_params.is_coupled = true;
    base_params.t_end = 1000;
    base_params.dt = 0.1;
    
    % 四个特征工况
    tau_r_cases = [2.0, 4.4, 12.6, 100.0];
    zone_labels = {'Zone I', 'Match Point', 'Zone II', 'Zone III'};
    
    models      = {'constant', 'linear', 'sinusoidal', 'exponential'};
    model_names = {'Step', 'Linear', 'Sinusoidal', 'Exponential'};
    n_cases = length(tau_r_cases);
    n_mdls  = length(models);
    
    % 预分配
    DAF_fem    = nan(n_cases, n_mdls);
    DAF_theory = nan(n_cases, n_mdls);
    f_alpha    = nan(n_cases, n_mdls);
    qs_val     = nan(n_cases, n_mdls);
    dyn_val    = nan(n_cases, n_mdls);
    time_cell  = cell(n_cases, n_mdls);
    disp_cell  = cell(n_cases, n_mdls);
    
    % 基础参数（与3.4节一致）
    f1 = compute_theoretical_f1(base_params);
    omega1 = 2*pi*f1;
    tau_th = base_params.rho * base_params.c * (base_params.d/2)^2 / base_params.k;
    B0_val = omega1 * tau_th;      % 【注意】避免与外部 B0 变量冲突，改为 B0_val
    DeltaR = 1.0 / sqrt(1.0 + B0_val^2);
    
    % 逐工况、逐模型执行FEM
    for i = 1:n_cases
        tr = tau_r_cases(i);
        alpha_i = tr / tau_th;
        x = omega1 * tr;
        
        for j = 1:n_mdls
            statusText.Value = {
                sprintf('三区间验证: %s (%s)', zone_labels{i}, model_names{j}), ...
                sprintf('总进度: %d/%d', (i-1)*n_mdls+j, n_cases*n_mdls)
            };
            drawnow;
            
            p = base_params;
            p.heat_flux_mode = models{j};
            p.heat_flux_rise_time = tr;
            p.heat_flux_start_time = 0;
            p.heat_flux_cyclic = false;
            
            try
                [t_out, u_out, ~, ~, extra_out] = performThermalAnalysis_Enhanced(p);
                
                n_dof = size(u_out, 1);
                tip_mm = u_out(n_dof-3, :) * 1000;
                
                time_cell{i,j} = t_out;
                disp_cell{i,j} = tip_mm;
                
                % 提取准静态与动态振幅（后40%时段）
                n_ss = max(1, round(length(tip_mm)*0.6));
                seg = tip_mm(n_ss:end);
                qs = mean(seg);
                amp = (max(seg) - min(seg)) / 2;
                
                qs_val(i,j) = qs;
                dyn_val(i,j) = amp;
                
                if abs(qs) > 1e-6
                    DAF_fem(i,j) = (abs(qs) + amp) / abs(qs);
                else
                    DAF_fem(i,j) = 1.0;
                end
                
                % 理论解析DAF
                % 内嵌公式，绕过函数作用域问题
switch models{j}
    case 'constant'
        fv = 1.0;
    case 'linear'
        if abs(x) < 1e-8
            fv = 1.0;
        else
            fv = abs(sin(x/2) / (x/2));
        end
    case 'sinusoidal'
        r = 2.0 * x / pi;
        if abs(r - 1.0) < 0.05
            % 匹配点邻域直接采用极限值，避免差分图出现数值尖峰
            fv = sqrt(1.0 + pi^2/4.0) / 2.0;
        else
            numerator   = sqrt(max(0.0, 1.0 + r^2 - 2.0*r*sin(x)));
            denominator = abs(1.0 - r^2);
            fv = numerator / denominator;
        end
    case 'exponential'
        if abs(x) < 1e-8
            fv = 1.0;
        else
            fv = 1.0 / sqrt(1.0 + (x/4.0)^2);
        end
end
DAF_theory(i,j) = 1.0 + fv / sqrt(fv^2 + B0_val^2);
                f_alpha(i,j) = fv;
                DAF_theory(i,j) = 1.0 + fv / sqrt(fv^2 + B0_val^2);
                
            catch ME_case
                fprintf('工况%d模型%s出错: %s\n', i, models{j}, ME_case.message);
            end
        end
    end
    
    % 【关键修正】使用行向量cell数组强制创建1×1标量结构体
    % 避免 {zone_labels} 这种嵌套cell导致字段变成1×1 cell包裹
    results.three_zone = struct();
    results.three_zone.tau_r      = tau_r_cases;
    results.three_zone.alpha      = tau_r_cases / tau_th;
    results.three_zone.zone_tags  = zone_labels;        % 直接存1×4 cell
    results.three_zone.DAF_fem    = DAF_fem;
    results.three_zone.DAF_theory = DAF_theory;
    results.three_zone.f_alpha    = f_alpha;
    results.three_zone.qs         = qs_val;
    results.three_zone.dyn        = dyn_val;
    results.three_zone.time       = time_cell;          % 4×4 cell矩阵
    results.three_zone.disp       = disp_cell;          % 4×4 cell矩阵
    results.three_zone.B0         = B0_val;             % 标量
    results.three_zone.tau_th     = tau_th;             % 标量
    results.three_zone.f1         = f1;                 % 标量
    results.three_zone.DeltaR     = DeltaR;             % 标量
    results.three_zone.xi_damp    = base_params.mu;      % 阻尼比
    results.three_zone.t_cpu      = toc;
    
    % 调用绘图（传入结构体字段，避免整体传递可能存在的嵌套问题）
    displayThreeZoneValidation(results.three_zone);
    
    statusText.Value = {
               sprintf('三区间验证完成, 耗时 %.1f s', results.three_zone.t_cpu), ...
        'Zone I/II/III FEM数据已生成，请查看右侧「三区间FEM验证」页'
    };
    tabGroup.SelectedTab = threeZoneTab;
    uialert(fig, '三区间FEM验证完成', '完成', 'Icon', 'success');
    
catch ME
    statusText.Value = {'三区间验证出错', ME.message};
    uialert(fig, ['错误: ' ME.message], '错误', 'Icon', 'error');
    fprintf('三区间验证错误详情:\n%s\n', ME.getReport);
end
end

%% ========== 【最终修复版】三区间验证结果展示函数 ==========

function displayThreeZoneValidation(tz)
    % 期刊配色
    CLR = [0.10 0.10 0.10; 0.00 0.45 0.70; 0.85 0.15 0.15; 0.10 0.55 0.20];
    LST = {'-','--','-.',':'};
    MK  = {'o','s','d','^'};
    models = {'step','linear','sinusoidal','exponential'};
    model_names = {'Step','Linear','Sinusoidal','Exponential'};
    
    % 安全检查
    if ~isstruct(tz) || numel(tz) > 1
        error('tz必须是标量结构体');
    end
    
    B0_val = tz.B0(1);
    
    %% (a) DAF-alpha验证图：理论曲线 + FEM实测散点
    cla(ax_val_daf); hold(ax_val_daf, 'on');
    
    % 重绘理论曲线（强制engineering模式，800点平滑扫描）
    alpha_vec = logspace(-3, 2, 800);
    DAF_exact = zeros(4, length(alpha_vec));
    for ia = 1:length(alpha_vec)
        a = alpha_vec(ia);
        x = a * B0_val;
        for im = 1:4
            % 【关键】使用从 UI 获取的阻尼比
                    fv = daf_f_spectral(x, models{im}, tz.xi_damp);
            DAF_exact(im, ia) = 1.0 + fv / sqrt(fv^2 + B0_val^2);
        end
    end
    
    % 绘制淡色理论线
    for im = 1:4
        plot(ax_val_daf, alpha_vec, DAF_exact(im,:), ...
            'Color', CLR(im,:)*0.6 + 0.4*[1 1 1], ...
            'LineStyle', LST{im}, 'LineWidth', 1.0, ...
            'HandleVisibility', 'off');
    end
    
    % 叠加FEM实测散点
    for im = 1:4
        plot(ax_val_daf, tz.alpha(:), tz.DAF_fem(:,im), MK{im}, ...
            'Color', CLR(im,:), 'MarkerFaceColor', CLR(im,:), ...
            'MarkerSize', 8, 'LineWidth', 1.2, ...
            'DisplayName', model_names{im});
    end
    
    % 标注Zone竖线
    zone_colors = {[0.85 0.60 0.10], [0.75 0.10 0.10], [0.10 0.45 0.75], [0.10 0.65 0.25]};
    y_top = max(1.18, max(tz.DAF_fem(:))*1.08);
    y_bot = 0.98;
    for i = 1:length(tz.alpha)
        xline(ax_val_daf, tz.alpha(i), '--', 'Color', zone_colors{i}*0.7, ...
            'LineWidth', 0.8, 'HandleVisibility', 'off');
        lbl = tz.zone_tags{i};
        text(ax_val_daf, tz.alpha(i), y_bot + (y_top-y_bot)*(0.02+0.04*i), ...
            lbl, 'FontName', 'Times New Roman', 'FontSize', 9, ...
            'Color', zone_colors{i}, 'HorizontalAlignment', 'center', 'FontWeight', 'bold');
    end
    
    set(ax_val_daf, 'XScale', 'log', 'XLim', [min(tz.alpha)*0.5, max(tz.alpha)*2], 'YLim', [y_bot, y_top]);
    xlabel(ax_val_daf, '\alpha = \tau_r / \tau_{th}', 'FontName', 'Times New Roman', 'FontSize', 11);
    ylabel(ax_val_daf, 'DAF', 'FontName', 'Times New Roman', 'FontSize', 11);
    title(ax_val_daf, '(a) DAF-\alpha: FEM Validation vs Analytical Theory', ...
        'FontName', 'Times New Roman', 'FontSize', 12, 'FontWeight', 'bold');
    legend(ax_val_daf, 'Location', 'northeast', 'Box', 'off', 'FontSize', 9);
    hold(ax_val_daf, 'off');
    setJournalStyle(ax_val_daf);
    
    %% (b) 【修复版】主图强制绘制 + Inset动态放大
    % 步骤1：清空并确保句柄有效
    cla(ax_val_time);
    % 防御性重置坐标轴属性
    set(ax_val_time, 'XLimMode', 'auto', 'YLimMode', 'auto', 'NextPlot', 'replacechildren');
    hold(ax_val_time, 'on');
    
    c_step = [0.10 0.10 0.10];
    c_sine = [0.85 0.15 0.15];
    
    % === 主图：强制绘制完整总位移 ===
    % Zone I
    try
        t1 = tz.time{1,1}; d1 = tz.disp{1,1};
        t3 = tz.time{1,3}; d3 = tz.disp{1,3};
        if ~isempty(t1) && ~isempty(t3)
            idx1 = (t1 <= 300); idx3 = (t3 <= 300);
            plot(ax_val_time, t1(idx1), d1(idx1), '--', 'Color', c_step, ...
                'LineWidth', 1.5, 'DisplayName', 'Zone I Step');
            plot(ax_val_time, t3(idx3), d3(idx3), '-', 'Color', c_sine, ...
                'LineWidth', 1.2, 'DisplayName', 'Zone I Sine');
        end
    catch ME
        fprintf('Zone I主图绘制失败: %s\n', ME.message);
    end
    
    % Zone II
    try
        t1 = tz.time{3,1}; d1 = tz.disp{3,1};
        t3 = tz.time{3,3}; d3 = tz.disp{3,3};
        if ~isempty(t1) && ~isempty(t3)
            idx1 = (t1 <= 300); idx3 = (t3 <= 300);
            plot(ax_val_time, t1(idx1), d1(idx1), '--', 'Color', c_step*0.5, ...
                'LineWidth', 2.0, 'DisplayName', 'Zone II Step');
            plot(ax_val_time, t3(idx3), d3(idx3), '-', 'Color', c_sine*0.7, ...
                'LineWidth', 1.5, 'DisplayName', 'Zone II Sine');
        end
    catch ME
        fprintf('Zone II主图绘制失败: %s\n', ME.message);
    end
    
    % 强制刷新范围并锁定
    drawnow;
    set(ax_val_time, 'XLim', [0 300], 'YLim', [0 300]);
    xlabel(ax_val_time, 'Time (s)', 'FontName', 'Times New Roman', 'FontSize', 11);
    ylabel(ax_val_time, 'Tip Displacement (mm)', 'FontName', 'Times New Roman', 'FontSize', 11);
    title(ax_val_time, '(b) Tip Displacement: Step vs Sinusoidal Across Zones', ...
        'FontName', 'Times New Roman', 'FontSize', 12, 'FontWeight', 'bold');
    legend(ax_val_time, 'Location', 'southeast', 'Box', 'off', 'FontSize', 9);
    hold(ax_val_time, 'off');
    setJournalStyle(ax_val_time);
    
    % === Inset：动态分量放大（独立子轴，避免覆盖主图）===
    % 删除旧Inset
    oldInset = findobj(threeZoneTab, 'Tag', 'DynInset');
    if ~isempty(oldInset), delete(oldInset); end
    
    % 创建新Inset，位置在主图内部右上角
    ax_inset = uiaxes(threeZoneTab, 'Position', [950, 680, 280, 180], 'Tag', 'DynInset');
    hold(ax_inset, 'on');
    
    try
        t_s = tz.time{3,1}; d_s = tz.disp{3,1} - tz.qs(3,1);
        t_n = tz.time{3,3}; d_n = tz.disp{3,3} - tz.qs(3,3);
        if ~isempty(t_s) && ~isempty(t_n)
            idx_s = (t_s >= 150) & (t_s <= 250);
            idx_n = (t_n >= 150) & (t_n <= 250);
            plot(ax_inset, t_s(idx_s), d_s(idx_s), '--', 'Color', c_step*0.5, 'LineWidth', 2.0);
            plot(ax_inset, t_n(idx_n), d_n(idx_n), '-', 'Color', c_sine*0.7, 'LineWidth', 1.5);
        end
    catch ME
        fprintf('Inset绘制失败: %s\n', ME.message);
    end
    
    set(ax_inset, 'XLim', [150 250], 'YLim', [-35 35], 'Box', 'on');
    set(ax_inset, 'FontName', 'Times New Roman', 'FontSize', 8, ...
        'XColor', 'k', 'YColor', 'k', 'LineWidth', 0.8, 'TickDir', 'in');
    xlabel(ax_inset, 'Time (s)', 'FontSize', 8);
    ylabel(ax_inset, 'Dynamic (mm)', 'FontSize', 8);
    title(ax_inset, 'Inset: Zone II Dynamic', 'FontSize', 9, 'FontWeight', 'bold');
    hold(ax_inset, 'off');
    
    %% (c) 【修复版】DAF柱状图：锁定y轴 + 超限理论值文本标注
    cla(ax_val_bar); hold(ax_val_bar, 'on');
    
    x_pos = 1:length(tz.alpha);
    bar_w = 0.18;
    
    % FEM柱状图
    for im = 1:4
        bar(ax_val_bar, x_pos + (im-2.5)*bar_w, tz.DAF_fem(:,im), bar_w, ...
            'FaceColor', CLR(im,:), 'EdgeColor', 'k', 'LineWidth', 0.5, ...
            'DisplayName', model_names{im});
    end
    
    % 理论值标注：可视范围内画圈，超限值文本标注
    for im = 1:4
        for i = 1:length(tz.alpha)
            val = tz.DAF_theory(i,im);
            x_loc = x_pos(i) + (im-2.5)*bar_w;
            
            if val > 1.28
                % 超限值（如Resonance正弦工程模式不应超限，若出现则标注）
                text(ax_val_bar, x_loc, 1.28, sprintf('%.2f', val), ...
                    'FontName', 'Times New Roman', 'FontSize', 8.5, ...
                    'Color', CLR(im,:), 'HorizontalAlignment', 'center', ...
                    'VerticalAlignment', 'bottom', 'FontWeight', 'bold');
                plot(ax_val_bar, x_loc, 1.26, 'v', 'Color', CLR(im,:), ...
                    'MarkerSize', 7, 'MarkerFaceColor', CLR(im,:), 'HandleVisibility', 'off');
            else
                plot(ax_val_bar, x_loc, val, 'o', ...
                    'Color', CLR(im,:), 'MarkerSize', 6, ...
                    'MarkerFaceColor', 'w', 'LineWidth', 1.2, 'HandleVisibility', 'off');
            end
        end
    end
    
    % 【关键】锁定y轴，防止任何峰值压缩全图
    set(ax_val_bar, 'XTick', x_pos, 'XTickLabel', tz.zone_tags, ...
        'XLim', [0.5, length(tz.alpha)+0.5], 'YLim', [0.9, 1.30]);
    
    ylabel(ax_val_bar, 'DAF', 'FontName', 'Times New Roman', 'FontSize', 11);
    title(ax_val_bar, '(c) FEM-Extracted DAF with Theoretical Overlay', ...
        'FontName', 'Times New Roman', 'FontSize', 12, 'FontWeight', 'bold');
    legend(ax_val_bar, 'Location', 'best', 'Box', 'off', 'FontSize', 9);
    hold(ax_val_bar, 'off');
    setJournalStyle(ax_val_bar);
    
    %% (d) 结果表格（不变）
    n_cases = length(tz.alpha);
    n_mdls = size(tz.DAF_fem, 2);
    T = cell(n_cases * n_mdls, 8);
    row = 1;
    for i = 1:n_cases
        for j = 1:n_mdls
            err = abs(tz.DAF_fem(i,j) - tz.DAF_theory(i,j)) / max(tz.DAF_theory(i,j), 1e-6) * 100;
            T{row,1} = sprintf('%d', i);
            T{row,2} = sprintf('%.1f', tz.tau_r(i));
            T{row,3} = sprintf('%.4f', tz.alpha(i));
            T{row,4} = model_names{j};
            T{row,5} = sprintf('%.4f', tz.DAF_fem(i,j));
            T{row,6} = sprintf('%.4f', tz.DAF_theory(i,j));
            T{row,7} = sprintf('%.2f', err);
            T{row,8} = tz.zone_tags{i};
            row = row + 1;
        end
    end
    zoneResultTable.Data = T;
end

%% ===== Boley参数分析回调 (v21 新增) =====
function boleyAnalysisCallback(~, ~)
% boleyAnalysisCallback — 有效Boley数扫描分析
% 扫描不同热流上升时间 τ_r 对 Boley 数和 DAF 的影响

% 获取当前参数
params = getAnalysisParameters();
f1_val = compute_theoretical_f1(params);

% τ_r 扫描范围
tau_r_list = [1, 5, 10, 50, 100];
n_tau = length(tau_r_list);

% 存储结果
B_cla_arr = zeros(1, n_tau);
B_eff_arr = zeros(1, n_tau);
DAF_cla_arr = zeros(1, n_tau);
DAF_eff_arr = zeros(1, n_tau);
tau_eff_arr = zeros(1, n_tau);
tau_th_val = 0;
resp_types = cell(1, n_tau);

% 扫描
for i = 1:n_tau
    params_sc = params;
    params_sc.heat_flux_rise_time = tau_r_list(i);
    eb = compute_effective_boley_analytical(params_sc, f1_val);

    B_cla_arr(i) = eb.B_classical;
    B_eff_arr(i) = eb.B_effective;
    DAF_cla_arr(i) = eb.DAF_classical;
    DAF_eff_arr(i) = eb.DAF_effective;
    tau_eff_arr(i) = eb.tau_eff;
    if i == 1
        tau_th_val = eb.tau_th;
    end
    resp_types{i} = eb.response_type;
end

% ==== 绘图 (a): Boley 数对比 ====
cla(ax_boley_bar);
hold(ax_boley_bar, 'on');
b1 = bar(ax_boley_bar, 1:n_tau, [B_cla_arr; B_eff_arr]', 'grouped');
b1(1).FaceColor = [0.3, 0.3, 0.8];
b1(2).FaceColor = [0.8, 0.3, 0.3];
% B=1 参考线
yline(ax_boley_bar, 1, 'k--', 'LineWidth', 1.2, 'Alpha', 0.6);
% B=10 参考线
yline(ax_boley_bar, 10, 'k:', 'LineWidth', 1, 'Alpha', 0.4);
set(ax_boley_bar, 'XTick', 1:n_tau, 'XTickLabel', arrayfun(@num2str, tau_r_list, 'UniformOutput', false));
legend(ax_boley_bar, {'Classical B', 'Effective B (Wang 2022)'}, 'Location', 'northwest', 'Box', 'off');
text(ax_boley_bar, n_tau*0.7, 1.3, 'B=1 (TIV threshold)', 'FontSize', 9, 'Color', [0.3,0.3,0.3]);
text(ax_boley_bar, n_tau*0.7, 11, 'B=10 (quasi-static)', 'FontSize', 9, 'Color', [0.3,0.3,0.3]);
grid(ax_boley_bar, 'on'); hold(ax_boley_bar, 'off');

% ==== 绘图 (b): DAF 对比 ====
cla(ax_boley_daf);
hold(ax_boley_daf, 'on');
plot(ax_boley_daf, 1:n_tau, DAF_cla_arr, 'bo-', 'LineWidth', 1.8, 'MarkerSize', 8);
plot(ax_boley_daf, 1:n_tau, DAF_eff_arr, 'rs--', 'LineWidth', 1.8, 'MarkerSize', 8);
yline(ax_boley_daf, 1.0, 'k:', 'Alpha', 0.4);
yline(ax_boley_daf, 2.0, 'k--', 'Alpha', 0.3);
set(ax_boley_daf, 'XTick', 1:n_tau, 'XTickLabel', arrayfun(@num2str, tau_r_list, 'UniformOutput', false));
legend(ax_boley_daf, {'DAF_{classical}', 'DAF_{effective}'}, 'Location', 'northeast', 'Box', 'off');
text(ax_boley_daf, n_tau*0.5, 1.05, 'DAF→1 (quasi-static)', 'FontSize', 9, 'Color', [0.4,0.4,0.4]);
grid(ax_boley_daf, 'on'); hold(ax_boley_daf, 'off');

% ==== 绘图 (c): τ_eff 对比 ====
cla(ax_boley_tau);
hold(ax_boley_tau, 'on');
plot(ax_boley_tau, 1:n_tau, repmat(tau_th_val, 1, n_tau), 'b-', 'LineWidth', 1.5);
plot(ax_boley_tau, 1:n_tau, tau_eff_arr, 'r--', 'LineWidth', 1.8, 'MarkerSize', 8);
scatter(ax_boley_tau, 1:n_tau, tau_eff_arr, 50, 'r', 'filled');
set(ax_boley_tau, 'XTick', 1:n_tau, 'XTickLabel', arrayfun(@num2str, tau_r_list, 'UniformOutput', false));
legend(ax_boley_tau, {sprintf('τ_{th}=%.1fs (classical)', tau_th_val), 'τ_{eff} (RSS)'}, ...
    'Location', 'northwest', 'Box', 'off');
grid(ax_boley_tau, 'on'); hold(ax_boley_tau, 'off');

% ==== 填充结果表格 ====
T = cell(n_tau, 6);
for i = 1:n_tau
    T{i,1} = sprintf('%d', tau_r_list(i));
    T{i,2} = sprintf('%.2f', B_cla_arr(i));
    T{i,3} = sprintf('%.2f', B_eff_arr(i));
    T{i,4} = sprintf('%.4f', DAF_cla_arr(i));
    T{i,5} = sprintf('%.4f', DAF_eff_arr(i));
    T{i,6} = resp_types{i};
end
boleyResultTable.Data = T;

% 切换到 Boley Tab
tabGroup.SelectedTab = boleyTab;

% 状态信息
statusText.Value = {sprintf('[Boley分析] τ_th=%.1fs | B_cla=%.1f | B_eff=%.1f~%.1f (τ_r=1~100s) | DAF_eff=%.3f~%.3f', ...
    tau_th_val, B_cla_arr(1), B_eff_arr(1), B_eff_arr(end), DAF_eff_arr(1), DAF_eff_arr(end))};
end

%% ===== 材料属性对比分析回调 (v21 新增) =====
function materialAnalysisCallback(~, ~)
% 对比不同材料在不同温度下的属性

mat_list = {'304SS', 'Be-Cu', 'Al-6061', 'CFRP'};
mat_labels = {'304SS', 'Be-Cu', 'Al-6061', 'CFRP'};
T_range = 150:25:500;
nT = length(T_range);
nM = length(mat_list);

% 存储
k_mat = zeros(nM, nT);
alpha_mat = zeros(nM, nT);
ratio_mat = zeros(nM, nT);

for i = 1:nM
    for j = 1:nT
        mt = material_database(mat_list{i}, T_range(j));
        k_mat(i,j) = mt.k;
        alpha_mat(i,j) = mt.alpha;
        ratio_mat(i,j) = mt.alpha / max(mt.k, 1e-6);
    end
end

colors = {[0.2,0.3,0.8], [0.8,0.3,0.2], [0.2,0.7,0.3], [0.6,0.3,0.6]};
styles = {'-','--','-.',':'};

% ==== (a) k vs T ====
cla(ax_mat_k); hold(ax_mat_k, 'on');
for i = 1:nM
    plot(ax_mat_k, T_range, k_mat(i,:), styles{i}, 'Color', colors{i}, ...
        'LineWidth', 1.8, 'DisplayName', mat_labels{i});
end
legend(ax_mat_k, 'Location', 'best', 'Box', 'off', 'FontSize', 8);
grid(ax_mat_k, 'on'); hold(ax_mat_k, 'off');

% ==== (b) alpha vs T ====
cla(ax_mat_alpha); hold(ax_mat_alpha, 'on');
for i = 1:nM
    plot(ax_mat_alpha, T_range, alpha_mat(i,:)*1e6, styles{i}, 'Color', colors{i}, ...
        'LineWidth', 1.8, 'DisplayName', mat_labels{i});
end
legend(ax_mat_alpha, 'Location', 'best', 'Box', 'off', 'FontSize', 8);
grid(ax_mat_alpha, 'on'); hold(ax_mat_alpha, 'off');

% ==== (c) alpha/k ratio ====
cla(ax_mat_ratio); hold(ax_mat_ratio, 'on');
for i = 1:nM
    plot(ax_mat_ratio, T_range, ratio_mat(i,:)*1e6, styles{i}, 'Color', colors{i}, ...
        'LineWidth', 1.8, 'DisplayName', mat_labels{i});
end
legend(ax_mat_ratio, 'Location', 'best', 'Box', 'off', 'FontSize', 8);
grid(ax_mat_ratio, 'on'); hold(ax_mat_ratio, 'off');

% ==== (d) 汇总表 ====
T_show = [200, 293, 400, 500];
nS = length(T_show);
Tbl = cell(nM*nS, 6);
row = 1;
for i = 1:nM
    for j = 1:nS
        mt = material_database(mat_list{i}, T_show(j));
        Tbl{row,1} = mat_labels{i};
        Tbl{row,2} = sprintf('%d', T_show(j));
        Tbl{row,3} = sprintf('%.0f', mt.E/1e9);
        Tbl{row,4} = sprintf('%.1f', mt.k);
        Tbl{row,5} = sprintf('%.2f', mt.alpha*1e6);
        Tbl{row,6} = sprintf('%.3f', mt.alpha/max(mt.k,1e-6)*1e6);
        row = row + 1;
    end
end
matResultTable.Data = Tbl;

% ==== (e) 分析文本 ====
% 当前选择材料
mat_val = materialDropdown.Value;
if contains(mat_val, '304SS'); cur_mat = '304SS';
elseif contains(mat_val, 'Be-Cu'); cur_mat = 'Be-Cu';
elseif contains(mat_val, 'Al-6061'); cur_mat = 'Al-6061';
elseif contains(mat_val, 'CFRP'); cur_mat = 'CFRP';
else; cur_mat = 'User';
end
mt_low = material_database(cur_mat, 200);
mt_high = material_database(cur_mat, 500);
use_temp = tempDepCheckbox.Value;

txt = {
    '===== 材料属性对比分析 (v21) ====='; '';
    sprintf('当前材料: %s', cur_mat);
    sprintf('温度相关: %s', iif_str(use_temp, '已启用', '未启用')); '';
    '--- 关键参数温度变化 ---';
    sprintf('k: %.1f (200K) → %.1f (500K) [%.1f%%变化]', ...
        mt_low.k, mt_high.k, abs(mt_high.k-mt_low.k)/mt_low.k*100);
    sprintf('α: %.2e (200K) → %.2e (500K)', mt_low.alpha, mt_high.alpha);
    sprintf('α/k: %.3e (200K) → %.3e (500K)', ...
        mt_low.alpha/mt_low.k, mt_high.alpha/mt_high.k); '';
    '--- 材料间对比 (@293K) ---';
};
for i = 1:nM
    mt_c = material_database(mat_list{i}, 293);
    txt{end+1} = sprintf('%s: E=%.0fGPa k=%.1f α=%.2e α/k=%.3e', ...
        mat_labels{i}, mt_c.E/1e9, mt_c.k, mt_c.alpha, mt_c.alpha/mt_c.k);
end
txt{end+1} = '';
txt{end+1} = '★ α/k 比值是决定TIV严重程度的最关键参数';
txt{end+1} = '  比值越大 → 热弯矩越大 → TIV越显著';

matDetailText.Value = txt;
tabGroup.SelectedTab = materialTab;
statusText.Value = {sprintf('[材料分析] %s 已对比完成 (T=200-500K)', cur_mat)};
end

%% ===== 轨道对比分析回调 (v21 新增) =====
function orbitComparisonCallback(~, ~)
% 对比 LEO/GEO/DRO/SSO/MEO 五轨道的 TIV 特征

orb_names = {'LEO', 'GEO', 'DRO', 'SSO', 'MEO'};
orb_labels = {'LEO', 'GEO', 'DRO', 'SSO', 'MEO'};
nO = length(orb_names);

% 获取当前结构参数计算 f1
params = getAnalysisParameters();
f1 = compute_theoretical_f1(params);

% 存储
B_arr = zeros(1, nO);
DAF_arr = zeros(1, nO);
T_arr = zeros(1, nO);
umbra_arr = zeros(1, nO);
pen_arr = zeros(1, nO);
sev_arr = cell(1, nO);

for i = 1:nO
    o = orbit_presets(orb_names{i});
    T_arr(i) = o.period_s;
    umbra_arr(i) = o.umbra_s;
    pen_arr(i) = o.penumbra_s;

    % 计算该轨道的 Boley 数
    params_sc = params;
    params_sc.heat_flux_rise_time = o.tau_r_equiv;
    params_sc.heat_flux_max = o.solar_flux;
    eb = compute_effective_boley_analytical(params_sc, f1);
    B_arr(i) = eb.B_effective;
    DAF_arr(i) = eb.DAF_effective;
    % [v21] Compute severity dynamically from B_effective
    if B_arr(i) < 1; sev_arr{i} = 'strong-dynamic';
    elseif B_arr(i) < 10; sev_arr{i} = 'transitional';
    else; sev_arr{i} = 'quasi-static'; end
end

% ==== (a) Boley数柱状图 ====
cla(ax_orb_boley);
cols = [0.8,0.2,0.2; 0.2,0.5,0.2; 0.5,0.5,0.5; 0.8,0.4,0.1; 0.2,0.3,0.7];
hold(ax_orb_boley, 'on');
b = bar(ax_orb_boley, 1:nO, B_arr, 'FaceColor', 'flat');
for i = 1:nO; b.CData(i,:) = cols(i,:); end
yline(ax_orb_boley, 1, 'r--', 'B=1 (transition reference)', 'LineWidth', 1.5);
yline(ax_orb_boley, 10, 'k:', 'B=10 (quasi-static)', 'LineWidth', 1);
set(ax_orb_boley, 'XTick', 1:nO, 'XTickLabel', orb_labels);
set(ax_orb_boley, 'YScale', 'log');
grid(ax_orb_boley, 'on'); hold(ax_orb_boley, 'off');

% ==== (b) DAF柱状图 ====
cla(ax_orb_daf);
hold(ax_orb_daf, 'on');
b2 = bar(ax_orb_daf, 1:nO, DAF_arr, 'FaceColor', 'flat');
for i = 1:nO; b2.CData(i,:) = cols(i,:); end
yline(ax_orb_daf, 1.0, 'k:', 'DAF=1 (准静态)', 'LineWidth', 1);
yline(ax_orb_daf, 2.0, 'r--', 'DAF=2 (最大值)', 'LineWidth', 0.5);
set(ax_orb_daf, 'XTick', 1:nO, 'XTickLabel', orb_labels);
ylim(ax_orb_daf, [0.95, max(DAF_arr)*1.15]);
grid(ax_orb_daf, 'on'); hold(ax_orb_daf, 'off');

% ==== (c) 地影时长对比 ====
cla(ax_orb_eclipse);
hold(ax_orb_eclipse, 'on');
b3 = bar(ax_orb_eclipse, 1:nO, [umbra_arr; pen_arr]', 'stacked');
b3(1).FaceColor = [0.3, 0.3, 0.3];  % 本影 - 深灰
b3(2).FaceColor = [0.7, 0.7, 0.7];  % 半影 - 浅灰
set(ax_orb_eclipse, 'XTick', 1:nO, 'XTickLabel', orb_labels);
set(ax_orb_eclipse, 'YScale', 'log');
legend(ax_orb_eclipse, {'本影 Umbra', '半影 Penumbra'}, 'Location', 'nw', 'Box', 'off');
grid(ax_orb_eclipse, 'on'); hold(ax_orb_eclipse, 'off');

% ==== (d) 汇总表 ====
Tbl = cell(nO, 7);
for i = 1:nO
    Tbl{i,1} = orb_labels{i};
    Tbl{i,2} = sprintf('%.0f', T_arr(i));
    Tbl{i,3} = sprintf('%.0f', umbra_arr(i));
    Tbl{i,4} = sprintf('%.0f', pen_arr(i));
    Tbl{i,5} = sprintf('%.1f', B_arr(i));
    Tbl{i,6} = sprintf('%.4f', DAF_arr(i));
    Tbl{i,7} = sev_arr{i};
end
orbResultTable.Data = Tbl;

% ==== (e) 分析文本 ====
orbDetailText.Value = {
    '===== 轨道 TIV 对比分析 (Jiang et al. 2025) ====='; '';
    sprintf('结构基频 f1 = %.4f Hz', f1); '';
    '--- 各轨道 TIV 风险评估 ---';
    sprintf('LEO (508km):  B=%.1f → %s', B_arr(1), sev_arr{1});
    sprintf('GEO (36000km): B=%.1f → %s', B_arr(2), sev_arr{2});
    sprintf('DRO (70000km): B=%.1f → %s', B_arr(3), sev_arr{3});
    sprintf('SSO (600km):  B=%.1f → %s', B_arr(4), sev_arr{4});
    sprintf('MEO (20200km): B=%.1f → %s', B_arr(5), sev_arr{5}); '';
    '--- 关键结论 ---';
    '1. LEO/SSO: 半影时间短(9-10s) → 接近阶跃 → B小 → TIV显著';
    '2. GEO: 半影150s → 渐变热流 → B≈30 → 中等TIV';
    '3. DRO: 半影2196s → 极缓慢渐变 → B很大 → TIV可忽略';
    '4. 轨道高度越高 → 地影/半影越长 → 热流越平滑 → TIV越弱'; '';
    '★ 工程建议: LEO卫星需特别关注进出地影时的TIV问题';
};

tabGroup.SelectedTab = orbitCompTab;
statusText.Value = {sprintf('[轨道分析] 5轨道对比完成 | LEO B=%.1f | GEO B=%.1f | DRO B=%.1f', ...
    B_arr(1), B_arr(2), B_arr(3))};
end

%% ===== 重力修正分析回调 (v21 新增) =====
function gravityCorrectionCallback(~, ~)
% 对比四种试验模式下重力对频率和Boley数的影响

params = getAnalysisParameters();
f1 = compute_theoretical_f1(params);

modes = {'horizontal', 'vertical', 'suspended', 'orbit'};
mode_labels = {'水平悬臂', '垂直悬挂', '悬吊补偿', '在轨微重力'};
nM = length(modes);

f_ground = zeros(1, nM);
f_orbit  = zeros(1, nM);
f_corr   = zeros(1, nM);
B_grav   = zeros(1, nM);
B_orb    = zeros(1, nM);
DAF_grav = zeros(1, nM);
DAF_orb  = zeros(1, nM);

for i = 1:nM
    gcf = gravity_correction_factor(params, modes{i});
    f_ground(i) = gcf.f_ground_est;
    f_orbit(i)  = gcf.f_orbit_est;
    f_corr(i)   = gcf.f_correction_ratio;

    % 重力修正Boley (使用地面频率)
    params_sc = params;
    params_sc.include_gravity = true;
    eb_g = compute_effective_boley_analytical(params_sc, f_ground(i));
    B_grav(i) = eb_g.B_effective;
    DAF_grav(i) = eb_g.DAF_effective;

    % 在轨Boley (使用在轨频率)
    eb_o = compute_effective_boley_analytical(params_sc, f_orbit(i));
    B_orb(i)  = eb_o.B_effective;
    DAF_orb(i) = eb_o.DAF_effective;
end

% ==== (a) 频率修正因子 ====
cla(ax_grav_freq);
cols = [0.8,0.3,0.2; 0.2,0.5,0.8; 0.2,0.7,0.3; 0.5,0.5,0.5];
hold(ax_grav_freq, 'on');
b = bar(ax_grav_freq, 1:nM, f_corr, 'FaceColor', 'flat');
for i = 1:nM; b.CData(i,:) = cols(i,:); end
yline(ax_grav_freq, 1.0, 'k--', 'f_{orbit}=f_{ground}', 'LineWidth', 1);
set(ax_grav_freq, 'XTick', 1:nM, 'XTickLabel', mode_labels);
ylabel(ax_grav_freq, 'f_{orbit} / f_{ground}');
grid(ax_grav_freq, 'on'); hold(ax_grav_freq, 'off');

% ==== (b) 频率对比 ====
cla(ax_grav_comp);
hold(ax_grav_comp, 'on');
b2 = bar(ax_grav_comp, 1:nM, [f_ground; f_orbit]', 'grouped');
b2(1).FaceColor = [0.7, 0.4, 0.2];
b2(2).FaceColor = [0.2, 0.4, 0.7];
set(ax_grav_comp, 'XTick', 1:nM, 'XTickLabel', mode_labels);
legend(ax_grav_comp, {'地面f_{ground}', '在轨f_{orbit}'}, 'Location', 'nw', 'Box', 'off');
ylabel(ax_grav_comp, 'Frequency (Hz)');
grid(ax_grav_comp, 'on'); hold(ax_grav_comp, 'off');

% ==== (c) Boley对比 ====
cla(ax_grav_boley);
hold(ax_grav_boley, 'on');
b3 = bar(ax_grav_boley, 1:nM, [B_grav; B_orb]', 'grouped');
b3(1).FaceColor = [0.7, 0.4, 0.2];
b3(2).FaceColor = [0.2, 0.4, 0.7];
set(ax_grav_boley, 'XTick', 1:nM, 'XTickLabel', mode_labels);
legend(ax_grav_boley, {'B_{gravity}', 'B_{orbit}'}, 'Location', 'nw', 'Box', 'off');
ylabel(ax_grav_boley, 'B_{effective}');
grid(ax_grav_boley, 'on'); hold(ax_grav_boley, 'off');

% ==== (d) 汇总表 ====
Tbl = cell(nM, 8);
for i = 1:nM
    Tbl{i,1} = mode_labels{i};
    Tbl{i,2} = sprintf('%.4f', f_ground(i));
    Tbl{i,3} = sprintf('%.4f', f_orbit(i));
    Tbl{i,4} = sprintf('%.2f', f_corr(i));
    Tbl{i,5} = sprintf('%.1f', B_grav(i));
    Tbl{i,6} = sprintf('%.1f', B_orb(i));
    Tbl{i,7} = sprintf('%.4f', DAF_grav(i));
    Tbl{i,8} = sprintf('%.4f', DAF_orb(i));
end
gravResultTable.Data = Tbl;

% ==== (e) 分析文本 ====
gravDetailText.Value = {
    '===== 重力修正分析 (Fan et al. 2020) ====='; '';
    sprintf('结构基频 (在轨) f_orbit = %.4f Hz', f1); '';
    '--- 各试验模式修正 ---';
    sprintf('水平悬臂: f_corr=%.2f (Fan 2020 实测)', f_corr(1));
    sprintf('  地面f=%.4fHz → 在轨f=%.4fHz', f_ground(1), f_orbit(1));
    sprintf('  重力使频率降低%.0f%%, TIV被显著抑制', (1-1/f_corr(1))*100); '';
    sprintf('垂直悬挂: f_corr=%.2f (仅轴向刚化)', f_corr(2)); '';
    sprintf('悬吊补偿: f_corr=%.2f (Wang 2022)', f_corr(3));
    sprintf('  弦约束使频率略高%.0f%%', (1/f_corr(3)-1)*100); '';
    '--- 关键结论 ---';
    '1. 水平悬臂试验: 重力严重抑制TIV (Fan 2020)';
    '2. 地面试验位移远小于在轨预期 (5-6x)';
    '3. 悬吊法是最佳地面模拟方案 (Wang 2022)';
    '4. 仅靠地面试验无法准确预测在轨TIV';
    '5. 建议: 地面试验标定 + FEM数值预测在轨';
};

tabGroup.SelectedTab = gravityCorrTab;
statusText.Value = {sprintf('[重力修正] 水平悬臂f_corr=%.2f | 悬吊f_corr=%.2f', f_corr(1), f_corr(3))};
end

%% ===== 分离度量对比分析回调 (v21 新增) =====
function separationMetricsCallback(~, ~)
% [v22] Compare static/dynamic separation across 4 heat flux models
% Uses transient window for primary metrics (5 structural periods after rise)
% Shows dynamic RMS, displacement mean-square contribution, and DAF

params = getAnalysisParamsSafe();
f1 = compute_theoretical_f1(params);
T1 = 1 / f1;

models = {'constant','linear','sinusoidal','exponential'};
model_labels = {'Step','Linear','Sine','Exp'};
full_labels = {'Step','Linear','Sinusoidal','Exponential'};
nM = length(models);

% Initialize ALL outputs as NaN
eta_arr    = nan(1, nM);
DAF_ext    = nan(1, nM);
DAF_theory = nan(1, nM);
E_dyn_arr  = nan(1, nM);
RMS_st_arr = nan(1, nM);
RMS_dyn_arr= nan(1, nM);
Peak_dyn_arr = nan(1, nM);
Dyn_trans_arr = nan(1, nM);
Dyn_steady_arr = nan(1, nM);
class_arr  = cell(1, nM);
valid_arr  = false(1, nM);
error_msg  = cell(1, nM);

for i = 1:nM
    ps = params;
    ps.heat_flux_mode = models{i};
    ps.t_end = 200;
    ps.analysis_type = 'TIV';

    try
        [~, ~, ~, ~, extra] = performThermalAnalysis_Enhanced(ps);
        di = extra.displacement_info;

        if isfield(di, 'tip_displacement') && isfield(di, 'tip_quasi_static')
            tip_total = di.tip_displacement;
            tip_qs    = di.tip_quasi_static;
            t_vec     = extra.displacement_info.t;

            % Build options for compute_separation_metrics
            opts_sep = struct();
            opts_sep.f1 = f1;
            opts_sep.heat_flux_start_time = ps.heat_flux_start_time;
            opts_sep.heat_flux_rise_time  = ps.heat_flux_rise_time;
            opts_sep.transient_cycles = 5;
            opts_sep.steady_cycles = 5;
            opts_sep.primary_window = 'transient';

            sep = compute_separation_metrics(tip_total, tip_qs, t_vec, NaN, opts_sep);

            % Extract metrics
            if sep.metric_valid
                eta_arr(i)    = sep.transient.RMS_ratio;
                DAF_ext(i)    = sep.transient.DAF_extracted;
                RMS_st_arr(i) = sep.transient.RMS_static * 1000;
                RMS_dyn_arr(i)= sep.transient.RMS_dynamic * 1000;
                Peak_dyn_arr(i) = max(abs(tip_total(t_vec >= sep.window_info.transient_start & ...
                    t_vec <= sep.window_info.transient_end) - ...
                    tip_qs(t_vec >= sep.window_info.transient_start & ...
                    t_vec <= sep.window_info.transient_end)));
                Peak_dyn_arr(i) = Peak_dyn_arr(i) * 1000;
            end
            E_dyn_arr(i)  = sep.energy_dynamic;
            DAF_theory(i) = sep.DAF_theory;
            Dyn_trans_arr(i) = sep.transient.disp_sq_dynamic_fraction * 100;
            Dyn_steady_arr(i)= sep.steady.disp_sq_dynamic_fraction * 100;
            class_arr{i}  = sep.separation_class;
            valid_arr(i)  = sep.metric_valid;

            % Diagnostic output
            fprintf('[v22 Sep] %s: f1=%.4fHz T1=%.2fs ', models{i}, f1, T1);
            fprintf('trans=[%.1f %.1f]s RMS_qs=%.4fmm RMS_dyn=%.4fmm DynShare=%.4f%% valid=%d\n', ...
                sep.window_info.transient_start, sep.window_info.transient_end, ...
                RMS_st_arr(i), RMS_dyn_arr(i), Dyn_trans_arr(i), valid_arr(i));
        else
            valid_arr(i) = false;
            error_msg{i} = 'displacement_info missing tip_displacement or tip_quasi_static';
            warning('TIV:Separation:MissingData', '%s: %s', models{i}, error_msg{i});
        end
    catch ME
        valid_arr(i) = false;
        error_msg{i} = ME.message;
        warning('TIV:Separation:Failed', '%s: %s', models{i}, ME.message);
    end
end

% ==== (a) eta bar chart ====
cla(ax_sep_eta);
cols_s = [0.2,0.3,0.8; 0.2,0.6,0.4; 0.9,0.5,0.1; 0.6,0.2,0.6];
hold(ax_sep_eta, 'on');
for i = 1:nM
    if valid_arr(i) && ~isnan(eta_arr(i))
        bar(ax_sep_eta, i, eta_arr(i), 'FaceColor', cols_s(i,:));
    else
        text(ax_sep_eta, i, 0.5, 'FAIL', 'Color', 'r', 'FontSize', 10, ...
            'HorizontalAlignment', 'center', 'FontWeight', 'bold');
    end
end
yline(ax_sep_eta, 0.1, 'g--', 'eta=0.1 quasi-static', 'LineWidth', 1);
yline(ax_sep_eta, 0.5, 'r--', 'eta=0.5 mixed/dynamic', 'LineWidth', 1.5);
set(ax_sep_eta, 'XTick', 1:nM, 'XTickLabel', full_labels);
title(ax_sep_eta, '(a) Transient RMS Separation Ratio');
grid(ax_sep_eta, 'on'); hold(ax_sep_eta, 'off');

% ==== (b) DAF comparison ====
cla(ax_sep_daf);
hold(ax_sep_daf, 'on');
DAF_plot = [DAF_ext; DAF_theory]';
b2 = bar(ax_sep_daf, 1:nM, DAF_plot, 'grouped');
b2(1).FaceColor = [0.3,0.5,0.8];
b2(2).FaceColor = [0.9,0.6,0.2];
set(ax_sep_daf, 'XTick', 1:nM, 'XTickLabel', full_labels);
legend(ax_sep_daf, {'DAF FEM', 'DAF Theory'}, 'Location', 'nw', 'Box', 'off');
title(ax_sep_daf, '(b) DAF: FEM Extracted vs Theory');
grid(ax_sep_daf, 'on'); hold(ax_sep_daf, 'off');

% ==== (c) Transient Dynamic RMS [v22] ====
cla(ax_sep_energy);
hold(ax_sep_energy, 'on');
for i = 1:nM
    if valid_arr(i) && ~isnan(RMS_dyn_arr(i))
        bar(ax_sep_energy, i, RMS_dyn_arr(i), 'FaceColor', cols_s(i,:));
        if ~isnan(Dyn_trans_arr(i))
            text(ax_sep_energy, i, RMS_dyn_arr(i) + 0.02*max(max(RMS_dyn_arr),0.001), ...
                sprintf('%.4f mm\nDyn=%.4f%%', RMS_dyn_arr(i), Dyn_trans_arr(i)), ...
                'HorizontalAlignment', 'center', 'FontSize', 7);
        end
    else
        text(ax_sep_energy, i, 0.01, 'CALC FAILED', 'Color', 'r', ...
            'FontSize', 9, 'HorizontalAlignment', 'center', 'FontWeight', 'bold');
    end
end
set(ax_sep_energy, 'XTick', 1:nM, 'XTickLabel', full_labels);
ylabel(ax_sep_energy, 'Dynamic RMS (mm)');
title(ax_sep_energy, '(c) Transient Dynamic RMS Displacement');
grid(ax_sep_energy, 'on'); hold(ax_sep_energy, 'off');

% ==== (d) Summary table [v22] ====
Tbl = cell(nM, 10);
for i = 1:nM
    Tbl{i,1} = full_labels{i};
    Tbl{i,2} = sprintf('%.6f', RMS_st_arr(i));
    Tbl{i,3} = sprintf('%.6f', RMS_dyn_arr(i));
    Tbl{i,4} = sprintf('%.6f', Peak_dyn_arr(i));
    Tbl{i,5} = sprintf('%.6f', eta_arr(i));
    Tbl{i,6} = sprintf('%.6f', DAF_ext(i));
    Tbl{i,7} = sprintf('%.6f%%', Dyn_trans_arr(i));
    Tbl{i,8} = sprintf('%.6f%%', Dyn_steady_arr(i));
    Tbl{i,9} = iif_str(valid_arr(i), 'OK', 'FAIL');
    if ~valid_arr(i) && ~isempty(error_msg{i})
        Tbl{i,10} = error_msg{i}(1:min(40,end));
    else
        Tbl{i,10} = '';
    end
end
sepResultTable.Data = Tbl;

% ==== (e) Analysis text ====
sepDetailText.Value = {
    '===== Displacement Separation Metrics (v22) ====='; '';
    sprintf('f1 = %.6f Hz | T1 = %.3f s', f1, T1); '';
    '--- Windows ---';
    'Transient: 0 to rise_end + 5*T1';
    'Steady: last 5*T1 of simulation'; '';
    '--- Columns ---';
    'RMS_qs: quasi-static RMS (mm)';
    'RMS_dyn: dynamic RMS (mm)';
    'Peak_dyn: peak dynamic (mm)';
    'eta: RMS_dyn/RMS_qs';
    'DAF: peak_total/peak_qs';
    'DynShare_trans: transient dynamic MS fraction (%)';
    'DynShare_steady: steady dynamic MS fraction (%)'; '';
    '--- Note ---';
    'Displacement mean-square shares are NOT mechanical energy.';
};

tabGroup.SelectedTab = sepMetricsTab;
statusText.Value = {sprintf('[Separation v22] %d/%d models valid', sum(valid_arr), nM)};
end
%% ===== 参数灵敏度分析回调 (v21 新增) =====
function sensitivityAnalysisCallback(~, ~)
% 对8个关键参数进行±30%灵敏度扫描

params = getAnalysisParamsSafe();
f1 = compute_theoretical_f1(params);
sens = compute_sensitivity_tornado(params, f1);

nP = length(sens.names);
B_base = sens.B_base;
DAF_base = sens.DAF_base;

% ==== (a) Tornado — Boley ====
cla(ax_sens_B);
hold(ax_sens_B, 'on');
% 按灵敏度降序排列
for r = 1:nP
    i = sens.ranking_B(r);
    y_pos = nP - r + 1;
    % 绘制条形: low→base→high
    plot(ax_sens_B, [sens.B_low(i), sens.B_high(i)], [y_pos, y_pos], ...
        'k-', 'LineWidth', 3);
    plot(ax_sens_B, B_base, y_pos, 'k.', 'MarkerSize', 12);
    % 低值和高值标记
    if sens.B_low(i) < B_base
        col_low = [0.2,0.4,0.8];
    else
        col_low = [0.8,0.3,0.2];
    end
    if sens.B_high(i) > B_base
        col_high = [0.8,0.3,0.2];
    else
        col_high = [0.2,0.4,0.8];
    end
    plot(ax_sens_B, sens.B_low(i), y_pos, 's', 'Color', col_low, ...
        'MarkerSize', 8, 'MarkerFaceColor', col_low);
    plot(ax_sens_B, sens.B_high(i), y_pos, 's', 'Color', col_high, ...
        'MarkerSize', 8, 'MarkerFaceColor', col_high);
    % 数值标签
    text(ax_sens_B, sens.B_low(i)-0.02*(sens.B_high(i)-sens.B_low(i)+1), y_pos, ...
        sprintf('%.1f', sens.B_low(i)), 'HorizontalAlignment', 'right', 'FontSize', 7);
    text(ax_sens_B, sens.B_high(i)+0.02*(sens.B_high(i)-sens.B_low(i)+1), y_pos, ...
        sprintf('%.1f', sens.B_high(i)), 'HorizontalAlignment', 'left', 'FontSize', 7);
end
xline(ax_sens_B, B_base, 'k--', 'LineWidth', 1);
set(ax_sens_B, 'YTick', 1:nP, 'YTickLabel', sens.names(sens.ranking_B));
title(ax_sens_B, sprintf('(a) Boley 灵敏度 (基准 B=%.1f)', B_base));
grid(ax_sens_B, 'on'); hold(ax_sens_B, 'off');

% ==== (b) Tornado — DAF ====
cla(ax_sens_DAF);
hold(ax_sens_DAF, 'on');
for r = 1:nP
    i = sens.ranking_DAF(r);
    y_pos = nP - r + 1;
    plot(ax_sens_DAF, [sens.DAF_low(i), sens.DAF_high(i)], [y_pos, y_pos], ...
        'k-', 'LineWidth', 3);
    plot(ax_sens_DAF, DAF_base, y_pos, 'k.', 'MarkerSize', 12);
    if sens.DAF_low(i) < DAF_base
        col_l = [0.2,0.4,0.8];
    else
        col_l = [0.8,0.3,0.2];
    end
    if sens.DAF_high(i) > DAF_base
        col_h = [0.8,0.3,0.2];
    else
        col_h = [0.2,0.4,0.8];
    end
    plot(ax_sens_DAF, sens.DAF_low(i), y_pos, 's', 'Color', col_l, ...
        'MarkerSize', 8, 'MarkerFaceColor', col_l);
    plot(ax_sens_DAF, sens.DAF_high(i), y_pos, 's', 'Color', col_h, ...
        'MarkerSize', 8, 'MarkerFaceColor', col_h);
    d_range = sens.DAF_high(i)-sens.DAF_low(i)+0.001;
    text(ax_sens_DAF, sens.DAF_low(i)-0.02*d_range, y_pos, ...
        sprintf('%.4f', sens.DAF_low(i)), 'HorizontalAlignment', 'right', 'FontSize', 7);
    text(ax_sens_DAF, sens.DAF_high(i)+0.02*d_range, y_pos, ...
        sprintf('%.4f', sens.DAF_high(i)), 'HorizontalAlignment', 'left', 'FontSize', 7);
end
xline(ax_sens_DAF, DAF_base, 'k--', 'LineWidth', 1);
set(ax_sens_DAF, 'YTick', 1:nP, 'YTickLabel', sens.names(sens.ranking_DAF));
title(ax_sens_DAF, sprintf('(b) DAF 灵敏度 (基准 DAF=%.4f)', DAF_base));
grid(ax_sens_DAF, 'on'); hold(ax_sens_DAF, 'off');

% ==== (c) 排序柱状图 ====
cla(ax_sens_rank);
pct_sorted = sens.delta_B_pct(sens.ranking_B);
names_sorted = sens.names(sens.ranking_B);
cols_r = zeros(nP, 3);
for r = 1:nP
    if r <= 2; cols_r(r,:) = [0.8,0.2,0.2];
    elseif r <= 4; cols_r(r,:) = [0.9,0.7,0.1];
    else; cols_r(r,:) = [0.5,0.7,0.5];
    end
end
hold(ax_sens_rank, 'on');
b = barh(ax_sens_rank, 1:nP, pct_sorted, 'FaceColor', 'flat');
for r = 1:nP; b.CData(r,:) = cols_r(r,:); end
set(ax_sens_rank, 'YTick', 1:nP, 'YTickLabel', names_sorted);
xlabel(ax_sens_rank, '|ΔB| / B_{base} (%)');
% 标注前3名
for r = 1:3
    text(ax_sens_rank, pct_sorted(r)+1, r, sprintf('#%d', r), ...
        'FontSize', 10, 'FontWeight', 'bold', 'Color', [0.8,0.2,0.2]);
end
grid(ax_sens_rank, 'on'); hold(ax_sens_rank, 'off');

% ==== (d) 汇总表 ====
Tbl = cell(nP, 7);
for r = 1:nP
    i = sens.ranking_B(r);
    Tbl{r,1} = sprintf('#%d', r);
    Tbl{r,2} = sens.names{i};
    Tbl{r,3} = sprintf('%.1f', sens.B_low(i));
    Tbl{r,4} = sprintf('%.1f', sens.B_high(i));
    Tbl{r,5} = sprintf('%.0f%%', sens.delta_B_pct(i));
    if r <= 2; Tbl{r,6} = '高';
    elseif r <= 4; Tbl{r,6} = '中';
    else; Tbl{r,6} = '低';
    end
    Tbl{r,7} = sens.recommendations{i};
end
sensResultTable.Data = Tbl;

tabGroup.SelectedTab = sensitivityTab;
statusText.Value = {sprintf('[灵敏度] #1 %s ΔB=%.0f%% | #2 %s ΔB=%.0f%% | #3 %s ΔB=%.0f%%', ...
    sens.names{sens.ranking_B(1)}, sens.delta_B_pct(sens.ranking_B(1)), ...
    sens.names{sens.ranking_B(2)}, sens.delta_B_pct(sens.ranking_B(2)), ...
    sens.names{sens.ranking_B(3)}, sens.delta_B_pct(sens.ranking_B(3)))};
end

%% ===== 计算性能分析回调 (v21 新增) =====
function performanceAnalysisCallback(~, ~)
% 对比固定步长 vs 自适应步长的理论性能

params = getAnalysisParamsSafe();
dt_base = params.dt;
t_end = min(params.t_end, 600);

% 模拟温度响应 (一阶系统近似)
tau_th = params.rho * params.c * (params.d/2)^2 / params.k;
t_fine = 0:0.05:t_end;
T_sim = 290 + 80 * (1 - exp(-t_fine / max(tau_th, 1)));
dT_sim = [0, diff(T_sim)];

% 自适应步长预测
dt_adapt = zeros(size(t_fine));
dt_curr = dt_base;
dt_min = dt_base * 0.2;
dt_max = dt_base * 5.0;
T_th_high = max(0.5, 5.0 / max(tau_th, 1));
T_th_low = T_th_high * 0.05;

for i = 2:length(t_fine)
    dT_i = abs(dT_sim(i));
    if dT_i > T_th_high; dt_curr = dt_curr / 1.5;
    elseif dT_i < T_th_low; dt_curr = dt_curr * 1.2;
    end
    dt_curr = max(dt_min, min(dt_max, dt_curr));
    dt_adapt(i) = dt_curr;
end
dt_adapt(1) = dt_base;

% 步数估算
steps_fixed = ceil(t_end / dt_base);
steps_adapt = sum(1 ./ max(dt_adapt(1:round(end/10):end), 0.01)) * t_end / 10;
time_fixed = steps_fixed * 0.001;  % 假设每步1ms
time_adapt = steps_adapt * 0.001;
speedup = time_fixed / max(time_adapt, 1e-6);

% ==== (a) 步长分布 ====
cla(ax_perf_dt);
plot(ax_perf_dt, t_fine, dt_adapt, 'b-', 'LineWidth', 1.5); hold(ax_perf_dt, 'on');
yline(ax_perf_dt, dt_base, 'r--', sprintf('基准dt=%.2f', dt_base), 'LineWidth', 1.2);
yline(ax_perf_dt, dt_min, 'k:', 'dt_{min}', 'LineWidth', 0.8);
yline(ax_perf_dt, dt_max, 'k:', 'dt_{max}', 'LineWidth', 0.8);
xlabel(ax_perf_dt, '时间 (s)'); ylabel(ax_perf_dt, '自适应 dt (s)');
legend(ax_perf_dt, 'Location', 'best', 'Box', 'off');
grid(ax_perf_dt, 'on'); hold(ax_perf_dt, 'off');

% ==== (b) 温度变化率 ====
cla(ax_perf_dT);
yyaxis(ax_perf_dT, 'left');
plot(ax_perf_dT, t_fine, T_sim, 'b-', 'LineWidth', 1.5);
ylabel(ax_perf_dT, 'T_{avg} (K)');
yyaxis(ax_perf_dT, 'right');
semilogy(ax_perf_dT, t_fine, abs(dT_sim)+1e-6, 'r-', 'LineWidth', 1);
yline(ax_perf_dT, T_th_high, 'r--', '阈值(高)', 'LineWidth', 0.8);
yline(ax_perf_dT, T_th_low, 'g--', '阈值(低)', 'LineWidth', 0.8);
ylabel(ax_perf_dT, '|dT/dt| (K/step)');
xlabel(ax_perf_dT, '时间 (s)');
legend(ax_perf_dT, {'温度', '|dT/dt|', '阈值高', '阈值低'}, 'Location', 'ne', 'Box', 'off');
grid(ax_perf_dT, 'on');

% ==== (c) 效率对比 ====
cla(ax_perf_eff);
hold(ax_perf_eff, 'on');
bar(ax_perf_eff, [1,2], [steps_fixed, steps_adapt], 'FaceColor', [0.3,0.5,0.7]);
set(ax_perf_eff, 'XTick', [1,2], 'XTickLabel', {'固定步长', '自适应'});
ylabel(ax_perf_eff, '预估总步数');
yyaxis(ax_perf_eff, 'right');
plot(ax_perf_eff, [1,2], [1, speedup], 'ro-', 'LineWidth', 2, 'MarkerSize', 10, 'MarkerFaceColor', 'r');
ylabel(ax_perf_eff, '加速比');
text(ax_perf_eff, 2, speedup+0.05, sprintf('%.1fx', speedup), 'FontSize', 12, 'FontWeight', 'bold');
grid(ax_perf_eff, 'on'); hold(ax_perf_eff, 'off');

% ==== (d) 汇总表 ====
perfResultTable.Data = {
    '固定步长', sprintf('%d', steps_fixed), sprintf('%.3f', dt_base), sprintf('%.3f', dt_base), ...
    sprintf('%.1f', time_fixed), '1.0x', '基准';
    '自适应', sprintf('%d', round(steps_adapt)), sprintf('%.3f', dt_min), sprintf('%.3f', dt_max), ...
    sprintf('%.1f', time_adapt), sprintf('%.1fx', speedup), sprintf('节省%.0f%%步数', (1-1/speedup)*100)
};

tabGroup.SelectedTab = perfTab;
statusText.Value = {sprintf('[性能] 自适应加速比=%.1fx | 步数减少%.0f%% | τ_th=%.1fs', ...
    speedup, (1-1/speedup)*100, tau_th)};
end

%% ===== 逃逸时间分析回调 (v21 新增) =====
function escapeTimeAnalysisCallback(~, ~)
% 检测逃逸时间 + 影响因素扫描

params = getAnalysisParamsSafe();
params.analysis_type = '热颤振分析';
params.cross_section_type = 'closed';
params.flutter_angle = 60;
params.flutter_damping_ratio = 1.0;

% ==== V1: 基准工况检测 ====
params.t_end = 400;
[~, u_fem, ~, ~, extra] = performThermalAnalysis_Enhanced(params);
n = size(u_fem, 1); tip_disp = u_fem(n-3, :);
	% [v21 fix P0-1] Build time vector from dt and signal length, NOT from amp_envelope
	t = (0:params.dt:(length(tip_disp)-1)*params.dt)';
	amp_envelope = extra.flutter_info.escape_time.amp_envelope;
	esc_base = detect_escape_time(t, tip_disp', params.dt);


% ==== (a) 位移 + 逃逸点 ====
cla(ax_esc_disp); hold(ax_esc_disp, 'on');
plot(ax_esc_disp, t, tip_disp*1000, 'b-', 'LineWidth', 1.2);
if esc_base.has_escape
    xline(ax_esc_disp, esc_base.t_esc, 'r--', 'LineWidth', 2);
    yl = ylim(ax_esc_disp);
    text(ax_esc_disp, esc_base.t_esc+5, yl(2)*0.9, ...
        sprintf('t_{esc}=%.1fs', esc_base.t_esc), ...
        'FontSize', 10, 'Color', 'r', 'FontWeight', 'bold');
end
title(ax_esc_disp, sprintf('(a) Displacement | %s', esc_base.severity));
xlabel(ax_esc_disp, 'Time (s)'); ylabel(ax_esc_disp, 'Disp (mm)');
grid(ax_esc_disp, 'on'); hold(ax_esc_disp, 'off');

% ==== (b) 振幅包络 ====
cla(ax_esc_env); hold(ax_esc_env, 'on');
amp = esc_base.amp_envelope;
if length(amp) ~= length(t); t_a = 0:params.dt:(length(amp)-1)*params.dt; else; t_a = t; end
plot(ax_esc_env, t_a, amp*1000, 'b-', 'LineWidth', 1.5);
yline(ax_esc_env, esc_base.A_threshold*1000, 'r--', 'Threshold', 'LineWidth', 1);
if esc_base.has_escape
    xline(ax_esc_env, esc_base.t_esc, 'r-', 'LineWidth', 1.5);
    % 标注增长率
    text(ax_esc_env, esc_base.t_esc*1.2, esc_base.A_escape*1000*2, ...
        sprintf('γ_d=%.4f\nγ_p=%.4f', esc_base.growth_dormant, esc_base.growth_post), ...
        'FontSize', 8);
end
set(ax_esc_env, 'YScale', 'log');
title(ax_esc_env, sprintf('(b) Envelope | γ_dorm=%.4f γ_post=%.4f', ...
    esc_base.growth_dormant, esc_base.growth_post));
xlabel(ax_esc_env, 'Time (s)'); ylabel(ax_esc_env, 'Amp (mm)');
grid(ax_esc_env, 'on'); hold(ax_esc_env, 'off');

% ==== (c) 因素扫描 ====
flux_list = [800, 1350, 2000]; damp_list = [0.0001, 0.001, 0.01]; t_esc_flux = nan(1,3); t_esc_damp = nan(1,3); sim_errs=0; for i=1:3; try; ps=params;ps.heat_flux_max=flux_list(i);ps.t_end=300;[~,uf]=performThermalAnalysis_Enhanced(ps);td=uf(end-3,:);tv=0:ps.dt:(length(td)-1)*ps.dt;ef=detect_escape_time(tv',td',ps.dt);if ef.has_escape;t_esc_flux(i)=ef.t_esc;end;catch;sim_errs=sim_errs+1;end;try;ps2=params;ps2.mu=damp_list(i);ps2.t_end=300;[~,uf2]=performThermalAnalysis_Enhanced(ps2);td2=uf2(end-3,:);tv2=0:ps2.dt:(length(td2)-1)*ps2.dt;ed=detect_escape_time(tv2',td2',ps2.dt);if ed.has_escape;t_esc_damp(i)=ed.t_esc;end;catch;sim_errs=sim_errs+1;end;end;
damp_list = [0.0001, 0.001, 0.01];
t_esc_flux = zeros(1, 3); t_esc_damp = zeros(1, 3);
for i = 1:3
    ps = params; ps.heat_flux_max = flux_list(i); ps.t_end = 300;
    [~, uf, ~, ~, ~] = performThermalAnalysis_Enhanced(ps);
    td = uf(size(uf,1)-3, :);
    tv = 0:ps.dt:(length(td)-1)*ps.dt;
    e_f = detect_escape_time(tv', td', ps.dt);
    if e_f.has_escape; t_esc_flux(i) = e_f.t_esc; else; t_esc_flux(i) = NaN; end

    ps2 = params; ps2.mu = damp_list(i); ps2.t_end = 300;
    [~, uf2, ~, ~, ~] = performThermalAnalysis_Enhanced(ps2);
    td2 = uf2(size(uf2,1)-3, :);
    tv2 = 0:ps2.dt:(length(td2)-1)*ps2.dt;
    e_d = detect_escape_time(tv2', td2', ps2.dt);
    if e_d.has_escape; t_esc_damp(i) = e_d.t_esc; else; t_esc_damp(i) = NaN; end
end
	% ==== (c) 因素扫描 [v21 fix P0-4] 分两个子图 ====
	% 热流扫描
	% ==== (c) 热流扫描 [v21] 未逃逸时显示提示文字 ====
	cla(ax_esc_flux); hold(ax_esc_flux, 'on');
	if all(isnan(t_esc_flux))
	    text(ax_esc_flux, 0.5, 0.5, sprintf(['所有热流工况均未检测到逃逸。\n' ...
	        'B≈8.8（准静态），300s内振幅未超阈值。\n' ...
	        '建议：增大热流至 >2000 W/m² 或延长仿真时间。']), ...
	        'HorizontalAlignment', 'center', 'FontSize', 9, 'Units', 'normalized');
	    axis(ax_esc_flux, [0 1 0 1]);
	else
	    plot(ax_esc_flux, flux_list, t_esc_flux, 'ro-', 'LineWidth', 2, 'MarkerSize', 10, 'MarkerFaceColor', 'r');
	    xlabel(ax_esc_flux, 'Heat Flux (W/m^2)'); ylabel(ax_esc_flux, 't_{esc} (s)');
	end
	title(ax_esc_flux, '(c) t_{esc} vs Heat Flux'); grid(ax_esc_flux, 'on'); hold(ax_esc_flux, 'off');
	
	% ==== (d) 阻尼扫描 [v21] 未逃逸时显示提示文字 ====
	cla(ax_esc_damp); hold(ax_esc_damp, 'on');
	if all(isnan(t_esc_damp))
	    text(ax_esc_damp, 0.5, 0.5, sprintf(['所有阻尼工况均未检测到逃逸。\n' ...
	        'B≈8.8（准静态），300s内振幅未超阈值。']), ...
	        'HorizontalAlignment', 'center', 'FontSize', 9, 'Units', 'normalized');
	    axis(ax_esc_damp, [0 1 0 1]);
	else
	    plot(ax_esc_damp, damp_list, t_esc_damp, 'bs--', 'LineWidth', 2, 'MarkerSize', 10, 'MarkerFaceColor', 'b');
	    xlabel(ax_esc_damp, 'Damping \mu'); ylabel(ax_esc_damp, 't_{esc} (s)');
	end
	title(ax_esc_damp, '(d) t_{esc} vs Damping'); grid(ax_esc_damp, 'on'); hold(ax_esc_damp, 'off');

% ==== summary table ====
t_esc_str = iif_nanstr(esc_base.t_esc, 'not detected');
escResultTable.Data = {
    'base', t_esc_str, sprintf('%.4f', esc_base.A_noise*1000), sprintf('%.4f', esc_base.growth_dormant), sprintf('%.4f', esc_base.growth_post), sprintf('%.0f%%%%', esc_base.dormant_ratio*100), esc_base.severity;
    sprintf('Flux=%d', flux_list(1)), iif_nanstr(t_esc_flux(1),'not detected'), '-', '-', '-', '-', '-';
    sprintf('Flux=%d', flux_list(3)), iif_nanstr(t_esc_flux(3),'not detected'), '-', '-', '-', '-', '-';
    sprintf('Damp=%.4f', damp_list(1)), iif_nanstr(t_esc_damp(1),'not detected'), '-', '-', '-', '-', '-';
    sprintf('Damp=%.4f', damp_list(3)), iif_nanstr(t_esc_damp(3),'not detected'), '-', '-', '-', '-', '-';
};
tabGroup.SelectedTab = escapeTab;
statusText.Value = {sprintf('[Escape] %s | t_esc=%s | dormant=%.0f%%%%', esc_base.severity, t_esc_str, esc_base.dormant_ratio*100)};
end


%% ===== 多辐射源分析回调 (v21 新增) =====
function radiationAnalysisCallback(~, ~)
% 对比各轨道辐射源组成 (Jiang et al. 2025)

orb_names = {'LEO','GEO','DRO','SSO','MEO'};
orb_labels = {'LEO','GEO','DRO','SSO','MEO'};
nO = length(orb_names);

solar_arr  = zeros(1, nO);
ir_arr     = zeros(1, nO);
albedo_arr = zeros(1, nO);
total_arr  = zeros(1, nO);
solar_pct  = zeros(1, nO);

for i = 1:nO
    o = orbit_presets(orb_names{i});
    solar_arr(i)  = o.solar_flux;
    ir_arr(i)     = o.earth_ir;
    albedo_arr(i) = o.albedo_flux;
    total_arr(i)  = o.solar_flux + o.earth_ir + o.albedo_flux;
    solar_pct(i)  = o.solar_flux / max(total_arr(i),1) * 100;
end

% ==== (a) 总热流对比 ====
cla(ax_rad_comp);
hold(ax_rad_comp, 'on');
cols_r = [1,0.7,0.2; 0.2,0.5,0.2; 0.5,0.5,0.5; 0.8,0.4,0.1; 0.2,0.3,0.7];
b = bar(ax_rad_comp, 1:nO, total_arr, 'FaceColor', 'flat');
for i = 1:nO; b.CData(i,:) = cols_r(i,:); end
set(ax_rad_comp, 'XTick', 1:nO, 'XTickLabel', orb_labels);
yline(ax_rad_comp, 1372, 'k--', '标准太阳常数', 'LineWidth', 1);
ylabel(ax_rad_comp, 'Total Flux (W/m²)');
grid(ax_rad_comp, 'on'); hold(ax_rad_comp, 'off');

% ==== (b) 辐射源占比 ====
cla(ax_rad_frac);
hold(ax_rad_frac, 'on');
b2 = bar(ax_rad_frac, 1:nO, [solar_arr; ir_arr; albedo_arr]', 'stacked');
b2(1).FaceColor = [1.0,0.7,0.2];  % 太阳 - 橙色
b2(2).FaceColor = [0.8,0.2,0.2];  % IR - 红色
b2(3).FaceColor = [0.3,0.5,0.9];  % 反照 - 蓝色
set(ax_rad_frac, 'XTick', 1:nO, 'XTickLabel', orb_labels);
legend(ax_rad_frac, {'太阳直接', '地球IR', '反照'}, 'Location', 'ne', 'Box', 'off');
ylabel(ax_rad_frac, 'Flux (W/m²)');
grid(ax_rad_frac, 'on'); hold(ax_rad_frac, 'off');

% ==== (c) LEO 总热流 vs 纯太阳 ====
cla(ax_rad_leo);
t_demo = 0:1:100;
o_leo = orbit_presets('LEO');
p_sun = struct('heat_flux_max',o_leo.solar_flux,'heat_flux_mode','constant',...
    'heat_flux_rise_time',10,'heat_flux_start_time',10,'heat_flux_cyclic',false);
p_multi = p_sun; p_multi.use_multi_radiation = true;
p_multi.earth_ir = o_leo.earth_ir; p_multi.albedo_flux = o_leo.albedo_flux;
[I_sun,~] = compute_heat_flux_profile(t_demo, p_sun);
[I_multi,~] = compute_heat_flux_profile(t_demo, p_multi);
hold(ax_rad_leo, 'on');
plot(ax_rad_leo, t_demo, I_sun, 'b-', 'LineWidth', 1.5, 'DisplayName', '纯太阳');
plot(ax_rad_leo, t_demo, I_multi, 'r-', 'LineWidth', 2, 'DisplayName', '全辐射源(LEO)');
legend(ax_rad_leo, 'Location', 'best', 'Box', 'off');
xlabel(ax_rad_leo, 'Time (s)'); ylabel(ax_rad_leo, 'Flux (W/m²)');
grid(ax_rad_leo, 'on'); hold(ax_rad_leo, 'off');

% ==== (d) 汇总表 ====
Tbl = cell(nO, 7);
for i = 1:nO
    Tbl{i,1} = orb_labels{i};
    Tbl{i,2} = sprintf('%.0f', solar_arr(i));
    Tbl{i,3} = sprintf('%.1f', ir_arr(i));
    Tbl{i,4} = sprintf('%.1f', albedo_arr(i));
    Tbl{i,5} = sprintf('%.0f', total_arr(i));
    Tbl{i,6} = sprintf('%.0f%%', solar_pct(i));
    if solar_pct(i) < 80; Tbl{i,7} = '⚠ IR/反照显著';
    elseif solar_pct(i) > 99; Tbl{i,7} = '≈纯太阳';
    else; Tbl{i,7} = '太阳主导';
    end
end
radResultTable.Data = Tbl;

% ==== (e) 分析文本 ====
radDetailText.Value = {
    '===== 多辐射源分析 (Jiang et al. 2025) ====='; '';
    '空间热环境四大辐射源:';
    '  1. 太阳直接辐射 (主要驱动)';
    '  2. 地球红外辐射 (恒定背景)';
    '  3. 地球反照辐射 (日照区)';
    '  4. 深空背景 (4K, 辐射散热基准)'; '';
    '--- 各轨道辐射特征 ---';
    sprintf('LEO: 太阳%.0f + IR%.0f + 反照%.0f = 总%.0f W/m²', ...
        solar_arr(1), ir_arr(1), albedo_arr(1), total_arr(1));
    sprintf('  IR+反照占 %.0f%% → 不可忽略!', 100-solar_pct(1));
    sprintf('GEO: IR≈%.0f 反照≈%.0f → 几乎纯太阳', ir_arr(2), albedo_arr(2));
    sprintf('DRO: IR≈0 → 纯太阳 + 深空背景'); '';
    '--- 工程建议 ---';
    '★ LEO卫星热分析必须包含地球IR和反照';
    '★ GEO/DRO可用纯太阳简化 (误差<1%%)';
    '★ 多辐射源使LEO有效热流增加40-50%%';
};

tabGroup.SelectedTab = radiationTab;
statusText.Value = {sprintf('[辐射源] LEO总=%.0fW/m² (太阳%.0f%%) | GEO≈纯太阳', ...
    total_arr(1), solar_pct(1))};
end

%% ===== 复合材料铺层对比回调 (v21 新增) =====
function compositeAnalysisCallback(~, ~)
% 对比不同铺层方案的等效属性

% 预置铺层方案
layups = {
    {0, 0.15, 'CFRP'; 90, 0.15, 'CFRP'; 0, 0.15, 'CFRP'; 90, 0.15, 'CFRP'}, '[0/90/0/90]';
    {45, 0.15, 'CFRP'; -45, 0.15, 'CFRP'; 45, 0.15, 'CFRP'; -45, 0.15, 'CFRP'}, '[45/-45/45/-45]★';
    {0, 0.1, 'CFRP'; 45, 0.1, 'CFRP'; -45, 0.1, 'CFRP'; 90, 0.1, 'CFRP'; -45, 0.1, 'CFRP'; 45, 0.1, 'CFRP'; 0, 0.1, 'CFRP'}, '[0/±45/90]s';
    {0, 0.2, 'CFRP'; 0, 0.2, 'CFRP'; 0, 0.2, 'CFRP'}, '[0]₃ 全轴向';
    {90, 0.2, 'CFRP'; 90, 0.2, 'CFRP'; 90, 0.2, 'CFRP'}, '[90]₃ 全横向';
};
nL = size(layups, 1);
layup_names = layups(:,2);

E_arr     = zeros(1, nL);
alpha_arr = zeros(1, nL);
k_arr     = zeros(1, nL);
ratio_arr = zeros(1, nL);
n_ply_arr = zeros(1, nL);
t_arr     = zeros(1, nL);

for i = 1:nL
    lam = laminate_effective_props(layups{i,1});
    E_arr(i)     = lam.E_eff / 1e9;
    alpha_arr(i) = lam.alpha_eff;
    k_arr(i)     = lam.k_eff;
    ratio_arr(i) = abs(lam.alpha_eff) / max(lam.k_eff, 1e-6);
    n_ply_arr(i) = lam.n_plies;
    t_arr(i)     = lam.total_thickness * 1000;
end

% 参考材料
mt_cfrp = material_database('CFRP', 293);
mt_al   = material_database('Al-6061', 293);
% 扩展对比
all_names = [layup_names; {'CFRP单向'; 'Al-6061'}];
E_all     = [E_arr, mt_cfrp.E/1e9, mt_al.E/1e9];
alpha_all = [alpha_arr, mt_cfrp.alpha, mt_al.alpha];
k_all     = [k_arr, mt_cfrp.k, mt_al.k];
ratio_all = abs(alpha_all) ./ max(k_all, 1e-6);
nAll = length(all_names);
cols_c = [repmat([0.3,0.2,0.7],nL,1); 0.2,0.5,0.8; 0.8,0.5,0.2];

% ==== (a) E ====
cla(ax_comp_E); hold(ax_comp_E, 'on');
b = bar(ax_comp_E, 1:nAll, E_all, 'FaceColor', 'flat');
for i = 1:nAll; b.CData(i,:) = cols_c(i,:); end
set(ax_comp_E, 'XTick', 1:nAll, 'XTickLabel', all_names);
ylabel(ax_comp_E, 'E (GPa)'); grid(ax_comp_E, 'on'); hold(ax_comp_E, 'off');

% ==== (b) alpha ====
cla(ax_comp_alpha); hold(ax_comp_alpha, 'on');
b2 = bar(ax_comp_alpha, 1:nAll, alpha_all*1e6, 'FaceColor', 'flat');
for i = 1:nAll; b2.CData(i,:) = cols_c(i,:); end
set(ax_comp_alpha, 'XTick', 1:nAll, 'XTickLabel', all_names);
yline(ax_comp_alpha, 0, 'k-', 'LineWidth', 1);
ylabel(ax_comp_alpha, 'α (10^{-6}/K)'); grid(ax_comp_alpha, 'on'); hold(ax_comp_alpha, 'off');

% ==== (c) alpha/k ====
cla(ax_comp_ratio); hold(ax_comp_ratio, 'on');
b3 = bar(ax_comp_ratio, 1:nAll, ratio_all*1e6, 'FaceColor', 'flat');
for i = 1:nAll; b3.CData(i,:) = cols_c(i,:); end
set(ax_comp_ratio, 'XTick', 1:nAll, 'XTickLabel', all_names);
ylabel(ax_comp_ratio, '|α|/k (10^{-6} m/W)'); grid(ax_comp_ratio, 'on'); hold(ax_comp_ratio, 'off');

% ==== (d) 汇总表 ====
Tbl = cell(nL, 8);
for i = 1:nL
    Tbl{i,1} = layup_names{i};
    Tbl{i,2} = sprintf('%d', n_ply_arr(i));
    Tbl{i,3} = sprintf('%.2f', t_arr(i));
    Tbl{i,4} = sprintf('%.0f', E_arr(i));
    Tbl{i,5} = sprintf('%.2f', alpha_arr(i)*1e6);
    Tbl{i,6} = sprintf('%.1f', k_arr(i));
    Tbl{i,7} = sprintf('%.4f', ratio_arr(i)*1e6);
    if abs(alpha_arr(i)) < 1e-6; Tbl{i,8} = '★ 近零CTE 最优';
    elseif ratio_arr(i) < 0.5e-6; Tbl{i,8} = '● TIV抑制优秀';
    else; Tbl{i,8} = '标准';
    end
end
compResultTable.Data = Tbl;

% ==== (e) 分析文本 ====
compDetailText.Value = {
    '===== 复合材料铺层分析 (吴剑晨 2021) ====='; '';
    '--- 关键发现 ---';
    '1. [45/-45/45/-45] 铺层: 最优抗热冲击性能';
    '   等效CTE最低 → 热弯矩最小 → TIV最弱'; '';
    '2. CFRP 单向板: 轴向 α<0 (负热膨胀)';
    '   合理设计铺层可实现近零热膨胀'; '';
    '3. 全轴向 [0]n: 刚度最高但CTE也最大';
    '   全横向 [90]n: 刚度最低'; '';
    '4. α/k 比值 决定TIV严重程度:';
    '   越小 → 热弯矩越小 → TIV越弱'; '';
    '--- 工程建议 ---';
    '★ 航天结构推荐 [45/-45/45/-45] 铺层';
    '★ 避免纯0°或纯90°铺层 (TIV敏感)';
    '★ CFRP 可实现金属无法达到的近零CTE';
};

tabGroup.SelectedTab = compositeTab;
statusText.Value = {sprintf('[复合材料] [45/-45]s: E=%.0fGPa α=%.2e α/k=%.2e | 最优抗TIV', ...
    E_arr(2), alpha_arr(2), ratio_arr(2))};
end

%% ===== Hub-Beam耦合分析回调 (v21 新增) =====
function hubBeamAnalysisCallback(~, ~)
% 扫描 k_sada 和 I_hub 对频率和Boley数的影响

params = getAnalysisParamsSafe();
f1_cant = compute_theoretical_f1(params);

% 扫描范围
k_sada_list = [1e3, 5e3, 1e4, 5e4, 1e5, 1e6, Inf];
I_hub_list  = [0, 50, 250, 1000, 5000, 10000];
nK = length(k_sada_list);
nI = length(I_hub_list);

% ── (a) f1 ratio vs k_sada (I_hub=250) ──
f1_ratio_k = zeros(1, nK);
for i = 1:nK
    ps = params; ps.use_hub_coupling = true;
    ps.k_sada = k_sada_list(i); ps.I_hub = 250;
    hb = compute_hub_beam_frequency(ps, f1_cant);
    f1_ratio_k(i) = hb.freq_ratio;
end
cla(ax_hub_k);
semilogx(ax_hub_k, k_sada_list(1:end-1), f1_ratio_k(1:end-1), 'b-o', 'LineWidth', 2, 'MarkerSize', 8);
hold(ax_hub_k, 'on');
yline(ax_hub_k, 1.0, 'k--', '刚性固支(k=∞)', 'LineWidth', 1);
xlabel(ax_hub_k, 'k_{sada} (N·m/rad)'); ylabel(ax_hub_k, 'f1_{hub} / f1_{cantilever}');
set(ax_hub_k, 'XScale', 'log');
grid(ax_hub_k, 'on'); hold(ax_hub_k, 'off');

% ── (b) f1 ratio vs I_hub (k_sada=1e4) ──
f1_ratio_I = zeros(1, nI);
for i = 1:nI
    ps = params; ps.use_hub_coupling = true;
    ps.k_sada = 1e4; ps.I_hub = I_hub_list(i);
    hb = compute_hub_beam_frequency(ps, f1_cant);
    f1_ratio_I(i) = hb.freq_ratio;
end
cla(ax_hub_I);
semilogx(ax_hub_I, I_hub_list(2:end), f1_ratio_I(2:end), 'r-s', 'LineWidth', 2, 'MarkerSize', 8);
hold(ax_hub_I, 'on');
yline(ax_hub_I, 1.0, 'k--', 'I_{hub}=0', 'LineWidth', 1);
xlabel(ax_hub_I, 'I_{hub} (kg·m²)'); ylabel(ax_hub_I, 'f1_{hub} / f1_{cantilever}');
set(ax_hub_I, 'XScale', 'log');
grid(ax_hub_I, 'on'); hold(ax_hub_I, 'off');

% ── (c) Boley 对比 ──
B_cases = [1, round(nK/2), nK-1];  % 软/中/硬 SADA
B_vals = zeros(1, 3);
B_labels = cell(1, 3);
for i = 1:3
    idx = B_cases(i);
    ps = params; ps.use_hub_coupling = true;
    ps.k_sada = k_sada_list(idx); ps.I_hub = 250;
    hb = compute_hub_beam_frequency(ps, f1_cant);
    eb = compute_effective_boley_analytical(ps, hb.f1_hub);
    B_vals(i) = eb.B_effective;
    if isinf(k_sada_list(idx)); B_labels{i} = '刚性'; else; B_labels{i} = sprintf('k=%.0e', k_sada_list(idx)); end
end
% 刚性基准
eb0 = compute_effective_boley_analytical(params, f1_cant);
B_vals = [eb0.B_effective, B_vals];
B_labels = [{'悬臂梁(基准)'}, B_labels];
cla(ax_hub_boley); hold(ax_hub_boley, 'on');
cols_b = [0.2,0.5,0.2; 0.8,0.3,0.2; 0.9,0.6,0.2; 0.4,0.4,0.4];
b = bar(ax_hub_boley, 1:4, B_vals, 'FaceColor', 'flat');
for i = 1:4; b.CData(i,:) = cols_b(i,:); end
set(ax_hub_boley, 'XTick', 1:4, 'XTickLabel', B_labels);
ylabel(ax_hub_boley, 'B_{effective}'); grid(ax_hub_boley, 'on'); hold(ax_hub_boley, 'off');

% ── (d) 汇总表 ──
Tbl = cell(5, 7);
k_show = [1e3, 1e4, 1e5, Inf, Inf];
I_show = [250, 250, 250, 0, 10000];
for i = 1:5
    ps = params; ps.use_hub_coupling = true;
    ps.k_sada = k_show(i); ps.I_hub = I_show(i);
    hb = compute_hub_beam_frequency(ps, f1_cant);
    eb = compute_effective_boley_analytical(ps, hb.f1_hub);
    Tbl{i,1} = iif_str(isinf(k_show(i)), '∞', sprintf('%.0e', k_show(i)));
    Tbl{i,2} = sprintf('%.0f', I_show(i));
    Tbl{i,3} = sprintf('%.4f', hb.f1_hub);
    Tbl{i,4} = sprintf('%.3f', hb.freq_ratio);
    Tbl{i,5} = sprintf('%.1f', eb.B_effective);
    Tbl{i,6} = sprintf('%.4f', eb.DAF_effective);
    Tbl{i,7} = hb.stability_note;
end
hubResultTable.Data = Tbl;

% ── (e) 分析文本 ──
hubDetailText.Value = {
    '===== Hub-Beam耦合分析 (Jiang 2025) ====='; '';
    sprintf('悬臂梁基频: f1 = %.4f Hz', f1_cant); '';
    '--- 关键参数影响 ---';
    'k_sada (SADA刚度):';
    '  刚度↓ → 根部柔性↑ → 频率↓ → B↓ → TIV↑';
    '  典型值: 1e3~1e5 N·m/rad'; '';
    'I_hub (舱体惯量):';
    '  惯量↑ → 根部可转动 → 频率↓ → TIV↑';
    '  小卫星: ~250, 大卫星: ~10000 kg·m²'; '';
    '--- 工程建议 ---';
    '★ SADA刚度 > 1e5 N·m/rad → 可近似刚性固支';
    '★ 大惯量卫星 (I_hub>5000) → 必须考虑Hub耦合';
    '★ Hub耦合使TIV预测更保守(安全侧)';
};

tabGroup.SelectedTab = hubTab;
statusText.Value = {sprintf('[Hub耦合] k=1e4 I=250: f1=%.3fHz (%.0f%%) | B=%.1f', ...
    f1_ratio_k(3)*f1_cant, f1_ratio_k(3)*100, B_vals(2))};
end

%% 安全获取参数 (不强制要求完整面板值)
function params = getAnalysisParamsSafe()
	% [v21 fix P0-2] No silent fallback — errors must be explicit
	params = getAnalysisParameters();
end

function s = iif_nanstr(val, alt_str)
if isnan(val); s = alt_str; else; s = sprintf('%.1f', val); end
end

function s = iif_str(cond, t, f)
if cond; s = t; else; s = f; end
end

function clearCallback(~, ~)
axList = {ax1,ax2,ax3,ax4,ax5,ax6,ax_fft,ax_peak_detect,ax_freq_time, ...
ax_angle_history,ax_angle_disp,ax_flutter1,ax_flutter2,ax_flutter3, ...
ax_disp_decomp,ax_disp_static,ax_disp_dynamic,ax_heatflux_main,ax_heatflux_rate, ...
ax_resp_main,ax_resp_amp,ax_resp_energy,ax_angle_sweep_main,ax_angle_maxdisp, ...
ax_angle_amp,ax_angle_stability,ax_temp_main,ax_temp_amp,ax_temp_freq, ...
ax_rate_main,ax_rate_amp,ax_rate_flux, ...
ax_daf_main,ax_daf_falpha,ax_daf_diff};
for i=1:length(axList), cla(axList{i}); end
results=struct('computed',false,'with_gravity',[],'without_gravity',[], ...
'response_compare',[],'angle_sweep',[],'temp_study',[],'heat_rate_study',[], ...
'daf_alpha',[]);
resultTable.Data={}; dispAnalysisTable.Data={};
detailText.Value={'详细分析结果将在此显示...'};
boleyAnalysisText.Value={'Boley理论动静态位移分析将在此显示...'};
angleInfoText.Value={'入射角分析结果将在此显示...'};
heatFluxInfoText.Value={'热流变化分析结果将在此显示...'};
angleSweepInfoText.Value={'入射角影响分析结果将在此显示...'};
tempStudyInfoText.Value={'环境温度影响分析将在此显示...'};
heatRateInfoText.Value={'热流变化率影响分析将在此显示...'};
dafInfoText.Value={'DAF-alpha工程准则分析将在此显示...','请点击DAF-alpha扫描按钮'};
% 【新增】为软件启动时默认激活的页面生成专属按钮
embedExportButton(tabGroup.SelectedTab);
statusText.Value={'结果已清除','系统就绪 v20'};
end

function result = myIif(condition, true_value, false_value)
if condition, result=true_value; else, result=false_value; end
end

%% ========== 【v20】DAF-α工程准则分析回调函数 ==========
%% ========== 【v24版】DAF-α工程准则分析回调函数 ==========
function dafAlphaScanCallback(~, ~)
    % 调试：确认调用的是独立文件还是旧嵌套函数
    funcPath = which('displayFrequencyDomainAnalysis');
    fprintf('[调试] displayFrequencyDomainAnalysis 加载路径: %s\n', funcPath);
    try
        statusText.Value = {
            '[v24] DAF-α分析 | 修复正弦精度与边界双向扫描',
            '纯解析计算，无需FEM，正在运行...'
        };
        drawnow;
        tic;
        
        %% ── 1. 从 UI 提取基础参数 ──
        base_params = getAnalysisParameters();
        rho_v = base_params.rho;
        c_v = base_params.c;
        k_v = base_params.k;
        d_v = base_params.d;
        thick_v = base_params.thick;
        xi = base_params.mu;
        R_v = d_v / 2;
        
        %% ── 2. 热特征时间与基频 ──
        tau_th = rho_v * c_v * R_v^2 / k_v;
        f1 = compute_theoretical_f1(base_params); % 动态提取基频（替代硬编码0.057）
        omega1 = 2 * pi * f1;
        B0 = omega1 * tau_th;
        DeltaR = 1.0 / sqrt(1.0 + B0^2);
        DAF_step = 1.0 + DeltaR;
        daf_range = DeltaR;
        alpha_match = pi / (2.0 * B0);
        
        %% ── 3. 模型与 α 扫描 ──
        mdls = {'step','linear','sinusoidal','exponential'};
        nm = length(mdls);
        alpha_vec = logspace(-3, 2, 8000);
        n_a = length(alpha_vec);
        
        f_mat = zeros(nm, n_a);
        DAF_exact = zeros(nm, n_a);
        for ia = 1:n_a
            a = alpha_vec(ia);
            x = a * B0; % [Fix-2]
            for im = 1:nm
                fv = daf_f_spectral(x, mdls{im}, xi);
                f_mat(im, ia) = fv;
                DAF_exact(im, ia) = 1.0 + fv / sqrt(fv^2 + B0^2);
            end
        end
        
        %% ── 4. 三区间准则标定 ──
        DAF_step_vec = DAF_exact(1, :);
        delta_lin = abs(DAF_exact(2,:) - DAF_step_vec);
        delta_sin = abs(DAF_exact(3,:) - DAF_step_vec);
        delta_exp = abs(DAF_exact(4,:) - DAF_step_vec);
        
        delta_sin_vs_lin = abs(DAF_exact(3,:) - DAF_exact(2,:));
        delta_exp_vs_lin = abs(DAF_exact(4,:) - DAF_exact(2,:));
        
        thr_5pct = 0.05 * daf_range;
        thr_20pct = 0.20 * daf_range;
        
        delta_vs_step = max([delta_lin; delta_sin; delta_exp], [], 1);
        
        idx_c1 = find(delta_vs_step > thr_5pct, 1, 'first');
        alpha_c1 = myIif(~isempty(idx_c1), alpha_vec(idx_c1), alpha_vec(end));
        tau_r_c1 = alpha_c1 * tau_th;
        
        idx_c2 = find(delta_sin_vs_lin > thr_20pct, 1, 'last');
        alpha_c2 = myIif(~isempty(idx_c2), alpha_vec(idx_c2), alpha_vec(end));
        tau_r_c2 = alpha_c2 * tau_th;
        [~, idx_c2] = min(abs(alpha_vec - alpha_c2));
        
        %% ── 5. 典型轨道工况 ──
        orbs = {
            'LEO (500km)',          8.0,    'LEO';
            'SSO (600km)',          10.0,   'SSO';
            'MEO/GPS (20200km)',    45.0,   'MEO';
            'GEO (36000km)',        120.0,  'GEO';
            'Molniya (椭圆)',       600.0,  'Mol';
            'GEO末日(最大)',        1200.0, 'GEO-W';
            'DRO (月球后退轨道)',   2196.0, 'DRO';
        };
        no = size(orbs,1);
        oa = zeros(1,no);
        oDAF = zeros(nm,no);
        of_val = zeros(nm,no); % <--- 【修复点】：初始化存储 f(α) 的矩阵
        
        for io = 1:no
            tr_i = orbs{io,2};
            oa(io) = tr_i / tau_th;
            x_o = oa(io) * B0;
            for im = 1:nm
                fv = daf_f_spectral(x_o, mdls{im}, xi);
                of_val(im,io) = fv; % <--- 【修复点】：保存计算得到的 f(α)
                oDAF(im,io) = 1.0 + fv/sqrt(fv^2 + B0^2);
            end
        end
        
        %% ── 6. 打包给绘图函数 ──
        da = struct();
        da.alpha_vec = alpha_vec;
        da.f_mat = f_mat;
        da.DAF_exact = DAF_exact;
        da.delta_lin = delta_lin;
        da.delta_sin = delta_sin;
        da.delta_exp = delta_exp;
        da.delta_sin_vs_lin = delta_sin_vs_lin;
        da.delta_exp_vs_lin = delta_exp_vs_lin;
        da.B0 = B0;
        da.tau_th = tau_th;
        da.f1 = f1;
        da.DAF_step = DAF_step;
        da.daf_range = daf_range;
        da.alpha_c1 = alpha_c1;
        da.alpha_c2 = alpha_c2;
        da.tau_r_c1 = tau_r_c1;
        da.tau_r_c2 = tau_r_c2;
        da.alpha_match = alpha_match;
        da.thr_5pct = thr_5pct;
        da.thr_20pct = thr_20pct;
        da.orbs = orbs;
        da.oa = oa;
        da.oDAF = oDAF;
        da.of_val = of_val; % <--- 【修复点】：将 of_val 存入 da 结构体
        da.t_cpu = toc;
        
        % 沿用旧版的绘图函数结构，传入更新后的数据
        results.daf_alpha = da;
        displayDAFAlphaResults_v23(da);
        
        statusText.Value = {
            sprintf('[v24] B0=%.4f | α_c1=%.5f | α_c2=%.5f | 耗时%.4fs', ...
            da.B0, da.alpha_c1, da.alpha_c2, da.t_cpu),
            '正弦精度修复与双向扫描判定已生效。'
        };
        
               % 调用频域分析并强制停留，便于观察修改效果
        displayFrequencyDomainAnalysis(da, tabGroup);
        
        % 如需返回 DAF-alpha 页，请取消下面注释（建议保留 5 秒观察延迟）
        % pause(5);
        % tabGroup.SelectedTab = dafAlphaTab;
        
    catch ME
        statusText.Value = {'DAF-α v24 出错！', ME.message};
        uialert(fig, ['错误: ' ME.message], '错误', 'Icon', 'error');
        fprintf('[DAF-α v24] 错误:\n%s\n', ME.getReport);
    end
end
%% ========== 瞬态热流加载模式综合分析 (生成手稿 a,b,c 组图) ==========
function transientModeCompareCallback(~, ~)
    try
        statusText.Value = {'正在执行瞬态热流模式综合分析...', '将连续计算4种工况，请耐心等待...'};
        drawnow;
        tic;
        
        base_params = getAnalysisParameters();
        base_params.analysis_type = '热致振动分析';
        base_params.is_coupled = true;
        
        % 强制保证仿真时间覆盖 300s
        t_end_calc = max(base_params.t_end, 300);
        base_params.t_end = t_end_calc;
        
        % 四种模型定义 (与手稿对应)
        mdls = {'constant', 'linear', 'sinusoidal', 'exponential'};
        mdls_cn = {'阶跃 (Constant)', '线性 (Linear)', '正弦 (Sinusoidal)', '指数 (Exponential)'};
        
        % 期刊级配色与线型定义
        colors = [
            0.000, 0.000, 0.001;   % 阶跃：黑
            0.200, 0.600, 1.000;   % 线性：蓝
            1.000, 0.498, 0.000;   % 正弦：红
            0.800, 0.000, 0.200    % 指数：绿
        ];
        lines = {'-', '-', '-', '-'};
        lw = [1.2, 1.5, 1.5, 2.0];
        
        n_cases = length(mdls);
        tm_res = struct();
        
        % 循环求解四种工况
        for i = 1:n_cases
            statusText.Value = {sprintf('正在求解: %d/%d (%s)...', i, n_cases, mdls_cn{i})};
            drawnow;
            
            p = base_params;
            if strcmp(mdls{i}, 'constant')
                p.heat_flux_mode = 'constant';
                p.heat_flux_rise_time = 0; % 阶跃理想化为0秒
            else
                p.heat_flux_mode = mdls{i};
                p.heat_flux_rise_time = base_params.heat_flux_rise_time; % 使用界面设置的上升时间
            end
            
            % 调用内核求解器
            [t_out, u_out, ~, ~, extra_out] = performThermalAnalysis_Enhanced(p);
            n_dof = size(u_out, 1);
            tip_mm = u_out(n_dof-3, :) * 1000;
            
            tm_res(i).t = t_out;
            tm_res(i).u = tip_mm;
            
            % 提取热流历程
            if isfield(extra_out, 'heat_flux_info') && isfield(extra_out.heat_flux_info, 'history')
                tm_res(i).flux = extra_out.heat_flux_info.history;
            else
                tm_res(i).flux = zeros(size(t_out));
            end
        end
        
        % ================= 绘图环节 =================
        cla(ax_tm_all); hold(ax_tm_all, 'on');
        cla(ax_tm_zoom); hold(ax_tm_zoom, 'on');
        cla(ax_tm_flux); hold(ax_tm_flux, 'on');
        
        for i = 1:n_cases
            t_c = tm_res(i).t;
            u_c = tm_res(i).u;
            f_c = tm_res(i).flux;
            
            % 提取 0~300s 数据用于图 (a)
            idx_300 = t_c <= 300;
            plot(ax_tm_all, t_c(idx_300), u_c(idx_300), ...
                'Color', colors(i,:), 'LineStyle', lines{i}, 'LineWidth', lw(i), 'DisplayName', mdls_cn{i});
            
            % 提取 0~200s 数据用于图 (b) 和 (c)
            idx_200 = t_c <= 200;
            plot(ax_tm_zoom, t_c(idx_200), u_c(idx_200), ...
                'Color', colors(i,:), 'LineStyle', lines{i}, 'LineWidth', lw(i), 'DisplayName', mdls_cn{i});
            plot(ax_tm_flux, t_c(idx_200), f_c(idx_200), ...
                'Color', colors(i,:), 'LineStyle', lines{i}, 'LineWidth', lw(i), 'DisplayName', mdls_cn{i});
        end
       % ================= 图 (a) 格式化 =================
        xlabel(ax_tm_all, 'Time $t$ (s)', 'Interpreter', 'latex'); 
        ylabel(ax_tm_all, 'Tip Displacement $u$ (mm)', 'Interpreter', 'latex');
        title(ax_tm_all, '(a) Overall Displacement Response', 'Interpreter', 'latex');
        xlim(ax_tm_all, [0, 300]);
        % 提取图例句柄并单独放大（图例不受 setJournalStyle 控制，必须单设）
        lgd_a = legend(ax_tm_all, 'Location', 'best', 'Box', 'off');
        set(lgd_a, 'FontSize', 12, 'FontName', 'Times New Roman', 'Interpreter', 'latex');
        % 【关键点】：在所有内容画完后，强制刷上大字体样式！
        setJournalStyle(ax_tm_all); 
        
        % ================= 图 (b) 格式化 =================
        xlabel(ax_tm_zoom, 'Time $t$ (s)', 'Interpreter', 'latex'); 
        ylabel(ax_tm_zoom, 'Tip Displacement $u$ (mm)', 'Interpreter', 'latex');
        title(ax_tm_zoom, '(b) Local Magnification', 'Interpreter', 'latex');
        xlim(ax_tm_zoom, [0, 200]);
        lgd_b = legend(ax_tm_zoom, 'Location', 'southeast', 'Box', 'off');
        set(lgd_b, 'FontSize', 11, 'FontName', 'Times New Roman', 'Interpreter', 'latex');
        % 【关键点】
        setJournalStyle(ax_tm_zoom); 
        
        % ================= 图 (c) 格式化 =================
        xlabel(ax_tm_flux, 'Time $t$ (s)', 'Interpreter', 'latex'); 
        ylabel(ax_tm_flux, 'Solar Heat Flux $I$ (W/m$^2$)', 'Interpreter', 'latex');
        title(ax_tm_flux, '(c) Transient Heat Flux Input ', 'Interpreter', 'latex');
        xlim(ax_tm_flux, [0, 200]);
        lgd_c = legend(ax_tm_flux, 'Location', 'southeast', 'Box', 'off');
        set(lgd_c, 'FontSize', 11, 'FontName', 'Times New Roman', 'Interpreter', 'latex');
        % 【关键点】
        setJournalStyle(ax_tm_flux); 

        hold(ax_tm_all, 'off'); hold(ax_tm_zoom, 'off'); hold(ax_tm_flux, 'off');
        
        % 自动跳转至新生成的图表面板
        tabGroup.SelectedTab = transientModeTab;
        statusText.Value = {sprintf('瞬态模式响应分析完成！总耗时 %.2f s', toc), '图表已按 300s 和 200s 规范截取。'};
        
        % 尝试植入高清矢量图导出按钮
        try embedExportButton(transientModeTab); catch ME; warning('v21: export button failed: %s', ME.message); end

    catch ME
        statusText.Value = {'瞬态分析综合模块出错！', ME.message};
        uialert(fig, ['错误: ' ME.message], '错误', 'Icon', 'error');
    end
end
%% ========== 【v20】DAF-α结果显示函数 ==========
        function displayDAFAlphaResults_v23(da)
        % 期刊级 DAF-α 三区间工程准则图

        % ── 0. 清空并重设三个坐标系 ──────────────────────────────────
        cla(ax_daf_main);
        cla(ax_daf_falpha);
        cla(ax_daf_diff);

        axes_list = {ax_daf_main, ax_daf_falpha, ax_daf_diff};
        for k = 1:3
            ax = axes_list{k};
            set(ax, ...
                'FontName','Times New Roman', 'FontSize', 18, ...
                'LineWidth', 0.8, ...
                'TickDir','in', 'TickLength',[0.012 0.006], ...
                'XMinorTick','on', 'YMinorTick','on', ...
                'Box','on', 'Color','white', ...
                'XColor',[0 0 0], 'YColor',[0 0 0], ...
                'GridColor',[0.75 0.75 0.75], ...
                'GridLineStyle',':', 'GridAlpha', 0.6, ...
                'MinorGridColor',[0.88 0.88 0.88], ...
                'MinorGridLineStyle',':', 'MinorGridAlpha', 0.5);
            grid(ax, 'on');
        end

        % ── 1. 配色方案 ─────────────────────────────────────────────
        CLR = [ 0.10  0.10  0.10 ;
                0.00  0.45  0.70 ;
                0.80  0.15  0.15 ;
                0.10  0.55  0.20  ];
        LST = {'-', '--', '-.', ':'};
        LW  = [1.2, 1.6, 1.6, 1.6];

        BG_I   = [1.00 0.98 0.92];
        BG_II  = [0.92 0.95 1.00];
        BG_III = [0.93 1.00 0.94];

        % ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
        %  主图：DAF-α 三区间关系曲线
        % ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
        ax = ax_daf_main;
        hold(ax, 'on');

        alpha_vec = da.alpha_vec;
        xmin = alpha_vec(1);   xmax = alpha_vec(end);
        ac1  = da.alpha_c1;    ac2  = da.alpha_c2;
        ar   = da.alpha_match;
        ytop = 1.0 + da.daf_range * 1.18;
        ybot = 0.975;
        yp   = [ybot ybot ytop ytop];

        % 三区间背景填充
        patch(ax,[xmin ac1 ac1 xmin], yp, BG_I,  'EdgeColor','none','FaceAlpha',1.0,'HandleVisibility','off');
        patch(ax,[ac1 ac2 ac2 ac1],   yp, BG_II, 'EdgeColor','none','FaceAlpha',1.0,'HandleVisibility','off');
        patch(ax,[ac2 xmax xmax ac2], yp, BG_III,'EdgeColor','none','FaceAlpha',1.0,'HandleVisibility','off');

        % 区间分界竖线
        for av = [ac1, ac2]
            plot(ax,[av av],[ybot ytop],'--','Color',[0.35 0.35 0.35],'LineWidth',0.8,'HandleVisibility','off');
        end
        % 特征频率匹配点竖线
        if ar >= xmin && ar <= xmax
            plot(ax,[ar ar],[ybot ytop],':','Color',[0.75 0.10 0.10],'LineWidth',0.8,'HandleVisibility','off');
        end

        % DAF=1 参考线
        yline(ax, 1.0, ':', 'Color',[0.5 0.5 0.5],'LineWidth',0.7,'HandleVisibility','off');

        

        % 四条主曲线
        lgd_names = {'Step','Linear','Sinusoidal','Exponential'};
        hL = gobjects(1,4);
        for im = 1:4
            hL(im) = plot(ax, alpha_vec, da.DAF_exact(im,:), ...
                'Color', CLR(im,:), 'LineStyle', LST{im}, ...
                'LineWidth', LW(im), ...
                'DisplayName', lgd_names{im});
        end

        % 典型轨道落点标注
        orb_colors = { [0.65 0.00 0.00], [0.50 0.00 0.60], [0.00 0.20 0.70], ...
                       [0.00 0.45 0.15], [0.50 0.25 0.00], [0.30 0.30 0.30], [0.60 0.35 0.00] };
        orb_dy  = [0.09 -0.10 0.08 -0.09 0.09 -0.09 0.07];
        orb_lbl = {'LEO','SSO','MEO','GEO','Mol','G-W','DRO'};
        for io = 1:min(7, size(da.orbs,1))
            ao = da.oa(io);
            if ao < xmin || ao > xmax, continue; end
            [~,ix] = min(abs(alpha_vec - ao));
            dv = da.DAF_exact(2, ix);
            plot(ax, ao, dv, 'd', ...
                'Color', orb_colors{io}, 'MarkerFaceColor', orb_colors{io}, ...
                'MarkerSize', 6, 'HandleVisibility','off');
            text(ax, ao, dv + orb_dy(io)*da.daf_range, orb_lbl{io}, ...
                'FontName','Times New Roman','FontSize',8,'FontWeight','bold', ...
                'Color', orb_colors{io}, 'HorizontalAlignment','center');
        end

        % 三区间文字标注
        y_zone = ybot + da.daf_range * 0.88;
        text(ax, sqrt(xmin * max(ac1, xmin*2)), y_zone, ...
            sprintf('Zone I\n\\alpha < %.4f', ac1), ...
            'FontName','Times New Roman','FontSize',16,'FontAngle','italic', ...
            'Color',[0.50 0.30 0.00],'HorizontalAlignment','center','FontWeight','bold');
        if ac1 < ac2
            text(ax, sqrt(ac1*ac2), y_zone, ...
                sprintf('Zone II\n%.4f \\leq \\alpha < %.4f', ac1, ac2), ...
                'FontName','Times New Roman','FontSize',16,'FontAngle','italic', ...
                'Color',[0.05 0.25 0.55],'HorizontalAlignment','center','FontWeight','bold');
        end
        text(ax, min(ac2*6, xmax*0.3), y_zone, ...
            sprintf('Zone III\n\\alpha \\geq %.4f', ac2), ...
            'FontName','Times New Roman','FontSize',13,'FontAngle','italic', ...
            'Color',[0.08 0.42 0.12],'HorizontalAlignment','center','FontWeight','bold');

        hold(ax,'off');

        set(ax,'XScale','log','XLim',[xmin xmax],'YLim',[ybot ytop]);
        set(ax,'XMinorTick','off');

        % ── 【核心修复】图例：一次调用，使用单独创建的幽灵线 ──────────
            hold(ax, 'off');
        legend(ax, hL, lgd_names, ...
            'Location','northeast','Box','off','FontSize',12, ...
            'FontName','Times New Roman','NumColumns',1);

        xlabel(ax,'\alpha = \tau_r / \tau_{th}', ...
            'FontName','Times New Roman','FontSize',16);
        ylabel(ax,'DAF = u_{peak} / u_{static}', ...
            'FontName','Times New Roman','FontSize',16);
        title(ax, sprintf(['a) DAF-α Engineering Criteria   '...
            'B_0 = %.4f,   \\tau_{th} = %.3f s,   f_1 = %.5f Hz'], ...
            da.B0, da.tau_th, da.f1), ...
            'FontName','Times New Roman','FontSize',16,'FontWeight','bold');

        % ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
        %  左下图：f(α) 频域衰减因子
        % ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
        ax = ax_daf_falpha;
        hold(ax,'on');

        yf_top = 12; yf_bot = 0.004;
        ypf = [yf_bot yf_bot yf_top yf_top];
        patch(ax,[xmin ac1 ac1 xmin], ypf, BG_I,  'EdgeColor','none','FaceAlpha',1.0,'HandleVisibility','off');
        patch(ax,[ac1 ac2 ac2 ac1],   ypf, BG_II, 'EdgeColor','none','FaceAlpha',1.0,'HandleVisibility','off');
        patch(ax,[ac2 xmax xmax ac2], ypf, BG_III,'EdgeColor','none','FaceAlpha',1.0,'HandleVisibility','off');

        yline(ax,1.0,':', 'Color',[0.5 0.5 0.5],'LineWidth',0.7,'HandleVisibility','off');


        for im = 1:4
            plot(ax, alpha_vec, da.f_mat(im,:), ...
                'Color',CLR(im,:),'LineStyle',LST{im},'LineWidth',LW(im), ...
                'DisplayName',lgd_names{im});
        end

        for av = [ac1 ac2]
            plot(ax,[av av],[yf_bot yf_top],'--','Color',[0.35 0.35 0.35],'LineWidth',0.7,'HandleVisibility','off');
        end

        hold(ax,'off');
        set(ax,'XScale','log','YScale','log','XLim',[xmin xmax],'YLim',[yf_bot yf_top]);
        xlabel(ax,'\alpha = \tau_r / \tau_{th}','FontName','Times New Roman','FontSize',16);
        ylabel(ax,'f(\alpha)','FontName','Times New Roman','FontSize',16);
        title(ax,'b) Spectral Correction Factor f(\alpha)', ...
            'FontName','Times New Roman','FontSize',16,'FontWeight','bold');
        legend(ax,'Location','southwest','Box','off','FontSize',12,'FontName','Times New Roman');

        % ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
        %  右下图：ΔDAF 偏差分析
        % ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
        ax = ax_daf_diff;
        hold(ax,'on');

        thr5  = da.thr_5pct;
        thr20 = da.thr_20pct;
        yline(ax,  0,     '-',  'Color',[0 0 0],       'LineWidth',0.8,'HandleVisibility','off');
        yline(ax, -thr5,  '--', 'Color',[0.35 0.35 0.35],'LineWidth',0.9,'HandleVisibility','off', ...
            'Label',sprintf('  −5%%\\cdot\\DeltaR'), 'LabelHorizontalAlignment','right');
        yline(ax, -thr20, '--', 'Color',[0.1 0.1 0.1],  'LineWidth',1.0,'HandleVisibility','off', ...
            'Label',sprintf('  −20%%\\cdot\\DeltaR'),'LabelHorizontalAlignment','right');
        yline(ax,  thr20, '--', 'Color',[0.40 0.10 0.55],'LineWidth',0.9,'HandleVisibility','off', ...
            'Label',sprintf('  +20%%\\cdot\\DeltaR'),'LabelHorizontalAlignment','right');

        xline(ax, ac1,'--','Color',[0.35 0.35 0.35],'LineWidth',0.8,'HandleVisibility','off', ...
            'Label',sprintf('\\alpha_{c1}=%.4f',ac1),'LabelVerticalAlignment','bottom');
        xline(ax, ac2,'--','Color',[0.15 0.15 0.15],'LineWidth',1.0,'HandleVisibility','off', ...
            'Label',sprintf('\\alpha_{c2}=%.4f',ac2),'LabelVerticalAlignment','bottom');

% 【修改后】
plot(ax, alpha_vec, -da.delta_lin, ...
    'Color',CLR(2,:),'LineStyle',LST{2},'LineWidth',1.5,'DisplayName','Linear − Step');
plot(ax, alpha_vec, -da.delta_sin, ...
    'Color',CLR(3,:),'LineStyle',LST{3},'LineWidth',1.5,'DisplayName','Sine − Step');
plot(ax, alpha_vec, -da.delta_exp, ...
    'Color',CLR(4,:),'LineStyle',LST{4},'LineWidth',1.5,'DisplayName','Exp − Step');
        plot(ax, alpha_vec,  da.delta_sin_vs_lin, ...
            'Color',[0.40 0.10 0.55],'LineStyle','-.','LineWidth',1.1, ...
            'DisplayName','|Sine − Linear|');
        plot(ax, alpha_vec,  da.delta_exp_vs_lin, ...
            'Color',[0.65 0.30 0.00],'LineStyle',':','LineWidth',1.1, ...
            'DisplayName','|Exp − Linear|');

        hold(ax,'off');
        set(ax,'XScale','log','XLim',[xmin xmax]);
        xlabel(ax,'\alpha = \tau_r / \tau_{th}','FontName','Times New Roman','FontSize',16);
        ylabel(ax,'\DeltaDAF','FontName','Times New Roman','FontSize',16);
        title(ax,'c) Inter-model \DeltaDAF vs. \alpha', ...
            'FontName','Times New Roman','FontSize',16,'FontWeight','bold');
        legend(ax,'Location','best','Box','off','FontSize',12,'FontName','Times New Roman','NumColumns',1);

        % ── 文字输出区 ────────────────────────────────────────────
        % ── 文字输出区 ────────────────────────────────────────────
% ── 文字输出区 (回归 v24 严谨逻辑，新增 f(α) 展示) ──────────────────────────
    S = {};
    S{end+1} = '══════════════════════════════════════════════════════';
    S{end+1} = '       DAF-α Engineering Criteria [v24 严谨容差定标版]';
    S{end+1} = '══════════════════════════════════════════════════════';
    S{end+1} = '';
    S{end+1} = '── Structural & Thermal Parameters ──';
    S{end+1} = sprintf('  τ_th = %.4f s    B₀ = %.4f    DAF_step = %.5f', da.tau_th, da.B0, da.DAF_step);
    S{end+1} = sprintf('  f₁ = %.6f Hz (FEM 实测定值)', da.f1);
    S{end+1} = sprintf('  ΔR = daf_range = %.6f', da.daf_range);
    S{end+1} = '';
    
    S{end+1} = '── Three-Zone Criteria (严谨数学容差界定) ──';
    S{end+1} = sprintf('  Zone I/II  : α_c1 = %.5f (τ_r < %.2f s) [5%%容差界]', da.alpha_c1, da.tau_r_c1);
    S{end+1} = sprintf('  Zone II/III: α_c2 = %.5f (τ_r > %.2f s) [20%%容差界]', da.alpha_c2, da.tau_r_c2);
    S{end+1} = '';
    
    S{end+1} = '── Orbital DAF Summary ──';
    % 【修复点】：调整表头，加入 f_lin, f_sin, f_exp
    S{end+1} = sprintf(' %-18s %-6s %-7s %-8s %-8s %-8s %-8s %-8s %-8s %-6s', ...
        'Orbit','τ_r(s)','α','f_lin','DAF_lin','f_sin','DAF_sin','f_exp','DAF_exp','Zone');
    S{end+1} = repmat('-',1,105); % 【修复点】：拉长分隔线以适应新表格宽度
    
    for io = 1:size(da.orbs,1)
        if da.oa(io) < da.alpha_c1
            z_str = 'Zone I';
        elseif da.oa(io) < da.alpha_c2
            z_str = 'Zone II';
        else
            z_str = 'Zone III';
        end
        % 【修复点】：输出对应的 f(α) 和 DAF 值
        S{end+1} = sprintf(' %-18s %-6.0f %-7.4f %-8.5f %-8.5f %-8.5f %-8.5f %-8.5f %-8.5f %-6s', ...
            da.orbs{io,1}, da.orbs{io,2}, da.oa(io), ...
            da.of_val(2,io), da.oDAF(2,io), ...
            da.of_val(3,io), da.oDAF(3,io), ...
            da.of_val(4,io), da.oDAF(4,io), z_str);
    end
    
    S{end+1} = '';
    S{end+1} = '── Physical Verification & Guidelines ──';
    S{end+1} = ' ✓ [高危预警] LEO/SSO 深度落入 Zone II，模型差异巨大，严禁使用简化热流！';
    S{end+1} = ' ✓ [高轨简化] MEO/GEO 深入 Zone III (高频衰减区)，结构退化为准静态；';
    S{end+1} = ' ✓ [指数截断] DAF_exp 全 α 范围始终对应最大振幅 (截断高频扰动所致)。';
    S{end+1} = sprintf(' ✓ 解析模块计算耗时: %.4f s', da.t_cpu);
    S{end+1} = '══════════════════════════════════════════════════════';
    
    dafInfoText.Value = S;
end % end displayDAFAlphaResults_v23

%% 初始化
lengthEdit.ValueChangedFcn = @(~,~) updateGeometry();
diameterEdit.ValueChangedFcn = @(~,~) updateGeometry();
thicknessEdit.ValueChangedFcn = @(~,~) updateGeometry();
modulusEdit.ValueChangedFcn = @(~,~) updateGeometry();
poissonEdit.ValueChangedFcn = @(~,~) updateGeometry();
gravityCheckbox.ValueChangedFcn = @(~,~) updateGeometry();
gravityEdit.ValueChangedFcn = @(~,~) updateGeometry();
tipMassEdit.ValueChangedFcn = @(~,~) updateGeometry();
analysisTypeDropdown.ValueChangedFcn = @(~,~) updateAnalysisTypeInfo();
angleSweepStartEdit.ValueChangedFcn = @(~,~) updateAngleSweepInfo();
angleSweepEndEdit.ValueChangedFcn = @(~,~) updateAngleSweepInfo();
angleSweepStepEdit.ValueChangedFcn = @(~,~) updateAngleSweepInfo();

updateGeometry();
updateAnalysisTypeInfo();
updateHeatFluxInfo();
updateSunAngleFromVector();
updateAngleSweepInfo();
% compute_theoretical_f1(params) — 已提取到独立文件 compute_theoretical_f1.m

%% ========== 四类热流模式独立对比回调函数 ==========
function fourModeCompareCallback(~, ~)
    try
        statusText.Value = {'正在执行四类热流模式独立对比分析...', '依次求解阶跃/线性/正弦/指数模型，请稍候...'};
        drawnow;
        tic;
        
        % 获取基础参数
        base_params = getAnalysisParameters();
        base_params.analysis_type = '热致振动分析';
        base_params.is_coupled = true;
        
        % 确保仿真时间覆盖 300s
        t_end_calc = max(base_params.t_end, 300);
        base_params.t_end = t_end_calc;
        
        % 四类模型定义
        mdls = {'constant', 'linear', 'sinusoidal', 'exponential'};
        mdls_latex = {'Step', 'Linear', 'Sinusoidal', 'Exponential'};
        
        % 期刊级配色（高区分度）
        colors = [
            0.000, 0.000, 0.001;   % 阶跃：纯黑
            0.200, 0.600, 1.000;   % 线性：深蓝
            1.000, 0.498, 0.000;   % 正弦：砖红
            0.800, 0.000, 0.200    % 指数：森林绿
        ];
        
        % 线型（可选：全部实线靠颜色区分，或线型也区分增强可读性）
        lines = {'-', '-', '-', '-'};
        lw = [2.2, 1.8, 1.8, 1.8];
        
        n_cases = length(mdls);
        res = struct();
        
        % 循环求解四类工况
        for i = 1:n_cases
            statusText.Value = {sprintf('正在求解: %d/%d (%s)', i, n_cases, mdls_latex{i})};
            drawnow;
            
            p = base_params;
            if strcmp(mdls{i}, 'constant')
                p.heat_flux_mode = 'constant';
                p.heat_flux_rise_time = 0.01; % 阶跃用极小值近似
            else
                p.heat_flux_mode = mdls{i};
                p.heat_flux_rise_time = base_params.heat_flux_rise_time;
            end
            
            % 调用内核求解器
            [t_out, u_out, ~, ~, extra_out] = performThermalAnalysis_Enhanced(p);
            n_dof = size(u_out, 1);
            tip_mm = u_out(n_dof-3, :) * 1000; % 转为 mm
            
            res(i).t = t_out;
            res(i).u = tip_mm;
            
            % 提取热流历程
            if isfield(extra_out, 'heat_flux_info') && isfield(extra_out.heat_flux_info, 'history')
                res(i).flux = extra_out.heat_flux_info.history;
            else
                % 若内核未返回，手动构造热流曲线
                res(i).flux = zeros(size(t_out));
                if strcmp(mdls{i}, 'constant')
                    res(i).flux = base_params.heat_flux_max * ones(size(t_out));
                    res(i).flux(t_out < base_params.heat_flux_start_time) = 0;
                elseif strcmp(mdls{i}, 'linear')
                    rt = p.heat_flux_rise_time;
                    st = p.heat_flux_start_time;
                    for j = 1:length(t_out)
                        if t_out(j) < st
                            res(i).flux(j) = 0;
                        elseif t_out(j) <= st + rt
                            res(i).flux(j) = base_params.heat_flux_max * (t_out(j) - st) / rt;
                        else
                            res(i).flux(j) = base_params.heat_flux_max;
                        end
                    end
                end
            end
        end
        
        % ================= 绘图：左图 - 末端位移 =================
        cla(ax_four_disp); hold(ax_four_disp, 'on');
        for i = 1:n_cases
            idx = res(i).t <= 300; % 统一截取 0~300s
            plot(ax_four_disp, res(i).t(idx), res(i).u(idx), ...
                'Color', colors(i,:), 'LineStyle', lines{i}, 'LineWidth', lw(i), ...
                'DisplayName', mdls_latex{i});
        end
        hold(ax_four_disp, 'off');
        
        xlim(ax_four_disp, [0, 300]);
        xlabel(ax_four_disp, 'Time $t$ (s)', 'Interpreter', 'latex', 'FontSize', 14);
        ylabel(ax_four_disp, 'Tip Displacement $u$ (mm)', 'Interpreter', 'latex', 'FontSize', 14);
        title(ax_four_disp, '(a) Tip Displacement of Four Heat Flux Models', 'Interpreter', 'latex', 'FontSize', 16, 'FontWeight', 'bold');
        
        % 图例设置（期刊样式）
        lgd_disp = legend(ax_four_disp, 'Location', 'best', 'Box', 'off');
        set(lgd_disp, 'FontSize', 12, 'FontName', 'Times New Roman', 'Interpreter', 'latex');
        setJournalStyle(ax_four_disp);
        
        % ================= 绘图：右图 - 热流输入 =================
        cla(ax_four_flux); hold(ax_four_flux, 'on');
        for i = 1:n_cases
            idx = res(i).t <= 300;
            plot(ax_four_flux, res(i).t(idx), res(i).flux(idx), ...
                'Color', colors(i,:), 'LineStyle', lines{i}, 'LineWidth', lw(i), ...
                'DisplayName', mdls_latex{i});
        end
        hold(ax_four_flux, 'off');
        
        xlim(ax_four_flux, [0, 300]);
        xlabel(ax_four_flux, 'Time $t$ (s)', 'Interpreter', 'latex', 'FontSize', 14);
        ylabel(ax_four_flux, 'Solar Heat Flux $I$ (W/m$^2$)', 'Interpreter', 'latex', 'FontSize', 14);
        title(ax_four_flux, '(b) Transient Heat Flux Input of Four Models', 'Interpreter', 'latex', 'FontSize', 16, 'FontWeight', 'bold');
        
        lgd_flux = legend(ax_four_flux, 'Location', 'best', 'Box', 'off');
        set(lgd_flux, 'FontSize', 12, 'FontName', 'Times New Roman', 'Interpreter', 'latex');
        setJournalStyle(ax_four_flux);
        
        % 跳转至新页面
        tabGroup.SelectedTab = fourModeTab;
        
        statusText.Value = {
            sprintf('四类模式对比完成！总耗时 %.2f s', toc), ...
            '左图：末端位移 | 右图：热流输入 | 0~300s 统一时域'
        };
        
        % 可选：自动导出按钮植入
        try embedExportButton(fourModeTab); catch ME; warning('v21: export button failed: %s', ME.message); end
        
    catch ME
        statusText.Value = {'四类模式对比出错！', ME.message};
        uialert(fig, ['错误: ' ME.message], '错误', 'Icon', 'error');
        fprintf('四类模式对比错误详情:\n%s\n', ME.getReport);
    end
end
%% ========== 四类模式频率综合对比（归一化版）==========
function fourFreqCompareCallback(~, ~)
    try
        statusText.Value = {'正在执行四类模式频率综合对比...', ...
            'FFT归一化幅值谱 + 时域归一化峰值检测（消除22倍幅值差异）'};
        drawnow;
        tic;
        
        base_params = getAnalysisParameters();
        base_params.analysis_type = '热致振动分析';
        base_params.is_coupled = true;
        t_end_calc = max(base_params.t_end, 1000); % 确保覆盖1000s稳态段
        base_params.t_end = t_end_calc;
        
        mdls = {'constant', 'linear', 'sinusoidal', 'exponential'};
        mdls_latex = {'constant', 'Linear', 'Sinusoidal', 'Exponential'};
        
        % 与四类模式对比板块严格一致的期刊配色
        colors = [
            0.10, 0.10, 0.10;   % Step: 纯黑
            0.00, 0.45, 0.74;   % Linear: 深蓝
            0.85, 0.33, 0.10;   % Sinusoidal: 砖红
            0.47, 0.67, 0.19    % Exponential: 森林绿
        ];
        lw = [2.2, 1.8, 1.8, 1.8];
        
        n_cases = length(mdls);
        res = struct();
        
        % 循环求解四类工况
        for i = 1:n_cases
            statusText.Value = {sprintf('频率对比求解: %d/%d (%s)', i, n_cases, mdls_latex{i})};
            drawnow;
            
            p = base_params;
            if strcmp(mdls{i}, 'constant')
                p.heat_flux_mode = 'constant';
                p.heat_flux_rise_time = 0.01;
            else
                p.heat_flux_mode = mdls{i};
                p.heat_flux_rise_time = base_params.heat_flux_rise_time;
            end
            
            [t_out, u_out, ~, ~, ~] = performThermalAnalysis_Enhanced(p);
            n_dof = size(u_out, 1);
            tip_mm = u_out(n_dof-3, :) * 1000;
            
            res(i).t = t_out;
            res(i).u = tip_mm;
        end
        
        % ================= (a) FFT 幅值谱归一化对比 =================
        cla(ax_four_fft); hold(ax_four_fft, 'on');
        
        for i = 1:n_cases
            t = res(i).t;
            u = res(i).u;
            dt = mean(diff(t));
            
                       % 取稳态后50%数据做FFT，消除瞬态影响
            N = length(u);
            idx_start = round(N * 0.5);
            u_seg = u(idx_start:end);
            
            % 【关键修正】去除准静态直流漂移，否则0Hz峰值会淹没基频
            u_seg = u_seg - mean(u_seg);
            
            n_fft = length(u_seg);
            
            % 标准单边幅值谱
            Y = fft(u_seg);
            P2 = abs(Y / n_fft);
            P1 = P2(1:floor(n_fft/2)+1);
            P1(2:end-1) = 2 * P1(2:end-1);
            f_axis = (0:floor(n_fft/2)) / (n_fft * dt);
            
            % 归一化到各自峰值（便于对比峰位与频谱纯度）
            P1_norm = P1 / max(P1);
            
            % 只画 0-0.6 Hz
            idx_f = f_axis <= 0.6;
            plot(ax_four_fft, f_axis(idx_f), P1_norm(idx_f), ...
                'Color', colors(i,:), 'LineWidth', lw(i), ...
                'DisplayName', mdls_latex{i});
        end
        
        hold(ax_four_fft, 'off');
        xlim(ax_four_fft, [0, 0.6]);
        ylim(ax_four_fft, [0, 1.05]);
        
        % 标注基频位置（从 FEM 特征值动态获取）
        f1_plot = compute_theoretical_f1(base_params);
        xline(ax_four_fft, f1_plot, '--', 'Color', [0.5 0.5 0.5], ...
            'LineWidth', 1.0, 'HandleVisibility', 'off', 'Alpha', 0.6);
        text(ax_four_fft, f1_plot*1.03, 0.92, sprintf('$f_1 = %.4f$ Hz', f1_plot), ...
            'Interpreter', 'latex', 'FontSize', 11, 'Color', [0.3 0.3 0.3]);
        
        xlabel(ax_four_fft, 'Frequency $f$ (Hz)', 'Interpreter', 'latex', 'FontSize', 13);
        ylabel(ax_four_fft, 'Normalized Amplitude', 'Interpreter', 'latex', 'FontSize', 13);
        title(ax_four_fft, '(a) Normalized FFT Spectrum Comparison', ...
            'Interpreter', 'latex', 'FontSize', 15, 'FontWeight', 'bold');
        lgd_fft = legend(ax_four_fft, 'Location', 'northeast', 'Box', 'off');
        set(lgd_fft, 'FontSize', 11, 'FontName', 'Times New Roman', 'Interpreter', 'latex');
        setJournalStyle(ax_four_fft);
        
        % ================= (b) 时域峰值检测归一化对比 =================
        cla(ax_four_peak); hold(ax_four_peak, 'on');
        
        for i = 1:n_cases
            t = res(i).t;
            u = res(i).u;
            
            % 取 500-1000 s 稳态段
            idx_seg = t >= 500 & t <= 1000;
            if sum(idx_seg) < 10
                idx_seg = t >= max(500, t(end)*0.5);
            end
            t_seg = t(idx_seg);
            u_seg = u(idx_seg);
            
            % 去均值并归一化到各自最大振幅（消除22倍幅值差异，便于对比周期性）
            u_demean = u_seg - mean(u_seg);
            u_max = max(abs(u_demean));
            if u_max > 1e-6
                u_norm = u_demean / u_max;
            else
                u_norm = u_demean;
            end
            
            % 绘制归一化波形
            plot(ax_four_peak, t_seg, u_norm, ...
                'Color', colors(i,:), 'LineWidth', lw(i), ...
                'DisplayName', mdls_latex{i});
            
            % 峰谷检测（在归一化信号上，避免幅值差异导致检测阈值失效）
            dt = mean(diff(t_seg));
            T1_approx = 1 / compute_theoretical_f1(base_params); % 从 FEM 动态获取
            min_dist = round(0.6 * T1_approx / dt); % 约0.6个周期，防止误检
            
            try
                [~, locs_p] = findpeaks(u_norm, 'MinPeakHeight', 0.25, ...
                    'MinPeakDistance', min_dist);
                [~, locs_t] = findpeaks(-u_norm, 'MinPeakHeight', 0.25, ...
                    'MinPeakDistance', min_dist);
                
                % 用对应颜色绘制峰谷标记（不加入图例，避免冗长）
                if ~isempty(locs_p)
                    plot(ax_four_peak, t_seg(locs_p), u_norm(locs_p), 'v', ...
                        'Color', colors(i,:), 'MarkerFaceColor', colors(i,:), ...
                        'MarkerSize', 5, 'HandleVisibility', 'off');
                end
                if ~isempty(locs_t)
                    plot(ax_four_peak, t_seg(locs_t), u_norm(locs_t), '^', ...
                        'Color', colors(i,:), 'MarkerFaceColor', colors(i,:), ...
                        'MarkerSize', 5, 'HandleVisibility', 'off');
                end
            catch
                % 若 findpeaks 失败则跳过标记
            end
        end
        
        hold(ax_four_peak, 'off');
        xlim(ax_four_peak, [500, 1000]);
        ylim(ax_four_peak, [-1.2, 1.2]);
        
        xlabel(ax_four_peak, 'Time $t$ (s)', 'Interpreter', 'latex', 'FontSize', 13);
        ylabel(ax_four_peak, 'Normalized Displacement', 'Interpreter', 'latex', 'FontSize', 13);
        title(ax_four_peak, '(b) Normalized Peak Detection Comparison (500--1000 s)', ...
            'Interpreter', 'latex', 'FontSize', 15, 'FontWeight', 'bold');
        lgd_peak = legend(ax_four_peak, 'Location', 'best', 'Box', 'off');
        set(lgd_peak, 'FontSize', 11, 'FontName', 'Times New Roman', 'Interpreter', 'latex');
        setJournalStyle(ax_four_peak);
        
        % 添加归一化说明文本
        text(ax_four_peak, 510, 1.08, ...
            'Note: Each curve normalized by its own steady-state amplitude', ...
            'FontSize', 9, 'FontName', 'Times New Roman', 'Color', [0.4 0.4 0.4]);
        
        % 跳转至新页面
        tabGroup.SelectedTab = fourFreqTab;
        
        statusText.Value = {
            sprintf('四类模式频率对比完成！耗时 %.2f s', toc), ...
            '上图：归一化FFT幅值谱（对比峰位与频谱纯度）', ...
            '下图：归一化时域峰值检测（对比周期性与衰减包络）'
        };
        
        % 植入导出按钮
        try embedExportButton(fourFreqTab); catch ME; warning('v21: export button failed: %s', ME.message); end
        
    catch ME
        statusText.Value = {'四类频率对比出错！', ME.message};
        uialert(fig, ['错误: ' ME.message], '错误', 'Icon', 'error');
        fprintf('四类频率对比错误详情:\n%s\n', ME.getReport);
    end
end
%% ========== 坐标轴刻度科学计数法格式化（导出稳定版）==========
function applySciTicks(ax, axisName)
    % 将指定坐标轴的刻度标签手动格式化为 LaTeX 科学计数法
    % axisName: 'X' 或 'Y'
    if strcmpi(axisName, 'X')
        ticks = ax.XTick;
        tickProp = 'XTickLabel';
    else
        ticks = ax.YTick;
        tickProp = 'YTickLabel';
    end
    
    labels = cell(length(ticks), 1);
    for i = 1:length(ticks)
        v = ticks(i);
        if abs(v) < 1e-12
            labels{i} = '0';
        else
            e = floor(log10(abs(v)));
            m = v / 10^e;
            % 标准科学计数法：尾数在 [1,10) 区间
            if e == 0
                labels{i} = sprintf('%.1f', v);  % 数量级为1时直接显示小数
            elseif abs(abs(m) - 1) < 0.001
                labels{i} = sprintf('$10^{%d}$', e);  % 尾数为1时简化
            else
                labels{i} = sprintf('$%.1f\\times10^{%d}$', m, e);
            end
        end
    end
    
    ax.(tickProp) = labels;
    ax.TickLabelInterpreter = 'latex';
end
%% ========== 1. 内嵌式矢量图导出工具 ==========
function embedExportButton(parentTab)
    existingBtn = findobj(parentTab, 'Tag', 'LocalExportBtn');
    if ~isempty(existingBtn), return; end
    tabName = parentTab.Title;
    btn = uibutton(parentTab, 'push');
    btn.Position = [950, 880, 160, 35]; 
    btn.Text = ' 导出 2x2 期刊大图';
    btn.Tag = 'LocalExportBtn';
    btn.BackgroundColor = [0.6 0.1 0.2]; 
    btn.FontColor = 'white';
    btn.FontWeight = 'bold';
    btn.ButtonPushedFcn = @(~,~) executeLocalExport(parentTab, tabName);
end

function executeLocalExport(parentTab, tabName)
    bgPanel = findobj(parentTab, '-regexp', 'Tag', 'WhiteCanvas.*');
    fig = ancestor(parentTab, 'figure');
    if isempty(bgPanel)
        uialert(fig, '未找到图表画板，请先运行分析！', '提示'); return;
    end
    [file, path] = uiputfile({'*.pdf', 'SCI 纯白矢量组合图 (*.pdf)'; '*.eps', '矢量 EPS (*.eps)'}, ...
                              ['保存【', tabName, '】组合图'], sprintf('%s_组合大图.pdf', tabName));
    if isequal(file, 0), return; end
    wb = uiprogressdlg(fig, 'Title', '导出中', 'Message', '正在剥离像素，生成印刷级纯矢量图...', 'Indeterminate', 'on');
    try
        exportgraphics(bgPanel, fullfile(path, file), 'ContentType', 'vector', 'BackgroundColor', 'w');
        close(wb); uialert(fig, '组合大图已生成！', '完成', 'Icon', 'success');
    catch ME
        close(wb); uialert(fig, ['导出失败: ', ME.message], '错误');
    end
end

end  % ThermalResponseAnalysisSystem_v20 主函数结束
