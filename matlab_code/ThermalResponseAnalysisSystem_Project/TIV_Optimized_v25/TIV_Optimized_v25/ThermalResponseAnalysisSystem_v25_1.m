function ThermalResponseAnalysisSystem_v25_1()
% 一维杆件结构热致响应分析系统 v25.1 — literature-aware validated-screening architecture
% 功能：热变形分析 + 热致振动分析 + 热颤振分析 + 重力效应
% + 优化基频提取分析 + 太阳入射角分析 + 动静态位移分析
% + 热流渐变模式分析 + 响应类型对比分析
% + [v24] 复合材料CLT + Hub-Beam耦合 + 振幅增长率与事件时间

% Ensure src/ subdirectories are on path
project_root = fileparts(mfilename('fullpath'));
src_root = fullfile(project_root, 'src');
v25_root = fullfile(src_root, 'v25');
if exist(src_root,'dir'), addpath(genpath(src_root)); end
if exist(v25_root,'dir'), addpath(v25_root,'-begin'); end
addpath(project_root,'-begin');
tiv_startup_v25_1(project_root);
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
fig = uifigure('Name', '一维杆件结构热致响应分析系统 v25.1', ...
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
'Value', 5400, 'Limits', [1000, 2000000], 'Enable', 'off', ...
'FontSize', 9);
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
    'Value', '[0.5, 0, 0.866025403784]', ...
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
    'Value', {'系统就绪 v25.1', '已加载瞬态模式综合分析模块'}, ...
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
boleyResultTable = uitable(boleyTab, 'Position', [30, 10, 1100, 180], ...
    'ColumnName', {'tau_r(s)', 'tau_th(s)', 'tau_eff(s)', 'alpha', 'B_classical', 'B_eff', 'DAF_classical', 'DAF_eff', 'DAF_FEM', 'Error_DAF%', 'Region', 'Status'}, ...
    'ColumnWidth', {55, 65, 65, 50, 65, 60, 75, 65, 65, 65, 120, 100}, 'FontSize', 9);

% Summary text area for Boley curves conclusion
boleySummaryText = uitextarea(boleyTab, 'Position', [600, 50, 530, 370], ...
    'Value', {'点击执行Boley分析按钮'}, ...
    'FontSize', 9, 'Editable', 'off');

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
xlabel(ax_mat_alpha, 'Material', 'FontSize', 10);
ylabel(ax_mat_alpha, 'α (1/K)', 'FontSize', 10);
setJournalStyle(ax_mat_alpha);

% (c) 关键比值 α/k vs T (TIV控制参数)
ax_mat_ratio = uiaxes(materialTab, 'Position', [770, 480, 340, 370]);
title(ax_mat_ratio, '(c) α/k 比值 vs 温度 (TIV关键参数)', 'FontSize', 11, 'FontWeight', 'bold');
xlabel(ax_mat_ratio, 'Material', 'FontSize', 10);
ylabel(ax_mat_ratio, 'α/k (m/W)', 'FontSize', 10);
setJournalStyle(ax_mat_ratio);

% (d) 材料属性汇总表
matResultTable = uitable(materialTab, 'Position', [10, 50, 1120, 200], ...
    'ColumnName', {'Material', 'Source ID', 'T(K)', 'rho(kg/m3)', 'cp(J/kgK)', 'E(GPa)', 'k(W/mK)', 'α(μ/K)', 'a(m2/s)', 'E/ρ(Mm2/s2)', 'f1(Hz)', 'tau_T(s)', 'B_RSS', 'Data Status', 'Warning'}, ...
    'ColumnWidth', {80, 90, 45, 65, 60, 55, 60, 55, 70, 75, 60, 60, 55, 85, 100}, 'FontSize', 8);

% (e) 当前材料属性对比文本
matDetailText = uitextarea(materialTab, 'Position', [10, 260, 1120, 200], ...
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
    'ColumnName', {'Orbit','Alt(km)','Period(s)','Period(min)','Umbra(s)','Umbra(min)','Pen(s)','B_classical','B_RSS','DAF_RSS','DAF_FEM','Region','Data Source','Status','Ref','Warning'}, ...
    'ColumnWidth', {40,50,60,55,60,55,50,65,60,65,60,70,120,95,60,80}, 'FontSize', 10);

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
    'ColumnName', {'Case','Config','Model','Valid','Stability','g/g0','LoadDir','P_tip(N)','P_self(N)','P/Pcr','f_gr(Hz)','f_orb(Hz)','Cf_go','Cf_og','B_gr','B_orb','DAF_gr','DAF_orb','A_gr','A_orb','A_ratio','Source','Status'}, ...
    'ColumnWidth', {45,85,95,40,55,40,55,55,55,45,60,60,50,50,50,50,55,55,45,45,45,80,120}, 'FontSize', 10);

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
title(ax_sep_energy, '(c) Energy Partition', 'FontSize', 11, 'FontWeight', 'bold');
ylabel(ax_sep_energy, 'Energy %', 'FontSize', 10);
setJournalStyle(ax_sep_energy);

% (d) 汇总表
sepResultTable = uitable(sepMetricsTab, 'Position', [30, 50, 700, 380], ...
    'ColumnName', {'Model', 'RiseDef', 'RMS_qs(mm)', 'RMS_dyn(mm)', 'eta_post', 'Class', 'DAF_Boley', 'DAF_ext', 'P_dyn(%)', 'C_dyn(%)', 'Valid', 'RecErr'}, ...
    'ColumnWidth', {55, 65, 65, 65, 55, 60, 65, 55, 55, 55, 40, 50}, 'FontSize', 9);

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
ylabel(ax_sens_rank, '', 'FontSize', 10);
setJournalStyle(ax_sens_rank);

% (d) 汇总表 + 建议
sensResultTable = uitable(sensitivityTab, 'Position', [580, 50, 520, 380], ...
    'ColumnName', {'Rank','Parameter','Symbol','B_low','B_base','B_high','Span%','S_central','S_omega','S_tau','Nonlin','Assessment'}, ...
    'ColumnWidth', {35,75,40,55,55,55,55,55,55,55,45,120}, 'FontSize', 9);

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
escapeTab = uitab(tabGroup, 'Title', '增长率与事件时间');

escRunBtn = uibutton(escapeTab, 'Position', [10, 880, 140, 28], ...
    'Text', '执行增长率与事件分析', 'ButtonPushedFcn', @escapeTimeAnalysisCallback, ...
    'BackgroundColor', [0.7, 0.2, 0.3], 'FontSize', 10, ...
    'FontWeight', 'bold', 'FontColor', 'white');

% (a) 位移时程 + 逃逸标注
ax_esc_disp = uiaxes(escapeTab, 'Position', [30, 480, 520, 370]);
title(ax_esc_disp, '(a) Dynamic Displacement & Envelope', 'FontSize', 11, 'FontWeight', 'bold');
xlabel(ax_esc_disp, 'Time (s)', 'FontSize', 10);
ylabel(ax_esc_disp, 'Displacement (mm)', 'FontSize', 10);
setJournalStyle(ax_esc_disp);

% (b) 振幅包络 + 增长率
ax_esc_env = uiaxes(escapeTab, 'Position', [580, 480, 520, 370]);
title(ax_esc_env, '(b) Cycle Amplitude & Robust Growth Fit', 'FontSize', 11, 'FontWeight', 'bold');
xlabel(ax_esc_env, 'Time (s)', 'FontSize', 10);
ylabel(ax_esc_env, 'Amplitude (mm)', 'FontSize', 10);
setJournalStyle(ax_esc_env);

% (c) 因素扫描 - 热流
ax_esc_flux = uiaxes(escapeTab, 'Position', [30, 50, 250, 380]);
title(ax_esc_flux, '(c) Growth Rate & Event Time vs Heat Flux', 'FontSize', 11, 'FontWeight', 'bold');
xlabel(ax_esc_flux, 'Heat Flux (W/m^2)', 'FontSize', 10);
ylabel(ax_esc_flux, 't_{esc} (s)', 'FontSize', 10);
setJournalStyle(ax_esc_flux);

% (d) 因素扫描 - 阻尼
ax_esc_damp = uiaxes(escapeTab, 'Position', [300, 50, 250, 380]);
title(ax_esc_damp, '(d) Growth Rate & Event Time vs Damping', 'FontSize', 11, 'FontWeight', 'bold');
xlabel(ax_esc_damp, 'Modal Damping Ratio \zeta', 'FontSize', 10);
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
    'ColumnName', {'Orbit', 'Data source', 'Solar abs.', 'Earth IR abs.', 'Albedo abs.', 'Total abs.', 'Solar peak frac.', 'Solar energy frac.'}, ...
    'ColumnWidth', {70, 115, 75, 80, 80, 75, 90, 95}, 'FontSize', 9);

% (e) 分析文本
radDetailText = uitextarea(radiationTab, 'Position', [590, 50, 520, 380], ...
    'Value', {'选择轨道后点击"执行辐射源对比分析"按钮'}, ...
    'FontSize', 10, 'Editable', 'off');

% Tab 28: 复合材料分析 (v21 新增)
compositeTab = uitab(tabGroup, 'Title', '复合材料分析');

compRunBtn = uibutton(compositeTab, 'Position', [10, 880, 140, 28], ...
    'Text', '执行复合材料铺层分析', 'ButtonPushedFcn', @compositeAnalysisCallback, ...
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
title(ax_comp_ratio, '(c) Extension-Bend Coupling Index χ_B', 'FontSize', 11, 'FontWeight', 'bold');
ylabel(ax_comp_ratio, 'Dimensionless coupling index', 'FontSize', 10);
setJournalStyle(ax_comp_ratio);

% (d) 汇总表
compResultTable = uitable(compositeTab, 'Position', [30, 50, 700, 380], ...
    'ColumnName', {'Layup', 'Nplies', 't(mm)', 'Ex(GPa)', 'Ey(GPa)', 'Gxy(GPa)', 'αx(μ/K)', 'αy(μ/K)', 'Sym', 'Bal', 'χB', 'Status'}, ...
    'ColumnWidth', {80, 40, 45, 55, 55, 60, 60, 60, 35, 35, 55, 45}, 'FontSize', 9);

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

uilabel(hubTab, 'Position', [165, 884, 105, 20], ...
    'Text', 'Hub inertia I_h:', 'FontName', 'Times New Roman', 'FontSize', 10);
hubInertiaEdit = uieditfield(hubTab, 'numeric', 'Position', [270, 882, 85, 24], ...
    'Value', 500, 'Limits', [1e-3, 1e6], ...
    'Tooltip', 'User-specified hub rotational inertia (kg·m^2); replace with the actual spacecraft value.');
uilabel(hubTab, 'Position', [375, 884, 115, 20], ...
    'Text', 'Fixed k_{SADA}:', 'FontName', 'Times New Roman', 'FontSize', 10);
hubStiffnessEdit = uieditfield(hubTab, 'numeric', 'Position', [490, 882, 90, 24], ...
    'Value', 5000, 'Limits', [1e-3, 1e9], ...
    'Tooltip', 'SADA rotational stiffness used for the hub-inertia sweep (N·m/rad).');

% (a) 频率比 vs k_sada
ax_hub_k = uiaxes(hubTab, 'Position', [30, 480, 340, 370]);
title(ax_hub_k, '(a) f1 ratio vs SADA Stiffness', 'FontSize', 11, 'FontWeight', 'bold');
xlabel(ax_hub_k, 'k_{sada} (N·m/rad)', 'FontSize', 10);
ylabel(ax_hub_k, 'f1_{hub} / f1_{cantilever}', 'FontSize', 10);
setJournalStyle(ax_hub_k);

% (b) 频率比 vs I_hub
ax_hub_I = uiaxes(hubTab, 'Position', [400, 480, 340, 370]);
title(ax_hub_I, '(b) Energy Participation vs SADA Stiffness', 'FontSize', 11, 'FontWeight', 'bold');
xlabel(ax_hub_I, 'k_{sada} (N·m/rad)', 'FontSize', 10);
ylabel(ax_hub_I, 'Kinetic-energy participation (%)', 'FontSize', 10);
setJournalStyle(ax_hub_I);

% (c) Boley数修正
ax_hub_boley = uiaxes(hubTab, 'Position', [770, 480, 340, 370]);
title(ax_hub_boley, '(c) Frequency Ratio vs Hub Inertia', 'FontSize', 11, 'FontWeight', 'bold');
ylabel(ax_hub_boley, 'f_{coupled}/f_{cantilever}', 'FontSize', 10);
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
escapeTableMode = 'summary';  % v24: shared state for table toggle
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
% Consistent journal-style axes for GUI and exported figures.
set(ax, 'Box', 'on', ...
    'LineWidth', 0.9, ...
    'FontName', 'Times New Roman', ...
    'FontSize', 10, ...
    'TickDir', 'in', ...
    'TickLength', [0.012, 0.012], ...
    'Color', 'white', ...
    'XColor', [0 0 0], ...
    'YColor', [0 0 0], ...
    'GridAlpha', 0.16, ...
    'MinorGridAlpha', 0.08);
ax.Title.FontName = 'Times New Roman';
ax.Title.FontWeight = 'bold';
ax.Title.FontSize = 11;
ax.XLabel.FontName = 'Times New Roman';
ax.YLabel.FontName = 'Times New Roman';
ax.XLabel.FontSize = 10.5;
ax.YLabel.FontSize = 10.5;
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
Di = d - 2*t_val;
A = pi/4 * (d^2 - Di^2);
I = pi/64 * (d^4 - Di^4);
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
params.vsun = parse_numeric_vector3_v25_1(sunVectorEdit.Value);
if any(~isfinite(params.vsun)) || norm(params.vsun)==0
    error('TIV:GUI:InvalidSunVector','Sun vector must contain three finite numeric components.');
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
params.gravity_direction = parse_numeric_vector3_v25_1(gravityDirEdit.Value);
if any(~isfinite(params.gravity_direction)) || norm(params.gravity_direction)==0
    error('TIV:GUI:InvalidGravityVector','Gravity direction must contain three finite numeric components.');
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
sunAngleInfo.Text = sprintf('→ 入射角仅描述热耦合方向；稳定性需增长率/特征值验证 [%s]',cs_type);
sunAngleInfo.FontColor = [0.35,0.35,0.55];
end

function crossSectionChanged()
% 【v21 新增】截面类型切换回调
cs_value = crossSectionDropdown.Value;
if contains(cs_value, '开口') || contains(cs_value, 'Open')
    crossSectionInfo.Text = '→ Yuan & Xiang (2018) 双准则 — 开口截面';
    crossSectionInfo.FontColor = [0.8, 0.3, 0];
else
    crossSectionInfo.Text = '→ 闭口截面：角度筛查 + 数值增长率/稳定性验证';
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
    try
        mt = material_database(mat_key,T_eval);
    catch ME
        uialert(fig,sprintf('材料数据不可用：%s',ME.message),'Material data unavailable');
        return;
    end
    if ~isfield(mt,'is_valid') || ~mt.is_valid
        uialert(fig,sprintf('%s 数据未验证或不完整，已禁止写入求解参数。',mat_key),'Invalid material dataset');
        return;
    end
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
vsun = parse_numeric_vector3_v25_1(sunVectorEdit.Value);
if numel(vsun) == 3 && norm(vsun) > 0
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
[t_out, u_out, T0_out, T_cs_out, extra_out] = performThermalAnalysis_Enhanced_v25(p);
    
    % 【新增补丁】拦截覆盖
    if isfield(extra_out, 'frequency_info')
        extra_out.frequency_info.theory_freq = compute_theoretical_f1_v25_1(p);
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
[t_out, u_out, ~, T_cs_out, extra_out] = performThermalAnalysis_Enhanced_v25(p);
    
    % 【新增补丁】拦截覆盖
    if isfield(extra_out, 'frequency_info')
        extra_out.frequency_info.theory_freq = compute_theoretical_f1_v25_1(p);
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
[t, u, ~, ~, extra] = performThermalAnalysis_Enhanced_v25(params_scan);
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
[t, u, T0, T_cs, extra] = performThermalAnalysis_Enhanced_v25(params);
    
    % 【新增补丁】强行拦截并用精确值覆盖后端传回的错误理论频率
    if isfield(extra, 'frequency_info')
        extra.frequency_info.theory_freq = compute_theoretical_f1_v25_1(params);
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
[t_d, u_d, ~, ~, e_d] = performThermalAnalysis_Enhanced_v25(params_deform);
statusText.Value = {'响应对比: 热变形完成(1/3)...', '正在计算热致振动...'}; drawnow;
params_vib = params; params_vib.analysis_type = '热致振动分析'; params_vib.is_coupled = true;
[t_v, u_v, ~, ~, e_v] = performThermalAnalysis_Enhanced_v25(params_vib);
statusText.Value = {'响应对比: 热致振动完成(2/3)...', '正在计算热颤振...'}; drawnow;
params_fl = params; params_fl.analysis_type = '热颤振分析'; params_fl.is_coupled = true;
params_fl.flutter_angle = theta_sun_deg; params_fl.flutter_damping_ratio = 0.5;
[t_f, u_f, ~, ~, e_f] = performThermalAnalysis_Enhanced_v25(params_fl);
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
[t1,u1,T1,~,~]=performThermalAnalysis_Enhanced_v25(p_ng);
p_wg=params; p_wg.include_gravity=true;
[t2,u2,T2,~,~]=performThermalAnalysis_Enhanced_v25(p_wg);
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
fprintf(fid,'热致响应分析结果 v25.1\n分析时间: %s\n分析类型: %s\n热流模式: %s\n\n时间(s)\t位移(m)\n', ...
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
        if ~isempty(results.T0)
            tf_val = results.T0(end,end);
        else
            tf_val = params.T0;
        end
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
            if isfield(di, 'quasi_static_disp') && ~isempty(di.quasi_static_disp)
                qs = di.quasi_static_disp;
            else
                qs = 0;
            end
            if isfield(di, 'dynamic_amplitude') && ~isempty(di.dynamic_amplitude)
                da = di.dynamic_amplitude;
            else
                da = 0;
            end

            % 【防丢失计算补丁】
            try 
                f1 = compute_theoretical_f1_v25_1(params);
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
            if isfield(di, 'amplification_factor') && ~isempty(di.amplification_factor)
                af = di.amplification_factor;
            else
                af = 1;
            end 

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
    f1 = compute_theoretical_f1_v25_1(base_params);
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
                [t_out, u_out, ~, ~, extra_out] = performThermalAnalysis_Enhanced_v25(p);
                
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
                    fv = evaluate_daf_model_v25_1(x, models{im}, tz.xi_damp);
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

%% ===== Boley参数分析回调 (v25) =====

function boleyAnalysisCallback(~, ~)
% [v25] Continuous scan + markers + dimensionless rise-time ratio + SCI export
params = getAnalysisParameters();
ps = params; ps.heat_flux_mode = 'linear';

% v24 computation: dense scan + marker points + alpha dimension
result = compute_boley_scan_v25(ps);

% ==== Figure (a): Boley Number vs Rise Time ====
cla(ax_boley_bar, 'reset'); hold(ax_boley_bar, 'on');

% Region backgrounds
xl = [min(result.tau_r_dense)*0.8, max(result.tau_r_dense)*1.2];
patch(ax_boley_bar, [xl(1) xl(2) xl(2) xl(1)], [1e-3 1e-3 1 1], ...
    [0.85 0.95 1], 'FaceAlpha', 0.2, 'EdgeColor', 'none', 'HandleVisibility', 'off');
patch(ax_boley_bar, [xl(1) xl(2) xl(2) xl(1)], [1 1 10 10], ...
    [0.95 1 0.85], 'FaceAlpha', 0.2, 'EdgeColor', 'none', 'HandleVisibility', 'off');
patch(ax_boley_bar, [xl(1) xl(2) xl(2) xl(1)], [10 10 1e3 1e3], ...
    [1 0.95 0.85], 'FaceAlpha', 0.2, 'EdgeColor', 'none', 'HandleVisibility', 'off');

% Classical B (dashed)
semilogx(ax_boley_bar, result.tau_r_dense, repmat(result.B_classical, size(result.tau_r_dense)), ...
    'k--', 'LineWidth', 1.5, 'DisplayName', sprintf('B_{classical}=%.2f', result.B_classical));
% B_eff continuous dense curve
semilogx(ax_boley_bar, result.tau_r_dense, result.B_eff_dense, ...
    'r-', 'LineWidth', 1.8, 'DisplayName', 'B_{eff} (RSS dense)');
% Marker points
semilogx(ax_boley_bar, result.tau_r_mark, result.B_eff_mark, ...
    'ro', 'MarkerSize', 8, 'MarkerFaceColor', 'r', 'DisplayName', 'Marker points');
% Reference lines
yline(ax_boley_bar, 1, 'k:', 'B=1', 'LineWidth', 0.8, 'HandleVisibility', 'off');
yline(ax_boley_bar, 10, 'k:', 'B=10', 'LineWidth', 0.8, 'HandleVisibility', 'off');
if ~isnan(result.tau_r_crit)
    xline(ax_boley_bar, result.tau_r_crit, 'm--', sprintf('%.0f s', result.tau_r_crit), 'LineWidth', 1.0, 'HandleVisibility', 'off');
end
set(ax_boley_bar, 'XScale', 'log', 'YScale', 'log');
xlabel(ax_boley_bar, '\tau_r (s)'); ylabel(ax_boley_bar, 'B = \omega_1\cdot\tau');
title(ax_boley_bar, '(a) Boley Number vs Rise Time');
legend(ax_boley_bar, 'Location', 'southeast', 'Box', 'off', 'FontSize', 8);
grid(ax_boley_bar, 'on'); hold(ax_boley_bar, 'off');

% ==== Figure (b): DAF vs Rise Time ====
cla(ax_boley_daf, 'reset'); hold(ax_boley_daf, 'on');
semilogx(ax_boley_daf, result.tau_r_dense, repmat(result.DAF_classical, size(result.tau_r_dense)), ...
    'b--', 'LineWidth', 1.5, 'DisplayName', sprintf('DAF_{classical}=%.4f', result.DAF_classical));
semilogx(ax_boley_daf, result.tau_r_dense, result.DAF_eff_dense, ...
    'r-', 'LineWidth', 1.8, 'DisplayName', 'DAF_{eff} (RSS engineering estimate)');
semilogx(ax_boley_daf, result.tau_r_mark, result.DAF_eff_mark, ...
    'rs', 'MarkerSize', 8, 'MarkerFaceColor', 'r', 'DisplayName', 'Marker points');
% Auto ylim (NOT hardcoded)
y_min = 0.999; y_auto = max(result.DAF_eff_dense(1), result.DAF_classical) * 1.06;
ylim(ax_boley_daf, [y_min, y_auto]);
set(ax_boley_daf, 'XScale', 'log');
xlabel(ax_boley_daf, '\tau_r (s)'); ylabel(ax_boley_daf, 'DAF = 1 + 1/\surd(1+B^2)');
title(ax_boley_daf, '(b) DAF vs Rise Time');
legend(ax_boley_daf, 'Location', 'northeast', 'Box', 'off', 'FontSize', 8);
text(ax_boley_daf, 0.02, 0.98, 'FEM NOT CONNECTED — RSS screening', ...
    'Units', 'normalized', 'FontSize', 7, 'Color', [0.5 0.5 0.5], 'VerticalAlignment', 'top');
grid(ax_boley_daf, 'on'); hold(ax_boley_daf, 'off');

% ==== Figure (c): Thermal Characteristic Time vs Rise Time ====
cla(ax_boley_tau, 'reset'); hold(ax_boley_tau, 'on');
semilogx(ax_boley_tau, result.tau_r_dense, repmat(result.tau_th, size(result.tau_r_dense)), ...
    'k--', 'LineWidth', 1.5, 'DisplayName', sprintf('\\tau_{th}=%.1f s', result.tau_th));
semilogx(ax_boley_tau, result.tau_r_dense, result.tau_r_dense, ...
    'Color', [0.6 0.6 0.6], 'LineStyle', ':', 'LineWidth', 1.0, 'DisplayName', '\tau = \tau_r');
semilogx(ax_boley_tau, result.tau_r_dense, result.tau_eff_dense, ...
    'r-', 'LineWidth', 1.8, 'DisplayName', '\tau_{eff} (RSS)');
semilogx(ax_boley_tau, result.tau_r_mark, result.tau_eff_mark, ...
    'ro', 'MarkerSize', 8, 'MarkerFaceColor', 'r', 'DisplayName', 'Marker points');
set(ax_boley_tau, 'XScale', 'log', 'YScale', 'log');
xlabel(ax_boley_tau, '\tau_r (s)'); ylabel(ax_boley_tau, '\tau (s)');
title(ax_boley_tau, '(c) Effective Thermal Characteristic Time vs Rise Time');
legend(ax_boley_tau, 'Location', 'northwest', 'Box', 'off', 'FontSize', 8);
grid(ax_boley_tau, 'on'); hold(ax_boley_tau, 'off');

% ==== Table ====
boleyResultTable.Data = result.table;

% ==== Summary ====
boleySummaryText.Value = result.summary_cn;

% ==== Export SCI figures ====
try
    out_dir = fullfile(fileparts(mfilename('fullpath')), 'results', 'v25_1', 'boley');
    plot_boley_sci_v25(result, out_dir);
catch ME_export
    warning('TIV_v25_1:BoleyExportFailed', ...
        'Boley SCI图导出失败：%s', ME_export.message);
end

% ==== Status ====
tabGroup.SelectedTab = boleyTab;

% MATLAB不允许在sprintf参数列表中执行赋值语句或if语句，
% 因此必须先单独构造临界上升时间字符串。
tcrit_str = 'N/A';
if isfield(result, 'tau_r_crit') && ~isempty(result.tau_r_crit) && ...
        isscalar(result.tau_r_crit) && isfinite(result.tau_r_crit)
    tcrit_str = sprintf('%.1f s', result.tau_r_crit);
end

statusText.Value = {sprintf( ...
    ['[Boley v25] tau_th=%.1fs B_cla=%.2f | tau_r=[%.0f,%.0f]s | ', ...
     'B_eff:[%.1f,%.1f] | DAF_eff:[%.4f,%.4f] | ', ...
     'tau_r_crit(B=10)=%s | FEM: NO - SCREENING_ONLY'], ...
    result.tau_th, result.B_classical, ...
    result.tau_r_mark(1), result.tau_r_mark(end), ...
    result.B_eff_mark(1), result.B_eff_mark(end), ...
    result.DAF_eff_mark(1), result.DAF_eff_mark(end), ...
    tcrit_str)};
end
%% ===== 材料属性对比分析回调 (v25) =====

function materialAnalysisCallback(~, ~)
% [v25] Traceable PROPERTY_AUDIT mode; incomplete datasets are excluded from publication ranking.
params = getAnalysisParameters();
T_ref = 293;

% Run v25 property audit
opts = struct('mode', 'PROPERTY_AUDIT', 'T_ref', T_ref, 'T_range', [200, 500], 'n_T_points', 50);
result = compute_material_analysis_v25(params, opts);

nM = size(result.mat_defs, 1);
display_names = result.mat_defs(:, 2);
all_idx = find(~isnan(result.rho));
pub_idx = find(result.mat_pub & ~isnan(result.rho));
colors = lines(nM);

% ==== (a) Thermal Diffusivity ====
cla(ax_mat_k, 'reset'); setJournalStyle(ax_mat_k); hold(ax_mat_k, 'on');
for j = 1:length(all_idx)
    i = all_idx(j);
    if ~isnan(result.a_ref(i))
        fc = colors(i, :);
        if ~result.mat_pub(i), fc = [0.7 0.7 0.7]; end
        bar(ax_mat_k, i, result.a_ref(i), 'FaceColor', fc);
        lbl = sprintf('%.2e', result.a_ref(i));
        if any(result.extrapolated(i, :)) && result.mat_pub(i)
            lbl = [lbl ' (EXTRAP)'];
        end
        text(ax_mat_k, i, result.a_ref(i)*1.2, lbl, 'HorizontalAlignment','center','FontSize',7);
    end
end
set(ax_mat_k, 'XTick', 1:nM, 'XTickLabel', display_names);
set(ax_mat_k, 'YScale', 'log'); ylabel(ax_mat_k, 'a = k/(\rho c_p) (m^2/s)');
title(ax_mat_k, sprintf('(a) Thermal Diffusivity at %d K', T_ref));
xtickangle(ax_mat_k, 25); grid(ax_mat_k, 'on'); hold(ax_mat_k, 'off');

% ==== (b) CTE ====
cla(ax_mat_alpha, 'reset'); setJournalStyle(ax_mat_alpha); hold(ax_mat_alpha, 'on');
for j = 1:length(all_idx)
    i = all_idx(j);
    if ~isnan(result.alpha_ref(i))
        fc = colors(i, :);
        if ~result.mat_pub(i), fc = [0.7 0.7 0.7]; end
        bar(ax_mat_alpha, i, result.alpha_ref(i)*1e6, 'FaceColor', fc);
        if ~result.mat_iso(i)
            text(ax_mat_alpha, i, result.alpha_ref(i)*1e6+0.5, 'axial', 'HorizontalAlignment','center','FontSize',7,'Color','r');
        end
        if any(result.extrapolated(i, :)) && result.mat_pub(i)
            text(ax_mat_alpha, i, result.alpha_ref(i)*1e6+2, 'EXTRAP', 'HorizontalAlignment','center','FontSize',6,'Color','r');
        end
    else
        text(ax_mat_alpha, i, 0.5, 'N/A', 'Color','r','FontWeight','bold','HorizontalAlignment','center');
    end
end
yline(ax_mat_alpha, 0, 'k--', 'LineWidth', 0.5);
set(ax_mat_alpha, 'XTick', 1:nM, 'XTickLabel', display_names);
ylabel(ax_mat_alpha, '\alpha (10^{-6}/K)');
title(ax_mat_alpha, sprintf('(b) CTE at %d K', T_ref));
xtickangle(ax_mat_alpha, 25); grid(ax_mat_alpha, 'on'); hold(ax_mat_alpha, 'off');

% ==== (c) Specific Modulus ====
cla(ax_mat_ratio, 'reset'); setJournalStyle(ax_mat_ratio); hold(ax_mat_ratio, 'on');
for j = 1:length(all_idx)
    i = all_idx(j);
    if ~isnan(result.sm_ref(i))
        fc = colors(i, :);
        if ~result.mat_pub(i), fc = [0.7 0.7 0.7]; end
        bar(ax_mat_ratio, i, result.sm_ref(i)/1e6, 'FaceColor', fc);
    end
end
set(ax_mat_ratio, 'XTick', 1:nM, 'XTickLabel', display_names);
ylabel(ax_mat_ratio, 'E/\rho (10^6 m^2/s^2)');
title(ax_mat_ratio, sprintf('(c) Specific Modulus at %d K', T_ref));
xtickangle(ax_mat_ratio, 25); grid(ax_mat_ratio, 'on'); hold(ax_mat_ratio, 'off');

% ==== Table (15 cols) ====
matResultTable.Data = result.table;

% ==== Summary ====
matDetailText.Value = result.summary_cn;

% ==== Export SCI ====
try
    out_dir = fullfile(fileparts(mfilename('fullpath')), 'results', 'v25_1', 'material');
    plot_material_sci_v25(result, out_dir);
catch ME_export
    warning('TIV_v25_1:MaterialExportFailed', ...
        '材料属性SCI图导出失败：%s', ME_export.message);
end

% ==== Status ====
n_pub = length(pub_idx); n_extrap = sum(any(result.extrapolated(pub_idx, :), 2));
statusText.Value = {sprintf(['[Material v25] PROPERTY_SCREENING | %d verified materials | %d extrapolated | ', ...
    'CFRP+BeCu excluded | Al-6061: PARTIALLY_VERIFIED | FEM: NO'], n_pub, n_extrap)};

tabGroup.SelectedTab = materialTab;
end
%% ===== 轨道对比分析回调 (v23) =====

function orbitComparisonCallback(~, ~)
% [v24] Continuous Boley curve + orbit markers. Table 16 cols. SSO/MEO REPRESENTATIVE.
params = getAnalysisParameters();
result = compute_orbit_comparison_v25(params);
n_orb = length(result.orbits.names);

% ==== (a) B_RSS continuous curve + orbit markers ====
cla(ax_orb_boley, 'reset'); setJournalStyle(ax_orb_boley); hold(ax_orb_boley, 'on');
% Region backgrounds
xl = [min(result.tau_r_dense)*0.8, max(result.tau_r_dense)*1.2];
patch(ax_orb_boley, [xl(1) xl(2) xl(2) xl(1)], [1e-3 1e-3 1 1], [0.85 0.95 1], 'FaceAlpha',0.2,'EdgeColor','none','HandleVisibility','off');
patch(ax_orb_boley, [xl(1) xl(2) xl(2) xl(1)], [1 1 10 10], [0.95 1 0.85], 'FaceAlpha',0.2,'EdgeColor','none','HandleVisibility','off');
% Continuous curve
semilogx(ax_orb_boley, result.tau_r_dense, result.B_eff_dense, 'r-', 'LineWidth',1.8, 'DisplayName','B_{eff}(tau_r)');
% Classical B
yline(ax_orb_boley, result.B_classical, 'b--', sprintf('B_{classical}=%.2f',result.B_classical), 'LineWidth',1.5, 'HandleVisibility','off');
yline(ax_orb_boley, 1, 'k:', 'B=1', 'HandleVisibility','off'); yline(ax_orb_boley, 10, 'k:', 'B=10', 'HandleVisibility','off');
if ~isnan(result.tau_r_crit), xline(ax_orb_boley, result.tau_r_crit, 'm--', sprintf('%.0fs',result.tau_r_crit), 'LineWidth',1, 'HandleVisibility','off'); end
% Orbit markers
for i = 1:n_orb
    is_lit = contains(result.orbits.data_status{i}, 'LITERATURE_REPLAY');
    sty = 's'; if is_lit, sty = 'o'; end
    ms = 8; if is_lit, ms = 10; end
    semilogx(ax_orb_boley, result.orbits.pen_s(i), result.orbits.B_RSS(i), sty, ...
        'MarkerSize', ms, 'MarkerFaceColor', subsref({'w','r'},struct('type','{}','subs',{{is_lit+1}})), 'LineWidth',1.5, ...
        'DisplayName', result.orbits.names{i});
end
set(ax_orb_boley, 'XScale', 'log', 'YScale', 'log');
xlabel(ax_orb_boley, '\tau_r = penumbra (s)'); ylabel(ax_orb_boley, 'B_{RSS}');
title(ax_orb_boley, '(a) B_{RSS} vs Penumbra Duration');
legend(ax_orb_boley, 'Location', 'southeast', 'Box', 'off', 'FontSize',7);
grid(ax_orb_boley, 'on'); hold(ax_orb_boley, 'off');

% ==== (b) DAF_RSS ====
cla(ax_orb_daf, 'reset'); setJournalStyle(ax_orb_daf); hold(ax_orb_daf, 'on');
semilogx(ax_orb_daf, result.tau_r_dense, result.DAF_eff_dense, 'r-', 'LineWidth',1.8, 'DisplayName','DAF_{eff}(tau_r)');
yline(ax_orb_daf, result.DAF_classical, 'b--', sprintf('DAF_{cl}=%.4f',result.DAF_classical), 'LineWidth',1.5, 'HandleVisibility','off');
yline(ax_orb_daf, 1.0, 'k:', 'DAF=1', 'HandleVisibility','off');
for i = 1:n_orb
    is_lit = contains(result.orbits.data_status{i}, 'LITERATURE_REPLAY');
    sty = 's'; if is_lit, sty = 'o'; end
    ms = 8; if is_lit, ms = 10; end
    semilogx(ax_orb_daf, result.orbits.pen_s(i), result.orbits.DAF_RSS(i), sty, ...
        'MarkerSize', ms, 'MarkerFaceColor', subsref({'w','b'},struct('type','{}','subs',{{is_lit+1}})), 'LineWidth',1.5, ...
        'DisplayName', result.orbits.names{i});
end
set(ax_orb_daf, 'XScale', 'log');
xlabel(ax_orb_daf, '\tau_r = penumbra (s)'); ylabel(ax_orb_daf, 'DAF_{RSS}');
title(ax_orb_daf, '(b) DAF_{RSS} — SCREENING ONLY');
legend(ax_orb_daf, 'Location', 'northeast', 'Box', 'off', 'FontSize',7);
grid(ax_orb_daf, 'on'); hold(ax_orb_daf, 'off');

% ==== (c) Penumbra comparison (ordered scientific point-line plot) ====
cla(ax_orb_eclipse, 'reset'); setJournalStyle(ax_orb_eclipse); hold(ax_orb_eclipse, 'on');
idx_orbit = 1:n_orb;
semilogy(ax_orb_eclipse, idx_orbit, result.orbits.pen_s, 'k-o', ...
    'LineWidth', 1.5, 'MarkerSize', 7, 'MarkerFaceColor', 'w');
for i = 1:n_orb
    is_lit = contains(result.orbits.data_status{i}, 'LITERATURE_REPLAY');
    if is_lit
        plot(ax_orb_eclipse, i, result.orbits.pen_s(i), 'o', ...
            'MarkerSize', 9, 'MarkerFaceColor', [0.80 0.20 0.20], 'MarkerEdgeColor', 'k');
    else
        plot(ax_orb_eclipse, i, result.orbits.pen_s(i), 's', ...
            'MarkerSize', 8, 'MarkerFaceColor', [0.75 0.75 0.75], 'MarkerEdgeColor', 'k');
    end
    text(ax_orb_eclipse, i, result.orbits.pen_s(i)*1.18, ...
        sprintf('%.0f s', result.orbits.pen_s(i)), ...
        'HorizontalAlignment','center','FontName','Times New Roman','FontSize',8);
end
set(ax_orb_eclipse, 'XTick', idx_orbit, 'XTickLabel', result.orbits.names, 'YScale', 'log');
ylabel(ax_orb_eclipse, 'Penumbra transition time, \tau_r (s)');
title(ax_orb_eclipse, '(c) Representative Penumbra Transition Times');
grid(ax_orb_eclipse, 'on'); hold(ax_orb_eclipse, 'off');

% ==== Table ====
orbResultTable.Data = result.table;
orbDetailText.Value = result.summary_cn;

tabGroup.SelectedTab = orbitCompTab;
statusText.Value = {sprintf(['[Orbit v24] tau_th=%.1fs | B_RSS:%.1f-%.1f | tau_r_crit=%.0fs | ', ...
    'LEO/GEO/DRO: Jiang 2025 | SSO/MEO: REPRESENTATIVE | FEM: NO — SCREENING_ONLY'], ...
    result.tau_th, min(result.orbits.B_RSS), max(result.orbits.B_RSS), result.tau_r_crit)};
end

%% ===== 重力修正分析回调 (v23) =====

function gravityCorrectionCallback(~, ~)
% [v24] Cf_go + Cf_og. Horizontal UNVERIFIED. Suspended NOT_MODELED.
params = getAnalysisParameters();
modal = solve_structural_modes(params);
result = compute_gravity_correction_v25(params, modal);
nC = length(result.configs); valid_idx = find(result.valid);

% ==== (a) Ground vs Orbit Frequency ====
cla(ax_grav_freq, 'reset'); setJournalStyle(ax_grav_freq); hold(ax_grav_freq, 'on');
for i = 1:nC
    if result.valid(i) && strcmp(result.case_type{i},'current_model')
        bar(ax_grav_freq, i, [result.f_ground(i) result.f_orbit(i)]*1000, 'grouped');
    elseif strcmp(result.case_type{i},'literature_reference')
        bar(ax_grav_freq, i, [result.f_ground(i) result.f_orbit(i)]*1000, 'FaceColor',[0.9 0.7 0.1]);
    end
end
set(ax_grav_freq, 'XTick',1:nC,'XTickLabel',result.configs); xtickangle(ax_grav_freq,25);
ylabel(ax_grav_freq,'Frequency (mHz)');
legend(ax_grav_freq,{'f_{ground}','f_{orbit}'},'Location','best','Box','off');
title(ax_grav_freq,'(a) Ground vs Orbit Frequency'); grid(ax_grav_freq,'on'); hold(ax_grav_freq,'off');

% ==== (b) Cf_go = f_orbit/f_ground ====
cla(ax_grav_comp, 'reset'); setJournalStyle(ax_grav_comp); hold(ax_grav_comp, 'on');
for i = 1:nC
    if result.valid(i) && ~isnan(result.Cf_go(i))
        if strcmp(result.case_type{i},'literature_reference')
            plot(ax_grav_comp,i,result.Cf_go(i),'yo','MarkerSize',14,'LineWidth',2,'MarkerFaceColor','y');
        elseif strcmp(result.case_type{i},'current_model')
            bar(ax_grav_comp,i,result.Cf_go(i),'FaceColor',[0.3 0.5 0.8]);
            text(ax_grav_comp,i,result.Cf_go(i)+0.05,sprintf('%.4f',result.Cf_go(i)),'HorizontalAlignment','center','FontSize',7);
        end
    else; text(ax_grav_comp,i,0.5,result.stability_status{i},'Color','r','FontWeight','bold','HorizontalAlignment','center','FontSize',8);
    end
end
yline(ax_grav_comp,1.0,'k--','Cf=1','LineWidth',1);
set(ax_grav_comp,'XTick',1:nC,'XTickLabel',result.configs); xtickangle(ax_grav_comp,25);
ylabel(ax_grav_comp,'Cf_{go} = f_{orbit}/f_{ground}');
title(ax_grav_comp,'(b) Cf_{ground-to-orbit}'); grid(ax_grav_comp,'on'); hold(ax_grav_comp,'off');

% ==== (c) B_ground vs B_orbit ====
cla(ax_grav_boley, 'reset'); setJournalStyle(ax_grav_boley); hold(ax_grav_boley, 'on');
for i = valid_idx
    if strcmp(result.case_type{i},'current_model') && ~isnan(result.B_ground(i))
        bar(ax_grav_boley,i,[result.B_ground(i) result.B_orbit(i)],'grouped');
    end
end
set(ax_grav_boley,'XTick',1:nC,'XTickLabel',result.configs); xtickangle(ax_grav_boley,25);
ylabel(ax_grav_boley,'B_{RSS}'); legend(ax_grav_boley,{'B_{ground}','B_{orbit}'},'Location','best','Box','off');
title(ax_grav_boley,'(c) Boley: Ground vs Orbit'); grid(ax_grav_boley,'on'); hold(ax_grav_boley,'off');

% Table
gravResultTable.Data = result.table;
gravDetailText.Value = result.summary_cn;

tabGroup.SelectedTab = gravityCorrTab;
statusText.Value = {sprintf(['[Gravity v25] Cf_go:[%.3f,%.3f] | Fan ref: INDEPENDENT (Cf=%.3f) | ',...
    'Horizontal: UNVERIFIED | Suspended: NOT_MODELED | FEM: NO'],...
    min(result.Cf_go(valid_idx)),max(result.Cf_go(valid_idx)),result.Cf_go(end))};
end
%% ===== 分离度量对比回调 (v23) =====

function separationMetricsCallback(~, ~)
% [v24] transient->post bug fixed. NaN init. Empty catch removed.
params = getAnalysisParameters();
result = compute_separation_comparison_v25(params);
nM = length(result.cases); colors = [0.2 0.3 0.8; 0.2 0.6 0.4; 0.9 0.5 0.1; 0.6 0.2 0.6];
labels = {'Step','Linear','Sine','Exp'};

% Pre-allocate with NaN (not zeros — zeros hide failures)
eta_t = nan(1,nM); eta_s = nan(1,nM); RMS_t = nan(1,nM); pk_t = nan(1,nM);
P_dyn = nan(1,nM); C_qs = nan(1,nM); C_dyn = nan(1,nM); C_cr = nan(1,nM);
peak_r = nan(1,nM); DAF_th = nan(1,nM); DAF_ext = nan(1,nM); valid_m = false(1,nM);

for i = 1:nM
    c = result.cases{i};
    if c.valid && isfield(c,'post')  % [v24 FIX] was 'transient' — field is 'post'
        try
            eta_t(i) = c.post.eta; eta_s(i) = c.late.eta;
            RMS_t(i) = c.post.RMS_dyn*1000; pk_t(i) = c.post.peak_dyn*1000;
            P_dyn(i) = c.post.P_dyn_comp; C_qs(i) = c.post.C_qs*100;
            C_dyn(i) = c.post.C_dyn*100; C_cr(i) = c.post.C_cross*100;
            peak_r(i) = c.post.peak_resp_ratio; DAF_th(i) = c.DAF_theory;
            DAF_ext(i) = c.DAF_ext; valid_m(i) = true;
        catch ME
            valid_m(i) = false;
            fprintf('[Sep v25] Case %s ERROR: %s\n', labels{i}, ME.message);
        end
    end
end

% ==== (a) eta ====
cla(ax_sep_eta, 'reset'); setJournalStyle(ax_sep_eta); hold(ax_sep_eta,'on');
b1=bar(ax_sep_eta,1:nM,[eta_t;eta_s]','grouped');
yline(ax_sep_eta,0.1,'g--','eta=0.1'); yline(ax_sep_eta,0.5,'r--','eta=0.5');
set(ax_sep_eta,'XTick',1:nM,'XTickLabel',labels);
legend(ax_sep_eta,{'\eta_{post}','\eta_{late}'},'Location','best','Box','off');
ylabel(ax_sep_eta,'\eta = RMS_{dyn}/RMS_{qs}');
title(ax_sep_eta,'(a) RMS Separation Ratio \eta'); set(ax_sep_eta,'YScale','log'); ylim(ax_sep_eta,[1e-3,1]); grid(ax_sep_eta,'on'); hold(ax_sep_eta,'off');

% ==== (b) Absolute Dynamic RMS ====
cla(ax_sep_daf, 'reset'); setJournalStyle(ax_sep_daf); hold(ax_sep_daf,'on');
for i=1:nM
    if valid_m(i)
        bar(ax_sep_daf,i,RMS_t(i),'FaceColor',colors(i,:));
        text(ax_sep_daf,i,RMS_t(i)+0.5,sprintf('%.4f',RMS_t(i)),'HorizontalAlignment','center','FontSize',7);
    else; text(ax_sep_daf,i,0.01,'FAIL','Color','r','FontSize',9,'HorizontalAlignment','center'); end
end
set(ax_sep_daf,'XTick',1:nM,'XTickLabel',labels);
ylabel(ax_sep_daf,'Dynamic RMS (mm)'); title(ax_sep_daf,'(b) Absolute Dynamic RMS'); set(ax_sep_daf,'YScale','log'); grid(ax_sep_daf,'on'); hold(ax_sep_daf,'off');

% ==== (c) Strict MS Decomposition: retain C_qs while exposing small signed terms ====
cla(ax_sep_energy, 'reset'); setJournalStyle(ax_sep_energy); hold(ax_sep_energy,'on');
idx_sep = 1:nM;
yyaxis(ax_sep_energy,'left');
plot(ax_sep_energy, idx_sep, C_qs, 'ko-', 'LineWidth',1.4, ...
    'MarkerSize',6, 'MarkerFaceColor','w', 'DisplayName','C_{qs}');
ylabel(ax_sep_energy,'Quasi-static MS share, C_{qs} (%)');
lo_qs = max(0, min(C_qs(valid_m))-1); ylim(ax_sep_energy,[lo_qs,100.5]);
yyaxis(ax_sep_energy,'right');
b = bar(ax_sep_energy, idx_sep, [C_dyn(:), C_cr(:)], 'grouped');
b(1).DisplayName = 'C_{dyn}'; b(2).DisplayName = 'C_{cross}';
yline(ax_sep_energy,0,'k-','HandleVisibility','off');
ylabel(ax_sep_energy,'Dynamic and cross MS terms (%)');
set(ax_sep_energy,'XTick',idx_sep,'XTickLabel',labels);
legend(ax_sep_energy,'Location','best','Box','off','FontSize',7);
title(ax_sep_energy,'(c) Strict Mean-Square Decomposition');
grid(ax_sep_energy,'on'); hold(ax_sep_energy,'off');

% ==== Table + Summary ====
sepResultTable.Data = result.table;
sepDetailText.Value = result.summary_cn;

tabGroup.SelectedTab = sepMetricsTab;
statusText.Value = {sprintf(['[Sep v25] eta_post:%.4f-%.4f | RMS_dyn:%.2f-%.2f mm | ',...
    'Step DAF:%.4f(thy) vs %.4f(FEM) | transient->post BUG FIXED'],...
    min(eta_t(valid_m)),max(eta_t(valid_m)),min(RMS_t(valid_m)),max(RMS_t(valid_m)),...
    DAF_th(1),DAF_ext(1))};
end
%% ===== 参数灵敏度分析回调 (v23) =====
function sensitivityAnalysisCallback(~, ~)
% [v23] Table mapping fixed, S_omega/S_tau decomposition, B-invariant noted
params = getAnalysisParameters();
delta = 0.30;
result = compute_boley_sensitivity_v25(params, delta);

nP = length(result.pnames); ranking = result.ranking;

% ==== (a): B_RSS Tornado ====
cla(ax_sens_B); hold(ax_sens_B,'on');
for r = 1:nP
    i = ranking(r); y_pos = r;
    if ~isnan(result.B_low(i)) && ~isnan(result.B_high(i))
        plot(ax_sens_B, [result.B_low(i),result.B_high(i)], [y_pos,y_pos], 'k-','LineWidth',3);
        plot(ax_sens_B, result.B_base, y_pos, 'k.','MarkerSize',12);
        plot(ax_sens_B, result.B_low(i), y_pos, 's','Color',[0.2 0.4 0.8],'MarkerSize',8,'MarkerFaceColor',[0.2 0.4 0.8]);
        plot(ax_sens_B, result.B_high(i), y_pos, 's','Color',[0.8 0.3 0.2],'MarkerSize',8,'MarkerFaceColor',[0.8 0.3 0.2]);
    end
end
xline(ax_sens_B, result.B_base, 'k--','LineWidth',1);
set(ax_sens_B, 'YTick',1:nP,'YTickLabel',result.pnames(ranking),'YDir','reverse');
title(ax_sens_B, sprintf('(a) B_{RSS} OAT +/-%d%% (B_0=%.1f)',round(delta*100),result.B_base));
xlabel(ax_sens_B, 'B_{RSS}  |  Blue=B(0.7p_0)  Red=B(1.3p_0)  Dot=baseline');
grid(ax_sens_B,'on'); hold(ax_sens_B,'off');

% ==== (b): Signed S_central ====
cla(ax_sens_DAF); hold(ax_sens_DAF,'on');
S_sorted = result.S_central(ranking);
cols = zeros(nP,3);
for r=1:nP
    as=abs(S_sorted(r));
    if as>=1; cols(r,:)=[0.8 0.2 0.2];
    elseif as>=0.5; cols(r,:)=[0.9 0.7 0.1];
    elseif as>=0.1; cols(r,:)=[0.2 0.6 0.2];
    else; cols(r,:)=[0.6 0.6 0.6]; end
end
bh=barh(ax_sens_DAF,1:nP,S_sorted,'FaceColor','flat');
for r=1:nP; bh.CData(r,:)=cols(r,:); end
set(ax_sens_DAF,'YTick',1:nP,'YTickLabel',result.pnames(ranking),'YDir','reverse');
xlabel(ax_sens_DAF,'S_{B,central} = (B_h-B_l)/(2\delta B_0)');
title(ax_sens_DAF,sprintf('(b) Signed Central Sensitivity (+/-%d%%)',round(delta*100)));
xline(ax_sens_DAF,0,'k-','LineWidth',1);
grid(ax_sens_DAF,'on'); hold(ax_sens_DAF,'off');

% ==== (c): S_omega / S_tau decomposition ====
cla(ax_sens_rank, 'reset'); setJournalStyle(ax_sens_rank); hold(ax_sens_rank,'on');
S_o_sorted = result.S_omega(ranking); S_t_sorted = result.S_tau(ranking);
bh_dec = barh(ax_sens_rank, 1:nP, [S_o_sorted(:), S_t_sorted(:)], 'stacked');
set(ax_sens_rank,'YTick',1:nP,'YTickLabel',result.pnames(ranking),'YDir','reverse');
xlabel(ax_sens_rank,'Signed contribution to S_B');
legend(ax_sens_rank,{'S_{\omega} (frequency)','S_{\tau} (thermal time)'}, ...
    'Location','best','Box','off','FontSize',7);
title(ax_sens_rank,'(c) Sensitivity Decomposition');
xline(ax_sens_rank,0,'k-','LineWidth',0.8,'HandleVisibility','off');
grid(ax_sens_rank,'on'); hold(ax_sens_rank,'off');

% ==== Table ====
sensResultTable.Data = result.table;

tabGroup.SelectedTab = sensitivityTab;
statusText.Value = {sprintf('[Sensitivity v25] OAT +/-%d%% | B0=%.1f | Top: %s S=%+.2f | B-invariant: alpha,mu (NOT TIV-invariant)',...
    round(delta*100),result.B_base,result.pnames{ranking(1)},result.S_central(ranking(1)))};
end
%% ===== 计算性能分析回调 (v21 新增) =====
function performanceAnalysisCallback(~, ~)
% 对比固定步长 vs 自适应步长的理论性能

params = getAnalysisParameters();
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
legend(ax_perf_dT, {'温度', '|dT/dt|', '阈值高', '阈值低'}, 'Location', 'northeast', 'Box', 'off');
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
%% ===== 逃逸分析回调 (v23) =====
function escapeTimeAnalysisCallback(~, ~)
% v24: Amplitude Growth & Event-Time Analysis
params = getAnalysisParameters();
modal = solve_structural_modes(params);

esc_opts = struct();
esc_opts.run_sweeps = true;
esc_opts.run_stability = true;
esc_opts.run_numerics = false;

% Read A_crit from GUI (mm -> m)
try
    esc_opts.A_crit = AcritEdit.Value / 1000;
    if isnan(esc_opts.A_crit) || esc_opts.A_crit <= 0
        esc_opts.A_crit = NaN;
        esc_opts.threshold_source = 'undefined';
    else
        esc_opts.threshold_source = 'user_defined';
    end
catch
    esc_opts.A_crit = NaN;
    esc_opts.threshold_source = 'undefined';
end

result = compute_escape_analysis_v25(params, modal, esc_opts);

% Reclassify the displayed regime from the fitted growth-rate confidence interval.
% A positive CI cannot be labelled as a limit cycle.
regime_display = 'undetermined';
if result.fit_valid && isfinite(result.gamma_CI_low) && isfinite(result.gamma_CI_high)
    if result.gamma_CI_low > 0
        regime_display = 'unstable_growth';
    elseif result.gamma_CI_high < 0
        regime_display = 'stable_decay';
    else
        regime_display = 'marginal_or_limit_cycle';
    end
end
result.regime = regime_display;
if istable(result.table) && ismember('ResponseRegime', result.table.Properties.VariableNames)
    try
        result.table.ResponseRegime(:) = {regime_display};
    catch
        result.table.ResponseRegime = repmat(string(regime_display), height(result.table), 1);
    end
end

% ---- (a) Dynamic displacement + envelope ----
cla(ax_esc_disp); hold(ax_esc_disp, 'on');
plot(ax_esc_disp, result.t_vec, result.u_dyn*1000, 'r-', 'LineWidth', 1.2);
if result.cyc.n_cycles > 0
    plot(ax_esc_disp, result.cyc.cyc_t, result.cyc.cyc_A*1000, 'b-', 'LineWidth', 1.8);
    plot(ax_esc_disp, result.cyc.cyc_t, -result.cyc.cyc_A*1000, 'b-', 'LineWidth', 1.8);
end
t0 = params.heat_flux_start_time;
xline(ax_esc_disp, t0, 'k--', 'Heat ON', 'LineWidth', 1);
if ~isnan(result.t_thermal_moment_stable)
    xline(ax_esc_disp, result.t_thermal_moment_stable, 'g--', 'Thermal stable', 'LineWidth', 1);
end
if ~isnan(result.A_crit) && result.A_crit > 0
    yline(ax_esc_disp, result.A_crit*1000, 'r:', sprintf('A_{crit}=%.1f mm', result.A_crit*1000), 'LineWidth', 1);
end
if result.event_observed
    xline(ax_esc_disp, result.t_event, 'r-', 'Event', 'LineWidth', 1.5);
end
xlabel(ax_esc_disp, 'Time (s)'); ylabel(ax_esc_disp, 'Dynamic Disp (mm)');
title(ax_esc_disp, sprintf('(a) Dynamic Displacement | Regime: %s', strrep(result.regime, '_', '\_')));
grid(ax_esc_disp, 'on'); hold(ax_esc_disp, 'off');

% ---- (b) Cycle amplitude + robust growth fit ----
cla(ax_esc_env); hold(ax_esc_env, 'on');
if result.cyc.n_cycles > 0
    plot(ax_esc_env, result.cyc.cyc_t, result.cyc.cyc_A*1000, 'b-o', ...
        'LineWidth', 1.5, 'MarkerSize', 4);
end
yline(ax_esc_env, result.A_floor*1000, 'k:', 'A_{floor} (num.)', 'LineWidth', 0.8);

if result.fit_valid && ~isnan(result.gamma)
    t_fit = result.cyc.cyc_t(result.cyc.cyc_t >= result.fit_start & ...
        result.cyc.cyc_t <= result.fit_end);
    if length(t_fit) > 2
        A_fit = exp(result.gr.intercept + result.gamma * t_fit) * 1000;
        plot(ax_esc_env, t_fit, A_fit, 'r-', 'LineWidth', 1.8);
        A_lo = exp(result.gr.intercept + result.gamma_CI_low * t_fit) * 1000;
        A_hi = exp(result.gr.intercept + result.gamma_CI_high * t_fit) * 1000;
        patch(ax_esc_env, [t_fit; flipud(t_fit)], [A_lo; flipud(A_hi)], ...
            'r', 'FaceAlpha', 0.1, 'EdgeColor', 'none');
    end
end
if ~isnan(result.A_crit) && result.A_crit > 0
    yline(ax_esc_env, result.A_crit*1000, 'r--', 'A_{crit}', 'LineWidth', 1.2);
end
if result.cp.has_change_point
    xline(ax_esc_env, result.cp.t_change, 'm--', 't_c', 'LineWidth', 1.5);
end
if result.event_observed
    xline(ax_esc_env, result.t_event, 'r-', 'Event', 'LineWidth', 1.5);
end
xlabel(ax_esc_env, 'Time (s)'); ylabel(ax_esc_env, 'Cycle Amplitude (mm)');
if ~isnan(result.gamma)
    tstr = sprintf('(b) Cycle Amp | \\gamma=%.2e [%.2e,%.2e] s^{-1} | 10-cyc=%.1f%% | R^2=%.3f', ...
        result.gamma, result.gamma_CI_low, result.gamma_CI_high, result.gamma10_pct, result.R2);
else
    tstr = '(b) Cycle Amplitude (growth rate unavailable)';
end
title(ax_esc_env, tstr);
grid(ax_esc_env, 'on'); hold(ax_esc_env, 'off');

% ---- (c) Gamma + Event map: Heat flux ----
fs_all = struct([]);
cla(ax_esc_flux);
if isfield(result.sweep, 'flux_sweep') && ~isempty(result.sweep.flux_sweep)
    fs_all = result.sweep.flux_sweep;
    q_vals = [fs_all.flux];
    g_vals = [fs_all.gamma];
    g_lo = [fs_all.gamma_CI_low];
    g_hi = [fs_all.gamma_CI_high];
    valid_g = ~isnan(g_vals);

    yyaxis(ax_esc_flux, 'left');
    hold(ax_esc_flux, 'on');
    if sum(valid_g) > 1
        errorbar(ax_esc_flux, q_vals(valid_g), 1e4*g_vals(valid_g), ...
            1e4*(g_vals(valid_g)-g_lo(valid_g)), 1e4*(g_hi(valid_g)-g_vals(valid_g)), ...
            'bo-', 'LineWidth', 1.5, 'MarkerSize', 8, 'MarkerFaceColor', 'b');
    end
    stress_idx = [fs_all.is_stress_test];
    if any(stress_idx)
        plot(ax_esc_flux, q_vals(stress_idx), 1e4*g_vals(stress_idx), ...
            'rs', 'MarkerSize', 10, 'LineWidth', 1.5);
    end
    if ~isnan(result.sweep.critical_flux)
        xline(ax_esc_flux, result.sweep.critical_flux, 'k--', ...
            sprintf('q_{cr}=%.0f', result.sweep.critical_flux), 'LineWidth', 1);
    end
    yline(ax_esc_flux, 0, 'k-', 'LineWidth', 0.5);
    ylabel(ax_esc_flux, '\gamma (10^{-4} s^{-1})', 'FontSize', 10);

    yyaxis(ax_esc_flux, 'right');
    obs_idx = find([fs_all.event_observed]);
    cen_idx = find(~[fs_all.event_observed]);
    if ~isempty(obs_idx)
        plot(ax_esc_flux, q_vals(obs_idx), [fs_all(obs_idx).t_event], ...
            'bo', 'MarkerSize', 8, 'MarkerFaceColor', 'b');
    end
    if ~isempty(cen_idx)
        plot(ax_esc_flux, q_vals(cen_idx), [fs_all(cen_idx).t_end], ...
            'rv', 'MarkerSize', 8, 'LineWidth', 1.5);
    end
    ylabel(ax_esc_flux, 'Observed event time / censoring time (s)', 'FontSize', 10);
    tmax_flux = max([fs_all.t_end]); ylim(ax_esc_flux,[0,1.08*tmax_flux]);
end
xlabel(ax_esc_flux, 'Heat Flux (W/m^2)');
if isempty(fs_all), nobsF=0; ncenF=0; else, nobsF=sum([fs_all.event_observed]); ncenF=sum(~[fs_all.event_observed]); end
title(ax_esc_flux,sprintf('(c) Flux Map | %d obs / %d censored',nobsF,ncenF));
grid(ax_esc_flux, 'on'); hold(ax_esc_flux, 'off');

% ---- (d) Gamma + Event map: Damping ----
ds_all = struct([]);
cla(ax_esc_damp);
if isfield(result.sweep, 'damping_sweep') && ~isempty(result.sweep.damping_sweep)
    ds_all = result.sweep.damping_sweep;
    z_vals = [ds_all.zeta];
    gd_vals = [ds_all.gamma];
    gd_lo = [ds_all.gamma_CI_low];
    gd_hi = [ds_all.gamma_CI_high];
    valid_gd = ~isnan(gd_vals);

    yyaxis(ax_esc_damp, 'left');
    hold(ax_esc_damp, 'on');
    if sum(valid_gd) > 1
        errorbar(ax_esc_damp, z_vals(valid_gd), 1e4*gd_vals(valid_gd), ...
            1e4*(gd_vals(valid_gd)-gd_lo(valid_gd)), 1e4*(gd_hi(valid_gd)-gd_vals(valid_gd)), ...
            'bs-', 'LineWidth', 1.5, 'MarkerSize', 8, 'MarkerFaceColor', 'b');
    end
    if ~isnan(result.sweep.critical_damping)
        xline(ax_esc_damp, result.sweep.critical_damping, 'k--', ...
            sprintf('\\zeta_{cr}=%.4f', result.sweep.critical_damping), 'LineWidth', 1);
    end
    yline(ax_esc_damp, 0, 'k-', 'LineWidth', 0.5);
    set(ax_esc_damp, 'XScale', 'log');
    ylabel(ax_esc_damp, '\gamma (10^{-4} s^{-1})', 'FontSize', 10);

    yyaxis(ax_esc_damp, 'right');
    obs_d = find([ds_all.event_observed]);
    cen_d = find(~[ds_all.event_observed]);
    if ~isempty(obs_d)
        plot(ax_esc_damp, z_vals(obs_d), [ds_all(obs_d).t_event], ...
            'bo', 'MarkerSize', 8, 'MarkerFaceColor', 'b');
    end
    if ~isempty(cen_d)
        plot(ax_esc_damp, z_vals(cen_d), [ds_all(cen_d).t_end], ...
            'rv', 'MarkerSize', 8, 'LineWidth', 1.5);
    end
    if result.sweep.n_censored_damp == length(ds_all)
        text(ax_esc_damp, mean(z_vals), mean([ds_all.t_end]), ...
            'ALL CENSORED', 'FontSize', 10, 'Color', 'r', ...
            'HorizontalAlignment', 'center', 'FontWeight', 'bold');
    end
    ylabel(ax_esc_damp, 'Observed event time / censoring time (s)', 'FontSize', 10);
    tmax_damp = max([ds_all.t_end]); ylim(ax_esc_damp,[0,1.08*tmax_damp]);
end
xlabel(ax_esc_damp, 'Modal Damping Ratio \zeta');
if isempty(ds_all), nobsD=0; ncenD=0; else, nobsD=sum([ds_all.event_observed]); ncenD=sum(~[ds_all.event_observed]); end
title(ax_esc_damp,sprintf('(d) Damping Map | %d obs / %d censored',nobsD,ncenD));
grid(ax_esc_damp, 'on'); hold(ax_esc_damp, 'off');

% ---- Table ----
updateEscapeTable(result);

% ---- Status ----
censor_info = '';
if result.censored
    censor_info = sprintf(' | Right-censored at %.0f s', result.t_end);
end
escape_note = '';
if ~result.model_supports_nonlinear_escape
    escape_note = ' | Nonlinear escape: DISABLED (beam->ANCF plate required)';
end
stab_info = '';
if isfield(result, 'ls') && isfield(result.ls, 'sigma_max') && ~isnan(result.ls.sigma_max)
    stab_info = sprintf(' | sigma_{max}=%.2e s^{-1}', result.ls.sigma_max);
end
statusText.Value = {sprintf(['[v25 Growth & Threshold Event] Regime: %s | gamma=%.2e [%.2e,%.2e] s^{-1} | ' ...
    '10-cyc=%.1f%% | R^2=%.3f%s%s%s'], ...
    result.regime, result.gamma, result.gamma_CI_low, result.gamma_CI_high, ...
    result.gamma10_pct, result.R2, censor_info, stab_info, escape_note)};

fprintf('\n');
for i = 1:length(result.diag)
    fprintf('%s\n', result.diag{i});
end
fprintf('\n');

tabGroup.SelectedTab = escapeTab;
end

function toggleEscapeTable()
if strcmp(escapeTableMode, 'summary')
    escapeTableMode = 'full';
    escTableToggleBtn.Text = '切换摘要表';
else
    escapeTableMode = 'summary';
    escTableToggleBtn.Text = '切换完整诊断表';
end
end

function updateEscapeTable(result)
if strcmp(escapeTableMode, 'summary')
    T = result.table;
    if ~isempty(T)
        summary_cols = {'Case', 'ResponseRegime', 'Gamma_sInv', 'Gamma10_pct', ...
            'EventStatus', 'EventTime_s', 'ObservationEnd_s', 'CensorType'};
        avail_cols = intersect(summary_cols, T.Properties.VariableNames, 'stable');
        escResultTable.Data = table2cell(T(:, avail_cols));
        escResultTable.ColumnName = avail_cols;
        col_w = zeros(1, length(avail_cols));
        for j = 1:length(avail_cols)
            col_w(j) = min(120, max(55, length(avail_cols{j})*8));
        end
        escResultTable.ColumnWidth = num2cell(col_w);
    end
else
    T = result.table;
    if ~isempty(T)
        escResultTable.Data = table2cell(T);
        escResultTable.ColumnName = T.Properties.VariableNames;
    end
end
end

function radiationAnalysisCallback(~, ~)
% [v23] Literature replay: ABSORBED values, no re-absorption. SSO/MEO separated.
result = compute_multi_radiation_v25(getAnalysisParameters());
nO = length(result.orbits);

% (a) Absorbed peak reference fluxes
cla(ax_rad_comp, 'reset'); setJournalStyle(ax_rad_comp); hold(ax_rad_comp,'on');
bar(ax_rad_comp, 1:nO, [result.sol_abs; result.ir_abs; result.alb_abs]', 'grouped');
set(ax_rad_comp, 'XTick',1:nO,'XTickLabel',result.labels);
ylabel(ax_rad_comp, 'Absorbed Boundary Flux (W/m^2)');
legend(ax_rad_comp, {'Solar (abs)','Earth IR (abs)','Albedo (abs)'},'Location','best','Box','off');
title(ax_rad_comp, '(a) Absorbed Boundary-Flux Components');
grid(ax_rad_comp,'on'); hold(ax_rad_comp,'off');

% (b) Orbital energy fraction
cla(ax_rad_frac, 'reset'); setJournalStyle(ax_rad_frac); hold(ax_rad_frac,'on');
bar(ax_rad_frac, 1:nO, [result.sol_efrac; result.ir_efrac; result.alb_efrac]', 'stacked');
set(ax_rad_frac, 'XTick',1:nO,'XTickLabel',result.labels);
ylabel(ax_rad_frac, 'Estimated Orbital Energy Fraction (%)');
legend(ax_rad_frac, {'Solar','Earth IR','Albedo'},'Location','best','Box','off');
title(ax_rad_frac, '(b) Estimated Orbital Energy Fraction (NOT peak fraction)');
grid(ax_rad_frac,'on'); hold(ax_rad_frac,'off');

% (c) LEO time history
cla(ax_rad_leo, 'reset'); setJournalStyle(ax_rad_leo); hold(ax_rad_leo,'on');
plot(ax_rad_leo, result.t_leo, result.Qs_leo, 'r-','LineWidth',1.5);
plot(ax_rad_leo, result.t_leo, result.Qe_leo, 'b--','LineWidth',1);
plot(ax_rad_leo, result.t_leo, result.Qa_leo, 'g:','LineWidth',1);
plot(ax_rad_leo, result.t_leo, result.Qs_leo+result.Qe_leo+result.Qa_leo, 'k-','LineWidth',2);
xlabel(ax_rad_leo,'Time (s)'); ylabel(ax_rad_leo,'Absorbed Flux (W/m^2)');
legend(ax_rad_leo,{'Solar','Earth IR','Albedo','Total'},'Location','best','Box','off');
title(ax_rad_leo, '(c) LEO: Literature Replay — Albedo=0 in Umbra');
grid(ax_rad_leo,'on'); hold(ax_rad_leo,'off');

% Table: result.table contains an explicit data-source column.
radResultTable.Data = result.table;
radResultTable.ColumnName = {'Orbit','Data source','Solar abs.','Earth IR abs.','Albedo abs.','Total abs.','Solar peak frac.','Solar energy frac.'};

% Summary
radDetailText.Value = result.summary_cn;

tabGroup.SelectedTab = radiationTab;
statusText.Value = {sprintf('[Radiation v25] Literature replay | No double absorption | %d orbits', nO)};
end
%% ===== 复合材料铺层分析回调 (v23) =====

function compositeAnalysisCallback(~, ~)
% v24: Composite CLT analysis with full traceability
result = compute_composite_clt_v25(struct('mode', 'CLT_SCREENING'));
T = result.table;
nL = length(result.L_names);
colors = lines(nL);

% ---- (a) In-plane elastic constants ----
cla(ax_comp_E, 'reset'); setJournalStyle(ax_comp_E); hold(ax_comp_E, 'on');
bar(ax_comp_E, 1:nL, [result.Ex; result.Ey; result.Gxy]', 'grouped');
set(ax_comp_E, 'XTick', 1:nL, 'XTickLabel', result.L_names);
ylabel(ax_comp_E, 'Modulus (GPa)');
legend(ax_comp_E, {'E_x', 'E_y', 'G_{xy}'}, 'Location', 'best', 'Box', 'off');
title(ax_comp_E, '(a) In-plane Elastic Constants');
xtickangle(ax_comp_E, 30); grid(ax_comp_E, 'on'); hold(ax_comp_E, 'off');

% ---- (b) Effective CTE (alpha_x, alpha_y, alpha_xy) ----
cla(ax_comp_alpha, 'reset'); setJournalStyle(ax_comp_alpha); hold(ax_comp_alpha, 'on');
bar(ax_comp_alpha, 1:nL, [result.ax; result.ay]', 'grouped');
set(ax_comp_alpha, 'XTick', 1:nL, 'XTickLabel', result.L_names);
ylabel(ax_comp_alpha, '\alpha (10^{-6}/K)');
legend(ax_comp_alpha, {'\alpha_x', '\alpha_y'}, 'Location', 'best', 'Box', 'off');
title(ax_comp_alpha, '(b) Effective In-plane CTE (Linear CLT)');
xtickangle(ax_comp_alpha, 30); grid(ax_comp_alpha, 'on'); hold(ax_comp_alpha, 'off');

% ---- (c) Coupling indices chi_A, chi_B, chi_D ----
cla(ax_comp_ratio, 'reset'); setJournalStyle(ax_comp_ratio); hold(ax_comp_ratio, 'on');
% Color by symmetry
col_sym = zeros(nL, 3);
for i = 1:nL
    if ~result.is_sym(i); col_sym(i,:) = [0.9 0.3 0.2];
    elseif result.chi_B(i) > 1e-6; col_sym(i,:) = [0.9 0.7 0.1];
    else; col_sym(i,:) = [0.3 0.7 0.3]; end
end
for i = 1:nL
    semilogy(ax_comp_ratio, i-0.2, max(result.chi_A(i), 1e-15), 's', ...
        'MarkerSize', 10, 'Color', [0.3 0.5 0.8], 'MarkerFaceColor', [0.3 0.5 0.8]);
    semilogy(ax_comp_ratio, i, max(result.chi_B(i), 1e-15), 'o', ...
        'MarkerSize', 12, 'Color', col_sym(i,:), 'MarkerFaceColor', col_sym(i,:));
    semilogy(ax_comp_ratio, i+0.2, max(result.chi_D(i), 1e-15), 'd', ...
        'MarkerSize', 10, 'Color', [0.6 0.3 0.7], 'MarkerFaceColor', [0.6 0.3 0.7]);
end
set(ax_comp_ratio, 'XTick', 1:nL, 'XTickLabel', result.L_names);
ylabel(ax_comp_ratio, 'Dimensionless coupling index');
set(ax_comp_ratio,'YScale','log'); ylim(ax_comp_ratio,[1e-12,1]);
yline(ax_comp_ratio,1e-6,'k:','Numerical threshold','HandleVisibility','off');
legend(ax_comp_ratio, {'\chi_A (Ext-Shear)', '\chi_B (Ext-Bend)', '\chi_D (Bend-Twist)'}, ...
    'Location', 'best', 'Box', 'off');
title(ax_comp_ratio, '(c) Coupling Indices \chi_A, \chi_B, \chi_D');
xtickangle(ax_comp_ratio, 30); grid(ax_comp_ratio, 'on'); hold(ax_comp_ratio, 'off');

% ---- Table ----
compResultTable.Data = table2cell(T);
compResultTable.ColumnName = T.Properties.VariableNames;

% ---- Detail text (summary) ----
compDetailText.Value = result.summary_cn;

% ---- Status ----
n_ok = sum(result.valid);
pct_est = sum(strcmp(result.warns, 'CONTAINS_ESTIMATES'));
statusText.Value = {sprintf(['[Composite v25] %s | %d/%d layups OK | chi_B: [%.1e, %.1e] | ' ...
    'Sym:%d/%d Bal:%d/%d | %d with estimates'], ...
    result.analysis_level, n_ok, nL, min(result.chi_B), max(result.chi_B), ...
    sum(result.is_sym), nL, sum(result.is_bal), nL, pct_est)};

tabGroup.SelectedTab = compositeTab;
end
%% ===== Hub-Beam耦合分析回调 (v23) =====
function hubBeamAnalysisCallback(~, ~)
% Reviewed Hub-Beam modal screening. Uses explicit user-defined I_hub and k_SADA.
params = getAnalysisParameters();
modal = solve_structural_modes(params);
f1_cant = modal.frequencies(1);
I_hub_base = hubInertiaEdit.Value;
k_fixed = hubStiffnessEdit.Value;

if ~(isfinite(I_hub_base) && I_hub_base > 0)
    uialert(fig, 'Hub inertia must be a positive finite value.', 'Invalid Hub Inertia');
    return;
end

% --- k_sada sweep at fixed, non-zero hub inertia ---
k_list = logspace(0,6,25); nK = numel(k_list);
f_rat_k = nan(1,nK); f1_k = nan(1,nK);
hub_p_k = nan(1,nK); beam_p_k = nan(1,nK);
B_k = nan(1,nK); DAF_k = nan(1,nK); valid_k = false(1,nK);

for i = 1:nK
    ps = params;
    ps.use_hub_coupling = true;
    ps.k_sada = k_list(i);
    ps.I_hub = I_hub_base;
    r = compute_hub_beam_v25(ps, modal);
    if isfield(r,'valid') && r.valid && isfield(r,'has_coupling') && r.has_coupling
        f_rat_k(i) = r.freq_ratio;
        f1_k(i) = f_rat_k(i)*f1_cant;
        if isfield(r,'hub_kinetic_pct'), hub_p_k(i) = r.hub_kinetic_pct; end
        if isfield(r,'beam_kinetic_pct'), beam_p_k(i) = r.beam_kinetic_pct; end
        if isfield(r,'B_coupled'), B_k(i) = r.B_coupled; end
        if isfield(r,'DAF_coupled'), DAF_k(i) = r.DAF_coupled; end
        valid_k(i) = isfinite(f_rat_k(i));
    end
end

% (a) Frequency ratio vs k_sada
cla(ax_hub_k, 'reset'); setJournalStyle(ax_hub_k); hold(ax_hub_k,'on');
if any(valid_k)
    semilogx(ax_hub_k, k_list(valid_k), f_rat_k(valid_k), 'o-', ...
        'LineWidth',1.6,'MarkerSize',5,'MarkerFaceColor','w');
else
    text(ax_hub_k,0.5,0.5,'No valid coupled modes', ...
        'Units','normalized','HorizontalAlignment','center','Color','r');
end
xline(ax_hub_k,50,'k:','R_y=50','HandleVisibility','off');
xline(ax_hub_k,5000,'k--','R_{x,z}=5000','HandleVisibility','off');
yline(ax_hub_k,1.0,'k-.','Cantilever','HandleVisibility','off');
xlabel(ax_hub_k,'SADA rotational stiffness, k_{SADA} (N·m/rad)');
ylabel(ax_hub_k,'f_{coupled}/f_{cantilever}');
title(ax_hub_k,sprintf('(a) Frequency Ratio at I_{hub}=%.1f kg·m^2',I_hub_base));
grid(ax_hub_k,'on'); hold(ax_hub_k,'off');

% (b) Kinetic-energy participation vs k_sada
cla(ax_hub_I, 'reset'); setJournalStyle(ax_hub_I); hold(ax_hub_I,'on');
valid_part = valid_k & isfinite(hub_p_k) & isfinite(beam_p_k);
if any(valid_part)
    semilogx(ax_hub_I,k_list(valid_part),hub_p_k(valid_part),'s-', ...
        'LineWidth',1.5,'MarkerSize',5,'DisplayName','Hub rotation');
    semilogx(ax_hub_I,k_list(valid_part),beam_p_k(valid_part),'^-', ...
        'LineWidth',1.5,'MarkerSize',5,'DisplayName','Beam elastic');
    plot(ax_hub_I,k_list(valid_part),hub_p_k(valid_part)+beam_p_k(valid_part), ...
        'k:','LineWidth',1,'DisplayName','Participation sum');
else
    text(ax_hub_I,0.5,0.5,'Participation data unavailable', ...
        'Units','normalized','HorizontalAlignment','center','Color','r');
end
xlabel(ax_hub_I,'SADA rotational stiffness, k_{SADA} (N·m/rad)');
ylabel(ax_hub_I,'Mass-normalized kinetic-energy participation (%)');
yline(ax_hub_I,100,'k:','100%','HandleVisibility','off');
ylim(ax_hub_I,[0,105]);
legend(ax_hub_I,'Location','best','Box','off');
title(ax_hub_I,'(b) Modal Energy Participation');
grid(ax_hub_I,'on'); hold(ax_hub_I,'off');

% (c) Frequency ratio vs I_hub at explicit fixed stiffness
cla(ax_hub_boley, 'reset'); setJournalStyle(ax_hub_boley); hold(ax_hub_boley,'on');
I_list = logspace(-1,3,16); nI = numel(I_list);
f_rat_I = nan(1,nI); mac_I = nan(1,nI);
for i = 1:nI
    ps2 = params;
    ps2.use_hub_coupling = true;
    ps2.k_sada = k_fixed;
    ps2.I_hub = I_list(i);
    r2 = compute_hub_beam_v25(ps2, modal);
    if isfield(r2,'valid') && r2.valid && isfield(r2,'has_coupling') && r2.has_coupling
        f_rat_I(i) = r2.freq_ratio;
        if isfield(r2,'MAC'), mac_I(i) = r2.MAC; end
        if isfield(r2,'mac_value'), mac_I(i) = r2.mac_value; end
    end
end
valid_I = isfinite(f_rat_I);
if any(valid_I)
    semilogx(ax_hub_boley,I_list(valid_I),f_rat_I(valid_I),'d-', ...
        'LineWidth',1.6,'MarkerSize',5,'MarkerFaceColor','w');
else
    text(ax_hub_boley,0.5,0.5,'No valid inertia-sweep modes', ...
        'Units','normalized','HorizontalAlignment','center','Color','r');
end
yline(ax_hub_boley,1.0,'k--','Cantilever','HandleVisibility','off');
xlabel(ax_hub_boley,'Hub rotational inertia, I_{hub} (kg·m^2)');
ylabel(ax_hub_boley,'f_{coupled}/f_{cantilever}');
title(ax_hub_boley,sprintf('(c) Frequency Ratio at k_{SADA}=%.0f N·m/rad',k_fixed));
grid(ax_hub_boley,'on'); hold(ax_hub_boley,'off');

% Table: use representative valid stiffness points and preserve physical fields.
idx_valid = find(valid_k);
if isempty(idx_valid)
    idx_show = [];
else
    idx_show = idx_valid(round(linspace(1,numel(idx_valid),min(8,numel(idx_valid)))));
    idx_show = unique(idx_show,'stable');
end
T = cell(numel(idx_show),7);
for j = 1:numel(idx_show)
    i = idx_show(j);
    T{j,1} = sprintf('%.3g',k_list(i));
    T{j,2} = sprintf('%.3g',I_hub_base);
    T{j,3} = sprintf('%.6f',f1_k(i));
    T{j,4} = sprintf('%.5f',f_rat_k(i));
    T{j,5} = local_num_or_na(B_k(i),'%.4f');
    T{j,6} = local_num_or_na(DAF_k(i),'%.4f');
    T{j,7} = 'Modal screening';
end
hubResultTable.ColumnName = {'k_{SADA}','I_{hub}','f_{tracked}(Hz)','f/f_{cant}','B_{coupled}','DAF_{coupled}','Status'};
hubResultTable.Data = T;

n_valid = sum(valid_k);
part_err = NaN;
if any(valid_part)
    part_err = max(abs(hub_p_k(valid_part)+beam_p_k(valid_part)-100));
end
hubDetailText.Value = {
    '===== Hub-Beam Modal Screening (reviewed) ====='; '';
    sprintf('User-defined I_hub = %.3f kg·m^2',I_hub_base);
    sprintf('Inertia sweep uses k_SADA = %.3f N·m/rad',k_fixed);
    sprintf('Valid stiffness points: %d/%d',n_valid,nK);
    sprintf('Cantilever reference f1 = %.6f Hz',f1_cant);
    sprintf('Maximum participation closure error = %s %%',local_num_or_na(part_err,'%.3f'));
    '';
    'Interpretation limits:';
    '1. Planar free-hub/SADA modal screening only; no 6-DOF time-domain attitude response.';
    '2. A zero hub inertia is prohibited because it produces a singular/nonphysical mass model.';
    '3. Curves are publishable only when a continuous tracked mode and acceptable MAC are confirmed.';
    '4. Do not compare this current-structure sweep directly with a literature spacecraft without parameter matching.'
};

statusText.Value = {sprintf('[Hub reviewed] valid=%d/%d | I_hub=%.1f | k_fixed=%.1f | f1_cant=%.5f Hz', ...
    n_valid,nK,I_hub_base,k_fixed,f1_cant)};
tabGroup.SelectedTab = hubTab;
end

function v = parse_numeric_vector3_v25_1(value)
% Parse a three-component numeric vector without eval/str2num.
if isnumeric(value)
    v = double(value(:));
else
    txt = char(string(value));
    txt = regexprep(txt, '[\[\]\(\)]', ' ');
    parts = regexp(strtrim(txt), '[,;\s]+', 'split');
    parts = parts(~cellfun('isempty',parts));
    if numel(parts) ~= 3
        error('TIV:GUI:Vector3Format', ...
            'Vector input must contain exactly three numeric components.');
    end
    v = nan(3,1);
    for ii = 1:3
        token = strtrim(parts{ii});
        if isempty(regexp(token, '^[+-]?(?:\d+(?:\.\d*)?|\.\d+)(?:[eE][+-]?\d+)?$', 'once'))
            error('TIV:GUI:Vector3Token', 'Invalid numeric token: %s', token);
        end
        v(ii) = str2double(token);
    end
end
if numel(v) ~= 3 || any(~isfinite(v)) || norm(v) <= eps
    error('TIV:GUI:Vector3Value', ...
        'Vector must have three finite components and nonzero norm.');
end
v = v(:);
end

function s = local_num_or_na(x,fmt)
if isfinite(x)
    s = sprintf(fmt,x);
else
    s = 'N/A';
end
end

function result = myIif(condition, true_val, false_val)
if condition
    result = true_val;
else
    result = false_val;
end
end

end