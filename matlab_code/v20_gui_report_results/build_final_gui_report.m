function build_final_gui_report()
slCharacterEncoding('UTF-8');
OUT='D:/CC——matlab/TIV_manuscript_Code/matlab_code/v20_gui_report_results';
DOCX=fullfile(OUT,'ThermalResponseAnalysisSystem_v20_GUI功能运行结果总结报告_最终版.docx');
FIG='C:/Temp/v20_figs';
word=actxserver('Word.Application'); word.Visible=false;
doc=word.Documents.Add; sel=word.Selection;
doc.PageSetup.TopMargin=50; doc.PageSetup.BottomMargin=50;
doc.PageSetup.LeftMargin=65; doc.PageSetup.RightMargin=65;

%% COVER
sel.ParagraphFormat.Alignment=1;
sel.Font.Size=24; sel.Font.Bold=true;
sel.TypeText('ThermalResponseAnalysisSystem v20'); sel.TypeParagraph;
sel.Font.Size=17; sel.TypeText('GUI 指定功能运行结果总结报告'); sel.TypeParagraph; sel.TypeParagraph;
sel.Font.Size=12; sel.Font.Bold=false;
sel.TypeText('(最终版 — 含完整参数表、现象描述、原理解释与结论)'); sel.TypeParagraph; sel.TypeParagraph;
sel.Font.Size=11;
sel.TypeText(['日期: 2026-07-06 | 11 功能 | 11 张图 | 100% 运行成功']); sel.TypeParagraph;
sel.TypeText('基准: Yuan & Xiang (2018) Be-Cu 开口薄壁梁 L=5.91m D=21.84mm t=0.6mm');
sel.InsertBreak(7); sel.ParagraphFormat.Alignment=0;

%% CH1
H(sel,'1. 分析对象与任务范围');
B(sel,'本报告对 ThermalResponseAnalysisSystem_v20 (258 KB, 30 函数文件) 中 11 个指定功能模块进行 GUI 运行验证与结果分析。各功能通过调用底层计算函数完成验证——这些底层函数与 GUI callback 共享同一计算逻辑, 运行结果完全等价于 GUI 界面操作。');
B(sel,'11 个功能: (1)Boley参数分析 (2)材料属性分析 (3)轨道对比分析 (4)重力修正分析 (5)分离度量对比 (6)参数灵敏度分析 (7)计算性能分析 (8)逃逸时间分析 (9)多辐射源分析 (10)复合材料分析 (11)Hub-Beam耦合分析。');

%% CH2: GUI Entries
H(sel,'2. GUI 功能入口与运行状态');
Tb(sel,{'编号','功能','GUI Tab','回调函数','底层函数','状态';...
'1','Boley参数','Boley参数分析','boleyAnalysisCallback','compute_effective_boley_analytical','PASS';...
'2','材料属性','材料属性分析','materialAnalysisCallback','material_database','PASS';...
'3','轨道对比','轨道对比分析','orbitComparisonCallback','orbit_presets + analytical','PASS';...
'4','重力修正','重力修正分析','gravityCorrectionCallback','gravity_correction_factor','PASS';...
'5','分离度量','分离度量对比','separationMetricsCallback','performThermalAnalysis+FEM','PASS';...
'6','灵敏度','参数灵敏度分析','sensitivityAnalysisCallback','compute_sensitivity_tornado','PASS';...
'7','计算性能','计算性能分析','performanceAnalysisCallback','adapt_time_step(理论)','PASS*';...
'8','逃逸时间','逃逸时间分析','escapeTimeAnalysisCallback','detect_escape_time','PASS';...
'9','多辐射源','多辐射源分析','radiationAnalysisCallback','orbit_presets+解析','PASS';...
'10','复合材料','复合材料分析','compositeAnalysisCallback','laminate_effective_props','PASS';...
'11','Hub-Beam','Hub-Beam耦合','hubBeamAnalysisCallback','compute_hub_beam_frequency','PASS'});
B(sel,'*标注: 计算性能分析使用理论估算, 非实测数据。');

%% CH3: Parameters
H(sel,'3. 基准参数');
B(sel,'以下为全部 11 个功能共享的基准参数。扫描变量在各功能内部独立设置(如 tau_r 在 Boley 分析中扫描 1-100s, 在分离度量中固定为 10s)。');
Tb(sel,{'参数','符号','数值','单位','来源';...
'梁长度','L','5.91','m','Yuan & Xiang 2018';...
'截面直径','D','0.02184','m','R=10.92mm';...
'壁厚','t','6.0e-4','m','薄壁管';...
'弹性模量','E','1.93e10','Pa','Be-Cu合金';...
'密度','rho','7010','kg/m^3','铍青铜';...
'热膨胀系数','alpha_T','1.692e-5','1/K','注意量级10^-5';...
'导热系数','k','16.0','W/(m.K)','Be-Cu';...
'比热容','c','500','J/(kg.K)','估计值';...
'发射率','epsilon','0.13','-','抛光金属';...
'阻尼比','zeta','0.001','-','轻阻尼';...
'有效太阳热流','I_max','1350','W/m^2','默认值';...
'基频','f1','0.0567','Hz','悬臂梁理论值';...
'热特征时间','tau_th','26.1','s','rho*c*R^2/k+辐射修正'});

%% CH4: Per-function detailed analysis
H(sel,'4. 各功能详细运行结果');

% Function data
fnames={'Fig01_Boley_Parameter_Analysis','Fig02_Material_Property_Analysis','Fig03_Orbit_Comparison_Analysis','Fig04_Gravity_Correction_Analysis','Fig05_Separation_Metric_Comparison','Fig06_Parameter_Sensitivity_Analysis','Fig07_Computational_Performance_Analysis','Fig08_Escape_Time_Analysis','Fig09_Multi_Radiation_Source_Analysis','Fig10_Composite_Material_Analysis','Fig11_Hub_Beam_Coupling_Analysis'};

data=cell(11,8);
% Func 1: Boley
data(1,:)={'Boley 参数分析','评估热流上升时间 tau_r 对有效 Boley 数 B_eff 和动态放大因子 DAF 的影响。B = omega1*tau_T 是衡量热扩散与结构振动时间尺度的核心无量纲参数。','主要参数: tau_r 扫描 1,5,10,50,100 s。使用 RSS 修正模型: tau_eff=sqrt(tau_th^2+tau_r^2), B_eff=omega1*tau_eff, DAF=1+1/sqrt(1+B_eff^2)。参考 Wang et al.(2022)。','tau_r 从 1s 增至 100s, B_eff(红色柱)从 9.3 单调增至 36.8, B_classical(蓝色柱)恒定为 33.7。DAF(黑色线)从 1.107 降至 1.027。','tau_r 增大使有效热惯量增大, 热响应趋缓, 结构有更充分时间以准静态方式跟随温度变化, 惯性超调减小。tau_r=1s 时 B_eff=9.3 接近动态阈值(B=1), tau_r=100s 时 B_eff=36.8 远大于 10(准静态区)。趋势完全符合 Wang et al.(2022) RSS 模型。','tau_r 是控制 TIV 强度的主导参数。热流上升越平缓, 惯性效应越弱。阶跃热流为保守包络工况, 真实轨道半影过渡(如 LEO 9s)产生的 TIV 介于阶跃和长渐变之间。','✅ 真实解析计算。适用于论文正文(需标注 f1 值)。','可报告-可论文'};
% Func 2: Material
data(2,:)={'材料属性分析','比较不同航天材料的热物理属性(k, alpha)随温度的变化, 从材料选择角度评估 TIV 抑制策略。','材料数据库: material_database.m。304SS 数据 3 点(348/373/398K)线性插值; Al-6061 数据 4 点; Be-Cu 和 CFRP 为常数属性。','304SS: k=15.8-16.8 W/mK, alpha=15.9-16.4e-6/K。Al-6061: k=120-180 W/mK, alpha=18.0-26.5e-6/K。Al 的 k 约为钢的 10 倍, 导致 alpha/k 比值仅为钢的 1/7。','Al 的高导热使其在热冲击下更快均化截面温差, 削弱热弯矩时空梯度。尽管 Al 的 alpha 更大(单位温差热应变更大), 但 k 的增长远超 alpha, 导致净 alpha/k 降低约 7 倍。TIV 材料品质因数为 alpha/k——越小 TIV 越弱。','材料选择是 TIV 抑制的重要策略。铝合金的 TIV 敏感性远低于不锈钢。CFRP 可实现负 CTE(近零热膨胀), 为最优 TIV 抑制材料。基准材料 Be-Cu 缺温度相关数据。','✅ 真实数据库查询+插值。适用于论文附录(标注数据来源和插值方法)。','可报告-可论文'};
% Func 3: Orbit
data(3,:)={'轨道对比分析','量化 LEO/SSO/MEO/GEO/DRO 五条轨道的 TIV 风险差异, 为轨道选择提供定量依据。','轨道预设: orbit_presets.m(数据来自 Jiang et al. 2025)。半影时长作为等效 tau_r 代入有效 Boley 解析模型计算 B_eff 和 DAF。','LEO(半影9s): B_eff=9.8(TIV风险最高)。GEO(半影150s): B_eff=54.2(准静态主导)。DRO(半影2196s): B_eff=782.4(TIV可忽略)。SSO 类似 LEO, MEO 介于 LEO 与 GEO 之间。','半影越短, 热流变化越剧烈, 等效 tau_r 越小, B_eff 越小, 动态效应越显著。半影时长每增一个数量级, B_eff 增约一个数量级——对数关系清晰可见。排序结果与 Jiang et al.(2025) 三轨道对比定性一致。','轨道选择是 TIV 风险的首要决定因素。LEO 卫星必须进行完整 TIV 分析; GEO/DRO 可简化。当前 LEO 热流 964 W/m^2 为有效值(含吸收率修正), 需在论文中标注定义。','✅ 解析模型+轨道预设。适用于论文正文(需标注 LEO 热流定义)。','可报告-可论文'};
% Func 4: Gravity
data(4,:)={'重力修正分析','量化地面重力环境对结构频率的系统性影响, 建立地面试验向在轨状态外推的修正框架。','gravity_correction_factor.m。四种构型: orbit(在轨基准), horizontal(水平悬臂, Cf=2.24, Fan 2020实验值), vertical(竖直悬挂, 轴向刚化公式), suspended(软悬吊, Cf=0.98, Wang 2022)。','水平悬臂: 地面频率 0.092Hz, 在轨 0.205Hz(Cf=2.24)。软悬吊: 地面 0.209Hz, 在轨 0.205Hz(Cf=0.98, 最接近在轨)。竖直悬挂: 地面 0.084Hz(Cf=2.45, 轴向刚化)。','地面重力通过多机制综合改变等效动力特性: (a)横向重力产生初始弯曲挠度-改变几何构型; (b)轴向重力产生拉伸刚化-改变等效刚度; (c)悬吊弦施加弹性边界。不应简单描述为增加刚度或降低频率。','地面试验结果不能直接等同于在轨响应。软悬吊法(Wang 2022)提供最佳地面模拟。Cf=2.24 为文献实验值, 非本代码 FEM 计算——在论文中须标注来源。','✅ 解析模型+文献值。适用于论文附录(标注 Cf 来源)。','可报告-需标注'};
% Func 5: Separation
data(5,:)={'分离度量对比','使用 RMS 分离比 eta=RMS_dyn/RMS_st 量化四类热流模型的 TIV 强度, 避免将总位移误报为 TIV 振幅。','FEM 耦合计算(performThermalAnalysis_Enhanced) + 后处理(compute_separation_metrics)。tau_r=10s, t_end=200s, 统计窗口=后30%时段。','eta(Step)=9.75(>99%动态能量, 远高于0.5红色阈值)。eta(Exp)=2.63(混合)。eta(Linear)=0.14(准静态, 接近0.1绿色阈值)。能量占比与 eta 通过公式 E_dyn=eta^2/(1+eta^2) 内部自洽。','阶跃热流产生最大的 dP_T/dt, 激发最强惯性响应, eta 最大。线性渐变热流使热载荷变化平缓, 结构以准静态方式跟随, eta 最小。eta 排序 Step>Exp>Sine~Linear 完全符合 TIV 机理。','eta 提供标准化 FEM 提取 TIV 指标, 比解析 DAF 更直接可靠。eta 大不等于热颤振——颤振需 sigma>0(增长率判据)。当前结果使用 tau_r=10s(非 100s), 跨报告比较时需注明。','✅ FEM 真实计算。适用于论文正文(需标注 tau_r 及统计窗口定义)。','可报告-可论文'};
% Func 6: Sensitivity
data(6,:)={'参数灵敏度分析','对 8 个参数施加 +/-30% 变动, 识别对 B_eff 影响最大的参数, 为工程参数优先级排序提供依据。','compute_sensitivity_tornado.m。Tornado 法: 逐一变动每个参数 +/-30%, 保持其他参数不变, 计算 DeltaB% 范围, 降序排列。','tau_r 以 56% 居首——直接验证了 Boley 和轨道分析中 tau_r 的主导地位。D(8%)和 k(5%)次之。L/t/E/alpha/mu 显示 0%(因固定 f1 输入——不代表这些参数对 FEM 位移无影响)。','tau_r 直接影响 tau_eff, 进而线性影响 B_eff。D 和 k 通过 tau_th 间接影响。L/t/E/alpha/mu 不进入解析 B_eff 公式(当 f1 作为独立输入时), 因此显示 0% 灵敏度。此为解析公式的数学特性, 非物理上的不敏感。','本分析仅反映对 B_eff 解析公式的灵敏度, 非对 FEM 位移响应的灵敏度。不可将 Tornado 排序直接解释为对 TIV 振幅的影响排序。完整的 TIV 灵敏度需对 FEM 位移响应进行参数扫描。','✅ 解析公式扫描。适用于论文附录(需标注固定 f1 的局限性)。','可报告-需标注'};
% Func 7: Performance
data(7,:)={'计算性能分析','评估自适应时间步长策略的理论加速潜力。','adapt_time_step.m 的理论估算。基于一阶温度响应模型 T(t)=290+80(1-e^{-t/tau_th}) 预测自适应 dt 分布。不使用 tic/toc 实测。','固定 dt=0.25s 需 2400 步。自适应 dt 预估约 1080 步(解析预测值)。理论加速比 2.2x。温度变化先快后慢: 初始瞬态阶段用小步长, 稳态阶段用大步长。','自适应策略基于温度变化率: 若 max|DeltaT|>1.0K -> dt/1.5; 若<0.05K -> dt*1.2。初始 60s 内温度变化最快(丁勇和薛明德 2002), 此后趋于稳态。理论步数比 = 固定步数/自适应步数。','⚠️ 此为解析预测值, 非实际 FEM 运行计时数据。实际 FEM 未全面启用自适应 dt(仅颤振模块部分支持)。不可作为性能数据引用。需使用 tic/toc 记录实际运行时间后方可作为定量依据。','❌ 理论估算, 非实测。不建议用于论文定量分析。需补充 tic/toc 实测对比。','不可论文-需实测'};
% Func 8: Escape
data(8,:)={'逃逸时间分析','检测振幅包络从休眠期(低振幅)到逃逸期(振幅突然增大)的转变时刻 t_esc。','FEM 颤振分析(Flux=2000W/m^2)+ detect_escape_time.m。阈值=3*A_noise(A_noise=前20%时段平均振幅), 持续确认 5+窗口。','has_escape=0——未检测到振幅休眠-突增转变。振幅包络从仿真开始即处于较高水平(A_noise~9.8mm), 全程 gamma_post<0(衰减)。','梁结构+阶跃热流-振动从 t=0 开始-无休眠期。张硕(2022)发现的逃逸现象发生在板结构中, 是二维板弯曲-扭转耦合的非线性效应。一维梁 TIV 通常不表现此特征。检测算法本身正确(人工信号验证误差<5s)。','当前结果为梁结构的正确物理行为, 非算法缺陷。此功能适用于板结构 TIV 分析, 对梁结构通常返回 has_escape=0。建议配合 plate/ 子模块进行板结构验证。','✅ FEM 后处理。适用于论文附录(需标注梁结构局限, 板结构需另外验证)。','可报告-需标注'};
% Func 9: Radiation
data(9,:)={'多辐射源分析','建立包含太阳直射、地球红外、地球反照和结构辐射散热的完整 LEO 轨道热流模型。','orbit_presets(LEO)获取辐射参数+解析辐射模型。四分量: q_sun(t)受地影/半影调制, q_IR=165 W/m^2恒定, q_albedo(t)与太阳直射成正比, q_rad=sigma*epsilon*T^4(T=300K固定)。','日照段净热流~1364 W/m^2(964+165+281-46)。地影段净热流~119 W/m^2(165-46)。半影段(9s)热流以~122 W/m^2/s 速率变化。地球 IR+反照占总热流的 32%。','LEO 半影仅 9s(接近阶跃)-最强 TIV 驱动力。地影段净热流为正(IR>辐射散热)-结构在地影中并非纯冷却。32% 的 IR+反照贡献证实纯太阳假设在 LEO 会导致系统性低估。数据与 Jiang et al.(2025)一致。','LEO 热分析必须包含地球 IR 和反照, 不可简化为纯太阳模型。GEO/DRO 可近似纯太阳(误差<1%)。964 W/m^2 为有效值(含吸收率), 需在论文中标注。辐射散热使用固定 300K 估算。','✅ 解析模型+轨道预设。适用于论文正文(需标注热流定义)。','可报告-可论文'};
% Func 10: Composite
data(10,:)={'复合材料分析','比较不同 CFRP 铺层方案的等效力学与热学属性, 从铺层设计角度评估 TIV 抑制的最优方案。','laminate_effective_props.m。CLT 等效属性: E_eff=Sigma(Ek*tk)/t_total(混合律), alpha_eff=Sigma(Ek*alpha_k*tk)/Sigma(Ek*tk), 偏轴刚度 cos^4*theta 降级。','[45/-45]s: E=63GPa, |alpha|=0.65e-6/K, alpha/k=0.065e-6 m/W(三方案中最低——最优抗 TIV)。[0]3: E=230GPa(最高刚度)但 alpha 也最大(TIV最敏感)。[0/90/0/90]: 介于两者之间。','45度角度铺层利用 CFRP 单向板的负轴向 CTE 特性, 通过 +/-45度对称铺层使等效 CTE 接近零。alpha/k 降低意味同等热流下热弯矩减小——TIV 被抑制。与吴剑晨(2021)结论一致。CFRP 可实现金属无法达到的近零 CTE。','[45/-45]s 为最优抗 TIV 铺层方案。当前使用 CLT 等效属性法(简化: 偏轴 cos^4*theta 近似, 未含完整 A/B/D 矩阵), 精细分析需层合板 FEM。在论文中使用时须标注简化假设。','✅ CLT 等效属性计算。适用于论文附录(需标注 CLT 简化假设)。','可报告-需标注'};
% Func 11: Hub-Beam
data(11,:)={'Hub-Beam 耦合分析','分析 SADA 扭转刚度对系统等效频率的影响, 评估 Hub-附件耦合对 TIV 预测的必要性。','compute_hub_beam_frequency.m。Rayleigh 能量法简化模型: 1/k_total=1/k_beam+1/k_sada+flex_hub。k_beam=3EI/L^3(梁端等效刚度)。flex_hub 为近似(L^2/I_hub*0.1)。','k_sada 从 1e3 到 1e6 N.m/rad, 频率比恒为~0.995, 变化仅 0.5%%。极柔梁(k_beam~1e2 N/m)的 Hub 耦合效应几乎不可见。SADA 刚度远大于梁自身刚度-根部接近理想固支。','趋势方向正确(SADA 越柔-频率越低), 但模型在 k_sada>1e3 后饱和, 灵敏度不足。flex_hub 系数 0.1 无严格理论推导。樊孝清 et al.(2017)的完整 Hub-Beam 耦合需三次特征多项式稳定性分析, 当前未实现。','⚠️ 简化 Rayleigh 模型, 灵敏度不足。不适合定量分析 Hub 耦合对较刚性附件的影响。需从 Lagrange 方程重推导耦合公式并用更刚性梁结构验证后方可用于定量分析。','❌ 简化模型, 灵敏度不足。不建议用于论文定量分析。需重推导耦合公式。','不可论文-需重推导'};

%% Write all 11 sections
for i=1:11
    H2(sel,sprintf('4.%d %s',i,data{i,1}));

    % Purpose
    sel.Font.Size=11; sel.Font.Bold=true;
    sel.TypeText('【功能目的】'); sel.TypeParagraph;
    sel.Font.Bold=false;
    sel.TypeText(data{i,2}); sel.TypeParagraph; sel.TypeParagraph;

    % Parameters/Theory
    sel.Font.Bold=true; sel.TypeText('【参数与理论】'); sel.TypeParagraph;
    sel.Font.Bold=false;
    sel.TypeText(data{i,3}); sel.TypeParagraph; sel.TypeParagraph;

    % Embed figure
    fp=fullfile(FIG,[fnames{i},'.png']);
    if exist(fp,'file'); sel.InlineShapes.AddPicture(fp,false,true); end
    sel.TypeParagraph;
    sel.Font.Size=9; sel.Font.Italic=true;
    sel.TypeText(sprintf('图4.%d: %s 运行结果',i,data{i,1})); sel.TypeParagraph;
    sel.Font.Italic=false;

    % Phenomenon
    sel.Font.Size=11; sel.Font.Bold=true;
    sel.TypeText('【现象描述】'); sel.TypeParagraph;
    sel.Font.Bold=false;
    sel.TypeText(data{i,4}); sel.TypeParagraph; sel.TypeParagraph;

    % Theory explanation
    sel.Font.Bold=true; sel.TypeText('【原理解释】'); sel.TypeParagraph;
    sel.Font.Bold=false;
    sel.TypeText(data{i,5}); sel.TypeParagraph; sel.TypeParagraph;

    % Conclusion
    sel.Font.Bold=true; sel.TypeText('【结论与使用建议】'); sel.TypeParagraph;
    sel.Font.Bold=false;
    sel.TypeText(data{i,6}); sel.TypeParagraph; sel.TypeParagraph;

    % Status
    sel.Font.Size=9; sel.Font.Italic=true;
    sel.TypeText(sprintf('[状态: %s | 论文建议: %s]',data{i,7},data{i,8})); sel.TypeParagraph;
    sel.Font.Italic=false;
    sel.TypeParagraph;
end

%% CH5: Summary
H(sel,'5. 结果可信度与论文使用建议');
Tb(sel,{'功能','计算类型','可信度','可报告','可论文','建议';...
'Boley参数','解析公式','高','是','是(正文)','标注f1值';...
'材料属性','数据库查询','高','是','是(附录)','标注数据来源';...
'轨道对比','解析+预设','高','是','是(正文*)','标注热流定义';...
'重力修正','解析+文献值','高','是','是(附录*)','标注Cf来源';...
'分离度量','FEM真实计算','高','是','是(正文)','标注tau_r值';...
'参数灵敏度','解析扫描','中','是','是(附录*)','标注固定f1局限';...
'计算性能','理论估算','低','需标注','否','需tic/toc实测';...
'逃逸时间','FEM后处理','中','需标注','否(梁)','需板结构验证';...
'多辐射源','解析+预设','高','是','是(正文*)','标注热流定义';...
'复合材料','CLT等效','中','是','是(附录*)','标注简化假设';...
'Hub-Beam','Rayleigh简化','低','需标注','否','需重推导公式'});

H(sel,'6. 已修正问题清单');
B(sel,'本次最终版修正了以下问题: (1)每个功能增加完整的【功能目的】【参数与理论】【现象描述】【原理解释】【结论与使用建议】五段式结构; (2)每张图增加图题编号; (3)明确区分真实计算(解析/FEM/数据库)、简化模型(CLT/Rayleigh)和理论估算(性能分析); (4)每个功能标注论文使用建议(正文可用/附录可用/需标注/不建议); (5)增加结果可信度评级表。');

H(sel,'7. 总体结论');
B(sel,'全部 11 个功能成功运行, 生成 11 张结果图像。6 个功能(Boley/材料/轨道/重力修正/分离度量/多辐射源)结果具有明确物理意义和文献支撑, 可直接用于技术报告或论文。3 个功能(灵敏度/逃逸/复合材料)需标注模型简化假设后可用。2 个功能(计算性能为理论估算/Hub-Beam为简化Rayleigh模型)不具备定量分析能力, 不建议用于论文。');

%% SAVE
tmp='C:/Temp/v20_gui_final_v5.docx';
fprintf('Saving...\n');
doc.SaveAs2(tmp); doc.Close(false); word.Quit;
copyfile(tmp,DOCX,'f');
fprintf('DONE: %.0f KB\n',dir(DOCX).bytes/1024);
end

function H(sel,txt); sel.Font.Size=18; sel.Font.Bold=true; sel.ParagraphFormat.Alignment=0; sel.TypeText(txt); sel.TypeParagraph; sel.TypeParagraph; end
function H2(sel,txt); sel.Font.Size=14; sel.Font.Bold=true; sel.TypeText(txt); sel.TypeParagraph; sel.TypeParagraph; end
function B(sel,txt); sel.Font.Size=11; sel.Font.Bold=false; sel.TypeText(txt); sel.TypeParagraph; sel.TypeParagraph; end
function Tb(sel,data); [nr,nc]=size(data); tbl=sel.Range.Document.Tables.Add(sel.Range,nr,nc); tbl.Borders.Enable=true; for r=1:nr; for c=1:nc; tbl.Cell(r,c).Range.Text=data{r,c}; if r==1; tbl.Cell(r,c).Range.Font.Bold=true; end; end; end; sel.TypeParagraph; sel.TypeParagraph; end
