function ThermalResponseAnalysisSystem_v22_optimized()
% 一维杆件结构热致响应分析系统 v22（审计优化版，不覆盖原文件）
% 功能：热变形分析 + 热致振动分析 + 热颤振分析 + 重力效应
% + 优化基频提取分析 + 太阳入射角分析 + 动静态位移分析
% + 热流渐变模式分析 + 响应类型对比分析
% + [v24] 复合材料CLT + Hub-Beam耦合 + 振幅增长率与事件时间
% + [Material Logic Fix] 材料参考温度一致性、缺失值真实显示、末端惯量诊断、紧凑SCI导出

% Resolve the real project root (the main file itself is in matlab_code/).
% Archived/audit/reanalysis trees are deliberately excluded to prevent
% duplicate historical functions from shadowing the reviewed runtime.
paths = initialize_project_paths('add_to_path', true);
project_root = paths.project_root;
main_file_dir = paths.matlab_code; %#ok<NASGU>
% Boley unified: all functions use local_boley_* or standalone files.
% Old external functions moved to legacy_disabled/boley_old_versions/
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
fig = uifigure('Name', '一维杆件结构热致响应分析系统 v22（审计优化版）', ...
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
geoPanel = uipanel(leftPanel, 'Position', [10, 838, 480, 100], ...
'Title', '几何参数 (Geometric Parameters)', ...
'FontWeight', 'bold', 'FontSize', 11, ...
'BackgroundColor', [0.95, 0.95, 1]);

uilabel(geoPanel, 'Position', [10, 60, 80, 18], 'Text', '长度 L (m):', ...
'FontWeight', 'bold', 'FontSize', 10);
lengthEdit = uieditfield(geoPanel, 'numeric', 'Position', [95, 60, 80, 18], ...
'Value', 5.91, 'Limits', [0.1, 50], 'Tooltip', '杆件总长度');

uilabel(geoPanel, 'Position', [190, 60, 80, 18], 'Text', '直径 D (m):', ...
'FontWeight', 'bold', 'FontSize', 10);
diameterEdit = uieditfield(geoPanel, 'numeric', 'Position', [275, 60, 190, 18], ...
'Value', 0.02184, 'Limits', [0.001, 1], 'ValueDisplayFormat', '%.5f');

uilabel(geoPanel, 'Position', [10, 40, 80, 18], 'Text', '厚度 t (m):', ...
'FontWeight', 'bold', 'FontSize', 10);
thicknessEdit = uieditfield(geoPanel, 'numeric', 'Position', [95, 40, 80, 18], ...
'Value', 0.000235, 'Limits', [1e-6, 0.1], 'ValueDisplayFormat', '%.6f');

uilabel(geoPanel, 'Position', [190, 40, 80, 18], 'Text', '单元数 Ne:', ...
'FontWeight', 'bold', 'FontSize', 10);
elementsEdit = uieditfield(geoPanel, 'numeric', 'Position', [275, 40, 190, 18], ...
'Value', 10, 'Limits', [5, 50]);

uilabel(geoPanel, 'Position', [10, 20, 100, 18], 'Text', '末端质量 Mt (kg):', ...
'FontWeight', 'bold', 'FontSize', 10);
tipMassEdit = uieditfield(geoPanel, 'numeric', 'Position', [115, 20, 60, 18], ...
'Value', 5, 'Limits', [0, 1000]);

uilabel(geoPanel, 'Position', [190, 20, 100, 18], 'Text', '转动惯量 Jt:', ...
'FontWeight', 'bold', 'FontSize', 10);
tipInertiaEdit = uieditfield(geoPanel, 'numeric', 'Position', [295, 20, 170, 18], ...
'Value', 200, 'Limits', [0, 10000]);

uilabel(geoPanel, 'Position', [10, 1, 80, 18], 'Text', '截面积 A:', ...
'FontWeight', 'bold', 'FontSize', 10, 'FontColor', [0, 0.5, 0]);
areaDisplay = uilabel(geoPanel, 'Position', [95, 1, 100, 18], ...
'Text', '计算中...', 'FontSize', 9, 'FontColor', [0.2, 0.2, 0.8]);

uilabel(geoPanel, 'Position', [200, 1, 80, 18], 'Text', '惯性矩 I:', ...
'FontWeight', 'bold', 'FontSize', 10, 'FontColor', [0, 0.5, 0]);
inertiaDisplay = uilabel(geoPanel, 'Position', [275, 1, 190, 18], ...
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
conductEdit = uieditfield(thermalPanel, 'numeric', 'Position', [320, 45, 55, 22], ...
'Value', 16.61, 'Limits', [0.1, 500]);
uilabel(thermalPanel, 'Position', [385, 45, 45, 22], 'Text', '吸收率:', ...
'FontWeight', 'bold', 'FontSize', 9);
solarAbsorptivityEdit = uieditfield(thermalPanel, 'numeric', ...
'Position', [430, 45, 35, 22], 'Value', 0.5, 'Limits', [0, 1], ...
'ValueDisplayFormat', '%.2f', ...
'Tooltip', '太阳光谱吸收率 alpha_s；与红外发射率 epsilon 分开设置');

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
    'Value', '[1, 0, 1.7320508076]', ...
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
    'Value', {'系统就绪 v22', '已加载瞬态模式综合分析模块'}, ...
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

% Tab 19: Boley时间尺度筛选与验证 (v22 optimized)
boleyTab = uitab(tabGroup, 'Title', 'Boley筛选与验证');

% ---- 顶部控制区 ----
boleyControlPanel = uipanel(boleyTab, ...
    'Position', [15, 866, 1120, 55], ...
    'Title', 'Boley time-scale screening controls', ...
    'FontName', 'Times New Roman', ...
    'FontSize', 10, 'FontWeight', 'bold', ...
    'BackgroundColor', [1, 1, 1]);

boleyRunBtn = uibutton(boleyControlPanel, ...
    'Position', [10, 5, 120, 28], ...
    'Text', '执行Boley分析', ...
    'ButtonPushedFcn', @boleyAnalysisCallback, ...
    'BackgroundColor', [0.12, 0.42, 0.72], ...
    'FontName', 'Times New Roman', ...
    'FontSize', 10, 'FontWeight', 'bold', ...
    'FontColor', 'white');

uilabel(boleyControlPanel, 'Position', [145, 8, 62, 20], ...
    'Text', '\tau_r,min:', 'Interpreter', 'tex', ...
    'FontName', 'Times New Roman', 'FontSize', 9);
boleyTauMinEdit = uieditfield(boleyControlPanel, 'numeric', ...
    'Position', [205, 7, 65, 22], ...
    'Value', 0.5, 'Limits', [0.01, 1e4], ...
    'ValueDisplayFormat', '%.2f');

uilabel(boleyControlPanel, 'Position', [280, 8, 62, 20], ...
    'Text', '\tau_r,max:', 'Interpreter', 'tex', ...
    'FontName', 'Times New Roman', 'FontSize', 9);
boleyTauMaxEdit = uieditfield(boleyControlPanel, 'numeric', ...
    'Position', [340, 7, 70, 22], ...
    'Value', 500, 'Limits', [0.02, 1e5], ...
    'ValueDisplayFormat', '%.1f');

uilabel(boleyControlPanel, 'Position', [420, 8, 50, 20], ...
    'Text', 'Points:', 'FontName', 'Times New Roman', 'FontSize', 9);
boleyPointCountEdit = uieditfield(boleyControlPanel, 'numeric', ...
    'Position', [470, 7, 60, 22], ...
    'Value', 401, 'Limits', [50, 5000], ...
    'RoundFractionalValues', 'on');

boleyUseRadiationCheck = uicheckbox(boleyControlPanel, ...
    'Position', [545, 8, 145, 20], ...
    'Text', '线性化辐射修正', 'Value', false, ...
    'FontName', 'Times New Roman', 'FontSize', 9, ...
    'ValueChangedFcn', @(~,~) updateBoleyRadiationState());

function updateBoleyRadiationState()
    if boleyUseRadiationCheck.Value
        boleyRadTempEdit.Enable = 'on';
    else
        boleyRadTempEdit.Enable = 'off';
    end
end

uilabel(boleyControlPanel, 'Position', [700, 8, 72, 20], ...
    'Text', 'T_{rad} (K):', 'Interpreter', 'tex', ...
    'FontName', 'Times New Roman', 'FontSize', 9);
boleyRadTempEdit = uieditfield(boleyControlPanel, 'numeric', ...
    'Position', [770, 7, 65, 22], ...
    'Value', 293, 'Limits', [2.7, 2000], ...
    'Enable', 'off');  % disabled by default (radiation correction OFF)

boleyExportCheck = uicheckbox(boleyControlPanel, ...
    'Position', [850, 8, 140, 20], ...
    'Text', '自动导出SCI图', 'Value', true, ...
    'FontName', 'Times New Roman', 'FontSize', 9);

boleyStatusLabel = uilabel(boleyControlPanel, 'Position', [995, 8, 115, 20], ...
    'Text', 'BOLEY RUNTIME FIX V25', ...
    'FontName', 'Times New Roman', 'FontSize', 8, ...
    'FontWeight', 'bold', 'FontColor', [0.15, 0.45, 0.15]);

% ---- Sub-tab layout: plots separate from results ----
boleySubTabs = uitabgroup(boleyTab, 'Position', [10, 10, 1140, 840]);

% Sub-Tab 1: Screening plots (2x2 grid)
boleyPlotTab = uitab(boleySubTabs, 'Title', '筛选图形总览');
plotGrid = uigridlayout(boleyPlotTab, [2, 2], ...
    'RowHeight', {'1x', '1x'}, 'ColumnWidth', {'1x', '1x'}, ...
    'Padding', [8, 8, 8, 8], 'RowSpacing', 8, 'ColumnSpacing', 8);

ax_boley_bar = uiaxes(plotGrid);
title(ax_boley_bar, '(a) Boley time-scale screening');
boley_axis_style_v27(ax_boley_bar);

ax_boley_daf = uiaxes(plotGrid);
title(ax_boley_daf, '(b) Analytical screening DAF');
boley_axis_style_v27(ax_boley_daf);

ax_boley_tau = uiaxes(plotGrid);
title(ax_boley_tau, '(c) Screening time scales');
boley_axis_style_v27(ax_boley_tau);

ax_boley_err = uiaxes(plotGrid);
title(ax_boley_err, '(d) Evidence and audit status');
boley_axis_style_v27(ax_boley_err);

% Sub-Tab 2: Results, summary, and data
boleyResultTab = uitab(boleySubTabs, 'Title', '结果与数据');
resultGrid = uigridlayout(boleyResultTab, [2, 1], ...
    'RowHeight', {200, '1x'}, 'ColumnWidth', {'1x'}, ...
    'Padding', [8, 8, 8, 8], 'RowSpacing', 6);

boleySummaryText = uitextarea(resultGrid, ...
    'Value', {'点击”执行Boley分析”开始。'}, ...
    'FontName', 'Times New Roman', 'FontSize', 9, 'Editable', 'off');

boleyResultTable = uitable(resultGrid, ...
    'ColumnName', {'Case','tau_r_s','alpha','tau_screen_s','B_screen','DAF_screen','DynamicExcess%','Region','Current','Note'}, ...
    'FontName', 'Times New Roman', 'FontSize', 9);

% Tab 20: 材料属性审计与结构模态筛查（理论逻辑修复版）
materialTab = uitab(tabGroup, 'Title', '材料属性分析');

% ---- 顶部控制区 ----
matRunBtn = uibutton(materialTab, ...
    'Position', [15, 875, 145, 30], ...
    'Text', '执行材料属性审计', ...
    'ButtonPushedFcn', @materialAnalysisCallback, ...
    'BackgroundColor', [0.18, 0.48, 0.33], ...
    'FontSize', 10, 'FontWeight', 'bold', ...
    'FontColor', 'white');

matUseGuiTCheck = uicheckbox(materialTab, ...
    'Position', [175, 880, 125, 22], ...
    'Text', '采用GUI初温', ...
    'Value', true, ...
    'Tooltip', '勾选后，材料属性参考温度自动与主分析初始温度T0保持一致。');

uilabel(materialTab, 'Position', [305, 880, 68, 22], ...
    'Text', '参考温度:');
matTRefEdit = uieditfield(materialTab, 'numeric', ...
    'Position', [374, 878, 66, 24], ...
    'Value', initTempEdit.Value, 'Limits', [4, 2000], ...
    'ValueDisplayFormat', '%.1f');
uilabel(materialTab, 'Position', [444, 880, 18, 22], 'Text', 'K');

matIncludeCurrentCheck = uicheckbox(materialTab, ...
    'Position', [475, 880, 145, 22], ...
    'Text', 'GUI中显示当前输入', ...
    'Value', true, ...
    'Tooltip', '当前GUI输入只作为用户输入审计值；发表前必须补充可追溯来源。');

matAllowExtrapModalCheck = uicheckbox(materialTab, ...
    'Position', [625, 880, 205, 22], ...
    'Text', '外推属性参与模态筛查', ...
    'Value', false, ...
    'Tooltip', '默认关闭。超出材料卡有效温区的属性只显示，不进入f1/Boley计算。');

matExportCheck = uicheckbox(materialTab, ...
    'Position', [835, 880, 165, 22], ...
    'Text', '自动导出SCI图/数据', ...
    'Value', true);

matShowExtrapValuesCheck = uicheckbox(materialTab, ...
    'Position', [15, 850, 155, 22], ...
    'Text', '图中显示外推值', ...
    'Value', false, ...
    'Tooltip', ['默认关闭：超出材料卡有效温区的值仅显示Outside range，' ...
                '不进入数值排序。打开后仅用于外推敏感性展示。']);

matSciIncludeCurrentCheck = uicheckbox(materialTab, ...
    'Position', [175, 850, 185, 22], ...
    'Text', 'SCI图包含GUI输入', ...
    'Value', false, ...
    'Tooltip', '默认关闭以避免用户输入与数据库基准材料重复出现在论文图中。');

matLevelInfoLabel = uilabel(materialTab, ...
    'Position', [375, 848, 505, 24], ...
    'Text', '属性与模态筛查；未运行材料间瞬态TIV', ...
    'HorizontalAlignment', 'left', ...
    'FontName', 'Times New Roman', ...
    'FontSize', 9, ...
    'FontColor', [0.45, 0.15, 0.10]);

matAuditInfoLabel = uilabel(materialTab, ...
    'Position', [885, 848, 240, 24], ...
    'Text', 'PROPERTY / MODAL SCREENING', ...
    'HorizontalAlignment', 'right', ...
    'FontName', 'Times New Roman', ...
    'FontSize', 9, ...
    'FontColor', [0.35, 0.35, 0.35]);

% ---- 2×2结果图：属性与同一结构模型下的基频 ----
ax_mat_k = uiaxes(materialTab, 'Position', [25, 565, 535, 270]);
title(ax_mat_k, '(a) Thermal Diffusivity');
xlabel(ax_mat_k, 'Material');
ylabel(ax_mat_k, 'a = k/(\rho c_p) (m^2 s^{-1})');
setJournalStyle(ax_mat_k); ax_mat_k.Color = 'white';

ax_mat_alpha = uiaxes(materialTab, 'Position', [590, 565, 535, 270]);
title(ax_mat_alpha, '(b) Coefficient of Thermal Expansion');
xlabel(ax_mat_alpha, 'Material');
ylabel(ax_mat_alpha, '\alpha (10^{-6} K^{-1})');
setJournalStyle(ax_mat_alpha); ax_mat_alpha.Color = 'white';

ax_mat_ratio = uiaxes(materialTab, 'Position', [25, 295, 535, 235]);
title(ax_mat_ratio, '(c) Specific Modulus');
xlabel(ax_mat_ratio, 'Material');
ylabel(ax_mat_ratio, 'E/\rho (10^6 m^2 s^{-2})');
setJournalStyle(ax_mat_ratio); ax_mat_ratio.Color = 'white';

ax_mat_freq = uiaxes(materialTab, 'Position', [590, 295, 535, 235]);
title(ax_mat_freq, '(d) Fundamental Frequency of Current Structure');
xlabel(ax_mat_freq, 'Material');
ylabel(ax_mat_freq, 'f_1 (Hz)');
setJournalStyle(ax_mat_freq); ax_mat_freq.Color = 'white';

% ---- 结论区：明确区分材料属性、模态筛查与瞬态TIV ----
matDetailText = uitextarea(materialTab, ...
    'Position', [25, 160, 1100, 110], ...
    'Value', {'点击“执行材料属性审计”开始计算。'}, ...
    'FontName', 'Times New Roman', ...
    'FontSize', 9, 'Editable', 'off', ...
    'BackgroundColor', [1, 1, 1]);

% ---- 底部结果表格 ----
matResultTable = uitable(materialTab, ...
    'Position', [25, 10, 1100, 132], ...
    'ColumnName', {'Material','Source','Tref_K','DataValidity', ...
        'a_m2_s','alpha_uK','E_rho_Mm2_s2','f1_Hz','ModalStatus'}, ...
    'ColumnWidth', {155,125,70,205,100,90,115,80,130}, ...
    'FontName', 'Times New Roman', ...
    'FontSize', 8.0, ...
    'RowName', []);

% Tab 21: 轨道对比分析 v25.1 — ORBIT GUI STYLE v25.1
orbitCompTab = uitab(tabGroup, 'Title', '轨道对比分析');

orbCtrlPanel = uipanel(orbitCompTab, 'Position', [10, 870, 1130, 35], ...
    'Title', 'Orbit Screening', 'FontName','Times New Roman','FontSize',9);
orbRunBtn = uibutton(orbCtrlPanel, 'Position', [10, 3, 140, 24], ...
    'Text', '执行轨道对比分析', 'ButtonPushedFcn', @orbitComparisonCallback, ...
    'BackgroundColor', [0.2, 0.4, 0.7], 'FontSize', 9, 'FontWeight', 'bold', 'FontColor', 'white');
uilabel(orbCtrlPanel, 'Position', [165, 5, 200, 16], ...
    'Text', 'ORBIT GUI STYLE v25.5', 'FontName','Times New Roman',...
    'FontSize',8,'FontWeight','bold','FontColor',[0.15 0.45 0.15]);

orbitInnerTabs = uitabgroup(orbitCompTab, 'Position', [5, 5, 1145, 860]);
orbitFigureTab = uitab(orbitInnerTabs, 'Title', '轨道筛查图');
orbitDataTab   = uitab(orbitInnerTabs, 'Title', '数据与总结');

ax_orb_boley = uiaxes(orbitFigureTab, 'Position', [30, 430, 1080, 370]);
title(ax_orb_boley, '(a) RSS Boley Number vs Penumbra Duration');
applyResultAxesStyle(ax_orb_boley);

ax_orb_daf = uiaxes(orbitFigureTab, 'Position', [30, 35, 520, 340]);
title(ax_orb_daf, '(b) Dynamic Amplification Screening');
applyResultAxesStyle(ax_orb_daf);

ax_orb_eclipse = uiaxes(orbitFigureTab, 'Position', [590, 35, 520, 340]);
title(ax_orb_eclipse, '(c) Representative Penumbra Duration');
applyResultAxesStyle(ax_orb_eclipse);

% Dimensionless map tab
orbitDimlessTab = uitab(orbitInnerTabs, 'Title', '无量纲匹配图');
ax_orb_dimless = uiaxes(orbitDimlessTab, 'Position', [80, 80, 980, 720]);
title(ax_orb_dimless, 'Dimensionless Orbit-Structure Screening Map');
applyResultAxesStyle(ax_orb_dimless, 'main');

% Data tab
orbResultTable = uitable(orbitDataTab, 'Position', [25, 430, 1095, 370], ...
    'ColumnName', {'Orbit','Level','Alt/km','T/min','Umb/s','Pen/s',...
    'B_RSS','DAF_ana','Dyn/%','Regime','FEM'}, ...
    'ColumnWidth', {42,55,42,48,48,45,58,62,48,118,42},...
    'FontName','Times New Roman','FontSize',11,'RowName',[]);

orbDetailText = uitextarea(orbitDataTab, 'Position', [25, 25, 1095, 375], ...
    'Value', {'点击"执行轨道对比分析"开始。'}, ...
    'FontName', 'Times New Roman', 'FontSize', 9, 'Editable', 'off');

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
    'ColumnName', {'轨道', '太阳(W/m²)', '地球IR', '反照', '总热流', '太阳占比', 'TIV评估'}, ...
    'ColumnWidth', {60, 80, 70, 70, 70, 70, 100}, 'FontSize', 9);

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
title(ax_comp_ratio, '(c) Coupling Indices (screening only)', 'FontSize', 11, 'FontWeight', 'bold');
ylabel(ax_comp_ratio, 'Dimensionless Coupling Index', 'FontSize', 10);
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

% 热流反演核可接收实测温度；GUI 默认执行带噪合成自检并明确证据级别。
invTab = uitab(tabGroup, 'Title', '热流反演与频谱');
invCtrlPanel = uipanel(invTab, 'Position', [10, 870, 1130, 35]);
invRunBtn = uibutton(invCtrlPanel, 'Position', [10, 3, 140, 24], ...
    'Text', '执行热流反演与频谱', 'ButtonPushedFcn', @inverseSpectralCallback, ...
    'BackgroundColor', [0.15, 0.45, 0.55], 'FontSize', 9, 'FontWeight', 'bold', 'FontColor', 'white');
invModelDropdown = uidropdown(invCtrlPanel, 'Position', [165, 5, 130, 20], ...
    'Items', {'Step','Ramp','Sine','Exponential'}, 'Value', 'Step', 'FontSize', 9);
uilabel(invCtrlPanel, 'Position', [305, 5, 180, 16], ...
    'Text', 'Tikhonov-GCV反演自检 + 频谱筛查', 'FontName','Times New Roman',...
    'FontSize',8,'FontWeight','bold','FontColor',[0.15 0.45 0.55]);
invSubTabs = uitabgroup(invTab, 'Position', [5, 5, 1145, 855]);
invFigureTab = uitab(invSubTabs, 'Title', '频谱分析图');
invDataTab = uitab(invSubTabs, 'Title', '数据与总结');
ax_inv_usf = uiaxes(invFigureTab, 'Position', [30, 430, 540, 370]);
title(ax_inv_usf, '(a) Heat Flux PSD & Transfer Function'); applyResultAxesStyle(ax_inv_usf);
ax_inv_daf = uiaxes(invFigureTab, 'Position', [600, 430, 540, 370]);
title(ax_inv_daf, '(b) USF vs DAF Comparison'); applyResultAxesStyle(ax_inv_daf);
ax_inv_so = uiaxes(invFigureTab, 'Position', [30, 35, 540, 370]);
title(ax_inv_so, '(c) Spectral Overlap & Modal Match'); applyResultAxesStyle(ax_inv_so);
ax_inv_prob = uiaxes(invFigureTab, 'Position', [600, 35, 540, 370]);
title(ax_inv_prob, '(d) Inverse Heat-Flux Self-Test'); applyResultAxesStyle(ax_inv_prob);
invResultTable = uitable(invDataTab, 'Position', [25, 430, 1095, 370], ...
    'ColumnName',{'Model','USF','SOF','DAF_RSS','DynExc%','Evidence','Selection'},...
    'ColumnWidth',{80,75,75,80,65,75,70},'FontName','Times New Roman','FontSize',9,'RowName',[]);
invDetailText = uitextarea(invDataTab, 'Position', [25, 25, 1095, 375], ...
    'Value', {'点击执行热流反演与频谱分析。GUI默认使用带噪合成温度完成方法自检，不等同于实验验证。'}, ...
    'FontName','Times New Roman','FontSize',9,'Editable','off');

% 概率模块为显式先验下的情景混合筛查，不冒充观测驱动BMA。
riskTab = uitab(tabGroup, 'Title', '概率情景与风险');
riskCtrlPanel = uipanel(riskTab, 'Position', [10, 870, 1130, 35]);
riskRunBtn = uibutton(riskCtrlPanel, 'Position', [10, 3, 140, 24], ...
    'Text', '执行概率风险分析', 'ButtonPushedFcn', @probabilisticRiskCallback, ...
    'BackgroundColor', [0.55, 0.25, 0.15], 'FontSize', 9, 'FontWeight', 'bold', 'FontColor', 'white');
uilabel(riskCtrlPanel, 'Position', [165, 5, 120, 16], 'Text', '样本数:', 'FontSize',9);
riskNSamplesEdit = uieditfield(riskCtrlPanel, 'numeric', 'Position', [235, 4, 55, 20], ...
    'Value', 50, 'Limits', [5, 2000], 'RoundFractionalValues','on','FontSize',9);
uilabel(riskCtrlPanel, 'Position', [300, 5, 80, 16], 'Text', 'u_limit(m):', 'FontSize',9);
riskULimitEdit = uieditfield(riskCtrlPanel, 'numeric', 'Position', [370, 4, 55, 20], ...
    'Value', 0.3, 'Limits', [0.01, 10], 'FontSize',9);
uilabel(riskCtrlPanel, 'Position', [440, 5, 200, 16], ...
    'Text', '等权情景混合 + VaR/CVaR筛查', 'FontName','Times New Roman',...
    'FontSize',8,'FontWeight','bold','FontColor',[0.55 0.25 0.15]);
riskSubTabs = uitabgroup(riskTab, 'Position', [5, 5, 1145, 855]);
riskFigureTab = uitab(riskSubTabs, 'Title', '风险分析图');
riskDataTab = uitab(riskSubTabs, 'Title', '数据与总结');
ax_risk_prob = uiaxes(riskFigureTab, 'Position', [30, 430, 540, 370]);
title(ax_risk_prob, '(a) Explicit Scenario Weights'); applyResultAxesStyle(ax_risk_prob);
ax_risk_map = uiaxes(riskFigureTab, 'Position', [600, 430, 540, 370]);
title(ax_risk_map, '(b) TIV Risk Map (Exceedance)'); applyResultAxesStyle(ax_risk_map);
ax_risk_cond = uiaxes(riskFigureTab, 'Position', [30, 35, 540, 370]);
title(ax_risk_cond, '(c) Conditional Risk by Model'); applyResultAxesStyle(ax_risk_cond);
ax_risk_tail = uiaxes(riskFigureTab, 'Position', [600, 35, 540, 370]);
title(ax_risk_tail, '(d) VaR & CVaR Distribution'); applyResultAxesStyle(ax_risk_tail);
riskResultTable = uitable(riskDataTab, 'Position', [25, 430, 1095, 370], ...
    'ColumnName',{'Metric','Value','Unit','Status'},...
    'ColumnWidth',{180,150,80,100},'FontName','Times New Roman','FontSize',9,'RowName',[]);
riskDetailText = uitextarea(riskDataTab, 'Position', [25, 25, 1095, 375], ...
    'Value', {'点击执行概率风险筛查。当前为显式等权情景混合，不是观测驱动BMA。'}, ...
    'FontName','Times New Roman','FontSize',9,'Editable','off');

% Enforce one publication-compatible font contract on every result axis,
% including legacy tabs that pre-date the audited plotting helpers.
allResultAxes=findall(fig,'Type','axes');
for iAxis=1:numel(allResultAxes)
    setJournalStyle(allResultAxes(iAxis));
end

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
set(ax, 'Box', 'on');
set(ax, 'LineWidth', 0.8);
set(ax, 'FontName', 'Times New Roman');
set(ax, 'FontSize', 9.5);
set(ax, 'TickDir', 'in');
set(ax, 'TickLength', [0.01, 0.01]);
grid(ax, 'off');
set(ax, 'Color', 'white');
ax.XColor = [0 0 0];
ax.YColor = [0 0 0];
ax.Title.FontName = 'Times New Roman';
ax.Title.FontWeight = 'normal';
ax.Title.FontSize = 10.5;
ax.XLabel.FontName = 'Times New Roman';
ax.XLabel.FontSize = 10;
ax.YLabel.FontName = 'Times New Roman';
ax.YLabel.FontSize = 10;
end

function applyResultAxesStyle(ax, panelType)
% v28: journal-compatible screen style; export helper enforces final size.
if nargin < 2, panelType = 'main'; end
switch panelType
    case 'main'
        tickFS = 9.5; labelFS = 10; titleFS = 10.5;
    case 'secondary'
        tickFS = 9; labelFS = 9.5; titleFS = 10;
    case 'dimensionless'
        tickFS = 9.5; labelFS = 10; titleFS = 10.5;
    otherwise
        tickFS = 9; labelFS = 9.5; titleFS = 10;
end
set(ax, 'FontName', 'Times New Roman', 'FontSize', tickFS, ...
    'LineWidth', 0.8, 'Box', 'on', 'TickDir', 'in', ...
    'TickLength', [0.012 0.012], 'Color', [1 1 1], ...
    'XColor', [0 0 0], 'YColor', [0 0 0], ...
    'XGrid', 'off', 'YGrid', 'off', ...
    'XMinorGrid', 'off', 'YMinorGrid', 'off', ...
    'Layer', 'top');
ax.Title.FontName  = 'Times New Roman'; ax.Title.FontSize  = titleFS;
ax.Title.FontWeight = 'normal';
ax.XLabel.FontName = 'Times New Roman'; ax.XLabel.FontSize = labelFS;
ax.YLabel.FontName = 'Times New Roman'; ax.YLabel.FontSize = labelFS;
try ax.Toolbar.Visible = 'on'; catch, end
end

function boley_axis_style_v27(ax)
% v28: delegates to unified applyResultAxesStyle
applyResultAxesStyle(ax);
end

%% ========== 辅助函数 ==========
function updateGeometry()
d = diameterEdit.Value;
t_val = thicknessEdit.Value;
if t_val >= d/2
areaDisplay.Text = '错误：厚度过大';
areaDisplay.FontColor = 'red';
% [FIX L4] 同时在错误时清空惯性矩和剪切模量显示
inertiaDisplay.Text = '计算中...';
shearDisplay.Text = '自动计算';
return;
end
% [FIX L4] 使用精确圆环截面公式，与 getAnalysisParameters 一致
A = pi/4 * (d^2 - (d - 2*t_val)^2);
I = pi/64 * (d^4 - (d - 2*t_val)^4);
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
% 光学吸收率与热膨胀系数是不同物理量。当前界面尚无独立输入框，
% 因此把原求解器使用的0.5显式保存，避免在各模块中继续隐式硬编码。
params.solar_absorptivity = solarAbsorptivityEdit.Value;
params.T0 = initTempEdit.Value;
params.dt = dtEdit.Value;
params.t_end = timeEdit.Value;
params.use_adaptive_dt = adaptiveDtCheckbox.Value;
params.is_coupled = coupledRadio.Value;
params.analysis_type = analysisTypeDropdown.Value;
params.vsun = parseVector3Strict(sunVectorEdit.Value, '太阳方向向量');
params.include_gravity = gravityCheckbox.Value;
params.g = gravityEdit.Value;
% 【v21】重力试验模式
sel_grav = gravityModeDropdown.Value;
if contains(sel_grav, '水平'); params.gravity_test_mode = 'horizontal';
elseif contains(sel_grav, '垂直'); params.gravity_test_mode = 'vertical';
elseif contains(sel_grav, '悬吊'); params.gravity_test_mode = 'suspended';
else; params.gravity_test_mode = 'orbit';
end
params.gravity_direction = parseVector3Strict(gravityDirEdit.Value, '重力方向向量');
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
% [FIX L5] 使用GUI阻尼参数μ，不再硬编码为1.0
params.flutter_damping_ratio = params.mu;
end
validateAnalysisParameters(params);
end

function v = parseVector3Strict(raw, label)
% 仅接受三个有限实数，避免 eval 执行任意表达式并消除静默回退。
if isnumeric(raw)
    values = raw;
else
    txt = strtrim(char(string(raw)));
    txt = regexprep(txt, '^\[|\]$', '');
    txt = strrep(txt, ',', ' ');
    txt = strrep(txt, ';', ' ');
    values = sscanf(txt, '%f');
end
if numel(values) ~= 3 || any(~isfinite(values)) || ~isreal(values)
    error('TIV:Input:InvalidVector', '%s必须由3个有限实数组成，例如 [-1 0 1.732]。', label);
end
v = reshape(double(values), 3, 1);
nrm = norm(v);
if nrm <= eps
    error('TIV:Input:ZeroVector', '%s不能为零向量。', label);
end
if abs(nrm - 1) > 1e-12
    warning('TIV:Input:VectorNormalized', ...
        '%s不是单位向量（原范数 %.6g），已自动归一化。', label, nrm);
    v = v/nrm;
end
end

function validateAnalysisParameters(p)
positive = {'l','d','thick','ne','E','rho','c','k','dt','t_end'};
for i = 1:numel(positive)
    name = positive{i};
    value = p.(name);
    if ~isscalar(value) || ~isfinite(value) || value <= 0
        error('TIV:Input:NonPositive', '%s必须为有限正数。', name);
    end
end
if p.thick >= p.d/2
    error('TIV:Input:InvalidGeometry', '壁厚必须小于外半径，确保内径为正。');
end
if p.ne < 2 || p.ne ~= round(p.ne)
    error('TIV:Input:InvalidMesh', '单元数ne必须为不小于2的整数。');
end
if p.Mtip < 0 || p.Jtip < 0 || p.g < 0
    error('TIV:Input:NegativeValue', '末端质量、末端惯量和重力加速度不得为负。');
end
if p.mu < 0 || p.mu >= 1
    error('TIV:Input:DampingRatio', '阻尼比必须满足 0 <= mu < 1。');
end
if p.nu <= -1 || p.nu >= 0.5
    error('TIV:Input:Poisson', '各向同性泊松比必须满足 -1 < nu < 0.5。');
end
if p.epsilon < 0 || p.epsilon > 1 || ...
        p.solar_absorptivity < 0 || p.solar_absorptivity > 1 || ...
        p.shadow_ratio < 0 || p.shadow_ratio > 1
    error('TIV:Input:UnitInterval', '发射率、太阳吸收率和阴影比例必须位于[0,1]。');
end
if p.heat_flux_max < 0 || p.heat_flux_rise_time < 0 || p.heat_flux_start_time < 0
    error('TIV:Input:HeatFlux', '热流峰值、上升时间和起始时间不得为负。');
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
    if strcmp(mat_key, 'User')
        matInfoLabel.Text = '(用户输入：保留当前字段值)';
        matInfoLabel.FontColor = [0.2, 0.35, 0.65];
        return;
    end
    mt = material_database(mat_key, T_eval);
    if ~mt.is_complete
        matInfoLabel.Text = sprintf('(%s)', mt.validation_status);
        matInfoLabel.FontColor = [0.80, 0.05, 0.05];
        statusText.Value = { ...
            sprintf('材料数据库未覆盖：%s', mat_key), ...
            mt.validation_status, ...
            '当前输入框未被覆盖；请提供可追溯的材料参数。'};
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
        matInfoLabel.Text = sprintf('(T相关: %s @%.0fK; %s)', mat_key, T_eval, mt.validation_status);
        matInfoLabel.FontColor = [0.8, 0.3, 0];
    else
        matInfoLabel.Text = sprintf('(%s 常数; %s)', mat_key, mt.validation_status);
        matInfoLabel.FontColor = [0.4, 0.4, 0.6];
    end
    % 更新剪切模量
    G_val = mt.E / (2*(1+mt.nu));
    shearDisplay.Text = sprintf('%.1f GPa', G_val/1e9);
end

function updateSunAngleFromVector()
try
vsun = parseVector3Strict(sunVectorEdit.Value,'太阳方向向量');
ex = [1; 0; 0];
theta = acos(dot(ex, vsun) / (norm(ex) * norm(vsun)));
theta_deg = theta * 180 / pi;
sunAngleEdit.Value = round(theta_deg, 1);
flutterAngleChanged();
updateAngleSweepInfo();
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

sigma_SB = 5.670374419e-8  % [FIX] unified with compute_boley_scan_optimized;
a_sr = base_params.solar_absorptivity;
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
sigma_SB = 5.670374419e-8  % [FIX] unified with compute_boley_scan_optimized;

a_sr = base_params.solar_absorptivity;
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
% [FIX L11] 同时设置所有相关字段为NaN，防止0值导致错误的severity计算
hr.B_eff(i) = NaN;
hr.tau_T_eff(i) = NaN;
hr.DAF_theory(i) = NaN;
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

function result = myIif(condition, true_value, false_value)
% myIif — inline-if helper: returns true_value if condition is true, else false_value
if condition, result = true_value; else, result = false_value; end
end

function s = iif_str(cond, t, f)
% iif_str — string version of inline-if
if cond, s = t; else, s = f; end
end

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
Boley = omega1 * tau_T;  % [FIX L1] B = ω₁·τ_T = 2π·τ_T/T₁ (not 2·τ_T/T₁)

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
% [FIX L5] 使用GUI阻尼参数μ，与getAnalysisParameters保持一致
params_scan.flutter_damping_ratio = params.mu;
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
thermal_moment = extra.flutter_info.thermal_moment(:)';
tip_disp_m = tip_disp / 1000;
dt = t(2) - t(1);
disp_rate = [0, diff(tip_disp_m)] / dt;
% [FIX L3] 移除错误转置：thermal_moment(1×N) .* disp_rate'(N×1) 会隐式展开为 N×N 矩阵
work_thermal = trapz(t, thermal_moment .* disp_rate);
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
omega1_use = omega1;
if params.Mtip > 0, omega1_use = omega1_tip; end
Boley = omega1_use * tau_T;  % [FIX L1] B = ω₁·τ_T = 2π·τ_T/T₁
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
                if isfield(extra, 'frequency_info')
                    displayFrequencyResultsEnhanced();
                end
            otherwise
                % [FIX L9] 未知分析类型时给出警告而非静默跳过
                statusText.Value = {sprintf('警告：未知分析类型 "%s"，仅显示通用结果', params.analysis_type)};
        end
        
        if isfield(extra, 'angle_info')
            displayAngleResults();
        end
        displayDataResults();
    
    % [FIX L9] 根据分析类型自动跳转到对应结果Tab
    switch params.analysis_type
        case '热致振动分析'
            tabGroup.SelectedTab = mainTab;
        case '热变形分析'
            tabGroup.SelectedTab = mainTab;
        case '热颤振分析'
            tabGroup.SelectedTab = flutterTab;
    end
    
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
params_fl.flutter_angle = theta_sun_deg;
% [FIX L5] 使用GUI阻尼参数μ，与其他分析一致
params_fl.flutter_damping_ratio = params.mu;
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
% displayHeatFluxResults
% 兼容不同版本 compute_heat_flux_profile 返回的字段名称，
% 并以实际绘制的热流历程计算最大值和变化率。

    %% 1. 基本检查
    if ~isfield(results, 'extra') || ...
       ~isstruct(results.extra) || ...
       ~isfield(results.extra, 'heat_flux_info')
        warning('displayHeatFluxResults:MissingInfo', ...
            '结果中不存在 heat_flux_info，跳过热流绘图。');
        return;
    end

    hfi = results.extra.heat_flux_info;

    if ~isstruct(hfi) || isempty(hfi)
        warning('displayHeatFluxResults:InvalidInfo', ...
            'heat_flux_info 不是有效的结构体，跳过热流绘图。');
        return;
    end

    %% 2. 兼容提取热流时间历程
    % 多源辐射开启时，应优先显示总热流，而不是仅太阳热流。
    if isfield(hfi, 'total_flux') && ...
            isnumeric(hfi.total_flux) && ~isempty(hfi.total_flux)

        heatFlux = double(hfi.total_flux(:));

    elseif isfield(hfi, 'history') && ...
            isnumeric(hfi.history) && ~isempty(hfi.history)

        heatFlux = double(hfi.history(:));

    elseif isfield(hfi, 'solar_only') && ...
            isnumeric(hfi.solar_only) && ~isempty(hfi.solar_only)

        heatFlux = double(hfi.solar_only(:));

    elseif isfield(hfi, 'I_sun_t') && ...
            isnumeric(hfi.I_sun_t) && ~isempty(hfi.I_sun_t)

        heatFlux = double(hfi.I_sun_t(:));

    elseif isfield(hfi, 'heat_flux') && ...
            isnumeric(hfi.heat_flux) && ~isempty(hfi.heat_flux)

        heatFlux = double(hfi.heat_flux(:));

    elseif isfield(hfi, 'profile') && ...
            isnumeric(hfi.profile) && ~isempty(hfi.profile)

        heatFlux = double(hfi.profile(:));

    else
        availableFields = strjoin(fieldnames(hfi), ', ');

        error('displayHeatFluxResults:MissingHistory', ...
            ['heat_flux_info 中未找到可用的热流历程字段。' ...
             '当前字段为：%s'], availableFields);
    end

    %% 3. 提取并校验时间向量
    timeVector = double(results.time(:));

    if numel(timeVector) ~= numel(heatFlux)
        if isfield(hfi, 'time') && ...
                isnumeric(hfi.time) && ...
                numel(hfi.time) == numel(heatFlux)

            timeVector = double(hfi.time(:));

        else
            error('displayHeatFluxResults:SizeMismatch', ...
                ['热流长度与时间长度不一致：' ...
                 'length(time)=%d，length(heatFlux)=%d。'], ...
                 numel(timeVector), numel(heatFlux));
        end
    end

    %% 4. 清除无效数据
    validMask = isfinite(timeVector) & isfinite(heatFlux);

    if nnz(validMask) < 2
        error('displayHeatFluxResults:InsufficientData', ...
            '有效热流数据点少于两个，无法绘图。');
    end

    timeVector = timeVector(validMask);
    heatFlux = heatFlux(validMask);

    %% 5. 从实际热流历程计算统计量
    maxHeatFlux = max(heatFlux);
    minHeatFlux = min(heatFlux);
    meanHeatFlux = mean(heatFlux);

    % 不再强制依赖 hfi.max_value
    hfi.max_value = maxHeatFlux;
    hfi.max_actual = maxHeatFlux;
    hfi.min_actual = minHeatFlux;
    hfi.mean_value = meanHeatFlux;
    hfi.history = heatFlux(:).';
    hfi.time = timeVector(:).';

    %% 6. 获取热流模式
    if isfield(hfi, 'mode') && ~isempty(hfi.mode)
        modeText = char(string(hfi.mode));
    elseif isfield(results, 'params') && ...
            isfield(results.params, 'heat_flux_mode')
        modeText = char(string(results.params.heat_flux_mode));
    else
        modeText = 'unknown';
    end

    hfi.mode = modeText;

    %% 7. 获取或重新计算热流变化率
    useExistingRate = false;

    if isfield(hfi, 'rate_history') && ...
            isnumeric(hfi.rate_history) && ...
            numel(hfi.rate_history) == numel(results.time)

        originalRate = double(hfi.rate_history(:));

        if numel(originalRate) == numel(validMask)
            heatFluxRate = originalRate(validMask);
            useExistingRate = all(isfinite(heatFluxRate));
        end
    end

    if ~useExistingRate
        if all(diff(timeVector) > 0)
            heatFluxRate = gradient(heatFlux, timeVector);
        else
            heatFluxRate = zeros(size(heatFlux));
            warning('displayHeatFluxResults:InvalidTime', ...
                '时间向量不是严格递增，热流变化率已设置为零。');
        end
    end

    hfi.rate_history = heatFluxRate(:).';
    hfi.max_rate = max(abs(heatFluxRate));

    % 将标准化后的结构体写回，供其他显示和导出模块使用
    results.extra.heat_flux_info = hfi;

    %% 8. 绘制热流时间历程
    cla(ax_heatflux_main);
    hold(ax_heatflux_main, 'on');

    fluxLine = plot(ax_heatflux_main, ...
        timeVector, heatFlux, ...
        'b-', ...
        'LineWidth', 1.5, ...
        'DisplayName', 'Heat flux');

    maxLine = yline(ax_heatflux_main, ...
        maxHeatFlux, ...
        'r--', ...
        sprintf('Maximum = %.1f W/m^2', maxHeatFlux), ...
        'LineWidth', 1.2, ...
        'LabelHorizontalAlignment', 'left');

    hold(ax_heatflux_main, 'off');

    title(ax_heatflux_main, ...
        sprintf('Heat Flux History — %s', modeText), ...
        'FontName', 'Times New Roman', ...
        'FontSize', 18, ...
        'FontWeight', 'bold');

    xlabel(ax_heatflux_main, ...
        'Time (s)', ...
        'FontName', 'Times New Roman', ...
        'FontSize', 16);

    ylabel(ax_heatflux_main, ...
        'Heat Flux (W/m^2)', ...
        'FontName', 'Times New Roman', ...
        'FontSize', 16);

    legend(ax_heatflux_main, ...
        [fluxLine, maxLine], ...
        {'Heat flux', sprintf('Maximum %.1f W/m^2', maxHeatFlux)}, ...
        'Location', 'best', ...
        'Box', 'off', ...
        'FontName', 'Times New Roman', ...
        'FontSize', 13);

    setJournalStyle(ax_heatflux_main);

    %% 9. 绘制热流变化率
    cla(ax_heatflux_rate);

    plot(ax_heatflux_rate, ...
        timeVector, heatFluxRate, ...
        'r-', ...
        'LineWidth', 1.3);

    title(ax_heatflux_rate, ...
        'Heat Flux Rate', ...
        'FontName', 'Times New Roman', ...
        'FontSize', 17, ...
        'FontWeight', 'bold');

    xlabel(ax_heatflux_rate, ...
        'Time (s)', ...
        'FontName', 'Times New Roman', ...
        'FontSize', 15);

    ylabel(ax_heatflux_rate, ...
        'dI/dt (W/(m^2 s))', ...
        'FontName', 'Times New Roman', ...
        'FontSize', 15);

    setJournalStyle(ax_heatflux_rate);

    %% 10. 更新文本总结
    if exist('heatFluxInfoText', 'var') && isvalid(heatFluxInfoText)
        heatFluxInfoText.Value = {
            'Heat-flux calculation summary'
            '----------------------------------------'
            sprintf('Mode: %s', modeText)
            sprintf('Maximum actual flux: %.4f W/m^2', maxHeatFlux)
            sprintf('Minimum actual flux: %.4f W/m^2', minHeatFlux)
            sprintf('Mean flux: %.4f W/m^2', meanHeatFlux)
            sprintf('Maximum |dI/dt|: %.4f W/(m^2 s)', hfi.max_rate)
            sprintf('Number of time points: %d', numel(timeVector))
        };
    end
end
function displayVibrationResults()
% displayVibrationResults
% 显示热致振动分析的末端位移、局部响应和温度历程。
%
% 注意：
% 本函数必须位于 ThermalResponseAnalysisSystem_v22_optimized
% 主函数内部，并与 displayHeatFluxResults、displayDisplacementAnalysis
% 保持同级嵌套关系。

    %% 1. 读取计算结果
    if ~isfield(results, 'time') || isempty(results.time)
        error('displayVibrationResults:MissingTime', ...
            'results.time 不存在或为空。');
    end

    if ~isfield(results, 'displacement') || isempty(results.displacement)
        error('displayVibrationResults:MissingDisplacement', ...
            'results.displacement 不存在或为空。');
    end

    t = double(results.time(:));
    u = results.displacement;
    T0 = results.T0;
    params = results.params;

    %% 2. 检查位移矩阵方向
    % 标准后端输出形式：
    % 行 = 结构自由度，列 = 时间点
    if size(u, 2) == numel(t)
        % 正常形式，不处理
    elseif size(u, 1) == numel(t)
        % 后端输出被转置时，自动恢复
        u = u.';
    else
        error('displayVibrationResults:DisplacementSizeMismatch', ...
            ['位移矩阵与时间向量不匹配：size(u)=[%d,%d]，' ...
             'length(t)=%d。'], ...
             size(u,1), size(u,2), numel(t));
    end

    nDof = size(u, 1);

    %% 3. 末端位移自由度检查
    % 原程序采用 u(n-3,:) 作为末端横向位移自由度
    if nDof < 4
        statusText.Value = {
            '警告：结构位移自由度不足'
            sprintf('当前自由度数量 nDof = %d', nDof)
            '无法使用 u(n-3,:) 提取末端横向位移'
        };

        error('displayVibrationResults:InsufficientDOF', ...
            '位移自由度数量小于4，无法提取末端位移。');
    end

    tipDof = nDof - 3;
    tipDispM = double(u(tipDof, :));
    tipDispM = tipDispM(:);
    tipDispMm = tipDispM * 1000;

    validDisp = isfinite(t) & isfinite(tipDispMm);

    if nnz(validDisp) < 2
        error('displayVibrationResults:InvalidDisplacement', ...
            '有效末端位移数据点少于两个。');
    end

    tDisp = t(validDisp);
    tipDispMmValid = tipDispMm(validDisp);

    %% 4. 绘制完整末端位移历程
    cla(ax1);
    plot(ax1, ...
        tDisp, tipDispMmValid, ...
        'b-', ...
        'LineWidth', 1.5);

    title(ax1, ...
        'Tip Displacement History', ...
        'FontName', 'Times New Roman', ...
        'FontSize', 18, ...
        'FontWeight', 'bold');

    xlabel(ax1, ...
        'Time (s)', ...
        'FontName', 'Times New Roman', ...
        'FontSize', 16);

    ylabel(ax1, ...
        'Displacement (mm)', ...
        'FontName', 'Times New Roman', ...
        'FontSize', 16);

    calculationType = myIif( ...
        params.is_coupled, ...
        'Coupled', ...
        'Uncoupled');

    gravityType = myIif( ...
        params.include_gravity, ...
        'Gravity', ...
        'No Gravity');

    legend(ax1, ...
        sprintf('%s, %s', calculationType, gravityType), ...
        'Location', 'northeast', ...
        'Box', 'off', ...
        'FontName', 'Times New Roman', ...
        'FontSize', 13);

    setJournalStyle(ax1);

    %% 5. 绘制前100秒局部响应
    cla(ax2);

    localMask = tDisp <= 100;

    if any(localMask)
        plot(ax2, ...
            tDisp(localMask), ...
            tipDispMmValid(localMask), ...
            'r-', ...
            'LineWidth', 1.5);
    else
        text(ax2, ...
            0.5, 0.5, ...
            'No data within the first 100 s', ...
            'Units', 'normalized', ...
            'HorizontalAlignment', 'center', ...
            'FontName', 'Times New Roman', ...
            'FontSize', 14);
    end

    title(ax2, ...
        'Response Detail (First 100 s)', ...
        'FontName', 'Times New Roman', ...
        'FontSize', 17, ...
        'FontWeight', 'bold');

    xlabel(ax2, ...
        'Time (s)', ...
        'FontName', 'Times New Roman', ...
        'FontSize', 15);

    ylabel(ax2, ...
        'Displacement (mm)', ...
        'FontName', 'Times New Roman', ...
        'FontSize', 15);

    setJournalStyle(ax2);

    %% 6. 绘制温度历程
    cla(ax3);

    temperaturePlotted = false;

    if ~isempty(T0) && isnumeric(T0)
        if size(T0, 1) == numel(t)
            % 行对应时间，最后一列对应末端温度
            temperatureHistory = double(T0(:, end));

            plot(ax3, ...
                t, temperatureHistory, ...
                'g-', ...
                'LineWidth', 1.5);

            temperaturePlotted = true;

        elseif size(T0, 2) == numel(t)
            % 列对应时间，最后一行对应末端温度
            temperatureHistory = double(T0(end, :)).';

            plot(ax3, ...
                t, temperatureHistory, ...
                'g-', ...
                'LineWidth', 1.5);

            temperaturePlotted = true;
        end
    end

    if ~temperaturePlotted
        text(ax3, ...
            0.5, 0.5, ...
            'Temperature history is unavailable', ...
            'Units', 'normalized', ...
            'HorizontalAlignment', 'center', ...
            'FontName', 'Times New Roman', ...
            'FontSize', 14);
    end

    title(ax3, ...
        'Temperature History', ...
        'FontName', 'Times New Roman', ...
        'FontSize', 17, ...
        'FontWeight', 'bold');

    xlabel(ax3, ...
        'Time (s)', ...
        'FontName', 'Times New Roman', ...
        'FontSize', 15);

    ylabel(ax3, ...
        'Temperature (K)', ...
        'FontName', 'Times New Roman', ...
        'FontSize', 15);

    setJournalStyle(ax3);

    %% 7. 更新数据表格
    maxDisplacementMm = max(abs(tipDispMmValid));
    rmsDisplacementMm = sqrt(mean(tipDispMmValid.^2));
    finalDisplacementMm = tipDispMmValid(end);

    if isfield(params, 'heat_flux_mode')
        heatFluxMode = char(string(params.heat_flux_mode));
    else
        heatFluxMode = 'unknown';
    end

    if isfield(results, 'compute_time') && ...
            isnumeric(results.compute_time) && ...
            isscalar(results.compute_time)
        computeTime = results.compute_time;
    else
        computeTime = NaN;
    end

    resultTable.Data = {
        '最大绝对位移', sprintf('%.6f', maxDisplacementMm), 'mm'
        '末端最终位移', sprintf('%.6f', finalDisplacementMm), 'mm'
        '位移RMS', sprintf('%.6f', rmsDisplacementMm), 'mm'
        '末端位移自由度', sprintf('%d', tipDof), '-'
        '热流模式', heatFluxMode, '-'
        '计算时间', sprintf('%.3f', computeTime), 's'
    };

    %% 8. 更新状态
    statusText.Value = {
        '热致振动结果显示完成'
        sprintf('末端位移DOF：%d', tipDof)
        sprintf('最大绝对位移：%.6f mm', maxDisplacementMm)
        sprintf('位移RMS：%.6f mm', rmsDisplacementMm)
    };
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
n=size(u,1);
% [FIX L7] 索引守卫
if n < 4, statusText.Value = {'警告：位移自由度不足'}; return; end
tip_disp=u(n-3,:);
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
extra=results.extra; n=size(u,1);
% [FIX L7] 索引守卫
if n < 4, statusText.Value = {'警告：位移自由度不足'}; return; end
tip_disp=u(n-3,:);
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
            peak_scale = max(abs(sc2), [], 'omitnan');
            if isfinite(peak_scale) && peak_scale > 100*eps(max(1,peak_scale))
                min_dist = max(1,round(0.5 / dt));
                pos_max = max(sc2,[],'omitnan');
                neg_max = max(-sc2,[],'omitnan');
                pks=[]; locs=[]; trgs=[]; tlocs=[];
                if pos_max > 0
                    [pks, locs] = findpeaks(sc2, ...
                        'MinPeakDistance', min_dist);
                    keep=pks>min(0.3*peak_scale,pos_max*(1-100*eps));
                    pks=pks(keep); locs=locs(keep);
                end
                if neg_max > 0
                    [trgs, tlocs] = findpeaks(-sc2, ...
                        'MinPeakDistance', min_dist);
                    keep=trgs>min(0.3*peak_scale,neg_max*(1-100*eps));
                    trgs=trgs(keep); tlocs=tlocs(keep);
                end
                if ~isempty(pks)
                    plot(ax_peak_detect, st(locs), sd(locs), 'rv', ...
                        'MarkerSize', 8, 'MarkerFaceColor', 'r');
                end
                if ~isempty(trgs)
                    plot(ax_peak_detect, st(tlocs), sd(tlocs), 'g^', ...
                        'MarkerSize', 8, 'MarkerFaceColor', 'g');
                end
                legend(ax_peak_detect, {'Signal', 'Peaks', 'Troughs'}, 'Location', 'best');
            end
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
n=size(u,1);
% [FIX L7] 索引守卫
if n < 4, statusText.Value = {'警告：位移自由度不足'}; return; end
tip_disp=u(n-3,:);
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
                    % [FIX L2] 正弦共振极限值: sqrt(1+π²/4)/2 ≈ 0.9348, 非 pi/4 ≈ 0.7854
                    f_alpha = sqrt(1 + pi^2/4) / 2; 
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
                % [FIX L10] 移除重复的DAF_theory赋值（原第3791行死代码）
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

%% ===== Boley时间尺度筛选与验证回调 (v22 optimized) =====
function boleyAnalysisCallback(~, ~)
try
    statusText.Value = {'[Boley筛选] 正在执行参数审计、模态计算与筛选分析...'};
    drawnow;

    params = getAnalysisParameters();

    opts = struct();
    opts.tau_r_min = boleyTauMinEdit.Value;
    opts.tau_r_max = boleyTauMaxEdit.Value;
    opts.n_dense = round(boleyPointCountEdit.Value);
    opts.include_linearized_radiation = boleyUseRadiationCheck.Value;
    opts.T_rad_ref = boleyRadTempEdit.Value;

    if isfield(params, 'use_exp_tau') && params.use_exp_tau
        opts.use_exp_tau = true;
        opts.tau_exp = local_get_param_safe(params, 'tau_exp', 23.5);
    end

    % 使用本文件内唯一的审计版实现，避免外部旧版函数与字段语义冲突。
    result = compute_boley_scan_optimized(params, opts);

    % 构建UI句柄结构体
    uiBoley = struct();
    uiBoley.axB   = ax_boley_bar;
    uiBoley.axDAF = ax_boley_daf;
    uiBoley.axTau = ax_boley_tau;
    uiBoley.axErr = ax_boley_err;
    uiBoley.table = boleyResultTable;
    uiBoley.summary = boleySummaryText;
    uiBoley.statusLabel = boleyStatusLabel;

    render_boley_gui_optimized(result, uiBoley);

    % SCI导出
    export_msg = '未导出';
    if boleyExportCheck.Value
        out_dir = fullfile(fileparts(mfilename('fullpath')), ...
            'results', 'boley_analysis');
        if ~exist(out_dir, 'dir'), mkdir(out_dir); end
        try
            % 导出CSV数据
            csv_path = fullfile(out_dir, ...
                sprintf('boley_scan_%s.csv', datestr(now,'yyyymmdd_HHMMSS')));
            writetable(result.table, csv_path);
            % 导出图形
            f_export = figure('Visible', 'off', 'Position', [100,100,1200,900]);
            tl = tiledlayout(2,2,'TileSpacing','compact','Padding','compact');
            export_axes = {uiBoley.axB, uiBoley.axDAF, uiBoley.axTau, uiBoley.axErr};
            for k = 1:4
                ax_dst = nexttile(tl);
                copyobj(allchild(export_axes{k}), ax_dst);
            end
            exportgraphics(f_export, fullfile(out_dir, ...
                sprintf('boley_screening_%s.pdf', datestr(now,'yyyymmdd_HHMMSS'))), ...
                'ContentType','vector');
            close(f_export);
            export_msg = sprintf('已导出至 %s', out_dir);
        catch ME_export
            export_msg = sprintf('导出失败: %s', ME_export.message);
        end
    end

    % 状态更新
    if result.current.available
        current_msg = sprintf('当前 tau_r=%.2fs | B_RSS=%.2f | DAF_RSS=%.4f | %s', ...
            result.current.tau_r, result.current.B_RSS, ...
            result.current.DAF_RSS, result.current.region);
    else
        current_msg = '当前GUI未提供有效的 heat_flux_rise_time。';
    end

    modal_info = '';
    if isfield(result.modal, 'warning') && ~isempty(result.modal.warning)
        modal_info = [' ⚠ ' result.modal.warning];
    end

    statusText.Value = { ...
        sprintf('[Boley筛选] f1=%.6f Hz | tau_cond=%.3f s | B_classical=%.3f%s', ...
            result.f1, result.tau_cond, result.B_classical, modal_info); ...
        current_msg; ...
        export_msg; ...
        sprintf('数据等级: %s — tau_RSS为程序定义的工程筛选时间尺度', result.data_level)};

    tabGroup.SelectedTab = boleyTab;

catch ME
    statusText.Value = { ...
        '[Boley筛选] 分析失败'; ...
        ['错误类型: ' ME.identifier]; ...
        ['位置: ' ME.stack(1).name ' (行 ' num2str(ME.stack(1).line) ')']; ...
        ME.message; ...
        '建议: 检查输入参数、solve_structural_modes、及扫描范围。'};
    uialert(fig, ME.message, 'Boley筛选错误', 'Icon', 'error');
    fprintf(2, 'Boley筛选错误:\n%s\n', ME.getReport('extended'));
end
end

function v = local_get_param_safe(s, name, default_val)
if isfield(s, name) && ~isempty(s.(name))
    v = s.(name);
else
    v = default_val;
end
end

%% ===== 材料属性审计与结构模态筛查回调（理论逻辑修复版） =====
function materialAnalysisCallback(~, ~)
% 在统一参考温度下执行材料属性审计，并在相同结构几何、末端质量和
% 末端转动惯量条件下调用统一模态求解器进行f1/Boley筛查。
% 本模块不运行材料间瞬态热-结构FEM，也不输出“最佳材料”排名。

try
    params = getAnalysisParameters();

    if matUseGuiTCheck.Value
        T_ref = params.T0;
        matTRefEdit.Value = T_ref;
    else
        T_ref = matTRefEdit.Value;
    end

    options = struct();
    options.T_ref = T_ref;
    options.include_current_gui = matIncludeCurrentCheck.Value;
    options.allow_extrapolated_modal = matAllowExtrapModalCheck.Value;
    options.show_extrapolated_values = matShowExtrapValuesCheck.Value;
    options.sci_include_current_gui = matSciIncludeCurrentCheck.Value;

    result = compute_material_analysis_optimized(params, options);

    render_material_gui_optimized(result, ...
        ax_mat_k, ax_mat_alpha, ax_mat_ratio, ax_mat_freq, ...
        matResultTable, matDetailText);

    export_msg = '未启用自动导出。';
    if matExportCheck.Value
        out_dir = fullfile(fileparts(mfilename('fullpath')), ...
            'results', 'material_optimized');
        exported = plot_material_sci_optimized(result, out_dir);
        export_msg = sprintf('SCI结果已导出: %s', exported.pdf);
    end

    n_total = numel(result.names);
    n_modal = sum(result.modal_valid);
    n_extrap = sum(result.extrapolated_at_Tref);
    n_clt = sum(strcmp(result.screening_status, 'REQUIRES_CLT'));
    n_missing = sum(strcmp(result.screening_status, 'MISSING_DATA'));

    matAuditInfoLabel.Text = sprintf('%d valid | %d modal | %d total | %.1f K', ...
        result.n_validated_property_cards, n_modal, n_total, result.T_ref);
    if result.transient.has_FEM
        matLevelInfoLabel.Text = sprintf(['TRANSIENT 1D TIV COMPLETED (%d/%d); ' ...
            'source-valid=%d'], sum(result.transient.valid), ...
            numel(result.transient.valid), ...
            sum(result.transient.publication_valid & result.transient.valid));
        matLevelInfoLabel.FontColor = [0.05, 0.40, 0.16];
    else
        matLevelInfoLabel.Text = 'VALIDATED COMPARISON UNAVAILABLE (<2 valid cards); no ranking';
        matLevelInfoLabel.FontColor = [0.72, 0.08, 0.08];
    end
    statusText.Value = { ...
        sprintf('[Material theory-fixed] Tref=%.1f K | validated=%d/%d | modal=%d/%d', ...
            result.T_ref, result.n_validated_property_cards, n_total, n_modal, n_total); ...
        sprintf('外推=%d | 需CLT=%d | 缺失=%d | tau_r,current=%.3f s', ...
            n_extrap, n_clt, n_missing, result.tau_r_current); ...
        sprintf('跨材料排序许可=%s | 频率控制判定=%s', ...
            mat_compute_local_pass_text(result.comparison_available), ...
            result.frequency_control_regime); ...
        export_msg; ...
        sprintf('数据等级：%s；峰值应力尚无恢复链路，保持NaN。',result.analysis_level)};

    tabGroup.SelectedTab = materialTab;

catch ME
    statusText.Value = { ...
        '[Material logic-fixed] 分析失败'; ...
        ME.message; ...
        '请检查compute_material_analysis_v24、solve_structural_modes及材料卡字段。'};
    uialert(fig, ME.message, '材料属性分析错误', 'Icon', 'error');
    fprintf(2, '材料属性分析错误详情:\n%s\n', ME.getReport('extended'));
end
end
%% ===== 轨道对比分析回调 (v23) =====

function orbitComparisonCallback(~, ~)
% v25.5: SCI visualization — large fonts, staggered labels, no B=1, tolerance lines
orbRunBtn.Enable = 'off';
cleanupObj = onCleanup(@() set(orbRunBtn, 'Enable', 'on'));
try
    params = getAnalysisParameters();
    result = compute_orbit_comparison_v24(params);
    n_orb = length(result.orbits.names);
    omega1 = result.omega1; tau_th = result.tau_th;

    render_orbit_transient_gui(result,ax_orb_boley,ax_orb_daf, ...
        ax_orb_eclipse,ax_orb_dimless,orbResultTable,orbDetailText);
    statusText.Value = {sprintf(['[Orbit] geometry=%d/%d | heat/transition=', ...
        '%d/%d | full-orbit heat histories available; structural solve is transition-only'], ...
        n_orb,n_orb,sum(result.orbits.transient_valid),n_orb)};
    tabGroup.SelectedTab = orbitCompTab;
    return;

    % [FIX v22.1] 死代码保留供参考；当前主路径为 render_orbit_transient_gui。
    % 如需恢复以下分析性筛查图，请删除上面 return 并调整调用顺序。

    cla(ax_orb_boley); applyResultAxesStyle(ax_orb_boley, 'main');
    ax_orb_boley.XScale = 'log'; ax_orb_boley.YScale = 'log';
    hold(ax_orb_boley, 'on');
    hCurve = loglog(ax_orb_boley, result.tau_r_dense, result.B_eff_dense, ...
        '-', 'Color', [0.0 0.35 0.65], 'LineWidth', 1.5, 'DisplayName', 'RSS screening curve');
    % No B=1 line — current structure B_RSS >= 8.85
    yline(ax_orb_boley, 10, '--', 'LineWidth', 0.9, 'HandleVisibility', 'off');
    text(ax_orb_boley, max(result.tau_r_dense)*0.6, 10.5, 'B = 10', ...
        'FontName','Times New Roman','FontSize',8,'Color',[0.4 0.4 0.4]);
    yline(ax_orb_boley, result.B_classical, '-.', 'LineWidth', 0.9, 'HandleVisibility', 'off');
    text(ax_orb_boley, max(result.tau_r_dense)*0.6, result.B_classical*1.05, ...
        sprintf('B_{classical}=%.2f',result.B_classical), ...
        'FontName','Times New Roman','FontSize',8,'Color',[0.4 0.4 0.4]);
    if ~isnan(result.tau_r_crit)
        xline(ax_orb_boley, result.tau_r_crit, '--', 'LineWidth', 0.9, 'HandleVisibility', 'off');
    end
    hLit = []; hRep = [];
    for i = 1:n_orb
        nm = result.orbits.names{i}; xp = result.orbits.pen_s(i); yp = result.orbits.B_RSS(i);
        is_lit = contains(result.orbits.data_status{i}, 'LITERATURE_REPLAY');
        if is_lit
            hLit = semilogx(ax_orb_boley, xp, yp, 'o', 'MarkerSize', 8, ...
                'MarkerFaceColor', [0.9 0.3 0.3], 'LineWidth', 1.2);
        else
            hRep = semilogx(ax_orb_boley, xp, yp, 's', 'MarkerSize', 8, ...
                'MarkerFaceColor', 'w', 'LineWidth', 1.2);
        end
        [dx, dy, ha, va] = orb_label_off(nm);
        text(ax_orb_boley, xp*dx, yp*dy, [' ' nm], ...
            'FontName','Times New Roman','FontSize',10,'HorizontalAlignment',ha,'VerticalAlignment',va);
    end
    xlim(ax_orb_boley, [0.8*min(result.orbits.pen_s), 2.5*max(result.orbits.pen_s)]);
    ylim(ax_orb_boley, [5, 1.5*max(result.orbits.B_RSS)]);
    hLeg = [hCurve];
    legStr = {'RSS screening curve'};
    if ~isempty(hLit), hLeg(end+1)=hLit; legStr{end+1}='Literature replay'; end
    if ~isempty(hRep), hLeg(end+1)=hRep; legStr{end+1}='Representative preset'; end
    legend(ax_orb_boley, hLeg, legStr, 'Location','northwest','Box','off','FontSize',11);
    xlabel(ax_orb_boley, 'Penumbra transition time, \tau_r (s)');
    ylabel(ax_orb_boley, 'RSS Boley number, B_{RSS}');
    title(ax_orb_boley, '(a) RSS Boley Number vs Penumbra Duration');
    hold(ax_orb_boley, 'off');

    % ── (b) DAF_RSS ──
    cla(ax_orb_daf); applyResultAxesStyle(ax_orb_daf, 'secondary');
    ax_orb_daf.XScale = 'log';
    hold(ax_orb_daf, 'on');
    semilogx(ax_orb_daf, result.tau_r_dense, result.DAF_eff_dense, ...
        '-', 'Color', [0.0 0.35 0.65], 'LineWidth', 1.5, 'DisplayName', 'RSS screening curve');
    yline(ax_orb_daf, result.DAF_classical, '--', 'LineWidth', 0.9, 'HandleVisibility', 'off');
    % DAF tolerance lines with labels
    for daf_v = [1.10, 1.05, 1.02]
        yline(ax_orb_daf, daf_v, ':', 'LineWidth', 0.6, 'HandleVisibility', 'off');
        text(ax_orb_daf, 1.5, daf_v, sprintf('%.0f%% excess',(daf_v-1)*100), ...
            'FontName','Times New Roman','FontSize',7,'Color',[0.5 0.5 0.5],'VerticalAlignment','bottom');
    end
    % Orbit markers with names (DAF uses ABSOLUTE y-offset, not multiplicative)
    for i = 1:n_orb
        nm = result.orbits.names{i}; xp = result.orbits.pen_s(i); yp = result.orbits.DAF_RSS(i);
        is_lit = contains(result.orbits.data_status{i}, 'LITERATURE_REPLAY');
        sty = 'o'; fc = [0.9 0.3 0.3];
        if ~is_lit, sty = 's'; fc = 'w'; end
        semilogx(ax_orb_daf, xp, yp, sty, 'MarkerSize', 8, 'MarkerFaceColor', fc, 'LineWidth', 1.2);
        % Absolute DAF offsets (DAF≈1, multiplicative fails)
        [~, ~, ha_daf, va_daf, dy_daf] = orb_label_daf(nm);
        text(ax_orb_daf, xp*1.12, yp + dy_daf, [' ' nm], ...
            'FontName','Times New Roman','FontSize',8,'HorizontalAlignment',ha_daf,'VerticalAlignment',va_daf);
    end
    % Note: top-right
    text(ax_orb_daf, 0.97, 0.95, {'Analytical screening only','Transient FEM: NOT RUN'}, ...
        'Units','normalized','FontName','Times New Roman','FontSize',8,...
        'Color',[0.3 0.3 0.3],'HorizontalAlignment','right','VerticalAlignment','top');
    ylim(ax_orb_daf, [0.998, max(result.DAF_eff_dense)+0.012]);
    xlabel(ax_orb_daf, 'Penumbra transition time, \tau_r (s)');
    ylabel(ax_orb_daf, 'Dynamic amplification factor, DAF_{RSS}');
    title(ax_orb_daf, '(b) Dynamic Amplification Screening');
    hold(ax_orb_daf, 'off');

    % ── (c) Penumbra: lollipop (no continuous line) ──
    cla(ax_orb_eclipse); applyResultAxesStyle(ax_orb_eclipse, 'secondary');
    ax_orb_eclipse.YScale = 'log';
    hold(ax_orb_eclipse, 'on');
    pen_vals = result.orbits.pen_s;
    y0 = 6.5;
    for i = 1:n_orb
        is_lit = contains(result.orbits.data_status{i}, 'LITERATURE_REPLAY');
        fc = 'w'; if is_lit, fc = [0.9 0.3 0.3]; end
        plot(ax_orb_eclipse, [i i], [y0 pen_vals(i)], '-', 'Color', [0.65 0.65 0.65], 'LineWidth', 0.8, 'HandleVisibility', 'off');
        plot(ax_orb_eclipse, i, pen_vals(i), 'o', 'MarkerSize', 8, 'MarkerFaceColor', fc, ...
            'Color', [0.0 0.35 0.65], 'LineWidth', 1.2, 'HandleVisibility', 'off');
        yLab = pen_vals(i)*1.35;
        if pen_vals(i) > 1000, yLab = pen_vals(i)*0.6; end
        text(ax_orb_eclipse, i, yLab, sprintf('%.0f s', pen_vals(i)), ...
            'FontName','Times New Roman','FontSize',8,'HorizontalAlignment','center');
    end
    set(ax_orb_eclipse, 'XTick', 1:n_orb, 'XTickLabel', result.orbits.names);
    ylim(ax_orb_eclipse, [y0, max(pen_vals)*2.5]);
    ylabel(ax_orb_eclipse, 'Penumbra duration, \tau_r (s)');
    title(ax_orb_eclipse, '(c) Representative Penumbra Duration');
    hold(ax_orb_eclipse, 'off');

    % ── Dimensionless map ──
    cla(ax_orb_dimless); applyResultAxesStyle(ax_orb_dimless, 'main');
    ax_orb_dimless.XScale = 'log'; ax_orb_dimless.YScale = 'log';
    hold(ax_orb_dimless, 'on');
    B0_current = result.omega1 * result.tau_th;
    alpha_grid = logspace(-3, 3, 200);
    B0_grid = logspace(-1, 3, 200);
    [AA, BB] = meshgrid(alpha_grid, B0_grid);
    B_RSS_grid = BB .* sqrt(1 + AA.^2);
    dyn_grid = 100 ./ sqrt(1 + B_RSS_grid.^2);
    contour_levels = [10, 5, 2, 1];
    contour_styles = {'-', '--', '-.', ':'};
    contour_colors = {[0.2 0.2 0.2], [0.0 0.3 0.6], [0.4 0.4 0.4], [0.2 0.2 0.2]};
    for k = 1:numel(contour_levels)
        [C, ~] = contour(ax_orb_dimless, AA, BB, dyn_grid, [contour_levels(k) contour_levels(k)], ...
            contour_styles{k}, 'LineWidth', 1.3, 'Color', contour_colors{k});
        text(ax_orb_dimless, 0.002, max(B0_grid)*0.85^(k-1), sprintf('%d%% excess', contour_levels(k)), ...
            'FontName','Times New Roman','FontSize',8,'Color',contour_colors{k});
    end
    yline(ax_orb_dimless, B0_current, '--', 'LineWidth', 1.0, 'HandleVisibility', 'off');
    text(ax_orb_dimless, 0.002, B0_current*1.1, sprintf('Current B_0=%.2f', B0_current), ...
        'FontName','Times New Roman','FontSize',9);
    for i = 1:n_orb
        nm = result.orbits.names{i}; xp = result.orbits.pen_s(i)/result.tau_th; yp = B0_current;
        is_lit = contains(result.orbits.data_status{i}, 'LITERATURE_REPLAY');
        sty = 'o'; fc = [0.9 0.3 0.3]; if ~is_lit, sty = 's'; fc = 'w'; end
        plot(ax_orb_dimless, xp, yp, sty, 'MarkerSize', 10, 'MarkerFaceColor', fc, 'LineWidth', 1.5);
        [dx, dy, ha, va] = orb_label_off(nm);
        text(ax_orb_dimless, xp*dx, yp*dy, [' ' nm], 'FontName','Times New Roman','FontSize',10,'HorizontalAlignment',ha,'VerticalAlignment',va);
    end
    xlabel(ax_orb_dimless, '\alpha = \tau_r / \tau_{th}');
    ylabel(ax_orb_dimless, 'B_0 = \omega_1 \tau_{th}');
    title(ax_orb_dimless, 'Dimensionless Orbit-Structure Screening Map');
    text(ax_orb_dimless, 0.97, 0.03, 'Proposed RSS analytical screening map | Transient FEM validation pending', ...
        'Units','normalized','FontName','Times New Roman','FontSize',8,'Color',[0.4 0.4 0.4],...
        'HorizontalAlignment','right');
    hold(ax_orb_dimless, 'off');

    % ── Table (11 cols, no Note) ──
    T_safe = cell(n_orb, 11);
    for i = 1:n_orb
        T_safe{i,1}  = result.orbits.names{i};
        T_safe{i,2}  = iif_orb(contains(result.orbits.data_status{i},'LITERATURE_REPLAY'),'TIME-LIT','PRESET');
        T_safe{i,3}  = result.orbits.alt_km(i);
        T_safe{i,4}  = round(result.orbits.period_s(i)/60, 1);
        T_safe{i,5}  = result.orbits.umbra_s(i);
        T_safe{i,6}  = result.orbits.pen_s(i);
        T_safe{i,7}  = round(result.orbits.B_RSS(i), 2);
        T_safe{i,8}  = round(result.orbits.DAF_RSS(i), 4);
        T_safe{i,9}  = round(100*(result.orbits.DAF_RSS(i)-1), 2);
        T_safe{i,10} = result.orbits.regions{i};
        T_safe{i,11} = 'NOT_RUN';
    end
    orbResultTable.Data = T_safe;
    orbDetailText.Value = result.summary_cn;
    statusText.Value = {sprintf(['[Orbit screening] %d orbits | ', ...
        'B_{classical}=%.3f | B_{RSS}=%.2f--%.2f | ', ...
        'analytical screening only; transient FEM NOT RUN'], ...
        n_orb,result.B_classical,min(result.orbits.B_RSS), ...
        max(result.orbits.B_RSS))};
    tabGroup.SelectedTab = orbitCompTab;

catch ME
    uialert(fig, ME.message, '轨道对比分析错误', 'Icon', 'error');
    fprintf(2, '%s\n', ME.getReport('extended'));
end
end
function render_orbit_transient_gui(result,axFlux,axTemp,axDyn,axCompare,resultTable,detailText)
colors=lines(numel(result.orbits.codes));
styles={'-','--','-.',':','-'};

cla(axFlux); applyResultAxesStyle(axFlux,'main'); hold(axFlux,'on');
for i=1:numel(result.orbits.codes)
    if result.orbits.flux_available(i)
        phase=result.orbit_time{i}/result.orbits.period_s(i);
        plot(axFlux,phase,result.absorbed_flux{i},styles{i}, ...
            'Color',colors(i,:),'LineWidth',1.8,'DisplayName',result.orbits.codes{i});
    end
end
xlabel(axFlux,'Orbital phase, t/P'); ylabel(axFlux,'Applied/absorbed heat flux (W/m^2)');
title(axFlux,'(a) One-orbit external heat-flux histories');
legend(axFlux,'Location','best','Box','off'); hold(axFlux,'off');

cla(axTemp); applyResultAxesStyle(axTemp,'secondary'); hold(axTemp,'on');
for i=1:numel(result.orbits.codes)
    if result.orbits.transient_valid(i)
        x=result.transition.time_s{i}/max(result.orbits.pen_s(i),eps);
        Tmax=max(result.transition.temperature_K{i},[],2);
        plot(axTemp,x,Tmax,styles{i},'Color',colors(i,:), ...
            'LineWidth',1.8,'DisplayName',result.orbits.codes{i});
    end
end
xlabel(axTemp,'Normalized transition time, t/\tau_r');
ylabel(axTemp,'Maximum axial temperature (K)');
title(axTemp,'(b) Eclipse-exit temperature response');
legend(axTemp,'Location','best','Box','off'); hold(axTemp,'off');

cla(axDyn); applyResultAxesStyle(axDyn,'secondary'); hold(axDyn,'on');
for i=1:numel(result.orbits.codes)
    if result.orbits.transient_valid(i)
        x=result.transition.time_s{i}/max(result.orbits.pen_s(i),eps);
        plot(axDyn,x,1e3*result.transition.dynamic_m{i},styles{i}, ...
            'Color',colors(i,:),'LineWidth',1.5,'DisplayName',result.orbits.codes{i});
    end
end
xlabel(axDyn,'Normalized transition time, t/\tau_r');
ylabel(axDyn,'Dynamic displacement (mm)');
title(axDyn,'(c) Dynamic component from consistent quasi-static subtraction');
legend(axDyn,'Location','best','Box','off'); hold(axDyn,'off');

cla(axCompare); applyResultAxesStyle(axCompare,'main'); hold(axCompare,'on');
valid=result.orbits.transient_valid;
x=result.orbits.DAF_RSS(valid); y=result.orbits.DAF_fem(valid);
if ~isempty(x)
    lo=min([x(:);y(:)]); hi=max([x(:);y(:)]);
    pad=max(0.005,0.1*(hi-lo+eps));
    plot(axCompare,[lo-pad,hi+pad],[lo-pad,hi+pad],'k--', ...
        'LineWidth',1.2,'DisplayName','Identity');
    for i=find(valid)
        plot(axCompare,result.orbits.DAF_RSS(i),result.orbits.DAF_fem(i),'o', ...
            'MarkerSize',8,'MarkerFaceColor',colors(i,:), ...
            'Color',colors(i,:),'DisplayName',result.orbits.codes{i});
    end
    xlim(axCompare,[lo-pad,hi+pad]); ylim(axCompare,[lo-pad,hi+pad]);
end
xlabel(axCompare,'DAF_{RSS} screening'); ylabel(axCompare,'DAF from 1D transition solve');
title(axCompare,'(d) Screening-to-transient comparison');
legend(axCompare,'Location','best','Box','off'); axis(axCompare,'square'); hold(axCompare,'off');

n=numel(result.orbits.codes);
T=cell(n,11);
for i=1:n
    T(i,:)={result.orbits.codes{i}, ...
        result.orbits.data_status{i},result.orbits.alt_km(i), ...
        result.orbits.period_s(i),result.orbits.umbra_s(i), ...
        result.orbits.pen_s(i),result.orbits.B_RSS(i), ...
        result.orbits.DAF_RSS(i),result.orbits.DAF_fem(i), ...
        result.orbits.DAF_error_pct(i),result.orbits.transient_valid(i)};
end
resultTable.ColumnName={'Orbit','DataLevel','Altitude_km','Period_s', ...
    'Umbra_s','Penumbra_s','B_RSS','DAF_RSS','DAF_1D','Error_pct','Valid'};
resultTable.Data=local_uitable_safe_data(T);
detailText.Value=cellstr(string(result.summary_cn));
end
function s = iif_orb(cond, t, f)
if cond, s = t; else, s = f; end
end
function [dx, dy, ha, va] = orb_label_off(name)
switch name
    case 'LEO',  dx = 1/1.15; dy = 1/1.12; ha = 'right'; va = 'top';
    case 'SSO',  dx = 1.12;   dy = 1.08;  ha = 'left';  va = 'bottom';
    case 'DRO',  dx = 1.10;   dy = 1/1.10; ha = 'left';  va = 'top';
    otherwise,   dx = 1.15;   dy = 1.05;  ha = 'left';  va = 'bottom';
end
end
function [dx, dy, ha, va, dy_abs] = orb_label_daf(name)
% Absolute y-offset for DAF plot (DAF≈1, multiplicative fails)
switch name
    case 'LEO',  dx=1.12; dy_abs=+0.003; ha='left';  va='bottom';
    case 'SSO',  dx=1.12; dy_abs=-0.004; ha='left';  va='top';
    case 'MEO',  dx=1.15; dy_abs=+0.003; ha='left';  va='bottom';
    case 'GEO',  dx=1.15; dy_abs=+0.003; ha='left';  va='bottom';
    case 'DRO',  dx=1.15; dy_abs=+0.003; ha='left';  va='bottom';
    otherwise,   dx=1.15; dy_abs=+0.003; ha='left';  va='bottom';
end
dy = 1.0;  % unused for DAF (use dy_abs)
end

%% ===== 重力修正分析回调 (v23) =====

function gravityCorrectionCallback(~, ~)
% [v24] Cf_go + Cf_og. Horizontal UNVERIFIED. Suspended NOT_MODELED.
params = getAnalysisParameters();
modal = solve_structural_modes(params);
result = compute_gravity_correction_v24(params, modal);
nC = length(result.configs); valid_idx = find(result.valid);

% ==== (a) Ground vs Orbit Frequency ====
cla(ax_grav_freq);  % [FIX] 移除 'reset' 避免重置 uifigure 中 Position 属性 hold(ax_grav_freq, 'on');
for i = 1:nC
    if result.valid(i) && strcmp(result.case_type{i},'current_model')
        bar(ax_grav_freq, i, [result.f_ground(i) result.f_orbit(i)]*1000, 'grouped');
    elseif strcmp(result.case_type{i},'literature_reference')
        bar(ax_grav_freq, i, [result.f_ground(i) result.f_orbit(i)]*1000, 'FaceColor',[0.9 0.7 0.1]);
    end
end
set(ax_grav_freq, 'XTick',1:nC,'XTickLabel',result.configs); xtickangle(ax_grav_freq,25);
ylabel(ax_grav_freq,'Frequency (mHz)');
title(ax_grav_freq,'(a) Ground vs Orbit Frequency'); grid(ax_grav_freq,'on'); hold(ax_grav_freq,'off');

% ==== (b) Cf_go = f_orbit/f_ground ====
cla(ax_grav_comp); hold(ax_grav_comp, 'on');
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
cla(ax_grav_boley); hold(ax_grav_boley, 'on');
for i = valid_idx
    if strcmp(result.case_type{i},'current_model') && ~isnan(result.B_ground(i))
        bar(ax_grav_boley,i,[result.B_ground(i) result.B_orbit(i)],'grouped');
    end
end
set(ax_grav_boley,'XTick',1:nC,'XTickLabel',result.configs); xtickangle(ax_grav_boley,25);
ylabel(ax_grav_boley,'B_{RSS}'); legend(ax_grav_boley,{'B_{ground}','B_{orbit}'},'Location','best','Box','off');
title(ax_grav_boley,'(c) Boley: Ground vs Orbit'); grid(ax_grav_boley,'on'); hold(ax_grav_boley,'off');

% Table — use new column labels from compute_gravity_correction_v24
if isfield(result, 'table_labels')
    gravResultTable.ColumnName = result.table_labels;
end
gravResultTable.Data = result.table;
gravDetailText.Value = result.summary_cn;

tabGroup.SelectedTab = gravityCorrTab;
statusText.Value = { ...
    sprintf('[Gravity v24] f_orbit=%.6f Hz | P_cr=%.2f N | P_eff/Pcr=%.2f | %s', ...
        result.f_orbit_Hz, result.P_cr_euler, ...
        result.P_eff_legacy/max(result.P_cr_euler,1e-15), result.status); ...
    sprintf('受拉 Cf_go=%.4f | 受压: %s | 水平: %s | 悬吊: %s', ...
        result.Cf_go(2), result.stability_status{3}, ...
        result.stability_status{4}, result.stability_status{5})};
end
%% ===== 分离度量对比回调 (v23) =====

function separationMetricsCallback(~, ~)
% [v24] transient->post bug fixed. NaN init. Empty catch removed.
try
params = getAnalysisParameters();
result = compute_separation_comparison_v23(params);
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
            fprintf('[Sep v24] Case %s ERROR: %s\n', labels{i}, ME.message);
        end
    end
end

% ==== (a) eta ====
cla(ax_sep_eta, 'reset'); hold(ax_sep_eta,'on');
b1=bar(ax_sep_eta,1:nM,[eta_t;eta_s]','grouped');
yline(ax_sep_eta,0.1,'g--','eta=0.1'); yline(ax_sep_eta,0.5,'r--','eta=0.5');
set(ax_sep_eta,'XTick',1:nM,'XTickLabel',labels);
legend(ax_sep_eta,{'\eta_{post}','\eta_{late}'},'Location','best','Box','off');
ylabel(ax_sep_eta,'\eta = RMS_{dyn}/RMS_{qs}');
title(ax_sep_eta,'(a) RMS Separation Ratio \eta'); grid(ax_sep_eta,'on'); hold(ax_sep_eta,'off');

% ==== (b) Absolute Dynamic RMS ====
cla(ax_sep_daf, 'reset'); hold(ax_sep_daf,'on');
for i=1:nM
    if valid_m(i)
        bar(ax_sep_daf,i,RMS_t(i),'FaceColor',colors(i,:));
        text(ax_sep_daf,i,RMS_t(i)+0.5,sprintf('%.4f',RMS_t(i)),'HorizontalAlignment','center','FontSize',7);
    else; text(ax_sep_daf,i,0.01,'FAIL','Color','r','FontSize',9,'HorizontalAlignment','center'); end
end
set(ax_sep_daf,'XTick',1:nM,'XTickLabel',labels);
ylabel(ax_sep_daf,'Dynamic RMS (mm)'); title(ax_sep_daf,'(b) Absolute Dynamic RMS (mm)');
grid(ax_sep_daf,'on'); hold(ax_sep_daf,'off');

% ==== (c) Strict MS Decomposition ====
cla(ax_sep_energy, 'reset'); hold(ax_sep_energy,'on');
bar(ax_sep_energy,1:nM,[C_qs;C_dyn;C_cr]','stacked');
set(ax_sep_energy,'XTick',1:nM,'XTickLabel',labels);
ylabel(ax_sep_energy,'Strict MS Share (%)');
legend(ax_sep_energy,{'C_{qs}','C_{dyn}','C_{cross}'},'Location','best','Box','off','FontSize',7);
title(ax_sep_energy,'(c) Strict Mean-Square Decomposition'); grid(ax_sep_energy,'on'); hold(ax_sep_energy,'off');

% ==== Table + Summary ====
if isfield(result,'table_labels')
    sepResultTable.ColumnName=result.table_labels;
end
sepResultTable.Data = result.table;
sepDetailText.Value = result.summary_cn;

tabGroup.SelectedTab = sepMetricsTab;
if any(valid_m)
    statusText.Value = {sprintf(['[Sep optimized] eta:%.4f-%.4f | ', ...
        'Step screen/FEM peak ratio: %.4f / %.4f'], ...
        min(eta_t(valid_m)),max(eta_t(valid_m)),DAF_th(1),DAF_ext(1))};
else
    statusText.Value={'[Sep optimized] 没有有效工况；请查看每个工况的Warning列。'};
end
catch ME
    statusText.Value={['[Sep optimized] 分析失败: ' ME.message]};
    uialert(fig,ME.message,'分离度量分析错误','Icon','error');
    fprintf(2,'%s\n',ME.getReport('extended'));
end
end
%% ===== 参数灵敏度分析回调 (v23) =====
function sensitivityAnalysisCallback(~, ~)
% [v23] Table mapping fixed, S_omega/S_tau decomposition, B-invariant noted
params = getAnalysisParameters();
delta = 0.30;
result = compute_boley_sensitivity_v23(params, delta);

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

% ==== (c): S_omega / S_tau / S_inter decomposition (barh fix) ====
cla(ax_sens_rank); hold(ax_sens_rank,'on');
S_o_sorted = result.S_omega(ranking);
S_t_sorted = result.S_tau(ranking);
S_i_sorted = result.S_inter(ranking);
% Use horizontal grouped bar (not vertical bar with YTick params)
bh = barh(ax_sens_rank, 1:nP, [S_o_sorted(:) S_t_sorted(:) S_i_sorted(:)], 'grouped');
set(ax_sens_rank,'YTick',1:nP,'YTickLabel',result.pnames(ranking),'YDir','reverse');
xlabel(ax_sens_rank,'Sensitivity contribution');
legend(ax_sens_rank,{'S_{omega} (frequency)','S_{tau,eff} (RSS time)','S_{inter} (finite-range)'},...
    'Location','best','Box','off','FontSize',7);
title(ax_sens_rank,'(c) Mechanism Decomposition: Frequency + Thermal Time + Interaction');
h = xline(ax_sens_rank,0,'k-','LineWidth',1); h.HandleVisibility='off';
grid(ax_sens_rank,'on'); hold(ax_sens_rank,'off');

% ==== Table ====
if isfield(result,'table_labels')
    sensResultTable.ColumnName=result.table_labels;
end
sensResultTable.Data = result.table;

tabGroup.SelectedTab = sensitivityTab;
statusText.Value = {sprintf('[Sensitivity optimized] OAT +/-%d%% | B0=%.1f | #1 %s S=%+.2f | 非Sobol/非综合TIV',...
    round(result.delta*100), result.B_base, result.pnames{result.ranking(1)}, result.S_central(result.ranking(1)))};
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
%% ===== 逃逸分析回调 (v23) =====
function escapeTimeAnalysisCallback(~, ~)
% v24: Amplitude Growth & Event-Time Analysis
try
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

result = compute_escape_analysis_v24(params, modal, esc_opts);  % Thornton (1996) Sec.5.2: exponential growth model for TIV stability
if ~result.valid
    if iscell(result.warning), detail=strjoin(result.warning,' | '); else, detail=char(string(result.warning)); end
    error('TIV:Escape:InvalidResult','增长率/事件时间求解无效：%s',detail);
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
else
    text(ax_esc_disp, 0.02, 0.92, 'THRESHOLD UNDEFINED', 'Units','normalized',...
        'FontSize',9,'Color',[0.75 0.1 0.1],'FontWeight','bold');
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
cla(ax_esc_flux);
fs_all=struct([]);
if isfield(result,'sweep') && isfield(result.sweep, 'flux_sweep') && ~isempty(result.sweep.flux_sweep)
    fs_all = result.sweep.flux_sweep;
    q_vals = [fs_all.flux];
    g_vals = [fs_all.gamma];
    g_lo = [fs_all.gamma_CI_low];
    g_hi = [fs_all.gamma_CI_high];
    valid_g = ~isnan(g_vals);

    yyaxis(ax_esc_flux, 'left');
    hold(ax_esc_flux, 'on');
    if sum(valid_g) > 1
        errorbar(ax_esc_flux, q_vals(valid_g), g_vals(valid_g), ...
            g_vals(valid_g)-g_lo(valid_g), g_hi(valid_g)-g_vals(valid_g), ...
            'bo-', 'LineWidth', 1.5, 'MarkerSize', 8, 'MarkerFaceColor', 'b');
    end
    stress_idx = [fs_all.is_stress_test];
    if any(stress_idx)
        plot(ax_esc_flux, q_vals(stress_idx), g_vals(stress_idx), ...
            'rs', 'MarkerSize', 10, 'LineWidth', 1.5);
    end
    if ~isnan(result.sweep.q_gamma0_interp)
        xline(ax_esc_flux, result.sweep.q_gamma0_interp, 'k--', ...
            sprintf('q_{\\gamma0}\\approx%.0f', result.sweep.q_gamma0_interp), 'LineWidth', 1);
    end
    yline(ax_esc_flux, 0, 'k-', 'LineWidth', 0.5);
    ylabel(ax_esc_flux, '\gamma (s^{-1})', 'FontSize', 10);
    % Force scientific notation for gamma axis
    ax_esc_flux.YAxis(1).Exponent = 0;
    try ax_esc_flux.YAxis(1).TickLabelFormat = '%.2e'; catch, end

    yyaxis(ax_esc_flux, 'right');
    obs_idx = find([fs_all.event_observed]);
    cen_idx = find(~[fs_all.event_observed]);
    % [FIX] Observed events: filled circles, NOT connected
    if ~isempty(obs_idx)
        plot(ax_esc_flux, q_vals(obs_idx), [fs_all(obs_idx).t_event], ...
            'bo', 'MarkerSize', 10, 'MarkerFaceColor', 'b', 'LineStyle', 'none');
    end
    % [FIX] Censored: open downward triangles, NOT connected by lines
    if ~isempty(cen_idx)
        plot(ax_esc_flux, q_vals(cen_idx), [fs_all(cen_idx).t_end], ...
            'rv', 'MarkerSize', 10, 'LineWidth', 1.5, 'LineStyle', 'none');
    end
    ylabel(ax_esc_flux, 't_{event} / t_{end} (s)', 'FontSize', 10);
end
xlabel(ax_esc_flux, 'Heat Flux (W/m^2)');
if isempty(fs_all)
    title(ax_esc_flux,'(c) Flux sweep not available');
    text(ax_esc_flux,0.5,0.5,'NOT RUN / NO VALID CASE','Units','normalized', ...
        'HorizontalAlignment','center');
else
    title(ax_esc_flux, sprintf('(c) Flux sweep | %d observed / %d censored', ...
        sum([fs_all.event_observed]), sum(~[fs_all.event_observed])));
end
grid(ax_esc_flux, 'on'); hold(ax_esc_flux, 'off');

% ---- (d) Gamma + Event map: Damping ----
cla(ax_esc_damp);
ds_all=struct([]);
if isfield(result,'sweep') && isfield(result.sweep, 'damping_sweep') && ~isempty(result.sweep.damping_sweep)
    ds_all = result.sweep.damping_sweep;
    z_vals = [ds_all.zeta];
    gd_vals = [ds_all.gamma];
    gd_lo = [ds_all.gamma_CI_low];
    gd_hi = [ds_all.gamma_CI_high];
    valid_gd = ~isnan(gd_vals);

    yyaxis(ax_esc_damp, 'left');
    hold(ax_esc_damp, 'on');
    if sum(valid_gd) > 1
        errorbar(ax_esc_damp, z_vals(valid_gd), gd_vals(valid_gd), ...
            gd_vals(valid_gd)-gd_lo(valid_gd), gd_hi(valid_gd)-gd_vals(valid_gd), ...
            'bs-', 'LineWidth', 1.5, 'MarkerSize', 8, 'MarkerFaceColor', 'b');
    end
    if ~isnan(result.sweep.zeta_gamma0_interp)
        xline(ax_esc_damp, result.sweep.zeta_gamma0_interp, 'k--', ...
            sprintf('\\zeta_{\\gamma0}\\approx%.4f', result.sweep.zeta_gamma0_interp), 'LineWidth', 1);
    end
    yline(ax_esc_damp, 0, 'k-', 'LineWidth', 0.5);
    set(ax_esc_damp, 'XScale', 'log');
    ylabel(ax_esc_damp, '\gamma (s^{-1})', 'FontSize', 10);
    try ax_esc_damp.YAxis(1).TickLabelFormat = '%.2e'; catch, end

    yyaxis(ax_esc_damp, 'right');
    obs_d = find([ds_all.event_observed]);
    cen_d = find(~[ds_all.event_observed]);
    if ~isempty(obs_d)
        plot(ax_esc_damp, z_vals(obs_d), [ds_all(obs_d).t_event], ...
            'bo', 'MarkerSize', 10, 'MarkerFaceColor', 'b', 'LineStyle', 'none');
    end
    if ~isempty(cen_d)
        plot(ax_esc_damp, z_vals(cen_d), [ds_all(cen_d).t_end], ...
            'rv', 'MarkerSize', 10, 'LineWidth', 1.5, 'LineStyle', 'none');
    end
    if result.sweep.n_censored_damp == length(ds_all)
        text(ax_esc_damp, mean(z_vals), mean([ds_all.t_end]), ...
            'ALL CENSORED', 'FontSize', 10, 'Color', 'r', ...
            'HorizontalAlignment', 'center', 'FontWeight', 'bold');
    end
    ylabel(ax_esc_damp, 't_{event} / t_{end} (s)', 'FontSize', 10);
end
xlabel(ax_esc_damp, 'Modal Damping Ratio \zeta');
if isempty(ds_all)
    title(ax_esc_damp,'(d) Damping sweep not available');
    text(ax_esc_damp,0.5,0.5,'NOT RUN / NO VALID CASE','Units','normalized', ...
        'HorizontalAlignment','center');
else
    title(ax_esc_damp, sprintf('(d) Damping Map | %d obs / %d censored', ...
        sum([ds_all.event_observed]), sum(~[ds_all.event_observed])));
end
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
statusText.Value = {sprintf(['[v24 Growth & Event] Regime: %s | gamma=%.2e [%.2e,%.2e] s^{-1} | ' ...
    '10-cyc=%.1f%% | R^2=%.3f%s%s%s'], ...
    result.regime, result.gamma, result.gamma_CI_low, result.gamma_CI_high, ...
    result.gamma10_pct, result.R2, censor_info, stab_info, escape_note)};

fprintf('\n');
for i = 1:length(result.diag)
    fprintf('%s\n', result.diag{i});
end
fprintf('\n');

tabGroup.SelectedTab = escapeTab;
catch ME
    statusText.Value={['[Growth & Event] 分析失败: ' ME.message]};
    uialert(fig,ME.message,'增长率与事件时间分析错误','Icon','error');
    fprintf(2,'%s\n',ME.getReport('extended'));
end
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
result = compute_multi_radiation_v23(getAnalysisParameters());
nO = length(result.orbits);

% (a) Absorbed peak reference fluxes
cla(ax_rad_comp); hold(ax_rad_comp,'on');
bar(ax_rad_comp, 1:nO, [result.sol_abs; result.ir_abs; result.alb_abs]', 'grouped');
set(ax_rad_comp, 'XTick',1:nO,'XTickLabel',result.labels);
ylabel(ax_rad_comp, 'Absorbed Boundary Flux (W/m^2)');
legend(ax_rad_comp, {'Solar (abs)','Earth IR (abs)','Albedo (abs)'},'Location','best','Box','off');
title(ax_rad_comp, '(a) Absorbed Peak Fluxes: Literature + Representative Presets');
grid(ax_rad_comp,'on'); hold(ax_rad_comp,'off');

% (b) Orbital energy fraction
cla(ax_rad_frac); hold(ax_rad_frac,'on');
bar(ax_rad_frac, 1:nO, [result.sol_efrac; result.ir_efrac; result.alb_efrac]', 'stacked');
set(ax_rad_frac, 'XTick',1:nO,'XTickLabel',result.labels);
ylabel(ax_rad_frac, 'Estimated Orbital Energy Fraction (%)');
legend(ax_rad_frac, {'Solar','Earth IR','Albedo'},'Location','best','Box','off');
title(ax_rad_frac, '(b) Integrated Positive External Heat-Input Fraction');
grid(ax_rad_frac,'on'); hold(ax_rad_frac,'off');

% (c) LEO time history
cla(ax_rad_leo); hold(ax_rad_leo,'on');
plot(ax_rad_leo, result.t_leo, result.Qs_leo, 'r-','LineWidth',1.5);
plot(ax_rad_leo, result.t_leo, result.Qe_leo, 'b--','LineWidth',1);
plot(ax_rad_leo, result.t_leo, result.Qa_leo, 'g:','LineWidth',1);
plot(ax_rad_leo, result.t_leo, result.Qs_leo+result.Qe_leo+result.Qa_leo, 'k-','LineWidth',2);
xlabel(ax_rad_leo,'Time (s)'); ylabel(ax_rad_leo,'Absorbed Flux (W/m^2)');
legend(ax_rad_leo,{'Solar','Earth IR','Albedo','Total'},'Location','best','Box','off');
title(ax_rad_leo, '(c) LEO: Screening Reconstruction (penumbra ramp, const. IR)');
grid(ax_rad_leo,'on'); hold(ax_rad_leo,'off');

% Table with aligned column names
if isfield(result, 'table_labels')
    radResultTable.ColumnName = result.table_labels;
end
radResultTable.Data = result.table;
radDetailText.Value = result.summary_cn;
tabGroup.SelectedTab = radiationTab;
statusText.Value = {sprintf('[Radiation v24] %d orbits | LEO/GEO/DRO: lit. | SSO/MEO: preset | Peak-sum ≠ instantaneous', nO)};
end
%% ===== 复合材料铺层分析回调 (v23) =====

function compositeAnalysisCallback(~, ~)
% v24: Composite CLT analysis with full traceability
params = getAnalysisParameters();
result = compute_composite_clt_v24(struct( ...
    'mode', 'CLT_SCREENING', ...
    'total_thickness_mm', 1e3*params.thick, ...
    'reference_temperature_K', params.T0));
T = result.table;
nL = length(result.L_names);
colors = lines(nL);

% ---- (a) In-plane elastic constants ----
cla(ax_comp_E); hold(ax_comp_E, 'on');
bar(ax_comp_E, 1:nL, [result.Ex; result.Ey; result.Gxy]', 'grouped');
set(ax_comp_E, 'XTick', 1:nL, 'XTickLabel', result.L_names);
ylabel(ax_comp_E, 'Modulus (GPa)');
legend(ax_comp_E, {'E_x', 'E_y', 'G_{xy}'}, 'Location', 'best', 'Box', 'off');
title(ax_comp_E, '(a) In-plane Elastic Constants');
xtickangle(ax_comp_E, 30); grid(ax_comp_E, 'on'); hold(ax_comp_E, 'off');

% ---- (b) Effective CTE (alpha_x, alpha_y, alpha_xy) ----
cla(ax_comp_alpha); hold(ax_comp_alpha, 'on');
bar(ax_comp_alpha, 1:nL, [result.ax; result.ay; result.axy]', 'grouped');
set(ax_comp_alpha, 'XTick', 1:nL, 'XTickLabel', result.L_names);
ylabel(ax_comp_alpha, '\alpha (10^{-6}/K)');
legend(ax_comp_alpha, {'\alpha_x', '\alpha_y', '\alpha_{xy}'}, 'Location', 'best', 'Box', 'off','FontSize',7);
title(ax_comp_alpha, '(b) Effective In-Plane CTE from CLT (\DeltaT=1K)');
xtickangle(ax_comp_alpha, 30); grid(ax_comp_alpha, 'on'); hold(ax_comp_alpha, 'off');

% ---- (c) Coupling indices chi_A, chi_B, chi_D ----
cla(ax_comp_ratio); hold(ax_comp_ratio, 'on');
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
ylabel(ax_comp_ratio, 'Coupling Index');
legend(ax_comp_ratio, {'\chi_A (Ext-Shear)', '\chi_B (Ext-Bend)', '\chi_D (Bend-Twist)'}, ...
    'Location', 'best', 'Box', 'off');
title(ax_comp_ratio, '(c) Coupling Indices \chi_A, \chi_B, \chi_D');
xtickangle(ax_comp_ratio, 30); grid(ax_comp_ratio, 'on'); hold(ax_comp_ratio, 'off');

% ---- Table ----
% Table: replace underscores in column names for display
col_names_display = strrep(T.Properties.VariableNames, '_', ' ');
compResultTable.ColumnName = col_names_display;
compResultTable.Data = table2cell(T);
compDetailText.Value = result.summary_cn;

% Status
n_ok = sum(result.valid);
est_flags = cellfun(@(x) contains(x,'ESTIMAT'), result.warns);
pct_est = sum(est_flags);
% Add ESTIMATED warning text on plots when applicable
if pct_est > 0
    for ax_h = [ax_comp_E, ax_comp_alpha]
        text(ax_h, 0.02, 0.96, '⚠ PLY DATA CONTAINS ESTIMATES', ...
            'Units','normalized','FontSize',7,'Color',[0.8 0.3 0],...
            'FontWeight','bold','VerticalAlignment','top');
    end
end
statusText.Value = {sprintf(['[Composite v24] %s | %d/%d layups OK | chi_B: [%.1e, %.1e] | ' ...
    'Sym:%d/%d Bal:%d/%d | %d with estimates'], ...
    result.analysis_level, n_ok, nL, min(result.chi_B), max(result.chi_B), ...
    sum(result.is_sym), nL, sum(result.is_bal), nL, pct_est)};

tabGroup.SelectedTab = compositeTab;
end
%% ===== Hub-Beam耦合分析回调 (v24 phase4 fix) =====
function hubBeamAnalysisCallback(~, ~)
% [v24 fix] 6x6 SADA matrix interface, non-zero I_hub, correct axis handles
params = getAnalysisParameters();
modal = solve_structural_modes(params);
f1_cant = modal.frequencies(1);

% Get reference SADA matrix
jd = jiang2025_hub_sada_dataset();
K_sada_ref = jd.SADA.K_local;  % 6x6: diag([1e7,1e7,1e7,5000,50,5000])

% --- k_sada sweep: vary Ry component in 6x6 matrix ---
k_list = logspace(0, 6, 15); nK = length(k_list);
f_rat_k = nan(1,nK); hub_p_k = nan(1,nK); beam_p_k = nan(1,nK);
valid_k = false(1,nK); mac_k = nan(1,nK);

for i = 1:nK
    K6 = K_sada_ref;
    K6(5,5) = k_list(i);  % vary Ry torsional stiffness
    opts = struct('k_sada_6x6', K6, 'I_hub_tensor', diag([130, 72, 122]), ...
        'include_translation', false);
    ps = params; ps.use_hub_coupling = true;
    r = compute_hub_beam_v24(ps, modal, opts);
    if r.valid && r.has_coupling
        f_rat_k(i) = r.freq_ratio; hub_p_k(i) = r.hub_kinetic_pct;
        beam_p_k(i) = r.beam_kinetic_pct; mac_k(i) = r.MAC;
        valid_k(i) = true;
    end
end

% (a) Frequency ratio vs k_sada
cla(ax_hub_k); hold(ax_hub_k, 'on');
if sum(valid_k) >= 3
    semilogx(ax_hub_k, k_list, f_rat_k, 'b-o', 'LineWidth', 2, 'MarkerSize', 6);
else
    text(ax_hub_k, 0.5, 0.5, 'INSUFFICIENT VALID POINTS', 'Units', 'normalized', ...
        'FontSize', 12, 'Color', 'r', 'HorizontalAlignment', 'center', 'FontWeight', 'bold');
end
h = xline(ax_hub_k, 50, 'r:', 'Ry=50', 'LineWidth', 1); h.HandleVisibility = 'off';
h = xline(ax_hub_k, 5000, 'r--', 'Rxz=5000', 'LineWidth', 1); h.HandleVisibility = 'off';
h = yline(ax_hub_k, 1.0, 'k--', 'Cantilever'); h.HandleVisibility = 'off';
xlabel(ax_hub_k, 'k_{sada,Ry} (N·m/rad)'); ylabel(ax_hub_k, 'f_{hub}/f_{cant}');
title(ax_hub_k, '(a) Frequency Ratio vs SADA Ry Stiffness (planar projection)');
set(ax_hub_k, 'XScale', 'log'); grid(ax_hub_k, 'on'); hold(ax_hub_k, 'off');

% (b) Modal kinetic-energy participation vs k_sada
cla(ax_hub_I); hold(ax_hub_I, 'on');
if sum(valid_k) >= 3
    semilogx(ax_hub_I, k_list, hub_p_k, 'r-s', 'LineWidth', 2, 'MarkerSize', 6);
    semilogx(ax_hub_I, k_list, beam_p_k, 'b-^', 'LineWidth', 2, 'MarkerSize', 6);
else
    text(ax_hub_I, 0.5, 0.5, 'INSUFFICIENT VALID POINTS', 'Units', 'normalized', ...
        'FontSize', 12, 'Color', 'r', 'HorizontalAlignment', 'center', 'FontWeight', 'bold');
end
xlabel(ax_hub_I, 'k_{sada,Ry} (N·m/rad)'); ylabel(ax_hub_I, 'Modal Kinetic-Energy Participation (%)');
ylim(ax_hub_I, [0, 100]);
legend(ax_hub_I, {'Hub rotation KE', 'Beam flexural KE'}, 'Location', 'best', 'Box', 'off', 'FontSize', 8);
title(ax_hub_I, '(b) Modal Kinetic-Energy Participation vs SADA Stiffness');
set(ax_hub_I, 'XScale', 'log'); grid(ax_hub_I, 'on'); hold(ax_hub_I, 'off');

% (c) Frequency ratio vs Hub inertia
cla(ax_hub_boley); hold(ax_hub_boley, 'on');
I_list = [0.1, 0.3, 1, 3, 10, 30, 72, 100, 300, 1000, 1e4]; nI = length(I_list);
f_rat_I = nan(1, nI); valid_I = false(1, nI);
for i = 1:nI
    K6_ref = K_sada_ref;
    opts_I = struct('k_sada_6x6', K6_ref, 'I_hub_tensor', I_list(i)*eye(3), ...
        'include_translation', false);
    ps_i = params; ps_i.use_hub_coupling = true;
    r_i = compute_hub_beam_v24(ps_i, modal, opts_I);
    if r_i.valid && r_i.has_coupling
        f_rat_I(i) = r_i.freq_ratio; valid_I(i) = true;
    end
end
if sum(valid_I) >= 3
    semilogx(ax_hub_boley, I_list, f_rat_I, 'm-^', 'LineWidth', 2, 'MarkerSize', 6);
else
    text(ax_hub_boley, 0.5, 0.5, sprintf('INSUFFICIENT POINTS (%d valid)', sum(valid_I)), ...
        'Units', 'normalized', 'FontSize', 12, 'Color', 'r', ...
        'HorizontalAlignment', 'center', 'FontWeight', 'bold');
end
h = yline(ax_hub_boley, 1.0, 'k--', 'Cantilever'); h.HandleVisibility = 'off';
xlabel(ax_hub_boley, 'I_{hub} (kg·m^2)'); ylabel(ax_hub_boley, 'f_{hub}/f_{cant}');
title(ax_hub_boley, '(c) Frequency Ratio vs Hub Inertia');
set(ax_hub_boley, 'XScale', 'log'); grid(ax_hub_boley, 'on'); hold(ax_hub_boley, 'off');

% Table: SADA sweep summary
nShow = min(8, nK);
T = cell(nShow, 7);
for i = 1:nShow
    T{i,1} = sprintf('%.1f', k_list(i));
    T{i,2} = iif_hub(valid_k(i), sprintf('%.4f', f_rat_k(i)), 'N/A');
    T{i,3} = iif_hub(valid_k(i), sprintf('%.3f', mac_k(i)), 'N/A');
    T{i,4} = iif_hub(valid_k(i), sprintf('%.1f', hub_p_k(i)), 'N/A');
    T{i,5} = iif_hub(valid_k(i), sprintf('%.1f', beam_p_k(i)), 'N/A');
    T{i,6} = iif_hub(valid_k(i), 'OK', 'FAIL');
    T{i,7} = 'Planar Ry FE + MAC tracking';
end
hubResultTable.ColumnName = {'k_sada_Ry','f_ratio','MAC','Hub KE%','Beam KE%','Valid','Note'};
hubResultTable.Data = T;

hubDetailText.Value = {
    '===== Hub-SADA-Beam Coupled Modal Analysis（审计优化版） ====='; '';
    '采用完整梁FE自由度、Hub转角与相对SADA弹簧；用质量加权MAC跟踪弯曲模态。'; '';
    '--- SADA输入语义 ---';
    '读取6×6局部刚度矩阵，但当前平面模型只投影Ry分量。';
    'Ry (SADA torsional axis) = 50 Nm/rad (scanned)'; '';
    '--- Hub inertia ---';
    'I_hub = diag([130, 72, 122]) kg·m2 (Jiang reference)'; '';
    '--- Limitations ---';
    'Hub translation and other five SADA coordinates: NOT included';
    'Time-domain TIV response: NOT RUN';
    'k_sada→∞且Hub惯量有限时是共同转动耦合体，不等同固定悬臂极限。';
    sprintf('Cantilever reference f1 = %.6f Hz', f1_cant);
};

tabGroup.SelectedTab = hubTab;
statusText.Value = {sprintf('[Hub-Beam optimized] f1_cant=%.4f Hz | SADA: %d/%d valid pts | planar Ry projection | MAC tracked', ...
    f1_cant, sum(valid_k), nK)};
end
function s = iif_hub(cond, t, f)
if cond, s = t; else, s = f; end
end

%% ========================================================================
%  单文件集成辅助函数：Boley与材料属性模块
%  这些函数原本为独立.m文件，现集成于主文件末尾，避免MATLAB路径遗漏。
% =========================================================================

%% ---- Integrated from compute_boley_scan_optimized.m ----
function result = compute_boley_scan_optimized(params, options)
%COMPUTE_BOLEY_SCAN_OPTIMIZED Reviewed Boley time-scale screening module.
%
% This routine separates three quantities that were previously mixed:
%   tau_cond : classical circumferential conduction time scale
%   tau_base : selected reference time scale (classical, calibrated, or
%              conduction + explicitly linearized radiation)
%   tau_RSS  : code-defined rise-time screening scale
%
% Literature basis for screening boundaries:
%   B=1  : Boley (1972) Eq.14 - transition from inertia-sensitive to transition
%   B=10 : Thornton (1996) Sec.4.3 - quasi-static threshold (DAF<1.005)
%   DAF = 1 + 1/sqrt(1+B^2) : Boley (1956, 1972) single-DOF step-response
%   tau_RSS = hypot(tau_base, tau_r) : code-defined engineering screening
%     (Fan 2020 PhD Sec.3.5 discusses RSS combination for effective time scales)
%              tau_RSS = hypot(tau_base, tau_r)
%
% IMPORTANT:
%   tau_RSS, B_RSS and DAF_RSS are engineering screening quantities. They
%   are not labelled as FEM results or as a universally validated literature
%   definition of an "effective thermal characteristic time".
%
% Required params fields:
%   rho, c, k, d, thick
% and the fields required by solve_structural_modes(params), unless an
% explicit first frequency is supplied through options.f1_hz.
%
% Optional options fields:
%   f1_hz                         explicit first frequency [Hz]
%   modal                         precomputed modal result
%   tau_r_min                     scan lower bound [s], default 0.5
%   tau_r_max                     scan upper bound [s], default 500
%   n_dense                       dense points, default 401
%   marker_times                  explicit marker times [s]
%   include_linearized_radiation  false by default
%   T_rad_ref                     radiation linearization temperature [K]
%   use_exp_tau                   experimental calibration switch
%   tau_exp                       experimental time scale [s]

if nargin < 2 || isempty(options)
    options = struct();
end
if ~isstruct(params) || ~isscalar(params)
    error('TIV:Boley:InvalidParams', 'params must be a scalar structure.');
end
if ~isstruct(options) || ~isscalar(options)
    error('TIV:Boley:InvalidOptions', 'options must be a scalar structure.');
end

required = {'rho','c','k','d','thick'};
for i = 1:numel(required)
    name = required{i};
    if ~isfield(params, name)
        error('TIV:Boley:MissingParameter', ...
            'Missing required parameter: params.%s', name);
    end
    local_validate_positive_scalar(params.(name), ['params.' name]);
end
if params.thick >= params.d/2
    error('TIV:Boley:InvalidGeometry', ...
        'Tube thickness must satisfy 0 < thick < d/2.');
end

rho = double(params.rho);
cp  = double(params.c);
k   = double(params.k);
D   = double(params.d);
t   = double(params.thick);
R   = D/2;

[f1, omega1, modal, modal_source] = local_get_frequency(params, options);

%% Classical reference
% Circumferential thermal diffusion scale. This is a characteristic scale,
% not a universal exact time constant for every boundary condition.
tau_cond = rho * cp * R^2 / k;
B_classical = omega1 * tau_cond;
DAF_classical = local_daf(B_classical);

%% Optional linearized radiation correction
include_rad = logical(local_get_option(options, ...
    'include_linearized_radiation', false));
T_rad_ref = NaN;
lambda_rad = NaN;
tau_rad_linearized = NaN;
tau_cond_rad = NaN;
if include_rad
    if ~isfield(params, 'epsilon')
        error('TIV:Boley:MissingEmissivity', ...
            ['Linearized radiation was requested, but params.epsilon ', ...
             'is unavailable.']);
    end
    local_validate_unit_interval(params.epsilon, 'params.epsilon');
    T_rad_ref = local_get_option(options, 'T_rad_ref', NaN);
    local_validate_positive_scalar(T_rad_ref, 'options.T_rad_ref');
    sigmaSB = 5.670374419e-8;
    lambda_rad = 4 * sigmaSB * double(params.epsilon) * T_rad_ref^3 ...
        / (rho * cp * t);
    tau_rad_linearized = 1 / lambda_rad;
    tau_cond_rad = 1 / (1/tau_cond + lambda_rad);
end

%% Select the reference time scale
use_exp_tau = logical(local_get_option(options, 'use_exp_tau', ...
    local_get_param(params, 'use_exp_tau', false)));
tau_exp = local_get_option(options, 'tau_exp', ...
    local_get_param(params, 'tau_exp', NaN));

if use_exp_tau
    local_validate_positive_scalar(tau_exp, ...
        'experimental thermal characteristic time');
    tau_base = double(tau_exp);
    tau_source = 'EXPERIMENTAL_CALIBRATION';
elseif include_rad
    tau_base = tau_cond_rad;
    tau_source = 'CONDUCTION_PLUS_LINEARIZED_RADIATION';
else
    tau_base = tau_cond;
    tau_source = 'CLASSICAL_CONDUCTION';
end

B_reference = omega1 * tau_base;
DAF_reference = local_daf(B_reference);

%% Dense scan
tau_r_min = local_get_option(options, 'tau_r_min', 0.5);
tau_r_max = local_get_option(options, 'tau_r_max', 500.0);
n_dense = round(local_get_option(options, 'n_dense', 401));
local_validate_positive_scalar(tau_r_min, 'options.tau_r_min');
local_validate_positive_scalar(tau_r_max, 'options.tau_r_max');
if tau_r_max <= tau_r_min
    error('TIV:Boley:InvalidScanRange', ...
        'tau_r_max must be greater than tau_r_min.');
end
if ~isscalar(n_dense) || ~isfinite(n_dense) || ...
        n_dense < 50 || n_dense > 5000
    error('TIV:Boley:InvalidPointCount', ...
        'n_dense must be an integer between 50 and 5000.');
end

tau_r_dense = logspace(log10(tau_r_min), log10(tau_r_max), n_dense);
tau_RSS_dense = hypot(tau_base, tau_r_dense);
B_RSS_dense = omega1 .* tau_RSS_dense;
DAF_RSS_dense = local_daf(B_RSS_dense);  % local_daf uses 1+1/sqrt(1+B^2), B>=0 ensures DAF in [1,2]
alpha_dense = tau_r_dense ./ tau_base;

%% B_RSS = 10 screening boundary
B_qs = 10.0;
critical_argument = (B_qs/omega1)^2 - tau_base^2;
if B_reference >= B_qs
    tau_r_crit = 0.0;
    critical_status = 'REFERENCE_ALREADY_QUASI_STATIC';
elseif critical_argument > 0
    tau_r_crit = sqrt(critical_argument);
    critical_status = 'FINITE_POSITIVE_BOUNDARY';
else
    tau_r_crit = NaN;
    critical_status = 'NO_REAL_POSITIVE_BOUNDARY';
end

%% Current GUI case
current_tau_r = local_get_param(params, 'heat_flux_rise_time', NaN);
mode_text = lower(string(local_get_param(params, 'heat_flux_mode', '')));
is_step_mode = contains(mode_text, 'constant') || contains(mode_text, 'step') ...
    || contains(mode_text, '阶跃');
if is_step_mode
    current_tau_r = 0;
elseif ~(isscalar(current_tau_r) && isnumeric(current_tau_r) && ...
        isfinite(current_tau_r) && current_tau_r >= 0)
    current_tau_r = NaN;
end

%% Marker points
marker_times = local_get_option(options, 'marker_times', []);
if isempty(marker_times)
    base_markers = [1, 5, 10, 12, 13, 15, 20, 50, 100, 200, 500];
    marker_times = base_markers(base_markers >= tau_r_min & ...
        base_markers <= tau_r_max);
    if isfinite(tau_r_crit) && tau_r_crit > 0 && ...
            tau_r_crit >= tau_r_min && tau_r_crit <= tau_r_max
        marker_times(end+1) = tau_r_crit; %#ok<AGROW>
    end
    if isfinite(current_tau_r) && current_tau_r > 0 && ...
            current_tau_r >= tau_r_min && current_tau_r <= tau_r_max
        marker_times(end+1) = current_tau_r; %#ok<AGROW>
    end
else
    if ~isnumeric(marker_times) || any(~isfinite(marker_times(:))) || ...
            any(marker_times(:) < 0)
        error('TIV:Boley:InvalidMarkers', ...
            'options.marker_times must contain finite nonnegative values.');
    end
    marker_times = marker_times(:).';
end
marker_times = unique(marker_times, 'sorted');

% Include the step-limit row in the table when the current GUI mode is step,
% but do not draw tau_r=0 on logarithmic axes.
if is_step_mode && ~any(marker_times == 0)
    marker_times = [0, marker_times];
end

tau_RSS_mark = hypot(tau_base, marker_times);
B_RSS_mark = omega1 .* tau_RSS_mark;
DAF_RSS_mark = local_daf(B_RSS_mark);
alpha_mark = marker_times ./ tau_base;
region_mark = arrayfun(@local_classify, B_RSS_mark, ...
    'UniformOutput', false);

is_current = false(size(marker_times));
if isfinite(current_tau_r)
    tol = max(1e-9, 1e-8 * max(1, current_tau_r));
    is_current = abs(marker_times-current_tau_r) <= tol;
end

notes = repmat({''}, size(marker_times));
for i = 1:numel(marker_times)
    if marker_times(i) == 0
        notes{i} = 'Step-limit reference; logarithmic plot excludes tau_r=0';
    else
        notes{i} = [region_mark{i} ' screening region'];
    end
end

n_mark = numel(marker_times);
result_table = table( ...
    marker_times(:), ...
    alpha_mark(:), ...
    repmat(tau_cond, n_mark, 1), ...
    repmat(tau_base, n_mark, 1), ...
    tau_RSS_mark(:), ...
    repmat(B_classical, n_mark, 1), ...
    repmat(B_reference, n_mark, 1), ...
    B_RSS_mark(:), ...
    repmat(DAF_classical, n_mark, 1), ...
    DAF_RSS_mark(:), ...
    string(region_mark(:)), ...
    is_current(:), ...
    string(notes(:)), ...
    'VariableNames', { ...
      'tau_r_s','alpha','tau_cond_s','tau_base_s','tau_RSS_s', ...
      'B_classical','B_reference','B_RSS','DAF_classical','DAF_RSS', ...
      'ScreeningRegion','CurrentCase','Note'});

current = struct('available', false, 'tau_r', NaN, 'alpha', NaN, ...
    'tau_RSS', NaN, 'B_RSS', NaN, 'DAF_RSS', NaN, ...
    'region', 'N/A', 'is_step_limit', false);
if isfinite(current_tau_r)
    current.available = true;
    current.tau_r = current_tau_r;
    current.alpha = current_tau_r / tau_base;
    current.tau_RSS = hypot(tau_base, current_tau_r);
    current.B_RSS = omega1 * current.tau_RSS;
    current.DAF_RSS = local_daf(current.B_RSS);
    current.region = local_classify(current.B_RSS);
    current.is_step_limit = is_step_mode;
end

%% Numerical audit
audit = struct();
audit.B_monotonic_non_decreasing = all(diff(B_RSS_dense) >= -1e-12);
audit.DAF_monotonic_non_increasing = all(diff(DAF_RSS_dense) <= 1e-12);
audit.tau_monotonic_non_decreasing = all(diff(tau_RSS_dense) >= -1e-12);
audit.identity_B_max_abs = max(abs(B_RSS_dense - omega1 .* tau_RSS_dense));
audit.identity_DAF_max_abs = max(abs(DAF_RSS_dense - local_daf(B_RSS_dense)));
audit.step_limit_B_abs = abs(omega1 * hypot(tau_base, 0) - B_reference);
audit.passed = audit.B_monotonic_non_decreasing && ...
    audit.DAF_monotonic_non_increasing && ...
    audit.tau_monotonic_non_decreasing && ...
    audit.identity_B_max_abs < 1e-10 && ...
    audit.identity_DAF_max_abs < 1e-12 && ...
    audit.step_limit_B_abs < 1e-12;
if ~audit.passed
    error('TIV:Boley:NumericalAuditFailed', ...
        'Internal Boley screening audit failed.');
end

% Cross-check the analytical screen against the current audited 1D
% transient solver. This remains numerical/model validation, not an
% experimental accuracy claim.
validation_rise = unique([0, ...
    max(local_get_param(params,'heat_flux_rise_time',tau_cond),params.dt), ...
    tau_cond]);
% [NOTE v22.1] validate_boley_against_transient 内部使用 b.tau_th_classical（仅经典传导），
    % 不感知调用者的 tau_base 选择（经典/实验/辐射修正）。交叉验证误差为保守估计。
    transient_validation = validate_boley_against_transient(params, ...
    struct('rise_times_s',validation_rise,'post_rise_cycles',6));

summary_cn = local_make_summary(f1, omega1, tau_cond, tau_base, ...
    tau_source, B_classical, B_reference, DAF_classical, ...
    DAF_reference, tau_r_min, tau_r_max, tau_r_crit, ...
    critical_status, current, include_rad, T_rad_ref, ...
    tau_rad_linearized, tau_cond_rad, audit);
summary_cn = [summary_cn; {''; ...
    '【瞬态交叉验证】'; ...
    sprintf('一维瞬态有效算例 %d/%d；平均相对差 %.2f%%；最大相对差 %.2f%%。', ...
    sum(transient_validation.valid(:)),numel(transient_validation.valid), ...
    transient_validation.mean_relative_error_pct, ...
    transient_validation.max_relative_error_pct); ...
    '误差包含筛查公式的模型误差与数值误差，不等价于实验验证误差。'}];

result = struct();
result.module = 'Boley parameter analysis - reviewed screening';
result.version = 'BoleyBlock_2026-07-reviewed';
result.data_level = 'ANALYTICAL_SCREENING_PLUS_1D_TRANSIENT_CROSSCHECK';
result.modal = modal;
result.modal_source = modal_source;
result.f1 = f1;
result.omega1 = omega1;
result.tau_cond = tau_cond;
result.tau_base = tau_base;
result.tau_source = tau_source;
result.include_linearized_radiation = include_rad;
result.T_rad_ref = T_rad_ref;
result.lambda_rad = lambda_rad;
result.tau_rad_linearized = tau_rad_linearized;
result.tau_cond_rad = tau_cond_rad;
result.B_classical = B_classical;
result.B_reference = B_reference;
result.DAF_classical = DAF_classical;
result.DAF_reference = DAF_reference;
result.tau_r_dense = tau_r_dense;
result.alpha_dense = alpha_dense;
result.tau_RSS_dense = tau_RSS_dense;
result.B_RSS_dense = B_RSS_dense;
result.DAF_RSS_dense = DAF_RSS_dense;
result.tau_r_mark = marker_times;
result.alpha_mark = alpha_mark;
result.tau_RSS_mark = tau_RSS_mark;
result.B_RSS_mark = B_RSS_mark;
result.DAF_RSS_mark = DAF_RSS_mark;
result.region_mark = region_mark;
result.current = current;
result.tau_r_crit = tau_r_crit;
result.critical_status = critical_status;
result.table = result_table;
result.audit = audit;
result.transient_validation = transient_validation;
result.summary_cn = summary_cn;
result.assumptions = { ...
    'Linear first-mode time-scale screening'; ...
    'tau_cond=rho*c*R^2/k is used as a circumferential diffusion scale'; ...
    'DAF=1+1/sqrt(1+B^2) is used only as the Boley screening relation'; ...
    'tau_RSS=hypot(tau_base,tau_r) is a code-defined engineering approximation'; ...
    'No FEM-extracted DAF is generated in this module'};
end

function [f1, omega1, modal, source] = local_get_frequency(params, options)
modal = [];
if isfield(options, 'f1_hz') && ~isempty(options.f1_hz)
    local_validate_positive_scalar(options.f1_hz, 'options.f1_hz');
    f1 = double(options.f1_hz);
    source = 'EXPLICIT_FREQUENCY';
elseif isfield(options, 'modal') && ~isempty(options.modal)
    modal = options.modal;
    f1 = local_extract_f1(modal);
    source = 'PRECOMPUTED_MODAL';
else
    if exist('solve_structural_modes', 'file') ~= 2
        error('TIV:Boley:MissingModalSolver', ...
            'solve_structural_modes.m is not available on the MATLAB path.');
    end
    modal = solve_structural_modes(params);
    f1 = local_extract_f1(modal);
    source = 'SOLVE_STRUCTURAL_MODES';
end
omega1 = 2*pi*f1;
end

function f1 = local_extract_f1(modal)
if ~isstruct(modal)
    error('TIV:Boley:InvalidModal', 'Modal result must be a structure.');
end
if isfield(modal, 'frequencies') && ~isempty(modal.frequencies)
    f1 = modal.frequencies(1);
elseif isfield(modal, 'f1') && ~isempty(modal.f1)
    f1 = modal.f1;
else
    error('TIV:Boley:MissingFrequency', ...
        'Modal result does not contain frequencies or f1.');
end
local_validate_positive_scalar(f1, 'first natural frequency');
f1 = double(f1);
end

function DAF = local_daf(B)
DAF = 1 + 1 ./ sqrt(1 + B.^2);  % Boley (1972) Eq.14; Thornton (1996) Sec.4.3 for step heat flux
end

function [region, regionCode] = classify_boley_screening_region(B)
% v25: B=10 → Boundary near B=10, B>10 → Large-B tendency (not Quasi-static)
validateattributes(B, {'numeric'}, {'scalar','real','finite','nonnegative'}, mfilename, 'B');
tolB = 1e-4 * max(1, abs(B));
if B < 1 - tolB
    region = 'Small-B / inertia-sensitive screening';
    regionCode = 'SMALL_B';
elseif abs(B - 1) <= tolB
    region = 'Boundary near B=1';
    regionCode = 'B1_BOUNDARY';
elseif B < 10 - tolB
    region = 'Transition screening region';
    regionCode = 'TRANSITION';
elseif abs(B - 10) <= tolB
    region = 'Boundary near B=10';
    regionCode = 'B10_BOUNDARY';
else
    region = 'Large-B / quasi-static tendency';
    regionCode = 'LARGE_B';
end
end
function region = local_classify(B)
% Legacy wrapper — delegates to new classify_boley_screening_region
[region, ~] = classify_boley_screening_region(B);
end

function value = local_get_option(options, name, default_value)
if isfield(options, name) && ~isempty(options.(name))
    value = options.(name);
else
    value = default_value;
end
end

function value = local_get_param(params, name, default_value)
if isfield(params, name) && ~isempty(params.(name))
    value = params.(name);
else
    value = default_value;
end
end

function local_validate_positive_scalar(value, name)
if ~(isnumeric(value) && isscalar(value) && isfinite(value) && value > 0)
    error('TIV:Boley:InvalidPositiveScalar', ...
        '%s must be a finite positive scalar.', name);
end
end

function local_validate_unit_interval(value, name)
if ~(isnumeric(value) && isscalar(value) && isfinite(value) && ...
        value > 0 && value <= 1)
    error('TIV:Boley:InvalidUnitInterval', ...
        '%s must satisfy 0 < value <= 1.', name);
end
end

function lines = local_make_summary(f1, omega1, tau_cond, tau_base, ...
    tau_source, B_classical, B_reference, DAF_classical, ...
    DAF_reference, tau_r_min, tau_r_max, tau_r_crit, ...
    critical_status, current, include_rad, T_rad_ref, ...
    tau_rad_linearized, tau_cond_rad, audit)

lines = { ...
    '===== Boley参数分析：审查后筛选结果 ====='; ...
    ''; ...
    '【数据等级】ANALYTICAL_SCREENING_ONLY（解析筛选，不是FEM验证）'; ...
    sprintf('结构一阶频率 f1 = %.6f Hz，omega1 = %.6f rad/s。', f1, omega1); ...
    sprintf('经典周向导热时间尺度 tau_cond = %.6f s。', tau_cond); ...
    sprintf('经典Boley数 B_classical = %.6f，DAF_classical = %.6f。', ...
        B_classical, DAF_classical); ...
    sprintf('参考时间尺度 tau_base = %.6f s，来源：%s。', ...
        tau_base, tau_source); ...
    sprintf('参考Boley数 B_reference = %.6f，DAF_reference = %.6f。', ...
        B_reference, DAF_reference); ...
    ''; ...
    sprintf('扫描范围：tau_r = %.3f–%.3f s。', tau_r_min, tau_r_max); ...
    'RSS定义：tau_RSS = sqrt(tau_base^2 + tau_r^2)。'; ...
    '注意：tau_RSS是程序定义的工程筛选时间，不应写成已被文献普遍验证的固有热特征时间。'; ...
    '分区依据为B_RSS：B<1强动态筛选区，1<=B<10过渡筛选区，B>=10准静态筛选区。'; ...
    'alpha=tau_r/tau_base仅是辅助时间比，不能替代B_RSS分区。'; ...
    ''; ...
    sprintf('数值审计：%s。', local_pass_text(audit.passed))};

if include_rad
    lines = [lines; { ...
        sprintf('已启用线性化辐射：T_ref=%.3f K，tau_rad=%.6f s，tau_cond+rad=%.6f s。', ...
            T_rad_ref, tau_rad_linearized, tau_cond_rad); ...
        '辐射修正仅在参考温度、发射率和线性化假设有依据时才可用于论文结果。'}]; %#ok<AGROW>
end

if strcmp(critical_status, 'FINITE_POSITIVE_BOUNDARY')
    lines = [lines; { ...
        ''; ...
        sprintf('B_RSS=10对应的筛选边界 tau_r,10 = %.6f s。', tau_r_crit); ...
        '该边界是动态/准静态筛选边界，不是热颤振临界条件。'}]; %#ok<AGROW>
elseif strcmp(critical_status, 'REFERENCE_ALREADY_QUASI_STATIC')
    lines = [lines; { ...
        ''; ...
        '参考工况本身已满足B_reference>=10，因此tau_r=0即位于准静态筛选区。'}]; %#ok<AGROW>
end

if current.available
    if current.is_step_limit
        current_label = '当前GUI为阶跃模式，采用tau_r=0的阶跃极限。';
    else
        current_label = sprintf('当前GUI上升时间 tau_r = %.6f s。', current.tau_r);
    end
    lines = [lines; { ...
        ''; ...
        '【当前GUI工况】'; ...
        current_label; ...
        sprintf('alpha = %.6f，tau_RSS = %.6f s。', ...
            current.alpha, current.tau_RSS); ...
        sprintf('B_RSS = %.6f，DAF_RSS = %.6f。', ...
            current.B_RSS, current.DAF_RSS); ...
        sprintf('当前时间尺度筛选区：%s。', current.region)}]; %#ok<AGROW>
end
end

function text_value = local_pass_text(passed)
if passed
    text_value = 'PASS（单调性、公式恒等式和阶跃极限均通过）';
else
    text_value = 'FAIL';
end
end

%% ---- Integrated from render_boley_gui_optimized.m ----
function render_boley_gui_optimized(result, ui)
%RENDER_BOLEY_GUI_OPTIMIZED Render reviewed Boley results in GUI UIAxes.
%
% Required ui fields: axB, axDAF, axTau, table, summary.

required = {'axB','axDAF','axTau','table','summary'};
for i = 1:numel(required)
    name = required{i};
    if ~isfield(ui, name) || isempty(ui.(name)) || ~isvalid(ui.(name))
        error('TIV:Boley:InvalidUIHandle', ...
            'ui.%s is missing or invalid.', name);
    end
end

c_curve = [0.80, 0.10, 0.08];
c_ref   = [0.08, 0.20, 0.75];
c_black = [0.10, 0.10, 0.10];
c_gray  = [0.45, 0.45, 0.45];
c_crit  = [0.80, 0.10, 0.75];

positive = result.tau_r_mark > 0;

%% (a) Boley number
ax = ui.axB;
cla(ax, 'reset');
hold(ax, 'on');
loglog(ax, result.tau_r_dense, ...
    repmat(result.B_classical, size(result.tau_r_dense)), ...
    '--', 'Color', c_black, 'LineWidth', 1.25, ...
    'DisplayName', sprintf('B_{classical}=%.3f', result.B_classical));
if abs(result.B_reference-result.B_classical) > 1e-10
    loglog(ax, result.tau_r_dense, ...
        repmat(result.B_reference, size(result.tau_r_dense)), ...
        '-.', 'Color', c_ref, 'LineWidth', 1.15, ...
        'DisplayName', sprintf('B_{reference}=%.3f', result.B_reference));
end
loglog(ax, result.tau_r_dense, result.B_RSS_dense, ...
    '-', 'Color', c_curve, 'LineWidth', 1.7, ...
    'DisplayName', 'B_{RSS} screening');
loglog(ax, result.tau_r_mark(positive), result.B_RSS_mark(positive), ...
    'o', 'Color', c_curve, 'MarkerFaceColor', 'w', ...
    'MarkerSize', 5, 'LineWidth', 1.0, ...
    'HandleVisibility', 'off');
yline(ax, 1, ':', 'B=1', 'Color', c_gray, ...
    'LineWidth', 0.8, 'HandleVisibility', 'off');
yline(ax, 10, ':', 'B=10', 'Color', c_gray, ...
    'LineWidth', 0.8, 'HandleVisibility', 'off');
if isfinite(result.tau_r_crit) && result.tau_r_crit > 0 && ...
        result.tau_r_crit >= min(result.tau_r_dense) && ...
        result.tau_r_crit <= max(result.tau_r_dense)
    xline(ax, result.tau_r_crit, '--', ...
        sprintf('B_{RSS}=10: %.2f s', result.tau_r_crit), ...
        'Color', c_crit, 'LineWidth', 1.0, ...
        'LabelVerticalAlignment', 'middle', ...
        'HandleVisibility', 'off');
end
xlabel(ax, 'Rise time, \tau_r (s)');
ylabel(ax, 'Boley number, B');
title(ax, '(a) Boley number versus rise time');
legend(ax, 'Location', 'southeast', 'Box', 'off', 'FontSize', 8.5);
local_style_axes(ax, true, true);
xlim(ax, [min(result.tau_r_dense), max(result.tau_r_dense)]);
hold(ax, 'off');

%% (b) DAF
ax = ui.axDAF;
cla(ax, 'reset');
hold(ax, 'on');
semilogx(ax, result.tau_r_dense, ...
    repmat(result.DAF_classical, size(result.tau_r_dense)), ...
    '--', 'Color', c_ref, 'LineWidth', 1.25, ...
    'DisplayName', sprintf('DAF_{classical}=%.4f', result.DAF_classical));
if abs(result.DAF_reference-result.DAF_classical) > 1e-10
    semilogx(ax, result.tau_r_dense, ...
        repmat(result.DAF_reference, size(result.tau_r_dense)), ...
        '-.', 'Color', c_black, 'LineWidth', 1.1, ...
        'DisplayName', sprintf('DAF_{reference}=%.4f', result.DAF_reference));
end
semilogx(ax, result.tau_r_dense, result.DAF_RSS_dense, ...
    '-', 'Color', c_curve, 'LineWidth', 1.7, ...
    'DisplayName', 'DAF_{RSS} screening');
semilogx(ax, result.tau_r_mark(positive), result.DAF_RSS_mark(positive), ...
    's', 'Color', c_curve, 'MarkerFaceColor', 'w', ...
    'MarkerSize', 4.8, 'LineWidth', 1.0, ...
    'HandleVisibility', 'off');
xlabel(ax, 'Rise time, \tau_r (s)');
ylabel(ax, 'DAF = 1 + 1/(1+B^2)^{1/2}');
title(ax, '(b) Dynamic amplification screening');
legend(ax, 'Location', 'northeast', 'Box', 'off', 'FontSize', 8.5);
local_style_axes(ax, true, false);
xlim(ax, [min(result.tau_r_dense), max(result.tau_r_dense)]);
y_all = [result.DAF_RSS_dense(:); result.DAF_classical; result.DAF_reference];
ylim(ax, [max(0.995, min(y_all)-0.012), max(y_all)+0.018]);
text(ax, 0.02, 0.04, 'Analytical screening; not FEM-extracted', ...
    'Units', 'normalized', 'FontName', 'Times New Roman', ...
    'FontSize', 7.5, 'Color', c_gray);
hold(ax, 'off');

%% (c) Time scales
ax = ui.axTau;
cla(ax, 'reset');
hold(ax, 'on');
loglog(ax, result.tau_r_dense, ...
    repmat(result.tau_cond, size(result.tau_r_dense)), ...
    '--', 'Color', c_black, 'LineWidth', 1.25, ...
    'DisplayName', sprintf('\tau_{cond}=%.2f s', result.tau_cond));
if abs(result.tau_base-result.tau_cond) > 1e-10
    loglog(ax, result.tau_r_dense, ...
        repmat(result.tau_base, size(result.tau_r_dense)), ...
        '-.', 'Color', c_ref, 'LineWidth', 1.1, ...
        'DisplayName', sprintf('\tau_{base}=%.2f s', result.tau_base));
end
loglog(ax, result.tau_r_dense, result.tau_RSS_dense, ...
    '-', 'Color', c_curve, 'LineWidth', 1.7, ...
    'DisplayName', '\tau_{RSS} screening');
loglog(ax, result.tau_r_mark(positive), result.tau_RSS_mark(positive), ...
    'o', 'Color', c_curve, 'MarkerFaceColor', 'w', ...
    'MarkerSize', 5, 'LineWidth', 1.0, ...
    'HandleVisibility', 'off');
loglog(ax, result.tau_r_dense, result.tau_r_dense, ...
    ':', 'Color', c_gray, 'LineWidth', 0.9, ...
    'DisplayName', '\tau=\tau_r');
xlabel(ax, 'Rise time, \tau_r (s)');
ylabel(ax, 'Time scale, \tau (s)');
title(ax, '(c) Reference and RSS screening time scales');
legend(ax, 'Location', 'northwest', 'Box', 'off', 'FontSize', 8.2);
local_style_axes(ax, true, true);
xlim(ax, [min(result.tau_r_dense), max(result.tau_r_dense)]);
hold(ax, 'off');

%% (d) Internal numerical verification (not experimental validation)
if isfield(ui, 'axErr') && ~isempty(ui.axErr) && isvalid(ui.axErr)
    ax = ui.axErr;
    cla(ax, 'reset');
    err = result.transient_validation.relative_error_pct;
    validErr = result.transient_validation.valid;
    meanErr = nan(1,size(err,2));
    for jj=1:size(err,2)
        values=err(validErr(:,jj),jj);
        if ~isempty(values), meanErr(jj)=mean(values,'omitnan'); end
    end
    bar(ax, 1:numel(meanErr), meanErr, 'FaceColor', [0.18 0.55 0.35]);
    hold(ax,'on');
    for jj=1:size(err,2)
        plot(ax,jj+0.08*(-(size(err,1)-1)/2:(size(err,1)-1)/2), ...
            err(:,jj),'ko','MarkerSize',3.5,'HandleVisibility','off');
    end
    set(ax,'XTick',1:numel(meanErr),'XTickLabel', ...
        result.transient_validation.labels);
    ylabel(ax, '|DAF_{FEM}-DAF_{screen}| / DAF_{screen} (%)');
    title(ax, '(d) Screening vs 1D transient cross-check');
    local_style_axes(ax, false, false);
    text(ax, 0.02, 0.96, sprintf('Internal identities: %s; not experimental validation', ...
        mat_compute_local_pass_text(result.audit.passed)), ...
        'Units', 'normalized', 'FontName', 'Times New Roman', ...
        'FontSize', 7.5, 'Color', c_gray, 'VerticalAlignment', 'top');
    hold(ax,'off');
end

%% Table and summary
ui.table.Data = result.table;
ui.table.ColumnName = { ...
    '\tau_r (s)', '\alpha', '\tau_{cond} (s)', '\tau_{base} (s)', ...
    '\tau_{RSS} (s)', 'B_{classical}', 'B_{reference}', 'B_{RSS}', ...
    'DAF_{classical}', 'DAF_{RSS}', 'Screening region', ...
    'Current', 'Note'};
ui.table.RowName = [];
try
    ui.table.FontName = 'Times New Roman';
    ui.table.FontSize = 8.2;
end
ui.summary.Value = result.summary_cn;
try
    ui.summary.FontName = 'Times New Roman';
    ui.summary.FontSize = 9;
end
end

function local_style_axes(ax, xlog, ylog)
set(ax, ...
    'FontName', 'Times New Roman', ...
    'FontSize', 10, ...
    'LineWidth', 0.9, ...
    'Box', 'on', ...
    'TickDir', 'in', ...
    'TickLength', [0.012, 0.012], ...
    'Color', 'white', ...
    'XColor', [0, 0, 0], ...
    'YColor', [0, 0, 0], ...
    'XGrid', 'on', ...
    'YGrid', 'on', ...
    'XMinorGrid', 'on', ...
    'YMinorGrid', 'on', ...
    'GridAlpha', 0.13, ...
    'MinorGridAlpha', 0.055);
if xlog
    ax.XScale = 'log';
end
if ylog
    ax.YScale = 'log';
end
ax.Title.FontName = 'Times New Roman';
ax.Title.FontSize = 11;
ax.Title.FontWeight = 'bold';
ax.XLabel.FontName = 'Times New Roman';
ax.YLabel.FontName = 'Times New Roman';
ax.XLabel.FontSize = 10.5;
ax.YLabel.FontSize = 10.5;
try
    ax.Toolbar.Visible = 'off';
catch
    % Release-dependent UIAxes property.
end
end

%% ---- Integrated from plot_boley_sci_optimized.m ----
function files = plot_boley_sci_optimized(result, out_dir)
%PLOT_BOLEY_SCI_OPTIMIZED Export SCI-ready Boley screening figures/data.
%
% Outputs:
%   Boley_parameter_analysis.pdf  vector PDF
%   Boley_parameter_analysis.tif  600 dpi TIFF
%   Boley_parameter_analysis.png  600 dpi PNG
%   Boley_parameter_data.csv      marker data
%   Boley_parameter_result.mat    complete result structure

if nargin < 2 || isempty(out_dir)
    out_dir = fullfile(pwd, 'results', 'boley_optimized');
end
if ~exist(out_dir, 'dir')
    mkdir(out_dir);
end

pdf_file = fullfile(out_dir, 'Boley_parameter_analysis.pdf');
tif_file = fullfile(out_dir, 'Boley_parameter_analysis.tif');
png_file = fullfile(out_dir, 'Boley_parameter_analysis.png');
csv_file = fullfile(out_dir, 'Boley_parameter_data.csv');
mat_file = fullfile(out_dir, 'Boley_parameter_result.mat');

c_curve = [0.80, 0.10, 0.08];
c_ref   = [0.08, 0.20, 0.75];
c_black = [0.10, 0.10, 0.10];
c_gray  = [0.45, 0.45, 0.45];
c_crit  = [0.80, 0.10, 0.75];

fig = figure('Color', 'white', ...
    'Units', 'centimeters', ...
    'Position', [2, 2, 19.0, 14.5], ...
    'PaperPositionMode', 'auto', ...
    'Renderer', 'painters', ...
    'Visible', 'off');
cleanup_obj = onCleanup(@() local_close_figure(fig)); %#ok<NASGU>

tl = tiledlayout(fig, 2, 2, ...
    'TileSpacing', 'compact', 'Padding', 'compact');

positive = result.tau_r_mark > 0;

%% (a) Boley number
ax = nexttile(tl, 1);
hold(ax, 'on');
loglog(ax, result.tau_r_dense, ...
    repmat(result.B_classical, size(result.tau_r_dense)), ...
    '--', 'Color', c_black, 'LineWidth', 1.15, ...
    'DisplayName', sprintf('Classical, B=%.3f', result.B_classical));
if abs(result.B_reference-result.B_classical) > 1e-10
    loglog(ax, result.tau_r_dense, ...
        repmat(result.B_reference, size(result.tau_r_dense)), ...
        '-.', 'Color', c_ref, 'LineWidth', 1.05, ...
        'DisplayName', sprintf('Reference, B=%.3f', result.B_reference));
end
loglog(ax, result.tau_r_dense, result.B_RSS_dense, ...
    '-', 'Color', c_curve, 'LineWidth', 1.55, ...
    'DisplayName', 'RSS screening');
loglog(ax, result.tau_r_mark(positive), result.B_RSS_mark(positive), ...
    'o', 'Color', c_curve, 'MarkerFaceColor', 'w', ...
    'MarkerSize', 4.2, 'LineWidth', 0.9, ...
    'HandleVisibility', 'off');
yline(ax, 1, ':', 'B=1', 'Color', c_gray, ...
    'HandleVisibility', 'off');
yline(ax, 10, ':', 'B=10', 'Color', c_gray, ...
    'HandleVisibility', 'off');
if isfinite(result.tau_r_crit) && result.tau_r_crit > 0 && ...
        result.tau_r_crit >= min(result.tau_r_dense) && ...
        result.tau_r_crit <= max(result.tau_r_dense)
    xline(ax, result.tau_r_crit, '--', ...
        sprintf('B_{RSS}=10, %.2f s', result.tau_r_crit), ...
        'Color', c_crit, 'LineWidth', 0.95, ...
        'HandleVisibility', 'off');
end
xlabel(ax, 'Rise time, \tau_r (s)');
ylabel(ax, 'Boley number, B');
title(ax, '(a) Boley number versus rise time');
legend(ax, 'Location', 'southeast', 'Box', 'off');
local_sci_axes(ax, true, true);
xlim(ax, [min(result.tau_r_dense), max(result.tau_r_dense)]);
hold(ax, 'off');

%% (b) DAF
ax = nexttile(tl, 2);
hold(ax, 'on');
semilogx(ax, result.tau_r_dense, ...
    repmat(result.DAF_classical, size(result.tau_r_dense)), ...
    '--', 'Color', c_ref, 'LineWidth', 1.15, ...
    'DisplayName', sprintf('Classical, %.4f', result.DAF_classical));
if abs(result.DAF_reference-result.DAF_classical) > 1e-10
    semilogx(ax, result.tau_r_dense, ...
        repmat(result.DAF_reference, size(result.tau_r_dense)), ...
        '-.', 'Color', c_black, 'LineWidth', 1.0, ...
        'DisplayName', sprintf('Reference, %.4f', result.DAF_reference));
end
semilogx(ax, result.tau_r_dense, result.DAF_RSS_dense, ...
    '-', 'Color', c_curve, 'LineWidth', 1.55, ...
    'DisplayName', 'RSS screening');
semilogx(ax, result.tau_r_mark(positive), result.DAF_RSS_mark(positive), ...
    's', 'Color', c_curve, 'MarkerFaceColor', 'w', ...
    'MarkerSize', 4.0, 'LineWidth', 0.9, ...
    'HandleVisibility', 'off');
xlabel(ax, 'Rise time, \tau_r (s)');
ylabel(ax, 'Dynamic amplification factor');
title(ax, '(b) Boley DAF screening relation');
legend(ax, 'Location', 'northeast', 'Box', 'off');
local_sci_axes(ax, true, false);
xlim(ax, [min(result.tau_r_dense), max(result.tau_r_dense)]);
y_all = [result.DAF_RSS_dense(:); result.DAF_classical; result.DAF_reference];
ylim(ax, [max(0.995, min(y_all)-0.012), max(y_all)+0.018]);
text(ax, 0.02, 0.04, 'Analytical screening; not FEM-extracted', ...
    'Units', 'normalized', 'FontName', 'Times New Roman', ...
    'FontSize', 7.2, 'Color', c_gray);
hold(ax, 'off');

%% (c) Time scales
ax = nexttile(tl, 3);
hold(ax, 'on');
loglog(ax, result.tau_r_dense, ...
    repmat(result.tau_cond, size(result.tau_r_dense)), ...
    '--', 'Color', c_black, 'LineWidth', 1.15, ...
    'DisplayName', sprintf('\tau_{cond}=%.2f s', result.tau_cond));
if abs(result.tau_base-result.tau_cond) > 1e-10
    loglog(ax, result.tau_r_dense, ...
        repmat(result.tau_base, size(result.tau_r_dense)), ...
        '-.', 'Color', c_ref, 'LineWidth', 1.0, ...
        'DisplayName', sprintf('\tau_{base}=%.2f s', result.tau_base));
end
loglog(ax, result.tau_r_dense, result.tau_RSS_dense, ...
    '-', 'Color', c_curve, 'LineWidth', 1.55, ...
    'DisplayName', '\tau_{RSS} screening');
loglog(ax, result.tau_r_mark(positive), result.tau_RSS_mark(positive), ...
    'o', 'Color', c_curve, 'MarkerFaceColor', 'w', ...
    'MarkerSize', 4.2, 'LineWidth', 0.9, ...
    'HandleVisibility', 'off');
loglog(ax, result.tau_r_dense, result.tau_r_dense, ...
    ':', 'Color', c_gray, 'LineWidth', 0.85, ...
    'DisplayName', '\tau=\tau_r');
xlabel(ax, 'Rise time, \tau_r (s)');
ylabel(ax, 'Time scale, \tau (s)');
title(ax, '(c) Reference and RSS time scales');
legend(ax, 'Location', 'northwest', 'Box', 'off');
local_sci_axes(ax, true, true);
xlim(ax, [min(result.tau_r_dense), max(result.tau_r_dense)]);
hold(ax, 'off');

%% (d) Summary
ax = nexttile(tl, 4);
axis(ax, 'off');
xlim(ax, [0, 1]);
ylim(ax, [0, 1]);
set(ax, 'Color', 'white', 'FontName', 'Times New Roman');

tau_range = [min(result.tau_RSS_dense), max(result.tau_RSS_dense)];
B_range = [min(result.B_RSS_dense), max(result.B_RSS_dense)];
DAF_range = [max(result.DAF_RSS_dense), min(result.DAF_RSS_dense)];

summary_lines = { ...
    '\bf(d) Key findings and screening summary\rm'; ...
    ''; ...
    sprintf('Structural frequency:  f_1 = %.4f Hz,  \\omega_1 = %.4f rad/s', ...
        result.f1, result.omega1); ...
    sprintf('Conduction time scale:  \\tau_{cond} = %.2f s', result.tau_cond); ...
    sprintf('Classical Boley number:  B_{classical} = %.2f', result.B_classical); ...
    sprintf('Classical DAF:  DAF_{classical} = %.4f', result.DAF_classical); ...
    ''; ...
    sprintf('Screening range:  \\tau_r = %.2g--%.2g s', ...
        min(result.tau_r_dense), max(result.tau_r_dense)); ...
    sprintf('\\tau_{RSS} range:  %.2f--%.2f s', tau_range(1), tau_range(2)); ...
    sprintf('B_{RSS} range:  %.2f--%.2f', B_range(1), B_range(2)); ...
    sprintf('DAF_{RSS} range:  %.4f--%.4f', DAF_range(1), DAF_range(2)); ...
    ''; ...
    'As rise time increases, the RSS screening time and Boley'; ...
    'number increase, whereas the Boley DAF approaches unity.'; ...
    'The RSS relation is an engineering screening approximation,'; ...
    'not a FEM-extracted or universal thermal time constant.'};

text(ax, 0.02, 0.98, summary_lines, ...
    'Units', 'normalized', ...
    'VerticalAlignment', 'top', ...
    'HorizontalAlignment', 'left', ...
    'Interpreter', 'tex', ...
    'FontName', 'Times New Roman', ...
    'FontSize', 9.0, ...
    'Color', c_black);
rectangle(ax, 'Position', [0.005, 0.01, 0.99, 0.98], ...
    'EdgeColor', c_black, 'LineWidth', 0.8);

%% Export
writetable(result.table, csv_file);
save(mat_file, 'result');

exportgraphics(fig, pdf_file, ...
    'ContentType', 'vector', 'BackgroundColor', 'white');
exportgraphics(fig, tif_file, ...
    'Resolution', 600, 'BackgroundColor', 'white');
exportgraphics(fig, png_file, ...
    'Resolution', 600, 'BackgroundColor', 'white');

files = struct('pdf', pdf_file, 'tif', tif_file, 'png', png_file, ...
    'csv', csv_file, 'mat', mat_file);
end

function local_sci_axes(ax, xlog, ylog)
set(ax, ...
    'FontName', 'Times New Roman', ...
    'FontSize', 8.5, ...
    'LineWidth', 0.8, ...
    'Box', 'on', ...
    'TickDir', 'in', ...
    'TickLength', [0.015, 0.015], ...
    'Color', 'white', ...
    'XColor', [0, 0, 0], ...
    'YColor', [0, 0, 0], ...
    'XGrid', 'on', ...
    'YGrid', 'on', ...
    'XMinorGrid', 'on', ...
    'YMinorGrid', 'on', ...
    'GridAlpha', 0.12, ...
    'MinorGridAlpha', 0.045);
if xlog
    ax.XScale = 'log';
end
if ylog
    ax.YScale = 'log';
end
ax.Title.FontName = 'Times New Roman';
ax.Title.FontSize = 9.4;
ax.Title.FontWeight = 'normal';
ax.XLabel.FontName = 'Times New Roman';
ax.YLabel.FontName = 'Times New Roman';
ax.XLabel.FontSize = 9.0;
ax.YLabel.FontSize = 9.0;
end

function local_close_figure(fig)
if ~isempty(fig) && isvalid(fig)
    close(fig);
end
end

%% ---- Integrated material-property computation (logic-fixed) ----
function result = compute_material_analysis_optimized(params, options)
%COMPUTE_MATERIAL_ANALYSIS_OPTIMIZED Property and modal screening only.
%
% The function deliberately separates three levels:
%   A. material-property audit at T_ref;
%   B. modal screening of the SAME geometry / tip attachments;
%   C. analytical Boley/RSS screening.
% It does NOT claim to run material-by-material transient TIV.
%
% Required project functions:
%   compute_material_analysis_v24.m
%   solve_structural_modes.m

if nargin < 2 || isempty(options)
    options = struct();
end

T_ref = local_option(options, 'T_ref', local_param(params,'T0',293));
include_current = logical(local_option(options, 'include_current_gui', true));
allow_extrap = logical(local_option(options, 'allow_extrapolated_modal', false));
show_extrap_values = logical(local_option(options, 'show_extrapolated_values', false));
sci_include_current = logical(local_option(options, 'sci_include_current_gui', false));

validateattributes(T_ref, {'numeric'}, {'scalar','finite','positive'}, ...
    mfilename, 'options.T_ref');

if exist('compute_material_analysis_v24', 'file') ~= 2
    error('TIV:MaterialMissingDependency', ...
        'compute_material_analysis_v24.m 未在MATLAB路径中。');
end
if exist('solve_structural_modes', 'file') ~= 2
    error('TIV:MaterialMissingModalSolver', ...
        'solve_structural_modes.m 未在MATLAB路径中。');
end

raw_opts = struct('mode', 'PROPERTY_AUDIT', ...
    'T_ref', T_ref, ...
    'T_range', [max(4, T_ref-100), T_ref+100], ...
    'n_T_points', 50);
raw = compute_material_analysis_v24(params, raw_opts);

[names, source_id] = local_names_and_sources(raw);
n = numel(names);

rho = local_numeric_field(raw, {'rho','rho_ref'}, n, NaN);
cp = local_numeric_field(raw, {'cp_ref','cp','c_ref'}, n, NaN);
E = local_numeric_field(raw, {'E_ref','E'}, n, NaN);
k = local_numeric_field(raw, {'k_ref','k'}, n, NaN);
alpha = local_numeric_field(raw, {'alpha_ref','alpha'}, n, NaN);
nu = local_numeric_field(raw, {'nu_ref','nu'}, n, 0.30);
epsilon = local_numeric_field(raw, {'epsilon_ref','epsilon'}, n, NaN);

% Fall back to the legacy audit table if direct arrays are absent.
rho = local_fill_from_table(rho, raw, 4, 1.0);
cp = local_fill_from_table(cp, raw, 5, 1.0);
E = local_fill_from_table(E, raw, 6, 1e9);
k = local_fill_from_table(k, raw, 7, 1.0);
alpha = local_fill_from_table(alpha, raw, 8, 1e-6);

% Normalize possible GPa / microstrain units returned by legacy cards.
finite_E = E(isfinite(E));
if ~isempty(finite_E) && median(abs(finite_E)) < 1e6
    E = E*1e9;
end
finite_alpha = alpha(isfinite(alpha));
if ~isempty(finite_alpha) && median(abs(finite_alpha)) > 1e-3
    alpha = alpha*1e-6;
end

if isfield(raw, 'a_ref')
    thermal_diffusivity = local_pad_numeric(raw.a_ref, n, NaN);
else
    thermal_diffusivity = nan(n,1);
end
if isfield(raw, 'sm_ref')
    specific_modulus = local_pad_numeric(raw.sm_ref, n, NaN);
else
    specific_modulus = nan(n,1);
end

isotropic = local_logical_field(raw, 'mat_iso', n, true);
source_verified = local_logical_field(raw, 'mat_pub', n, false);
extrapolated = false(n,1);
if isfield(raw, 'extrapolated') && ~isempty(raw.extrapolated)
    ex = logical(raw.extrapolated);
    if isvector(ex)
        extrapolated(1:min(n,numel(ex))) = ex(1:min(n,numel(ex)));
    else
        extrapolated(1:min(n,size(ex,1))) = any(ex(1:min(n,size(ex,1)),:),2);
    end
end
legacy_status = local_text_column(raw, 14, n);
legacy_warning = local_text_column(raw, 15, n);

for i = 1:n
    if ~isfinite(thermal_diffusivity(i)) && ...
            all(isfinite([k(i), rho(i), cp(i)])) && rho(i)>0 && cp(i)>0
        thermal_diffusivity(i) = k(i)/(rho(i)*cp(i));
    end
    if ~isfinite(specific_modulus(i)) && ...
            all(isfinite([E(i), rho(i)])) && rho(i)>0
        specific_modulus(i) = E(i)/rho(i);
    end
end

% Add current GUI data as a separately labelled, unverified user card.
if include_current
    names{end+1,1} = 'Current GUI input';
    source_id{end+1,1} = 'USER_INPUT';
    rho(end+1,1) = local_param(params, 'rho', NaN);
    cp(end+1,1) = local_param(params, 'c', NaN);
    E(end+1,1) = local_param(params, 'E', NaN);
    k(end+1,1) = local_param(params, 'k', NaN);
    alpha(end+1,1) = local_param(params, 'alpha', NaN);
    nu(end+1,1) = local_param(params, 'nu', 0.30);
    epsilon(end+1,1) = local_param(params, 'epsilon', NaN);
    isotropic(end+1,1) = true;
    source_verified(end+1,1) = false;
    extrapolated(end+1,1) = false;
    legacy_status{end+1,1} = 'USER_INPUT';
    legacy_warning{end+1,1} = '发表前必须补充可追溯材料来源、牌号、状态和有效温区。';
    if all(isfinite([rho(end), cp(end), k(end)])) && rho(end)>0 && cp(end)>0
        thermal_diffusivity(end+1,1) = k(end)/(rho(end)*cp(end));
    else
        thermal_diffusivity(end+1,1) = NaN;
    end
    if all(isfinite([E(end),rho(end)])) && rho(end)>0
        specific_modulus(end+1,1) = E(end)/rho(end);
    else
        specific_modulus(end+1,1) = NaN;
    end
end

n = numel(names);
rho = local_pad_numeric(rho,n,NaN);
cp = local_pad_numeric(cp,n,NaN);
E = local_pad_numeric(E,n,NaN);
k = local_pad_numeric(k,n,NaN);
alpha = local_pad_numeric(alpha,n,NaN);
nu = local_pad_numeric(nu,n,0.30);
epsilon = local_pad_numeric(epsilon,n,NaN);
thermal_diffusivity = local_pad_numeric(thermal_diffusivity,n,NaN);
specific_modulus = local_pad_numeric(specific_modulus,n,NaN);
isotropic = local_pad_logical(isotropic,n,true);
source_verified = local_pad_logical(source_verified,n,false);
extrapolated = local_pad_logical(extrapolated,n,false);
legacy_status = local_pad_cell(legacy_status,n,'');
legacy_warning = local_pad_cell(legacy_warning,n,'');
source_id = local_pad_cell(source_id,n,'UNSPECIFIED');
is_user_input = strcmpi(source_id,'USER_INPUT');

screening_status = repmat({''},n,1);
warning_text = repmat({''},n,1);
property_complete = false(n,1);
modal_eligible = false(n,1);
modal_attempted = false(n,1);
modal_valid = false(n,1);
f1 = nan(n,1);           % attached (Mtip, Jtip from GUI)
f1_bare = nan(n,1);      % bare beam (Mtip=0, Jtip=0)
freq_drop_pct = nan(n,1);
attachment_dominated = false(n,1);
modal_message = repmat({''},n,1);

for i = 1:n
    property_complete(i) = all(isfinite([rho(i), cp(i), E(i), k(i), alpha(i), nu(i)])) ...
        && rho(i)>0 && cp(i)>0 && E(i)>0 && k(i)>0;

    % Convert every name/status entry to one scalar string before using
    % short-circuit logical operators.  This also protects against legacy
    % tables that may return nested cells or string arrays.
    lname = lower(local_scalar_text(names{i}));
    lstat = lower(local_scalar_text(legacy_status{i}));
    is_composite = contains(lname,'cfrp') || ...
        contains(lname,'composite') || ~isotropic(i);
    missing_declared = contains(lstat,'missing') || contains(lstat,'n/a');

    if is_composite
        screening_status{i} = 'REQUIRES_CLT';
        warning_text{i} = '各向异性材料必须转入CLT/复合梁模型；不得按单一各向同性E、alpha和k直接排名。';
    elseif ~property_complete(i) || missing_declared
        screening_status{i} = 'MISSING_DATA';
        warning_text{i} = '材料卡缺少rho、cp、E、k、alpha或nu；缺失值保持NaN。';
    elseif extrapolated(i)
        screening_status{i} = 'EXTRAPOLATED';
        warning_text{i} = '参考温度超出当前材料卡有效温区；默认不进入模态筛查。';
    elseif is_user_input(i)
        screening_status{i} = 'USER_CONSTANTS_APPLIED_AT_TREF';
        warning_text{i} = ['当前GUI常数被直接应用于Tref；这不等于已验证的低温/高温材料属性，' ...
            '发表前必须补充可追溯来源及有效温区。'];
    elseif source_verified(i)
        screening_status{i} = 'VERIFIED_OR_PROJECT_CARD';
        warning_text{i} = legacy_warning{i};
    else
        screening_status{i} = 'PARTIAL_OR_ESTIMATED';
        warning_text{i} = legacy_warning{i};
    end

    if isempty(warning_text{i})
        warning_text{i} = legacy_warning{i};
    end

    modal_eligible(i) = isotropic(i) && property_complete(i) && ...
        ~strcmp(screening_status{i},'REQUIRES_CLT') && ...
        ~strcmp(screening_status{i},'MISSING_DATA') && ...
        (~extrapolated(i) || allow_extrap);

    if modal_eligible(i)
        modal_attempted(i) = true;
        ps = params;
        ps.E = E(i); ps.rho = rho(i); ps.c = cp(i);
        ps.k = k(i); ps.alpha = alpha(i); ps.nu = nu(i);
        ps.G = E(i)/(2*(1+nu(i)));
        if isfinite(epsilon(i)), ps.epsilon = epsilon(i); end
        try
            % Bare beam (Mtip=0, Jtip=0)
            ps_bare = ps; ps_bare.Mtip = 0; ps_bare.Jtip = 0;
            modal_bare = solve_structural_modes(ps_bare);
            if isfield(modal_bare,'frequencies') && ~isempty(modal_bare.frequencies) ...
                    && isfinite(modal_bare.frequencies(1)) && modal_bare.frequencies(1)>0
                f1_bare(i) = modal_bare.frequencies(1);
            end
            % Attached (GUI Mtip, Jtip)
            modal_att = solve_structural_modes(ps);
            if isfield(modal_att,'frequencies') && ~isempty(modal_att.frequencies) ...
                    && isfinite(modal_att.frequencies(1)) && modal_att.frequencies(1)>0
                f1(i) = modal_att.frequencies(1);
                modal_valid(i) = true;
                modal_message{i} = 'OK';
                if isfinite(f1_bare(i)) && f1_bare(i) > 0
                    freq_drop_pct(i) = (f1_bare(i) - f1(i)) / f1_bare(i) * 100;
                end
            else
                modal_message{i} = 'Modal solver returned no positive finite f1.';
            end
        catch ME
            modal_message{i} = ME.message;
        end
    else
        modal_message{i} = 'Not evaluated under current audit rules.';
    end
end
attachment_dominated = isfinite(f1_bare) & isfinite(f1) & f1_bare > 0 & ...
    (f1_bare - f1) ./ f1_bare > 0.5;

% Derived isotropic indicators are not defined for CLT-required or missing
% cards.  Preserve raw E/k/etc. in the full export, but do not construct
% misleading isotropic thermal diffusivity, specific modulus, thermal time,
% Boley number, or DAF for those cards.
derived_property_valid = isotropic & property_complete & ...
    ~strcmp(screening_status,'REQUIRES_CLT') & ...
    ~strcmp(screening_status,'MISSING_DATA');
thermal_diffusivity_raw_card = thermal_diffusivity;
specific_modulus_raw_card = specific_modulus;
thermal_diffusivity(~derived_property_valid) = NaN;
specific_modulus(~derived_property_valid) = NaN;

% A cross-material ranking is permitted only when at least two independent,
% source-verified, in-range, isotropic cards are available. User constants,
% extrapolated cards, estimated cards, CLT cards, and missing cards are not
% allowed to determine a published ranking.
validated_property_mask = derived_property_valid & source_verified & ...
    ~extrapolated & ~is_user_input & ...
    strcmp(screening_status,'VERIFIED_OR_PROJECT_CARD');
n_validated_property_cards = sum(validated_property_mask);
comparison_available = n_validated_property_cards >= 2;
validated_modal_mask = validated_property_mask & modal_valid;
modal_comparison_available = sum(validated_modal_mask) >= 2;

% Geometry / inertia diagnostics.  These quantities explain why E/rho may
% not predict f1 when a large tip mass or rotational inertia is present.
L = local_param(params,'l',NaN);
D = local_param(params,'d',NaN);
twall = local_param(params,'thick',NaN);
A = local_param(params,'A',NaN);
if ~(isfinite(A) && A>0) && all(isfinite([D,twall])) && D>0 && twall>0
    Di = max(D-2*twall,0);
    A = pi/4*(D^2-Di^2);
end
Mtip = local_param(params,'Mtip',0);
Jtip = local_param(params,'Jtip',0);
beam_mass = nan(n,1);
Mtip_mbeam = nan(n,1);
Jtip_Jbeam = nan(n,1);
if all(isfinite([L,A])) && L>0 && A>0
    beam_mass = rho*A*L;
    idx = isfinite(beam_mass) & beam_mass>0;
    Mtip_mbeam(idx) = Mtip ./ beam_mass(idx);
    Jbeam_root = beam_mass*L^2/3;
    idxJ = isfinite(Jbeam_root) & Jbeam_root>0;
    Jtip_Jbeam(idxJ) = Jtip ./ Jbeam_root(idxJ);
end

valid_inertia = Jtip_Jbeam(modal_valid & isfinite(Jtip_Jbeam));
if isempty(valid_inertia)
    frequency_control_regime = 'UNDETERMINED';
elseif median(valid_inertia) >= 10
    frequency_control_regime = 'TIP_ROTATIONAL_INERTIA_DOMINATED';
elseif median(valid_inertia) >= 1
    frequency_control_regime = 'TIP_INERTIA_SIGNIFICANT';
else
    frequency_control_regime = 'DISTRIBUTED_MASS_RELEVANT';
end

% Thin circular tube thermal-diffusion screening time.
R = D/2;
tau_cond = nan(n,1);
if isfinite(R) && R>0
    idx = isfinite(thermal_diffusivity) & thermal_diffusivity>0;
    tau_cond(idx) = R^2 ./ thermal_diffusivity(idx);
end

omega1 = 2*pi*f1;
B_classical = omega1 .* tau_cond;
if isfield(params,'heat_flux_mode') && strcmpi(params.heat_flux_mode,'constant')
    tau_r_current = 0;
else
    tau_r_current = local_param(params,'heat_flux_rise_time',NaN);
end
if ~isfinite(tau_r_current) || tau_r_current < 0
    tau_r_current = NaN;
end

tau_RSS_current = nan(n,1);
B_RSS_current = nan(n,1);
DAF_RSS = nan(n,1);
if isfinite(tau_r_current)
    tau_RSS_current = sqrt(tau_cond.^2 + tau_r_current.^2);
    B_RSS_current = omega1 .* tau_RSS_current;
    DAF_RSS = 1 + 1./sqrt(1 + B_RSS_current.^2);
end

region = repmat({'N/A'},n,1);
for i = 1:n
    if isfinite(B_RSS_current(i))
        [region{i}, ~] = classify_boley_screening_region(B_RSS_current(i));
    end
end

% Identify whether the GUI card is nearly the same as an existing database
% card.  It remains visible in the GUI, but is hidden from the SCI figure by
% default to avoid duplicated categories.
near_duplicate_of = repmat({''},n,1);
user_idx = find(is_user_input,1,'first');
if ~isempty(user_idx)
    candidates = find(~is_user_input & property_complete);
    best_score = inf; best_i = [];
    p_user = [rho(user_idx),cp(user_idx),E(user_idx),k(user_idx),alpha(user_idx)];
    for j = candidates(:)'
        p_j = [rho(j),cp(j),E(j),k(j),alpha(j)];
        rel = abs(p_user-p_j)./max(abs(p_j),eps);
        score = max(rel);
        if score < best_score
            best_score = score; best_i = j;
        end
    end
    if ~isempty(best_i) && best_score <= 0.05
        near_duplicate_of{user_idx} = names{best_i};
        warning_text{user_idx} = sprintf('%s 与“%s”的主要属性最大相对差约%.1f%%；SCI图默认不重复显示GUI输入。', ...
            warning_text{user_idx}, names{best_i}, 100*best_score);
    end
end

% SCI plot mask: by default omit current GUI input, but never invent values
% for missing / CLT / unevaluated entries.
sci_plot_mask = true(n,1);
if ~sci_include_current
    sci_plot_mask(is_user_input) = false;
end

% Numerical consistency audit.
audit = struct();
audit.primary_properties_positive = all(rho(isfinite(rho))>0) && ...
    all(cp(isfinite(cp))>0) && all(E(isfinite(E))>0) && all(k(isfinite(k))>0);
audit.diffusivity_positive = all(thermal_diffusivity(isfinite(thermal_diffusivity))>0);
audit.modal_positive = all(f1(isfinite(f1))>0);
audit.no_modal_for_clt = all(~modal_valid(strcmp(screening_status,'REQUIRES_CLT')));
audit.no_modal_for_missing = all(~modal_valid(strcmp(screening_status,'MISSING_DATA')));
audit.no_modal_for_extrapolated_when_disabled = allow_extrap || ...
    all(~modal_valid(extrapolated));
audit.no_isotropic_derived_for_clt = all(~isfinite(thermal_diffusivity( ...
    strcmp(screening_status,'REQUIRES_CLT')))) && ...
    all(~isfinite(specific_modulus(strcmp(screening_status,'REQUIRES_CLT'))));
audit.no_isotropic_timescale_for_clt = true; % checked after tau_cond construction below
audit.rss_identity = all(abs(B_RSS_current(isfinite(B_RSS_current)) - ...
    omega1(isfinite(B_RSS_current)).*tau_RSS_current(isfinite(B_RSS_current))) < 1e-10);
audit.no_isotropic_timescale_for_clt = all(~isfinite(tau_cond( ...
    strcmp(screening_status,'REQUIRES_CLT')))) && ...
    all(~isfinite(B_classical(strcmp(screening_status,'REQUIRES_CLT')))) && ...
    all(~isfinite(B_RSS_current(strcmp(screening_status,'REQUIRES_CLT'))));
audit.passed = audit.primary_properties_positive && audit.diffusivity_positive && ...
    audit.modal_positive && audit.no_modal_for_clt && audit.no_modal_for_missing && ...
    audit.no_modal_for_extrapolated_when_disabled && ...
    audit.no_isotropic_derived_for_clt && audit.no_isotropic_timescale_for_clt && ...
    audit.rss_identity;

T = table(string(names), string(source_id), repmat(T_ref,n,1), ...
    rho, cp, E/1e9, k, alpha*1e6, thermal_diffusivity, ...
    specific_modulus/1e6, thermal_diffusivity_raw_card, ...
    specific_modulus_raw_card/1e6, f1, beam_mass, Mtip_mbeam, Jtip_Jbeam, ...
    tau_cond, B_classical, B_RSS_current, DAF_RSS, ...
    string(screening_status), source_verified, extrapolated, ...
    validated_property_mask, modal_valid, string(near_duplicate_of), ...
    string(warning_text), ...
    'VariableNames', {'Material','Source','Tref_K','rho_kg_m3', ...
    'cp_J_kgK','E_GPa','k_W_mK','alpha_uK','a_m2_s', ...
    'E_rho_Mm2_s2','a_raw_card_m2_s','E_rho_raw_card_Mm2_s2', ...
    'f1_Hz','beam_mass_kg','Mtip_mbeam','Jtip_Jbeam','tau_cond_s', ...
    'B_classical','B_RSS_current','DAF_RSS','Status','SourceVerified', ...
    'ExtrapolatedAtTref','ValidatedForComparison','ModalValid', ...
    'NearDuplicateOf','Warning'});

modal_status = repmat({''},n,1);
for i = 1:n
    if modal_valid(i)
        modal_status{i} = 'VALID';
    elseif modal_attempted(i)
        modal_status{i} = 'FAILED';
    else
        modal_status{i} = 'NOT RUN';
    end
end
alpha_screening = alpha;
alpha_screening(~derived_property_valid) = NaN;
display_table = table(string(names), string(source_id), repmat(T_ref,n,1), ...
    string(screening_status), thermal_diffusivity, alpha_screening*1e6, ...
    specific_modulus/1e6, f1, string(modal_status), ...
    'VariableNames', {'Material','Source','Tref_K','DataValidity', ...
    'a_m2_s','alpha_uK','E_rho_Mm2_s2','f1_Hz','ModalStatus'});

summary_cn = local_summary(names, screening_status, warning_text, ...
    thermal_diffusivity, alpha, specific_modulus, f1, tau_cond, ...
    B_classical, B_RSS_current, DAF_RSS, tau_r_current, ...
    extrapolated, modal_valid, allow_extrap, show_extrap_values, audit, T_ref, ...
    local_param(params,'T0',NaN), frequency_control_regime, ...
    Jtip_Jbeam, near_duplicate_of, is_user_input, validated_property_mask, ...
    validated_modal_mask, comparison_available, modal_comparison_available);

transient_options = struct('mode','TIV_RESPONSE_COMPARISON','T_ref',T_ref);
transient = compute_material_analysis_v24(params, transient_options);
summary_cn = [summary_cn; {''}; transient.summary_cn(:)];

result = struct();
result.analysis_level = 'PROPERTY_MODAL_AND_1D_TRANSIENT_COMPARISON';
result.T_ref = T_ref;
result.T0_gui = local_param(params,'T0',NaN);
result.tau_r_current = tau_r_current;
result.names = names;
result.source_id = source_id;
result.is_user_input = is_user_input;
result.sci_plot_mask = sci_plot_mask;
result.show_extrapolated_values = show_extrap_values;
result.validated_property_mask = validated_property_mask;
result.validated_modal_mask = validated_modal_mask;
result.n_validated_property_cards = n_validated_property_cards;
result.comparison_available = comparison_available;
result.modal_comparison_available = modal_comparison_available;
result.derived_property_valid = derived_property_valid;
result.rho = rho;
result.cp = cp;
result.E = E;
result.k = k;
result.alpha = alpha;
result.alpha_screening = alpha_screening;
result.nu = nu;
result.epsilon = epsilon;
result.thermal_diffusivity = thermal_diffusivity;
result.specific_modulus = specific_modulus;
result.thermal_diffusivity_raw_card = thermal_diffusivity_raw_card;
result.specific_modulus_raw_card = specific_modulus_raw_card;
result.isotropic = isotropic;
result.source_verified = source_verified;
result.extrapolated_at_Tref = extrapolated;
result.screening_status = screening_status;
result.requires_clt = strcmp(screening_status, 'REQUIRES_CLT');
result.warning_text = warning_text;
result.near_duplicate_of = near_duplicate_of;
result.property_complete = property_complete;
result.modal_eligible = modal_eligible;
result.modal_attempted = modal_attempted;
result.modal_valid = modal_valid;
result.modal_message = modal_message;
result.f1 = f1;
result.f1_bare = f1_bare;
result.freq_drop_pct = freq_drop_pct;
result.attachment_dominated = attachment_dominated;
result.beam_mass = beam_mass;
result.Mtip_mbeam = Mtip_mbeam;
result.Jtip_Jbeam = Jtip_Jbeam;
result.frequency_control_regime = frequency_control_regime;
result.tau_cond = tau_cond;
result.B_classical = B_classical;
result.tau_RSS_current = tau_RSS_current;
result.B_RSS_current = B_RSS_current;
result.DAF_RSS = DAF_RSS;
result.region = region;
result.table = T;
result.display_table = display_table;
result.summary_cn = summary_cn;
result.audit = audit;
result.raw_v24 = raw;
result.transient = transient;
end

function summary = local_summary(names, status, warnings, a, alpha, sm, f1, ...
    tau, Bc, Brss, daf, tau_r, extrap, modal_valid, allow_extrap, ...
    show_extrap_values, audit, T_ref, T0_gui, freq_regime, Jratio, ...
    near_duplicate_of, is_user_input, validated_property_mask, ...
    validated_modal_mask, comparison_available, modal_comparison_available)
summary = { ...
    '===== 材料属性分析：理论与数据有效性审计结论 ====='; ...
    sprintf('请求参考温度 Tref = %.1f K；GUI初始温度 T0 = %.1f K；当前热流上升时间 tau_r = %.3f s。', ...
        T_ref, T0_gui, tau_r); ...
    '本页面仅执行材料卡审计、同一结构/末端附件下的模态筛查，以及解析Boley/RSS筛查；未运行材料间瞬态TIV。'; ...
    '热扩散率、CTE和比模量均是单项指标，不能单独决定热弯矩、动态位移或材料TIV优劣。'; ...
    '用户GUI输入被视为温度无关常数直接应用于Tref，不等同于已验证的Tref材料属性。'};

if isfinite(T0_gui) && abs(T_ref-T0_gui) > max(1,0.01*abs(T0_gui))
    summary{end+1,1} = '警告：Tref与GUI初温不一致；该结果属于独立材料卡审计，不能直接替代当前实际工况。';
else
    summary{end+1,1} = '参考温度已与GUI初温保持一致，但数据库材料仍必须分别满足其有效温区要求。';
end

n_valid = sum(validated_property_mask);
if comparison_available
    summary{end+1,1} = sprintf('跨材料排序许可：是。共有%d种独立、可追溯、处于有效温区的各向同性材料卡。', n_valid);
else
    summary{end+1,1} = sprintf(['跨材料排序许可：否。只有%d种满足“来源可追溯+温区有效+各向同性+非用户常数”的材料卡；' ...
        '少于2种，因此不生成最佳材料或属性高低排名。'], n_valid);
end

if show_extrap_values
    summary{end+1,1} = '外推显示状态：开启。外推点仅用于敏感性观察，以空心标记显示，不属于验证数据。';
else
    summary{end+1,1} = '外推显示状态：关闭。超出有效温区的材料只标注Outside range，不在图中显示数值点。';
end

switch freq_regime
    case 'TIP_ROTATIONAL_INERTIA_DOMINATED'
        summary{end+1,1} = '频率控制判定：末端转动惯量主导（典型Jtip/Jbeam >= 10）；f1不应由E/rho直接推断。';
    case 'TIP_INERTIA_SIGNIFICANT'
        summary{end+1,1} = '频率控制判定：末端惯量显著；E/rho与f1仅具有有限相关性。';
    case 'DISTRIBUTED_MASS_RELEVANT'
        summary{end+1,1} = '频率控制判定：梁分布质量仍重要；E/rho可作为趋势指标，但不能替代统一模态求解。';
    otherwise
        summary{end+1,1} = '频率控制判定：因有效模态或惯量数据不足，暂无法判断。';
end

jr = Jratio(isfinite(Jratio) & modal_valid);
if ~isempty(jr)
    summary{end+1,1} = sprintf('已计算模态条目的Jtip/Jbeam范围：%.2f–%.2f。',min(jr),max(jr));
end

% Only validated in-range independent cards may determine material rankings.
if comparison_available
    idx = find(validated_property_mask & isfinite(a));
    if numel(idx)>=2
        [v,j] = max(a(idx)); i = idx(j);
        summary{end+1,1} = sprintf('有效材料卡中热扩散率最高：%s，a=%.3e m^2/s；这仍不是“最小TIV”的充分条件。', names{i}, v);
    end
    idx = find(validated_property_mask & isfinite(alpha));
    if numel(idx)>=2
        [v,j] = min(abs(alpha(idx))); i = idx(j);
        summary{end+1,1} = sprintf('有效材料卡中|CTE|最小：%s，|alpha|=%.3f×10^{-6} K^{-1}。', names{i}, abs(v)*1e6);
    end
    idx = find(validated_property_mask & isfinite(sm));
    if numel(idx)>=2
        [v,j] = max(sm(idx)); i = idx(j);
        summary{end+1,1} = sprintf('有效材料卡中比模量最高：%s，E/rho=%.3f×10^6 m^2/s^2。', names{i}, v/1e6);
    end
else
    summary{end+1,1} = '由于有效可比较材料少于2种，本次不输出热扩散率、CTE或比模量的跨材料极值结论。';
end

if modal_comparison_available
    idx = find(validated_modal_mask & isfinite(f1));
    [v,j] = max(f1(idx)); i = idx(j);
    summary{end+1,1} = sprintf('有效材料卡中，当前结构及末端附件下最高f1：%s，%.5f Hz。', names{i}, v);
    idx = find(validated_modal_mask & isfinite(Bc));
    if numel(idx)>=2
        vals=Bc(idx); [vmin,jmin]=min(vals); [vmax,jmax]=max(vals);
        summary{end+1,1} = sprintf('有效材料经典Boley数范围：%.3f (%s) 至 %.3f (%s)。', ...
            vmin,names{idx(jmin)},vmax,names{idx(jmax)});
    end
    idx = find(validated_modal_mask & isfinite(Brss));
    if numel(idx)>=2
        vals=Brss(idx); [vmin,jmin]=min(vals); [vmax,jmax]=max(vals);
        summary{end+1,1} = sprintf('当前tau_r下有效材料B_RSS范围：%.3f (%s) 至 %.3f (%s)；DAF_RSS仅为解析筛查量。', ...
            vmin,names{idx(jmin)},vmax,names{idx(jmax)});
    end
else
    summary{end+1,1} = '有效材料模态结果少于2种，因此不进行f1、Boley数或DAF的跨材料排序。';
end

% Report the user-defined card separately without treating it as validation.
uidx = find(is_user_input,1,'first');
if ~isempty(uidx)
    if isfinite(f1(uidx))
        summary{end+1,1} = sprintf(['用户常数卡单独结果：f1=%.5f Hz，tau_cond=%.4f s，' ...
            'B_classical=%.4f，B_RSS=%.4f，DAF_RSS=%.4f；这些值不是数据库验证结果。'], ...
            f1(uidx),tau(uidx),Bc(uidx),Brss(uidx),daf(uidx));
    else
        summary{end+1,1} = '用户常数卡未得到有效模态结果；不得用其替代经过温度验证的材料卡。';
    end
end

summary{end+1,1} = sprintf('数据状态：外推%d项；需CLT%d项；缺失%d项；成功模态%d项。', ...
    sum(extrap), sum(strcmp(status,'REQUIRES_CLT')), ...
    sum(strcmp(status,'MISSING_DATA')), sum(modal_valid));
if allow_extrap
    summary{end+1,1} = '警告：本次允许外推属性进入模态筛查，只能作为敏感性试算，不得进入验证排名。';
else
    summary{end+1,1} = '外推属性默认不参与f1/Boley筛查。';
end
if any(strcmp(status,'REQUIRES_CLT'))
    summary{end+1,1} = ['CFRP/复合材料必须使用正交各向异性单层卡、铺层及CLT/复合梁模型；' ...
        '其各向同性热扩散率、比模量、tau_cond和Boley派生量已设为NaN。'];
end
if any(strcmp(status,'MISSING_DATA'))
    summary{end+1,1} = '缺失数据保持NaN；图中只显示N/A，不绘制接近零的假数据点。';
end
nd = find(~cellfun(@isempty,near_duplicate_of));
if ~isempty(nd)
    summary{end+1,1} = sprintf('GUI输入与“%s”近似重复；SCI图默认隐藏GUI输入，GUI审计表仍保留。', near_duplicate_of{nd(1)});
end
summary{end+1,1} = sprintf('数值审计：%s。', mat_compute_local_pass_text(audit.passed));
summary{end+1,1} = ['最终材料优劣必须比较各材料独立瞬态温度场、热弯矩、准静态位移和动态位移；' ...
    '本页面不能替代瞬态TIV。'];

uw = unique(string(warnings));
uw = uw(strlength(strtrim(uw))>0);
if ~isempty(uw)
    summary{end+1,1} = sprintf('主要警告示例：%s', char(uw(1)));
end
end

function txt = mat_compute_local_pass_text(tf)
if tf, txt = '通过'; else, txt = '未通过'; end
end

function [names, sources] = local_names_and_sources(raw)
if isfield(raw,'mat_defs') && ~isempty(raw.mat_defs)
    md = raw.mat_defs;
    if size(md,2)>=2
        names = cellstr(string(md(:,2)));
        sources = cellstr(string(md(:,1)));
    else
        names = cellstr(string(md(:,1)));
        sources = repmat({'PROJECT_CARD'},numel(names),1);
    end
elseif isfield(raw,'names')
    names = cellstr(string(raw.names(:)));
    sources = repmat({'PROJECT_CARD'},numel(names),1);
else
    if isfield(raw,'rho'), n = numel(raw.rho); else, n = 0; end
    names = arrayfun(@(i)sprintf('Material %d',i),(1:n)', 'UniformOutput',false);
    sources = repmat({'PROJECT_CARD'},n,1);
end
end

function out = local_numeric_field(s, candidates, n, default)
out = repmat(default,n,1);
for kk = 1:numel(candidates)
    if isfield(s,candidates{kk}) && ~isempty(s.(candidates{kk}))
        out = local_pad_numeric(s.(candidates{kk}),n,default);
        return;
    end
end
end

function out = local_logical_field(s, field, n, default)
if isfield(s,field) && ~isempty(s.(field))
    out = local_pad_logical(s.(field),n,default);
else
    out = repmat(logical(default),n,1);
end
end

function out = local_fill_from_table(out, raw, col, scale)
if ~isfield(raw,'table') || isempty(raw.table), return; end
n = numel(out);
vals = local_table_numeric(raw.table,col,n)*scale;
mask = ~isfinite(out) & isfinite(vals);
out(mask) = vals(mask);
end

function vals = local_table_numeric(T,col,n)
vals = nan(n,1);
try
    if istable(T)
        if width(T) < col, return; end
        c = T{:,col};
    else
        if size(T,2) < col, return; end
        c = T(:,col);
    end
    for ii=1:min(n,numel(c))
        if iscell(c), v=c{ii}; else, v=c(ii); end
        if isnumeric(v) && isscalar(v)
            vals(ii)=double(v);
        else
            vals(ii)=str2double(string(v));
        end
    end
catch
end
end

function vals = local_text_column(raw,col,n)
vals = repmat({''},n,1);
if ~isfield(raw,'table') || isempty(raw.table), return; end
try
    T=raw.table;
    if istable(T)
        if width(T)<col, return; end
        c=T{:,col};
    else
        if size(T,2)<col, return; end
        c=T(:,col);
    end
    for ii=1:min(n,numel(c))
        if iscell(c), v=c{ii}; else, v=c(ii); end
        vals{ii}=char(string(v));
    end
catch
end
end

function v = local_option(s,name,default)
if isfield(s,name) && ~isempty(s.(name)), v=s.(name); else, v=default; end
end

function v = local_param(s,name,default)
if isfield(s,name) && ~isempty(s.(name)), v=s.(name); else, v=default; end
end

function out = local_pad_numeric(v,n,default)
out = repmat(default,n,1);
if isempty(v), return; end
v = double(v(:));
out(1:min(n,numel(v))) = v(1:min(n,numel(v)));
end

function out = local_pad_logical(v,n,default)
out = repmat(logical(default),n,1);
if isempty(v), return; end
v = logical(v(:));
out(1:min(n,numel(v))) = v(1:min(n,numel(v)));
end

function out = local_pad_cell(v,n,default)
out = repmat({default},n,1);
if isempty(v), return; end
v = cellstr(string(v(:)));
out(1:min(n,numel(v))) = v(1:min(n,numel(v)));
end

function txt = local_scalar_text(value)
%LOCAL_SCALAR_TEXT Convert arbitrary legacy text data to one string scalar.
% Short-circuit operators && and || require scalar logical operands.  A
% nested cell/string array passed to CONTAINS can otherwise create a
% logical array.  Joining all entries preserves status keywords while
% guaranteeing one scalar result.
try
    s = string(value);
    if isempty(s)
        txt = "";
    else
        s = s(:).';
        txt = strjoin(s, " ");
    end
catch
    txt = "";
end
end

%% ---- Integrated material GUI rendering (logic-fixed) ----
function render_material_gui_optimized(result, ax_a, ax_alpha, ax_sm, ...
    ax_f1, result_table, detail_text, varargin)
% Render numeric values only. Missing / CLT / unevaluated cases are shown as
% text annotations, never as artificial near-zero data points.

mat_gui_local_plot(ax_a, result, result.thermal_diffusivity, ...
    sprintf('(a) Thermal Diffusivity Screening at T_{ref}=%.1f K',result.T_ref), ...
    'a = k/(\rho c_p) (m^2 s^{-1})', true, '%.3g', false);

mat_gui_local_plot(ax_alpha, result, result.alpha*1e6, ...
    sprintf('(b) CTE Screening at T_{ref}=%.1f K',result.T_ref), ...
    '\alpha (10^{-6} K^{-1})', false, '%.3g', true);
yline(ax_alpha,0,'-','Color',[0.35 0.35 0.35], ...
    'LineWidth',0.8,'HandleVisibility','off');

mat_gui_local_plot(ax_sm, result, result.specific_modulus/1e6, ...
    '(c) Specific Modulus (Material Index Only)', ...
    'E/\rho (10^6 m^2 s^{-2})', false, '%.3g', false);

mat_gui_local_plot(ax_f1, result, result.f1, ...
    '(d) Fundamental Frequency with Current Tip Attachments', ...
    'f_1 (Hz)', false, '%.4f', false);

if isfield(result,'transient') && result.transient.has_FEM
    result_table.Data = local_uitable_safe_data(result.transient.table);
    result_table.ColumnName = result.transient.table_headers;
    result_table.ColumnWidth = 'auto';
    display_T = [];
elseif isfield(result,'display_table') && istable(result.display_table)
    display_T = result.display_table;
elseif istable(result.table)
    display_T = result.table;
else
    display_T = [];
end
if istable(display_T)
    % A UITable whose Data is a cell array accepts only numeric, logical,
    % or character values. TABLE2CELL preserves string/categorical/datetime
    % scalars, which causes a runtime error for Material, Source, Status,
    % Warning, and similar text columns. Convert every table element to a
    % UITable-safe scalar while preserving numeric values and NaN.
    result_table.Data = local_table_to_uitable_cell(display_T);
    result_table.ColumnName = cellstr(string(display_T.Properties.VariableNames));
elseif ~(isfield(result,'transient') && result.transient.has_FEM)
    result_table.Data = local_uitable_safe_data(result.table);
end
try, result_table.RowName = []; catch, end
detail_text.Value = cellstr(string(result.summary_cn));
end

function data = local_table_to_uitable_cell(T)
%LOCAL_TABLE_TO_UITABLE_CELL Convert a MATLAB table to legacy-safe UITable data.
% The returned cell array contains only numeric scalars, logical scalars,
% and character vectors. This is compatible with UITable across MATLAB
% releases and avoids string/categorical/datetime assignment failures.
raw = table2cell(T);
data = cell(size(raw));
for r = 1:size(raw,1)
    for c = 1:size(raw,2)
        data{r,c} = local_uitable_safe_scalar(raw{r,c});
    end
end
end

function data = local_uitable_safe_data(value)
%LOCAL_UITABLE_SAFE_DATA Sanitize non-table data before assigning UITable.Data.
if isnumeric(value) || islogical(value)
    data = value;
elseif iscell(value)
    data = cell(size(value));
    for k = 1:numel(value)
        data{k} = local_uitable_safe_scalar(value{k});
    end
elseif isstring(value) || iscategorical(value)
    data = cellstr(string(value));
elseif ischar(value)
    data = value;
else
    data = {local_uitable_safe_scalar(value)};
end
end

function out = local_uitable_safe_scalar(value)
%LOCAL_UITABLE_SAFE_SCALAR Return one value accepted in a UITable cell.
if isempty(value)
    out = '';
    return;
end

if isnumeric(value)
    if isscalar(value)
        out = value;
    else
        out = mat2str(value);
    end
    return;
end

if islogical(value)
    if isscalar(value)
        out = value;
    else
        out = mat2str(value);
    end
    return;
end

if ischar(value)
    out = value;
    return;
end

if isstring(value)
    if all(ismissing(value),'all')
        out = '';
    else
        value = value(~ismissing(value));
        out = char(strjoin(value(:).', ' | '));
    end
    return;
end

if iscategorical(value)
    out = char(strjoin(string(value(:).'), ' | '));
    return;
end

if isdatetime(value) || isduration(value) || iscalendarduration(value)
    out = char(strjoin(string(value(:).'), ' | '));
    return;
end

if iscell(value)
    parts = cell(size(value));
    for k = 1:numel(value)
        item = local_uitable_safe_scalar(value{k});
        if isnumeric(item) || islogical(item)
            parts{k} = mat2str(item);
        else
            parts{k} = item;
        end
    end
    out = strjoin(parts(:).', ' | ');
    return;
end

% Defensive fallback for unexpected objects/structs. Never pass an object
% directly into UITable.Data because older releases reject it.
try
    out = char(string(value));
catch
    try
        out = strtrim(evalc('disp(value)'));
    catch
        out = '<unsupported value>';
    end
end
end

function mat_gui_local_plot(ax, result, values, title_text, y_text, use_log, fmt, include_zero)
cla(ax,'reset');
hold(ax,'on');

n = numel(values);
x = 1:n;
plot_values = values;
plot_values(strcmp(result.screening_status,'REQUIRES_CLT')) = NaN;
plot_values(strcmp(result.screening_status,'MISSING_DATA')) = NaN;
if isfield(result,'show_extrapolated_values') && ~result.show_extrapolated_values
    plot_values(result.extrapolated_at_Tref) = NaN;
end
finite_idx = find(isfinite(plot_values) & (~use_log | plot_values>0));

for ii = 1:numel(finite_idx)
    i = finite_idx(ii);
    [marker, edge, face, label] = mat_gui_local_status_style( ...
        result.screening_status{i}, result.modal_valid(i));
    plot(ax,x(i),plot_values(i),'LineStyle','none', ...
        'Marker',marker,'MarkerSize',7.5, ...
        'MarkerEdgeColor',edge,'MarkerFaceColor',face, ...
        'LineWidth',1.15,'HandleVisibility','off');
end

% Set truthful limits before labels / status annotations.
mat_gui_local_limits(ax, plot_values, use_log, include_zero);
yL = ylim(ax);

for ii = 1:numel(finite_idx)
    i = finite_idx(ii);
    [~, edge, ~, label] = mat_gui_local_status_style( ...
        result.screening_status{i}, result.modal_valid(i));
    ytxt = mat_gui_local_offset(plot_values(i),yL,use_log,+1);
    text(ax,x(i),ytxt,sprintf(fmt,plot_values(i)), ...
        'FontName','Times New Roman','FontSize',7.2, ...
        'HorizontalAlignment','center','VerticalAlignment','bottom', ...
        'Clipping','on');
    if ~strcmp(label,'OK') && ~strcmp(label,'PROPERTY')
        yflag = mat_gui_local_offset(plot_values(i),yL,use_log,-1);
        text(ax,x(i),yflag,label,'FontName','Times New Roman', ...
            'FontSize',6.6,'HorizontalAlignment','center', ...
            'VerticalAlignment','top','Color',edge,'Clipping','on');
    end
end

% No artificial points for missing, CLT or unevaluated modal cases.
missing_idx = find(~isfinite(plot_values) | (use_log & plot_values<=0));
for i = missing_idx(:)'
    txt = mat_gui_local_missing_text(result.screening_status{i}, ...
        result.modal_attempted(i), result.modal_valid(i), ...
        contains(title_text,'Fundamental Frequency'));
    yann = mat_gui_local_annotation_y(yL,use_log);
    text(ax,x(i),yann,txt,'FontName','Times New Roman', ...
        'FontSize',7.0,'Color',[0.38 0.12 0.12], ...
        'HorizontalAlignment','center','VerticalAlignment','top', ...
        'Clipping','on','Interpreter','none');
end

short_names = mat_local_short_names(result.names);
set(ax,'XTick',x,'XTickLabel',short_names, ...
    'FontName','Times New Roman','FontSize',8.1, ...
    'LineWidth',0.8,'TickDir','in','Box','on','Color','white', ...
    'XColor','black','YColor','black', ...
    'XGrid','off','YGrid','on','GridAlpha',0.10,'MinorGridAlpha',0.04);
if n>0, xlim(ax,[0.5,n+0.5]); end
xtickangle(ax,18);
if use_log, set(ax,'YScale','log','YMinorGrid','on'); end
xlabel(ax,'Material','FontName','Times New Roman','FontSize',9);
ylabel(ax,y_text,'FontName','Times New Roman','FontSize',9);
title(ax,title_text,'FontName','Times New Roman', ...
    'FontSize',9.1,'FontWeight','normal');
try, ax.Toolbar.Visible='off'; catch, end

if contains(title_text,'Fundamental Frequency')
    h1=plot(ax,NaN,NaN,'o','MarkerSize',6.0,'MarkerFaceColor',[0.10 0.35 0.60], ...
        'MarkerEdgeColor',[0.10 0.35 0.60],'LineStyle','none');
    h2=plot(ax,NaN,NaN,'s','MarkerSize',6.0,'MarkerFaceColor','white', ...
        'MarkerEdgeColor',[0.75 0.20 0.15],'LineStyle','none','LineWidth',1.0);
    h3=plot(ax,NaN,NaN,'d','MarkerSize',6.0,'MarkerFaceColor','white', ...
        'MarkerEdgeColor',[0.35 0.35 0.35],'LineStyle','none','LineWidth',1.0);
    legend(ax,[h1 h2 h3],{'Valid modal result','Extrapolated / excluded', ...
        'User / partial property card'}, ...
        'Location','best','Box','off','FontName','Times New Roman','FontSize',6.9);
end
hold(ax,'off');
end

function mat_gui_local_limits(ax, values, use_log, include_zero)
v = values(isfinite(values));
if use_log, v=v(v>0); end
if isempty(v)
    if use_log, ylim(ax,[1e-6 1]); else, ylim(ax,[0 1]); end
    return;
end
if use_log
    lo=min(v); hi=max(v);
    if hi<=lo, lo=lo/2; hi=hi*2; end
    ylim(ax,[lo/1.7, hi*2.0]);
else
    lo=min(v); hi=max(v); span=hi-lo;
    if span<=0, span=max(abs(hi),1e-12); end
    if include_zero || lo>=0
        lo_plot=min(0,lo-0.12*span);
    else
        lo_plot=lo-0.18*span;
    end
    hi_plot=hi+0.30*span;
    if hi_plot<=lo_plot, hi_plot=lo_plot+1; end
    ylim(ax,[lo_plot hi_plot]);
end
end

function y = mat_gui_local_offset(v,yL,use_log,direction)
if use_log
    ratio=(yL(2)/yL(1))^0.035;
    if direction>0, y=v*ratio; else, y=v/ratio; end
else
    dy=0.035*(yL(2)-yL(1));
    y=v+direction*dy;
end
end

function y = mat_gui_local_annotation_y(yL,use_log)
if use_log
    y=10^(log10(yL(2))-0.08*(log10(yL(2))-log10(yL(1))));
else
    y=yL(2)-0.08*(yL(2)-yL(1));
end
end

function txt = mat_gui_local_missing_text(status, attempted, valid, is_frequency)
s=upper(string(status));
if contains(s,'CLT')
    txt='Requires CLT';
elseif contains(s,'MISSING')
    txt='N/A';
elseif contains(s,'EXTRAP')
    if is_frequency, txt='Outside range / not run'; else, txt='Outside range'; end
elseif attempted && ~valid
    txt='Solver failed';
else
    txt='Not evaluated';
end
end

function names = mat_local_short_names(names_in)
names=cellstr(string(names_in));
for i=1:numel(names)
    names{i}=strrep(names{i},'Current GUI input','GUI input');
    names{i}=strrep(names{i},'SS baseline','SS baseline');
    names{i}=strrep(names{i},'CFRP axial','CFRP');
end
end

function [marker,edge,face,label] = mat_gui_local_status_style(status,modal_valid)
s=upper(string(status));
if contains(s,'EXTRAP')
    marker='s'; edge=[0.75 0.20 0.15]; face='white'; label='EXTRAP';
elseif contains(s,'CLT')
    marker='d'; edge=[0.45 0.20 0.55]; face='white'; label='CLT';
elseif contains(s,'MISSING')
    marker='x'; edge=[0.55 0.10 0.10]; face='none'; label='MISSING';
elseif contains(s,'USER')
    marker='d'; edge=[0.20 0.20 0.20]; face='white'; label='USER CONST';
elseif contains(s,'PARTIAL') || contains(s,'ESTIMATED')
    marker='^'; edge=[0.45 0.45 0.45]; face='white'; label='PARTIAL';
else
    marker='o'; edge=[0.10 0.35 0.60];
    if modal_valid, face=edge; label='OK'; else, face='white'; label='PROPERTY'; end
end
end

%% ---- Integrated SCI export for material screening (logic-fixed) ----
function files = plot_material_sci_optimized(result, out_dir)
% Export tightly cropped SCI-style figures. Missing values are annotations,
% not zero-valued markers. Current GUI input is omitted by default.

if nargin<2 || isempty(out_dir)
    out_dir=fullfile(pwd,'results','material_optimized');
end
if ~exist(out_dir,'dir'), mkdir(out_dir); end

pdf_file=fullfile(out_dir,'Material_property_audit.pdf');
tif_file=fullfile(out_dir,'Material_property_audit.tif');
png_file=fullfile(out_dir,'Material_property_audit.png');
csv_file=fullfile(out_dir,'Material_property_audit.csv');
summary_csv_file=fullfile(out_dir,'Material_property_screening_summary.csv');
mat_file=fullfile(out_dir,'Material_property_audit.mat');
txt_file=fullfile(out_dir,'Material_property_audit_summary.txt');

mask = result.sci_plot_mask(:);
if ~any(mask), mask=true(numel(result.names),1); end
r = mat_sci_local_subset(result,mask);

fig=figure('Color','white','Units','centimeters', ...
    'Position',[2 2 18.2 13.4], ...
    'PaperUnits','centimeters','PaperSize',[18.2 13.4], ...
    'PaperPosition',[0 0 18.2 13.4], ...
    'PaperPositionMode','manual','Renderer','painters','Visible','off');
cleanup=onCleanup(@()mat_sci_local_close(fig)); %#ok<NASGU>
tl=tiledlayout(fig,2,2,'TileSpacing','compact','Padding','compact');

ax=nexttile(tl,1);
mat_sci_local_plot(ax,r,r.thermal_diffusivity, ...
    '(a) Thermal diffusivity screening','a = k/(\rho c_p) (m^2 s^{-1})',true,'%.3g',false);

ax=nexttile(tl,2);
mat_sci_local_plot(ax,r,r.alpha*1e6, ...
    '(b) Coefficient-of-expansion screening','\alpha (10^{-6} K^{-1})',false,'%.3g',true);
yline(ax,0,'-','Color',[0.35 0.35 0.35],'LineWidth',0.7,'HandleVisibility','off');

ax=nexttile(tl,3);
mat_sci_local_plot(ax,r,r.specific_modulus/1e6, ...
    '(c) Specific modulus (material index only)','E/\rho (10^6 m^2 s^{-2})',false,'%.3g',false);

ax=nexttile(tl,4);
mat_sci_local_plot(ax,r,r.f1, ...
    '(d) Fundamental frequency with current tip attachments','f_1 (Hz)',false,'%.4f',false);

if result.show_extrapolated_values
    extrap_note = 'extrapolated sensitivity values shown';
else
    extrap_note = 'outside-range cards excluded';
end
sgtitle(tl,sprintf(['Material-card screening requested at T_{ref}=%.1f K; %s; ', ...
    'transient TIV not run'],result.T_ref,extrap_note), ...
    'FontName','Times New Roman','FontSize',10.0,'FontWeight','normal');

writetable(result.table,csv_file);
if isfield(result,'display_table') && istable(result.display_table)
    writetable(result.display_table,summary_csv_file);
end
save(mat_file,'result');
mat_sci_write_summary(txt_file,result.summary_cn);

if exist('exportgraphics','file')==2
    try
        exportgraphics(tl,pdf_file,'ContentType','vector','BackgroundColor','white');
        exportgraphics(tl,tif_file,'Resolution',600,'BackgroundColor','white');
        exportgraphics(tl,png_file,'Resolution',600,'BackgroundColor','white');
    catch
        exportgraphics(fig,pdf_file,'ContentType','vector','BackgroundColor','white');
        exportgraphics(fig,tif_file,'Resolution',600,'BackgroundColor','white');
        exportgraphics(fig,png_file,'Resolution',600,'BackgroundColor','white');
    end
else
    print(fig,pdf_file,'-dpdf','-painters','-bestfit');
    print(fig,tif_file,'-dtiff','-r600');
    print(fig,png_file,'-dpng','-r600');
end

files=struct('pdf',pdf_file,'tif',tif_file,'png',png_file, ...
    'csv',csv_file,'summary_csv',summary_csv_file, ...
    'mat',mat_file,'summary',txt_file);
end

function r = mat_sci_local_subset(result,mask)
r=result;
fields={'names','source_id','is_user_input','rho','cp','E','k','alpha','nu', ...
    'epsilon','thermal_diffusivity','specific_modulus','isotropic', ...
    'source_verified','extrapolated_at_Tref','screening_status','warning_text', ...
    'property_complete','derived_property_valid','validated_property_mask', ...
    'validated_modal_mask','modal_eligible','modal_attempted','modal_valid', ...
    'modal_message','f1','beam_mass','Mtip_mbeam','Jtip_Jbeam','tau_cond', ...
    'B_classical','tau_RSS_current','B_RSS_current','DAF_RSS','region'};
for kf=1:numel(fields)
    f=fields{kf};
    if isfield(result,f) && numel(result.(f))==numel(mask)
        v=result.(f);
        r.(f)=v(mask,:);
    end
end
r.sci_plot_mask=true(sum(mask),1);
end

function mat_sci_local_plot(ax,result,values,title_text,y_text,use_log,fmt,include_zero)
hold(ax,'on');
n=numel(values); x=1:n;
plot_values=values;
plot_values(strcmp(result.screening_status,'REQUIRES_CLT'))=NaN;
plot_values(strcmp(result.screening_status,'MISSING_DATA'))=NaN;
if isfield(result,'show_extrapolated_values') && ~result.show_extrapolated_values
    plot_values(result.extrapolated_at_Tref)=NaN;
end
finite_idx=find(isfinite(plot_values) & (~use_log | plot_values>0));
for ii=1:numel(finite_idx)
    i=finite_idx(ii);
    [m,e,f,lbl]=mat_sci_local_style(result.screening_status{i},result.modal_valid(i));
    plot(ax,x(i),plot_values(i),'LineStyle','none','Marker',m,'MarkerSize',6.2, ...
        'MarkerEdgeColor',e,'MarkerFaceColor',f,'LineWidth',1.0,'HandleVisibility','off');
end

mat_sci_local_limits(ax,plot_values,use_log,include_zero);
yL=ylim(ax);
for ii=1:numel(finite_idx)
    i=finite_idx(ii);
    [~,e,~,lbl]=mat_sci_local_style(result.screening_status{i},result.modal_valid(i));
    yt=mat_sci_local_offset(plot_values(i),yL,use_log,+1);
    text(ax,x(i),yt,sprintf(fmt,plot_values(i)),'FontName','Times New Roman', ...
        'FontSize',6.7,'HorizontalAlignment','center','VerticalAlignment','bottom','Clipping','on');
    if ~strcmp(lbl,'OK') && ~strcmp(lbl,'PROPERTY')
        yf=mat_sci_local_offset(plot_values(i),yL,use_log,-1);
        text(ax,x(i),yf,lbl,'FontName','Times New Roman','FontSize',6.0, ...
            'Color',e,'HorizontalAlignment','center','VerticalAlignment','top','Clipping','on');
    end
end

missing_idx=find(~isfinite(plot_values) | (use_log & plot_values<=0));
for i=missing_idx(:)'
    txt=mat_sci_local_missing_text(result.screening_status{i}, ...
        result.modal_attempted(i),result.modal_valid(i), ...
        contains(title_text,'Fundamental frequency'));
    ya=mat_sci_local_annotation_y(yL,use_log);
    text(ax,x(i),ya,txt,'FontName','Times New Roman','FontSize',6.4, ...
        'Color',[0.38 0.12 0.12],'HorizontalAlignment','center', ...
        'VerticalAlignment','top','Clipping','on','Interpreter','none');
end

set(ax,'XTick',x,'XTickLabel',mat_local_short_names(result.names), ...
    'FontName','Times New Roman','FontSize',7.2,'LineWidth',0.75, ...
    'TickDir','in','Box','on','Color','white','XGrid','off','YGrid','on', ...
    'GridAlpha',0.09,'MinorGridAlpha',0.04);
if n>0, xlim(ax,[0.5,n+0.5]); end
xtickangle(ax,18);
if use_log, set(ax,'YScale','log','YMinorGrid','on'); end
xlabel(ax,'Material','FontName','Times New Roman','FontSize',8.0);
ylabel(ax,y_text,'FontName','Times New Roman','FontSize',8.0);
title(ax,title_text,'FontName','Times New Roman','FontSize',8.5,'FontWeight','normal');

if contains(title_text,'Fundamental frequency')
    h1=plot(ax,NaN,NaN,'o','MarkerSize',5.3,'MarkerFaceColor',[0.10 0.35 0.60], ...
        'MarkerEdgeColor',[0.10 0.35 0.60],'LineStyle','none');
    h2=plot(ax,NaN,NaN,'s','MarkerSize',5.3,'MarkerFaceColor','white', ...
        'MarkerEdgeColor',[0.75 0.20 0.15],'LineStyle','none');
    h3=plot(ax,NaN,NaN,'d','MarkerSize',5.3,'MarkerFaceColor','white', ...
        'MarkerEdgeColor',[0.35 0.35 0.35],'LineStyle','none');
    legend(ax,[h1 h2 h3],{'Valid modal result','Extrapolated / excluded', ...
        'Partial / CLT property card'},'Location','best','Box','off', ...
        'FontName','Times New Roman','FontSize',6.0);
end
hold(ax,'off');
end

function mat_sci_local_limits(ax,values,use_log,include_zero)
v=values(isfinite(values)); if use_log,v=v(v>0);end
if isempty(v)
    if use_log,ylim(ax,[1e-6 1]);else,ylim(ax,[0 1]);end
    return;
end
if use_log
    lo=min(v);hi=max(v);if hi<=lo,lo=lo/2;hi=hi*2;end
    ylim(ax,[lo/1.7 hi*2.0]);
else
    lo=min(v);hi=max(v);span=hi-lo;if span<=0,span=max(abs(hi),1e-12);end
    if include_zero || lo>=0,lo2=min(0,lo-0.12*span);else,lo2=lo-0.18*span;end
    hi2=hi+0.30*span;if hi2<=lo2,hi2=lo2+1;end
    ylim(ax,[lo2 hi2]);
end
end

function y=mat_sci_local_offset(v,yL,use_log,direction)
if use_log
    ratio=(yL(2)/yL(1))^0.035;
    if direction>0,y=v*ratio;else,y=v/ratio;end
else
    y=v+direction*0.035*(yL(2)-yL(1));
end
end

function y=mat_sci_local_annotation_y(yL,use_log)
if use_log
    y=10^(log10(yL(2))-0.08*(log10(yL(2))-log10(yL(1))));
else
    y=yL(2)-0.08*(yL(2)-yL(1));
end
end

function txt=mat_sci_local_missing_text(status,attempted,valid,is_frequency)
s=upper(string(status));
if contains(s,'CLT'),txt='Requires CLT';
elseif contains(s,'MISSING'),txt='N/A';
elseif contains(s,'EXTRAP')
    if is_frequency,txt='Outside range / not run';else,txt='Outside range';end
elseif attempted && ~valid,txt='Solver failed';
else,txt='Not evaluated';end
end

function [m,e,f,lbl]=mat_sci_local_style(status,modal_valid)
s=upper(string(status));
if contains(s,'EXTRAP')
    m='s';e=[0.75 0.20 0.15];f='white';lbl='EXTRAP';
elseif contains(s,'CLT')
    m='d';e=[0.45 0.20 0.55];f='white';lbl='CLT';
elseif contains(s,'MISSING')
    m='x';e=[0.55 0.10 0.10];f='none';lbl='MISSING';
elseif contains(s,'USER')
    m='d';e=[0.20 0.20 0.20];f='white';lbl='USER CONST';
elseif contains(s,'PARTIAL') || contains(s,'ESTIMATED')
    m='^';e=[0.45 0.45 0.45];f='white';lbl='PARTIAL';
else
    m='o';e=[0.10 0.35 0.60];
    if modal_valid,f=e;lbl='OK';else,f='white';lbl='PROPERTY';end
end
end

function mat_sci_write_summary(file,lines)
fid=fopen(file,'w','n','UTF-8');
if fid<0,return;end
c=onCleanup(@()fclose(fid)); %#ok<NASGU>
for i=1:numel(lines),fprintf(fid,'%s\n',char(string(lines{i})));end
end

function mat_sci_local_close(fig)
if ~isempty(fig) && isvalid(fig), close(fig); end
end

%% ═══════════════════════════════════════════════════════════════════════════
%% INNOVATION 2: USF & Spectral Analysis Callback
%% ═══════════════════════════════════════════════════════════════════════════
function inverseSpectralCallback(~, ~)
invRunBtn.Enable = 'off';
cleanupObj = onCleanup(@() set(invRunBtn, 'Enable', 'on'));
try
    params = getAnalysisParameters();
    mdl = invModelDropdown.Value;
    model_map = struct('Step','step','Ramp','linear','Sine','sinusoidal','Exponential','exponential');
    t_test = (0:params.dt:min(params.t_end,500))';
    modal=solve_structural_modes(params);
    f1_modal=modal.frequencies(1);

    % -- (a) PSD + Transfer Function --
    models_4 = {'Step','Ramp','Sine','Exponential'};
    r_all=cell(1,4); q_all=cell(1,4);
    usf_vals=nan(1,4); sof_vals=nan(1,4);
    boley_vals=nan(1,4); daf_rss_vals=nan(1,4);
    omega1=2*pi*f1_modal;
    tau_cond=params.rho*params.c*(params.d/2)^2/params.k;
    for i=1:4
        pm=params; pm.heat_flux_mode=model_map.(models_4{i});
        if i==1, pm.heat_flux_rise_time=0; end
        qt=compute_heat_flux_profile(t_test,pm);
        q_all{i}=double(qt(:));
        r_all{i}=compute_spectral_screening_v22opt(pm,t_test,qt,modal);
        usf_vals(i)=r_all{i}.USF; sof_vals(i)=r_all{i}.SOF;
        boley_vals(i)=omega1*hypot(tau_cond,pm.heat_flux_rise_time);
        daf_rss_vals(i)=1+1/sqrt(1+boley_vals(i)^2);
    end
    sel=find(strcmp(models_4,mdl),1);
    r=r_all{sel};
    q_selected=q_all{sel};
    synthetic=simulate_lumped_temperature_v28(t_test,q_selected,params, ...
        struct('noise_std',0.05,'seed',2800+sel));
    inv_result=inverse_heat_flux_tikhonov_v28(t_test, ...
        synthetic.T_observed,params,struct( ...
        'q_reference',q_selected,'measurement_sigma',synthetic.noise_std, ...
        'data_level','SYNTHETIC_NOISY_SELF_TEST'));
    if isfinite(inv_result.reference_metrics.correlation)
        corr_text=sprintf('%.3f',inv_result.reference_metrics.correlation);
    else
        corr_text='N/A (constant reference)';
    end

    cla(ax_inv_usf); applyResultAxesStyle(ax_inv_usf, 'secondary');
    hold(ax_inv_usf, 'on');
    yyaxis(ax_inv_usf, 'left');
    idx_f = r.frequency <= max(1,5*f1_modal);
    semilogy(ax_inv_usf, r.frequency(idx_f), max(r.heatFluxPSD(idx_f),realmin), 'b-', 'LineWidth',1.5);
    ylabel(ax_inv_usf, 'PSD (W^2/m^4/Hz)');
    yyaxis(ax_inv_usf, 'right');
    plot(ax_inv_usf, r.frequency(idx_f), r.transferFunction(idx_f), 'r-', 'LineWidth',1.5);
    xline(ax_inv_usf, f1_modal, '--k', sprintf('f_1=%.4fHz',f1_modal), 'LineWidth',1);
    ylabel(ax_inv_usf, '|H_{thermal}H_{mechanical}|'); xlabel(ax_inv_usf, 'Frequency (Hz)');
    title(ax_inv_usf, sprintf('(a) %s: USF=%.4f, SOF=%.4f', mdl, r.USF, r.SOF));
    legend(ax_inv_usf, {'PSD_q','Combined transfer','f_1'}, 'Location','best','Box','off','FontSize',9);
    hold(ax_inv_usf, 'off');

    % -- (b) Four-model screening --
    cla(ax_inv_daf); applyResultAxesStyle(ax_inv_daf, 'secondary');
    hold(ax_inv_daf, 'on');
    bar(ax_inv_daf, 1:4, [usf_vals; sof_vals]');
    yyaxis(ax_inv_daf, 'right');
    plot(ax_inv_daf, 1:4, daf_rss_vals, 'ko-', 'LineWidth',2, 'MarkerSize',8, 'MarkerFaceColor','k');
    yyaxis(ax_inv_daf, 'left');
    set(ax_inv_daf, 'XTick',1:4,'XTickLabel',models_4);
    legend(ax_inv_daf, {'USF','SOF','DAF_{RSS}'}, 'Location','best','Box','off','FontSize',9);
    ylabel(ax_inv_daf, 'Screening factor'); title(ax_inv_daf, '(b) Spectral and Boley screening');
    hold(ax_inv_daf, 'off');

    % -- (c) Thermal and mechanical filters --
    cla(ax_inv_so); applyResultAxesStyle(ax_inv_so, 'secondary');
    hold(ax_inv_so, 'on');
    semilogx(ax_inv_so,r.frequency(2:end),r.thermalTransfer(2:end),'b-','LineWidth',1.5);
    semilogx(ax_inv_so,r.frequency(2:end),r.mechanicalTransfer(2:end),'r-','LineWidth',1.5);
    xline(ax_inv_so,f1_modal,'k--','f_1');
    xlabel(ax_inv_so,'Frequency (Hz)'); ylabel(ax_inv_so,'Normalized transfer');
    title(ax_inv_so,sprintf('(c) Filters | tau_{cond}=%.3f s, zeta=%.4f',r.tau_cond,r.damping_ratio));
    legend(ax_inv_so,{'Thermal','Mechanical','f_1'},'Location','best','Box','off');
    hold(ax_inv_so, 'off');

    % -- (d) Heat-flux inverse-method self-test --
    cla(ax_inv_prob); applyResultAxesStyle(ax_inv_prob, 'secondary');
    hold(ax_inv_prob,'on');
    plot(ax_inv_prob,t_test,q_selected,'k-','LineWidth',1.7, ...
        'DisplayName','Reference q (synthetic)');
    plot(ax_inv_prob,t_test,inv_result.q_estimated,'Color',[0.15 0.55 0.75], ...
        'LineWidth',1.2,'DisplayName','Tikhonov estimate');
    xlabel(ax_inv_prob,'Time (s)');
    ylabel(ax_inv_prob,'Heat flux (W/m^2)');
    title(ax_inv_prob,sprintf(['(d) Synthetic IHCP self-test | NRMSE=%.3f, ', ...
        'r=%s'],inv_result.reference_metrics.NRMSE,corr_text));
    legend(ax_inv_prob,'Location','best','Box','off','FontSize',8);
    hold(ax_inv_prob,'off');

    % -- Table --
    T = cell(4,7);
    for i = 1:4
        T{i,1}=models_4{i}; T{i,2}=sprintf('%.4f',usf_vals(i));
        T{i,3}=sprintf('%.4f',sof_vals(i)); T{i,4}=sprintf('%.4f',daf_rss_vals(i));
        T{i,5}=sprintf('%.1f%%',(daf_rss_vals(i)-1)*100);
        if i==sel
            T{i,6}='SYNTHETIC IHCP';
            T{i,7}=sprintf('GCV lambda=%.2g',inv_result.lambda);
        else
            T{i,6}='FORWARD ONLY';
            T{i,7}='N/A';
        end
    end
    invResultTable.Data = T;
    % [FIX v22.1] USF/SOF 为代码定义的新指标，未在文献中经过普遍验证。
    % USF = sqrt(dyn_energy/thermal_energy); SOF = spectral_overlap_integral.
    % 反演方法基于 Hansen (1998) Rank-Deficient Problems 的 Tikhonov+GCV 框架。
    invDetailText.Value = {
        '=== 热流反演与频谱筛查（v28审计优化版） ===';
        sprintf('选择情景: %s | USF=%.4f | SOF=%.4f', mdl, r.USF, r.SOF);
        sprintf('模态频率: f1=%.4f Hz | B_classical=%.2f', f1_modal, omega1*tau_cond);
        sprintf('反演自检: lambda=%.3g | q-NRMSE=%.4f | corr=%s', ...
            inv_result.lambda,inv_result.reference_metrics.NRMSE,corr_text);
        sprintf('温度拟合: RMSE=%.4f K | R2=%.5f | 有效自由度=%.1f', ...
            inv_result.rmse_temperature_K,inv_result.R2_temperature, ...
            inv_result.effective_dof);
        '';
        'USF：经过一阶热滤波后的机械RMS放大筛查；SOF：归一化频谱重叠指标。';
        '反演：二阶Tikhonov正则化，GCV选择lambda；GUI输入为0.05 K噪声的合成温度。';
        '该结果是方法自检，不是实验验证；外部实测温度可直接传给inverse_heat_flux_tikhonov_v28。';
        '没有实验观测误差模型和似然，因此仍不计算模型后验或“最佳模型”。';
        '';
        '【当前限制】平均温度降阶模型未包含传感器滞后、空间梯度和光学参数不确定性；频谱结果依赖记录长度、采样率与去趋势。'};
    results.inverse_spectral=struct('spectral',{r_all}, ...
        'inverse',inv_result,'synthetic',synthetic,'selected_model',mdl);
    tabGroup.SelectedTab = invTab;
    statusText.Value={sprintf(['[Inverse+Spectrum] %s | q-NRMSE=%.3f | ', ...
        'corr=%s | USF=%.4f'],mdl,inv_result.reference_metrics.NRMSE, ...
        corr_text,r.USF)};
catch ME
    uialert(fig, ME.message, '频谱筛查错误', 'Icon','error');
    fprintf(2,'%s\n',ME.getReport('extended'));
end
end

%% ═══════════════════════════════════════════════════════════════════════════
%% INNOVATION 4: Probabilistic Risk Analysis Callback
%% ═══════════════════════════════════════════════════════════════════════════
function probabilisticRiskCallback(~, ~)
riskRunBtn.Enable = 'off';
cleanupObj = onCleanup(@() set(riskRunBtn, 'Enable', 'on'));
try
    params = getAnalysisParameters();
    nSamp = riskNSamplesEdit.Value;
    uLim = riskULimitEdit.Value;
    statusText.Value = {sprintf('[Risk] 正在建立4个名义FEM锚点并运行%d个分层样本...', nSamp)};
    drawnow;
    rr=compute_probabilistic_risk_v22opt(params,nSamp,uLim);
    % [FIX v22.1] 对7变量系统，nSamp<1000可能严重低估VaR95尾部；
    % 代理模型未经验证，结果仅用于筛查，不可用于认证。
    models_4=rr.models;

    % -- (a) Explicit scenario weights --
    cla(ax_risk_prob); applyResultAxesStyle(ax_risk_prob, 'secondary');
    bar(ax_risk_prob, 1:4, rr.weights, 'FaceColor',[0.55 0.25 0.15]);
    set(ax_risk_prob, 'XTick',1:4,'XTickLabel',models_4);
    ylabel(ax_risk_prob, 'Scenario weight'); title(ax_risk_prob, '(a) Explicit equal weights (not posterior)');

    % -- (b) Risk map: exceedance probability --
    cla(ax_risk_map); applyResultAxesStyle(ax_risk_map, 'secondary');
    bar(ax_risk_map, 1:4, rr.exceedance, 'FaceColor',[0.8 0.3 0.2]); hold(ax_risk_map,'on');
    errorbar(ax_risk_map,1:4,rr.exceedance, ...
        rr.exceedance-rr.exceedance_CI95(:,1)', ...
        rr.exceedance_CI95(:,2)'-rr.exceedance,'k.','LineWidth',1.2);
    set(ax_risk_map, 'XTick',1:4,'XTickLabel',models_4);
    ylabel(ax_risk_map, 'P(u>u_{lim})');
    yline(ax_risk_map, rr.mixture_risk, 'r--','LineWidth',1.5);
    ylim(ax_risk_map,[0 1]); hold(ax_risk_map,'off');
    title(ax_risk_map, sprintf('(b) Exceedance + Wilson 95%% CI | mixture=%.3f',rr.mixture_risk));

    % -- (c) Histogram of peak displacement --
    cla(ax_risk_cond); applyResultAxesStyle(ax_risk_cond, 'secondary');
    histogram(ax_risk_cond, rr.pooled, 30, 'FaceColor',[0.55 0.25 0.15], 'EdgeColor','k');
    xline(ax_risk_cond, uLim, 'r-', 'LineWidth',2);
    xline(ax_risk_cond, rr.VaR95, 'b--', 'LineWidth',1.5);
    xlabel(ax_risk_cond, 'Peak displacement (m)'); ylabel(ax_risk_cond, 'Count');
    title(ax_risk_cond, sprintf('(c) FEM-anchored surrogate | VaR95=%.3fm',rr.VaR95));

    % -- (d) CDF with risk thresholds --
    cla(ax_risk_tail); applyResultAxesStyle(ax_risk_tail, 'secondary');
    hold(ax_risk_tail, 'on');
    x_cdf=rr.pooled(:); f_cdf=(1:numel(x_cdf))'/numel(x_cdf);
    stairs(ax_risk_tail, x_cdf, f_cdf, 'b-', 'LineWidth', 2);
    xline(ax_risk_tail, uLim, 'r-', sprintf('u_{lim}=%.2f', uLim), 'LineWidth', 2);
    xline(ax_risk_tail, rr.VaR95, 'b--', sprintf('VaR95=%.3f',rr.VaR95), 'LineWidth', 1.5);
    xlabel(ax_risk_tail, 'Peak displacement (m)');
    ylabel(ax_risk_tail, 'Cumulative probability');
    ylim(ax_risk_tail, [0 1.02]);
    title(ax_risk_tail, sprintf('(d) Empirical CDF | VaR95=%.3fm CVaR95=%.3fm',rr.VaR95,rr.CVaR95));
    hold(ax_risk_tail, 'off');

    % -- Table --
    T = cell(7,4);
    T(1,:)={'Scenario-mixture P_exceed',sprintf('%.4f',rr.mixture_risk),'—','SCREENING'};
    T(2,:)={'VaR95',sprintf('%.4f',rr.VaR95),'m','SCREENING'};
    T(3,:)={'CVaR95',sprintf('%.4f',rr.CVaR95),'m','SCREENING'};
    for i=1:4
        T(3+i,:)={sprintf('%s risk',models_4{i}), ...
            sprintf('%.4f [%.4f, %.4f]',rr.exceedance(i), ...
            rr.exceedance_CI95(i,1),rr.exceedance_CI95(i,2)), ...
            '—','WILSON 95% CI'};
    end
    riskResultTable.Data = T;
    riskDetailText.Value = {
        '=== 概率情景与风险筛查（审计优化版） ===';
        sprintf('样本数: %d/模型 | 位移限值: %.2f m', nSamp, uLim);
        sprintf('等权情景混合风险: %.4f | VaR95: %.4f m | CVaR95: %.4f m',rr.mixture_risk,rr.VaR95,rr.CVaR95);
        sprintf('名义FEM锚点 [m]: %s',mat2str(rr.u_ref,4));
        '';
        rr.input_assumption;
        rr.surrogate;
        rr.model_semantics;
        '';
        '【当前限制】样本不是全FEM；输入分布、相关性和代理误差均未由试验标定。';
        '风险结果只能用于筛查，不能直接用于可靠性认证或设计放行。'};
    tabGroup.SelectedTab = riskTab;
    statusText.Value = {sprintf('[Risk] 完成：%d样本/模型，情景混合风险=%.4f，VaR95=%.3fm', ...
        nSamp,rr.mixture_risk,rr.VaR95)};
catch ME
    uialert(fig, ME.message, '风险分析错误', 'Icon','error');
    fprintf(2,'%s\n',ME.getReport('extended'));
end
end

function s = iif_inv(cond, t, f)
if cond, s = t; else, s = f; end
end

%% ========== DAF-alpha工程准则扫描回调 ==========
function dafAlphaScanCallback(~, ~)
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
    xi = base_params.mu;
    R_v = d_v / 2;

    %% ── 2. 热特征时间与基频 ──
    tau_th = rho_v * c_v * R_v^2 / k_v;
    f1 = compute_theoretical_f1(base_params);
    omega1 = 2 * pi * f1;
    B0 = omega1 * tau_th;
    DeltaR = 1.0 / sqrt(1.0 + B0^2);
    DAF_step = 1.0 + DeltaR;
    daf_range = DeltaR;
    alpha_match = pi / (2.0 * B0);

    %% ── 3. 模型与 α 扫描 ──
    mdls = {'step','linear','sinusoidal','exponential'};
    nm = length(mdls);
    alpha_vec = logspace(-3, 2, 8000);  % 不含alpha=0（对数轴），阶跃极限 alpha→0 由 DAF_step 单独处理
    n_a = length(alpha_vec);

    f_mat = zeros(nm, n_a);
    DAF_exact = zeros(nm, n_a);
    for ia = 1:n_a
        a = alpha_vec(ia);
        x = a * B0;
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
    of_val = zeros(nm,no);

    for io = 1:no
        tr_i = orbs{io,2};
        oa(io) = tr_i / tau_th;
        x_o = oa(io) * B0;
        for im = 1:nm
            fv = daf_f_spectral(x_o, mdls{im}, xi);
            of_val(im,io) = fv;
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
    da.of_val = of_val;
    da.t_cpu = toc;

    results.daf_alpha = da;
    displayDAFAlphaResults_v23(da);

    statusText.Value = {
        sprintf('[v24] B0=%.4f | α_c1=%.5f | α_c2=%.5f | 耗时%.4fs', ...
        da.B0, da.alpha_c1, da.alpha_c2, da.t_cpu),
        '正弦精度修复与双向扫描判定已生效。'
    };

    tabGroup.SelectedTab = dafAlphaTab;

catch ME
    statusText.Value = {'DAF-α v24 出错！', ME.message};
    uialert(fig, ['错误: ' ME.message], '错误', 'Icon', 'error');
    fprintf('[DAF-α v24] 错误:\n%s\n', ME.getReport);
end
end

%% ========== DAF-alpha结果显示函数 ==========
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

legend(ax, hL, lgd_names, ...
    'Location','northeast','Box','off','FontSize',12, ...
    'FontName','Times New Roman','NumColumns',1);

xlabel(ax,'\alpha = \tau_r / \tau_{th}', ...
    'FontName','Times New Roman','FontSize',16);
ylabel(ax,'DAF = u_{peak} / u_{static}', ...
    'FontName','Times New Roman','FontSize',16);
title(ax, sprintf(['a) DAF-\\alpha Engineering Criteria   '...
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
    'Label',sprintf('  -5%%\\cdot\\DeltaR'), 'LabelHorizontalAlignment','right');
yline(ax, -thr20, '--', 'Color',[0.1 0.1 0.1],  'LineWidth',1.0,'HandleVisibility','off', ...
    'Label',sprintf('  -20%%\\cdot\\DeltaR'),'LabelHorizontalAlignment','right');
yline(ax,  thr20, '--', 'Color',[0.40 0.10 0.55],'LineWidth',0.9,'HandleVisibility','off', ...
    'Label',sprintf('  +20%%\\cdot\\DeltaR'),'LabelHorizontalAlignment','right');

xline(ax, ac1,'--','Color',[0.35 0.35 0.35],'LineWidth',0.8,'HandleVisibility','off', ...
    'Label',sprintf('\\alpha_{c1}=%.4f',ac1),'LabelVerticalAlignment','bottom');
xline(ax, ac2,'--','Color',[0.15 0.15 0.15],'LineWidth',1.0,'HandleVisibility','off', ...
    'Label',sprintf('\\alpha_{c2}=%.4f',ac2),'LabelVerticalAlignment','bottom');

plot(ax, alpha_vec, -da.delta_lin, ...
    'Color',CLR(2,:),'LineStyle',LST{2},'LineWidth',1.5,'DisplayName','Linear - Step');
plot(ax, alpha_vec, -da.delta_sin, ...
    'Color',CLR(3,:),'LineStyle',LST{3},'LineWidth',1.5,'DisplayName','Sine - Step');
plot(ax, alpha_vec, -da.delta_exp, ...
    'Color',CLR(4,:),'LineStyle',LST{4},'LineWidth',1.5,'DisplayName','Exp - Step');
plot(ax, alpha_vec,  da.delta_sin_vs_lin, ...
    'Color',[0.40 0.10 0.55],'LineStyle','-.','LineWidth',1.1, ...
    'DisplayName','|Sine - Linear|');
plot(ax, alpha_vec,  da.delta_exp_vs_lin, ...
    'Color',[0.65 0.30 0.00],'LineStyle',':','LineWidth',1.1, ...
    'DisplayName','|Exp - Linear|');

hold(ax,'off');
set(ax,'XScale','log','XLim',[xmin xmax]);
xlabel(ax,'\alpha = \tau_r / \tau_{th}','FontName','Times New Roman','FontSize',16);
ylabel(ax,'\DeltaDAF','FontName','Times New Roman','FontSize',16);
title(ax,'c) Inter-model \DeltaDAF vs. \alpha', ...
    'FontName','Times New Roman','FontSize',16,'FontWeight','bold');
legend(ax,'Location','best','Box','off','FontSize',12,'FontName','Times New Roman','NumColumns',1);

% ── 文字输出区 ────────────────────────────────────────────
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
S{end+1} = sprintf(' %-18s %-6s %-7s %-8s %-8s %-8s %-8s %-8s %-8s %-6s', ...
    'Orbit','τ_r(s)','α','f_lin','DAF_lin','f_sin','DAF_sin','f_exp','DAF_exp','Zone');
S{end+1} = repmat('-',1,105);

for io = 1:size(da.orbs,1)
    if da.oa(io) < da.alpha_c1
        z_str = 'Zone I';
    elseif da.oa(io) < da.alpha_c2
        z_str = 'Zone II';
    else
        z_str = 'Zone III';
    end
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
end

%% ========== 清除所有结果回调 ==========
function clearCallback(~, ~)
axList = {ax1,ax2,ax3,ax4,ax5,ax6,ax_fft,ax_peak_detect,ax_freq_time, ...
    ax_angle_history,ax_angle_disp,ax_flutter1,ax_flutter2,ax_flutter3, ...
    ax_disp_decomp,ax_disp_static,ax_disp_dynamic,ax_heatflux_main,ax_heatflux_rate, ...
    ax_resp_main,ax_resp_amp,ax_resp_energy,ax_angle_sweep_main,ax_angle_maxdisp, ...
    ax_angle_amp,ax_angle_stability,ax_temp_main,ax_temp_amp,ax_temp_freq, ...
    ax_rate_main,ax_rate_amp,ax_rate_flux, ...
    ax_daf_main,ax_daf_falpha,ax_daf_diff};
for i=1:length(axList)
    try cla(axList{i}); catch; end
end
results = struct('computed',false,'with_gravity',[],'without_gravity',[], ...
    'response_compare',[],'angle_sweep',[],'temp_study',[],'heat_rate_study',[], ...
    'daf_alpha',[]);
try resultTable.Data = {}; catch; end
try dispAnalysisTable.Data = {}; catch; end
try detailText.Value = {'详细分析结果将在此显示...'}; catch; end
try boleyAnalysisText.Value = {'Boley理论动静态位移分析将在此显示...'}; catch; end
try angleInfoText.Value = {'入射角分析结果将在此显示...'}; catch; end
try heatFluxInfoText.Value = {'热流变化分析结果将在此显示...'}; catch; end
try angleSweepInfoText.Value = {'入射角影响分析结果将在此显示...'}; catch; end
try tempStudyInfoText.Value = {'环境温度影响分析将在此显示...'}; catch; end
try heatRateInfoText.Value = {'热流变化率影响分析将在此显示...'}; catch; end
try dafInfoText.Value = {'DAF-alpha工程准则分析将在此显示...','请点击DAF-alpha扫描按钮'}; catch; end
statusText.Value = {'结果已清除','系统就绪 v22'};
end

%% ========== 瞬态热流加载模式综合分析回调 ==========
function transientModeCompareCallback(~, ~)
try
    statusText.Value = {'正在执行瞬态热流模式综合分析...', '将连续计算4种工况，请耐心等待...'};
    drawnow;
    tic;

    base_params = getAnalysisParameters();
    base_params.analysis_type = '热致振动分析';
    base_params.is_coupled = true;

    t_end_calc = max(base_params.t_end, 300);
    base_params.t_end = t_end_calc;

    mdls = {'constant', 'linear', 'sinusoidal', 'exponential'};
    mdls_cn = {'阶跃 (Constant)', '线性 (Linear)', '正弦 (Sinusoidal)', '指数 (Exponential)'};

    colors = [
        0.000, 0.000, 0.001;
        0.200, 0.600, 1.000;
        1.000, 0.498, 0.000;
        0.800, 0.000, 0.200
    ];
    lines = {'-', '-', '-', '-'};
    lw = [1.2, 1.5, 1.5, 2.0];

    n_cases = length(mdls);
    tm_res = struct();

    for i = 1:n_cases
        statusText.Value = {sprintf('正在求解: %d/%d (%s)...', i, n_cases, mdls_cn{i})};
        drawnow;

        p = base_params;
        if strcmp(mdls{i}, 'constant')
            p.heat_flux_mode = 'constant';
            p.heat_flux_rise_time = 0;
        else
            p.heat_flux_mode = mdls{i};
            p.heat_flux_rise_time = base_params.heat_flux_rise_time;
        end

        [t_out, u_out, ~, ~, extra_out] = performThermalAnalysis_Enhanced(p);
        n_dof = size(u_out, 1);
        tip_mm = u_out(n_dof-3, :) * 1000;

        tm_res(i).t = t_out;
        tm_res(i).u = tip_mm;

        if isfield(extra_out, 'heat_flux_info') && isfield(extra_out.heat_flux_info, 'history')
            tm_res(i).flux = extra_out.heat_flux_info.history;
        else
            error('TIV:GUI:MissingHeatFluxHistory', ...
                'Backend did not return heat_flux_info.history.');
        end
    end

    cla(ax_tm_all); hold(ax_tm_all, 'on');
    cla(ax_tm_zoom); hold(ax_tm_zoom, 'on');
    cla(ax_tm_flux); hold(ax_tm_flux, 'on');

    for i = 1:n_cases
        t_c = tm_res(i).t;
        u_c = tm_res(i).u;
        f_c = tm_res(i).flux;

        idx_300 = t_c <= 300;
        plot(ax_tm_all, t_c(idx_300), u_c(idx_300), ...
            'Color', colors(i,:), 'LineStyle', lines{i}, 'LineWidth', lw(i), 'DisplayName', mdls_cn{i});

        idx_200 = t_c <= 200;
        plot(ax_tm_zoom, t_c(idx_200), u_c(idx_200), ...
            'Color', colors(i,:), 'LineStyle', lines{i}, 'LineWidth', lw(i), 'DisplayName', mdls_cn{i});
        plot(ax_tm_flux, t_c(idx_200), f_c(idx_200), ...
            'Color', colors(i,:), 'LineStyle', lines{i}, 'LineWidth', lw(i), 'DisplayName', mdls_cn{i});
    end

    xlabel(ax_tm_all, 'Time t (s)'); ylabel(ax_tm_all, 'Tip Displacement u (mm)');
    title(ax_tm_all, '(a) Overall Displacement Response (0~300s)');
    xlim(ax_tm_all, [0, 300]);
    lgd_a = legend(ax_tm_all, 'Location', 'best', 'Box', 'off');
    set(lgd_a, 'FontSize', 12, 'FontName', 'Times New Roman');
    setJournalStyle(ax_tm_all);

    xlabel(ax_tm_zoom, 'Time t (s)'); ylabel(ax_tm_zoom, 'Tip Displacement u (mm)');
    title(ax_tm_zoom, '(b) Local Magnification (0~200s)');
    xlim(ax_tm_zoom, [0, 200]);
    lgd_b = legend(ax_tm_zoom, 'Location', 'southeast', 'Box', 'off');
    set(lgd_b, 'FontSize', 11, 'FontName', 'Times New Roman');
    setJournalStyle(ax_tm_zoom);

    xlabel(ax_tm_flux, 'Time t (s)'); ylabel(ax_tm_flux, 'Solar Heat Flux I (W/m^2)');
    title(ax_tm_flux, '(c) Transient Heat Flux Input (0~200s)');
    xlim(ax_tm_flux, [0, 200]);
    lgd_c = legend(ax_tm_flux, 'Location', 'southeast', 'Box', 'off');
    set(lgd_c, 'FontSize', 11, 'FontName', 'Times New Roman');
    setJournalStyle(ax_tm_flux);

    hold(ax_tm_all, 'off'); hold(ax_tm_zoom, 'off'); hold(ax_tm_flux, 'off');

    tabGroup.SelectedTab = transientModeTab;
    statusText.Value = {sprintf('瞬态模式响应分析完成！总耗时 %.2f s', toc), '图表已按 300s 和 200s 规范截取。'};

catch ME
    statusText.Value = {'瞬态分析综合模块出错！', ME.message};
    uialert(fig, ['错误: ' ME.message], '错误', 'Icon', 'error');
end
end

%% ========== 四类热流模式独立对比回调 ==========
function fourModeCompareCallback(~, ~)
try
    statusText.Value = {'正在执行四类热流模式独立对比分析...', '依次求解阶跃/线性/正弦/指数模型，请稍候...'};
    drawnow;
    tic;

    base_params = getAnalysisParameters();
    base_params.analysis_type = '热致振动分析';
    base_params.is_coupled = true;

    t_end_calc = max(base_params.t_end, 300);
    base_params.t_end = t_end_calc;

    mdls = {'constant', 'linear', 'sinusoidal', 'exponential'};
    mdls_latex = {'Step', 'Linear', 'Sinusoidal', 'Exponential'};

    colors = [
        0.000, 0.000, 0.001;
        0.200, 0.600, 1.000;
        1.000, 0.498, 0.000;
        0.800, 0.000, 0.200
    ];
    lines = {'-', '-', '-', '-'};
    lw = [2.2, 1.8, 1.8, 1.8];

    n_cases = length(mdls);
    res = struct();

    for i = 1:n_cases
        statusText.Value = {sprintf('正在求解: %d/%d (%s)', i, n_cases, mdls_latex{i})};
        drawnow;

        p = base_params;
        if strcmp(mdls{i}, 'constant')
            p.heat_flux_mode = 'constant';
            p.heat_flux_rise_time = 0.01;
        else
            p.heat_flux_mode = mdls{i};
            p.heat_flux_rise_time = base_params.heat_flux_rise_time;
        end

        [t_out, u_out, ~, ~, extra_out] = performThermalAnalysis_Enhanced(p);
        n_dof = size(u_out, 1);
        tip_mm = u_out(n_dof-3, :) * 1000;

        res(i).t = t_out;
        res(i).u = tip_mm;

        if isfield(extra_out, 'heat_flux_info') && isfield(extra_out.heat_flux_info, 'history')
            res(i).flux = extra_out.heat_flux_info.history;
        else
            error('TIV:GUI:MissingHeatFluxHistory', ...
                'Backend did not return heat_flux_info.history.');
        end
    end

    cla(ax_four_disp); hold(ax_four_disp, 'on');
    for i = 1:n_cases
        idx = res(i).t <= 300;
        plot(ax_four_disp, res(i).t(idx), res(i).u(idx), ...
            'Color', colors(i,:), 'LineStyle', lines{i}, 'LineWidth', lw(i), ...
            'DisplayName', mdls_latex{i});
    end
    hold(ax_four_disp, 'off');

    xlim(ax_four_disp, [0, 300]);
    xlabel(ax_four_disp, 'Time t (s)'); ylabel(ax_four_disp, 'Tip Displacement u (mm)');
    title(ax_four_disp, '(a) Tip Displacement of Four Heat Flux Models');
    lgd_disp = legend(ax_four_disp, 'Location', 'best', 'Box', 'off');
    set(lgd_disp, 'FontSize', 12, 'FontName', 'Times New Roman');
    setJournalStyle(ax_four_disp);

    cla(ax_four_flux); hold(ax_four_flux, 'on');
    for i = 1:n_cases
        idx = res(i).t <= 300;
        plot(ax_four_flux, res(i).t(idx), res(i).flux(idx), ...
            'Color', colors(i,:), 'LineStyle', lines{i}, 'LineWidth', lw(i), ...
            'DisplayName', mdls_latex{i});
    end
    hold(ax_four_flux, 'off');

    xlim(ax_four_flux, [0, 300]);
    xlabel(ax_four_flux, 'Time t (s)'); ylabel(ax_four_flux, 'Solar Heat Flux I (W/m^2)');
    title(ax_four_flux, '(b) Transient Heat Flux Input of Four Models');
    lgd_flux = legend(ax_four_flux, 'Location', 'best', 'Box', 'off');
    set(lgd_flux, 'FontSize', 12, 'FontName', 'Times New Roman');
    setJournalStyle(ax_four_flux);

    tabGroup.SelectedTab = fourModeTab;

    statusText.Value = {
        sprintf('四类模式对比完成！总耗时 %.2f s', toc), ...
        '左图：末端位移 | 右图：热流输入 | 0~300s 统一时域'
    };

catch ME
    statusText.Value = {'四类模式对比出错！', ME.message};
    uialert(fig, ['错误: ' ME.message], '错误', 'Icon', 'error');
    fprintf('四类模式对比错误详情:\n%s\n', ME.getReport);
end
end

%% ========== 四类模式频率综合对比回调 ==========
function fourFreqCompareCallback(~, ~)
try
    statusText.Value = {'正在执行四类模式频率综合对比...', ...
        'FFT归一化幅值谱 + 时域归一化峰值检测'};
    drawnow;
    tic;

    base_params = getAnalysisParameters();
    base_params.analysis_type = '热致振动分析';
    base_params.is_coupled = true;
    t_end_calc = max(base_params.t_end, 1000);
    base_params.t_end = t_end_calc;

    mdls = {'constant', 'linear', 'sinusoidal', 'exponential'};
    mdls_latex = {'Step', 'Linear', 'Sinusoidal', 'Exponential'};

    colors = [
        0.10, 0.10, 0.10;
        0.00, 0.45, 0.74;
        0.85, 0.33, 0.10;
        0.47, 0.67, 0.19
    ];
    lw = [2.2, 1.8, 1.8, 1.8];

    n_cases = length(mdls);
    res = struct();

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

    % (a) FFT 幅值谱归一化对比
    cla(ax_four_fft); hold(ax_four_fft, 'on');

    for i = 1:n_cases
        t = res(i).t;
        u = res(i).u;
        dt = mean(diff(t));

        N = length(u);
        idx_start = round(N * 0.5);
        u_seg = u(idx_start:end);
        u_seg = u_seg - mean(u_seg);

        n_fft = length(u_seg);
        Y = fft(u_seg);
        P2 = abs(Y / n_fft);
        P1 = P2(1:floor(n_fft/2)+1);
        P1(2:end-1) = 2 * P1(2:end-1);
        f_axis = (0:floor(n_fft/2)) / (n_fft * dt);

        P1_norm = P1 / max(P1);

        idx_f = f_axis <= 0.6;
        plot(ax_four_fft, f_axis(idx_f), P1_norm(idx_f), ...
            'Color', colors(i,:), 'LineWidth', lw(i), ...
            'DisplayName', mdls_latex{i});
    end

    hold(ax_four_fft, 'off');
    xlim(ax_four_fft, [0, 0.6]);
    ylim(ax_four_fft, [0, 1.05]);

    f1_plot = compute_theoretical_f1(base_params);
    xline(ax_four_fft, f1_plot, '--', 'Color', [0.5 0.5 0.5], ...
        'LineWidth', 1.0, 'HandleVisibility', 'off', 'Alpha', 0.6);
    text(ax_four_fft, f1_plot*1.03, 0.92, sprintf('f_1 = %.4f Hz', f1_plot), ...
        'FontSize', 11, 'Color', [0.3 0.3 0.3]);

    xlabel(ax_four_fft, 'Frequency f (Hz)'); ylabel(ax_four_fft, 'Normalized Amplitude');
    title(ax_four_fft, '(a) Normalized FFT Spectrum Comparison');
    lgd_fft = legend(ax_four_fft, 'Location', 'northeast', 'Box', 'off');
    set(lgd_fft, 'FontSize', 11, 'FontName', 'Times New Roman');
    setJournalStyle(ax_four_fft);

    % (b) 时域峰值检测归一化对比
    cla(ax_four_peak); hold(ax_four_peak, 'on');

    for i = 1:n_cases
        t = res(i).t;
        u = res(i).u;

        idx_seg = t >= 500 & t <= 1000;
        if sum(idx_seg) < 10
            idx_seg = t >= max(500, t(end)*0.5);
        end
        t_seg = t(idx_seg);
        u_seg = u(idx_seg);

        u_demean = u_seg - mean(u_seg);
        u_max = max(abs(u_demean));
        if u_max > 1e-6
            u_norm = u_demean / u_max;
        else
            u_norm = u_demean;
        end

        plot(ax_four_peak, t_seg, u_norm, ...
            'Color', colors(i,:), 'LineWidth', lw(i), ...
            'DisplayName', mdls_latex{i});

        dt = mean(diff(t_seg));
        T1_approx = 1 / compute_theoretical_f1(base_params);
        min_dist = round(0.6 * T1_approx / dt);

        try
            [~, locs_p] = findpeaks(u_norm, 'MinPeakHeight', 0.25, ...
                'MinPeakDistance', min_dist);
            [~, locs_t] = findpeaks(-u_norm, 'MinPeakHeight', 0.25, ...
                'MinPeakDistance', min_dist);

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
        end
    end

    hold(ax_four_peak, 'off');
    xlim(ax_four_peak, [500, 1000]);
    ylim(ax_four_peak, [-1.2, 1.2]);

    xlabel(ax_four_peak, 'Time t (s)'); ylabel(ax_four_peak, 'Normalized Displacement');
    title(ax_four_peak, '(b) Normalized Peak Detection Comparison (500--1000 s)');
    lgd_peak = legend(ax_four_peak, 'Location', 'best', 'Box', 'off');
    set(lgd_peak, 'FontSize', 11, 'FontName', 'Times New Roman');
    setJournalStyle(ax_four_peak);

    text(ax_four_peak, 510, 1.08, ...
        'Note: Each curve normalized by its own steady-state amplitude', ...
        'FontSize', 9, 'FontName', 'Times New Roman', 'Color', [0.4 0.4 0.4]);

    tabGroup.SelectedTab = fourFreqTab;

    statusText.Value = {
        sprintf('四类模式频率对比完成！耗时 %.2f s', toc), ...
        '上图：归一化FFT幅值谱（对比峰位与频谱纯度）', ...
        '下图：归一化时域峰值检测（对比周期性与衰减包络）'
    };

catch ME
    statusText.Value = {'四类频率对比出错！', ME.message};
    uialert(fig, ['错误: ' ME.message], '错误', 'Icon', 'error');
    fprintf('四类频率对比错误详情:\n%s\n', ME.getReport);
end
end

%% ========== 导出按钮辅助函数 ==========
function embedExportButton(parentTab)
existingBtn = findobj(parentTab, 'Tag', 'EmbeddedExportBtn');
if ~isempty(existingBtn)
    delete(existingBtn);
end
btn = uibutton(parentTab, 'push');
btn.Text = '导出高清矢量图';
btn.Tag = 'EmbeddedExportBtn';
btn.BackgroundColor = [0.6 0.1 0.2];
btn.FontColor = 'white';
btn.FontWeight = 'bold';
btn.FontSize = 9;
btn.Position = [950, 440, 160, 28];
btn.ButtonPushedFcn = @(~,~) localExportFigure(parentTab);
end

function localExportFigure(parentTab)
fig = ancestor(parentTab, 'figure');
[file, path] = uiputfile({'*.pdf', 'SCI纯白矢量组合图 (*.pdf)'; '*.eps', '矢量EPS (*.eps)'}, ...
    '保存期刊级矢量图', sprintf('%s_期刊组合图.pdf', parentTab.Title));
if isequal(file, 0), return; end
wb = uiprogressdlg(fig, 'Title', '导出中', 'Message', '正在生成印刷级纯矢量图...', 'Indeterminate', 'on');
try
    exportgraphics(parentTab, fullfile(path, file), 'ContentType', 'vector', 'BackgroundColor', 'w');
    close(wb);
    uialert(fig, '期刊级矢量组合图已生成！', '完成', 'Icon', 'success');
catch ME
    try close(wb); catch; end
    uialert(fig, ['导出失败: ' ME.message], '错误', 'Icon', 'error');
end
end

end
