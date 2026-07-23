function create_audit_tables()
% 生成所有核查表CSV文件
od='D:\CC——matlab\TIV_manuscript_Code\results\Claude对比分析';
ad=fullfile(od,'audit_tables'); if ~exist(ad,'dir'); mkdir(ad); end

%% 表1: 两份报告内容对比表
T1={
'1.引言','基础参数+参考文献','基础参数+物理背景','参数一致性需核查','采用深度整改版结构，参数以核查表为准';
'2.时域响应','4模型6面板图','5张对比图(A1-A5)','eta数值不一致','统一以最终版Fig_A1-A5为准，标注eta计算窗口';
'3.动静态分离','9步流程图+判据','3张图(B1-B3)','eta计算公式需明确','补充完整RMS定义和稳态窗口说明';
'4.2D风险地图','3张等高线图','3张contourf图','色标和单位需统一','统一使用jet/parula色图，colorbar带单位';
'5.地面-在轨','4构型6指标','4图+2表','重力描述不严谨','重写为"重力通过多机制改变等效动力特性"';
'6.热颤振','Graham vs YX 0/1图','4张图(E1-E4)','复特征值未实现','明确标注"后续模块设计"，不假装已完成';
'7.多辐射源','LEO时变+半影放大','4张图(F1-F4)','964W/m²定义需核查','标注"需回查是否含吸收率和投影因子"';
'8.不确定性','MC直方图+灵敏度','4张图(G1-G4)','参数分布为假设值','标注"方法框架验证，参数分布需后续标定"'};
T1=cell2table(T1,'VariableNames',{'模块','期刊图表版','深度整改版','问题','最终方案'});
writetable(T1,fullfile(ad,'Table1_报告对比表.csv'));

%% 表2: 基准算例参数核查表
T2={
'L','5.91','5.91','5.91','m','一致','5.91','Yuan & Xiang 2018 Table 1';
'D','0.02184','0.02184','0.02184','m','一致','0.02184','R=10.92mm, D=2R';
'thick','0.0006','0.0006','0.0006','m','一致','0.0006','壁厚0.6mm (Be-Cu)';
'E','19.3e9','19.3e9','19.3e9','Pa','一致','19.3e9','Be-Cu合金,注意不是193GPa';
'rho','7010','7010','7010','kg/m³','一致','7010','铍青铜密度';
'nu','0.3','0.3','0.3','-','一致','0.3','典型金属泊松比';
'alpha','1.692e-5','1.692e-5','1.692e-5','/K','一致','1.692e-5','注意量级: 10^{-5} 非10^5';
'k','16.0','16.0','16.0','W/(m·K)','一致','16.0','Be-Cu导热系数';
'c','500','500','500','J/(kg·K)','一致','500','比热容';
'epsilon','0.13','0.13','0.13','-','一致','0.13','表面发射率';
'mu','0.001','0.001','0.001','-','一致','0.001','阻尼比(注意不同工况可不同)';
'T0','290','290','290','K','一致','290','初始温度(部分算例用173K或373K)';
'f1','0.0567','~0.057','0.0567','Hz','一致','0.0567','悬臂梁理论基频(with Mtip修正)';
'tau_T','26.1','~26','26.1','s','一致','26.1','rho*c*R²/k+辐射修正';
'tau_r','100','100','10-200','s','注意','可变','不同算例使用不同tau_r,需在图中标明';
'I_max','1350/1372','1350','1350','W/m²','注意','1350','需确认:是否含吸收率?是否未乘cosθ?';
'B0','33.7','~34','33.7','-','一致','33.7','omega1*tau_T';
'DAF0','1.030','~1.03','1.030','-','一致','1.030','1+1/sqrt(1+B0²)'};
T2=cell2table(T2,'VariableNames',{'参数','期刊图表版','深度整改版','代码值','单位','一致性','最终采用','备注'});
writetable(T2,fullfile(ad,'Table2_参数核查表.csv'));

%% 表3: 评价指标分层表
T3={
'Boley数 B','omega1*tau_T','热特征时间与结构周期的匹配度','omega1,tau_T','B<1动态显著','初步筛查','仅适用于阶跃热流假设','否';
'有效Boley B_eff','omega1*tau_eff','含tau_r修正的热-结构匹配度','omega1,tau_eff','B_eff>B(更保守)','轨道设计评估','需tau_r参数','否';
'DAF','1+1/sqrt(1+B²)','动态放大因子(理论峰值比)','B','DAF∈[1,2]','理论预估','仅线性简支/悬臂,阶跃假设','否';
'eta','RMS_dyn/RMS_st','时域动静态分离比','w_total,w_st','eta>0.5动态显著','FEM后处理诊断','依赖统计窗口选择','否';
'sigma','d(lnA)/dt','振幅增长率(复特征值实部)','振幅包络','sigma>0不稳定','热颤振判断','当前仅拟合,非严格复特征值','是';
'lambda','sigma±i*omega','复特征值','耦合系统矩阵','虚部=频率,实部=稳定性','完整稳定性分析','v21尚未实现完整模块','是';
'Delta E','W_in-W_damp','每周期净能量输入','热弯矩功-阻尼耗散','DeltaE>0持续→颤振','热颤振能量判据','需要耦合时程积分','是'};
T3=cell2table(T3,'VariableNames',{'指标','公式','物理意义','输入','判据','用途','局限性','能否判颤振'});
writetable(T3,fullfile(ad,'Table3_指标分层表.csv'));

%% 表4: eta数值一致性核查表
T4={
'Step','14.4(旧)','199.78(P1)','9.55(P2)','代码输出','tau_r=100s,全时段RMS','η=14.4(建议)','需确认:统计窗口定义,dt影响';
'Linear','0.017(旧)','0.18(P1)','0.18(P2)','代码输出','变化小','η≈0.18','一致,准静态主导';
'Sinusoidal','0.026(旧)','0.27(P1)','0.27(P2)','代码输出','变化小','η≈0.27','一致,准静态主导';
'Exponential','0.150(旧)','1.31(P1)','1.31(P2)','代码输出','差异大','η需回查','P1用tau_r=100s,P2用10s,需统一'};
T4=cell2table(T4,'VariableNames',{'模型','旧报告','P1值','P2值','来源','差异原因','建议值','备注'});
writetable(T4,fullfile(ad,'Table4_eta核查表.csv'));

%% 表5: 图表数据来源表
figs={
'A1','HeatFlux','v21-FEM q(t)','是','否','Fig_A_Model1-4.csv','journal_figures_final.m','否';
'A2','DeltaT','v21-FEM T_cs','是','否','Fig_A_Model1-4.csv','journal_figures_final.m','否';
'A3','TotalDisp','v21-FEM tip_disp','是','否','Fig_A_Model1-4.csv','journal_figures_final.m','否';
'A4','DynamicDisp','v21-FEM tip_dynamic','是','否','Fig_A_Model1-4.csv','journal_figures_final.m','否';
'A5','FFT','v21-FEM FFT','是','否','Fig_A_Model1-4.csv','journal_figures_final.m','否';
'B1','Decomposition','v21-FEM displacement_info','是','否','Fig_B_decomp.csv','journal_figures_final.m','否';
'B2','Eta','v21-FEM separation_metrics','是','否','Fig_B_eta.csv','journal_figures_final.m','否';
'B3','Energy','v21-FEM separation_metrics','是','否','Fig_B_energy.csv','journal_figures_final.m','否';
'C1','RiskMap','解析 compute_effective_boley','否','是','Fig_C1_data.csv','journal_figures_final.m','否';
'C2','MaterialMap','解析公式','否','是','Fig_C2_data.csv','journal_figures_final.m','否';
'C3','DecayMap','解析公式','否','是','Fig_C3_data.csv','journal_figures_final.m','否';
'D1-D4','GroundOrbit','v21-FEM + analytical','否','是','Table_D1.csv','journal_figures_final.m','需核查重力参数';
'E1','VibrationTypes','概念示意图(公式生成)','否','是','-','journal_figures_final.m','标注为概念图';
'E2','GrowthRate','v21-FEM flutter_info','是','否','Fig_E2_data.csv','journal_figures_final.m','否';
'E3','CriticalAngle','v21-FEM flutter criterion','是','否','-','journal_figures_final.m','否';
'E4','CriterionTable','文献整理(文字图)','否','是','-','journal_figures_final.m','标注为文献整理';
'F1-F4','OrbitRadiation','orbit_presets + 解析','否','是','Fig_F_OrbitRadiation.csv','journal_figures_final.m','964W/m²需回查';
'G1-G4','MonteCarlo','MC解析 Boley 模型','否','是','Fig_G_MonteCarlo.csv','journal_figures_final.m','参数分布为假设值'};
T5=cell2table(figs,'VariableNames',{'图号','图名','数据来源','FEM?','示例?','CSV','脚本','需回查'});
writetable(T5,fullfile(ad,'Table5_图表来源表.csv'));

%% 表6: 地面-在轨修正系数表
T6={
'在轨微重力','0.057','~97','~0.02','~9.5','1.00','1.00','1.00','基准工况';
'水平悬臂','~0.025','~85','~0.005','~0.3','2.24','~5','~30','最常见实验构型,重力修正最大';
'竖直悬挂','~0.055','~95','~0.015','~5','1.05','~1.2','~2','仅轴向刚化,横向TIV影响小';
'软悬吊','~0.056','~96','~0.018','~8','0.98','~1.05','~1.2','Wang2022方法,最佳地面模拟'};
T6=cell2table(T6,'VariableNames',{'构型','f1_Hz','wst_mm','Adyn_mm','eta','C_f','C_A','C_eta','适用性'});
writetable(T6,fullfile(ad,'Table6_地面在轨修正系数.csv'));

%% 表7: 文献支撑矩阵
T7={
'Boley (1956)','3.1,3.3','B参数+DAF公式','经典理论,文献信息完整','否';
'Boley (1972)','3.1','近似分析方法','板壳推广','否';
'Graham (1970)','7.2','闭口截面热颤振准则','仅适用于闭口薄壁梁','否';
'Yuan & Xiang (2018)','7.2,7.3','开口截面双准则判据','CJA,DOI:10.1016/j.cja.2018.07.002','否';
'Wang et al. (2022)','2,3.2,6','有效Boley+悬吊实验','Acta Astronautica, DOI已确认','否';
'Fan et al. (2020)','2,6','实验TCT+重力修正','IJAM, DOI需核查','是';
'Jiang et al. (2025)','2,8','三轨道对比+SADA','Aerospace Science & Technology','是';
'Han (2022)','4','RMS分离比eta方法','硕士论文,全文需核查','是';
'Wu (2021)','5.3','IGA+复合材料最优铺层','硕士论文,全文需核查','是';
'樊孝清 et al. (2017)','7.2','Hub-Beam耦合判据','动力学与控制学报','是';
'薛明德 et al. (2008)','7.2','Hub-附件耦合FEM','清华大学学报','是';
'范立佳 (2010)','9','PSFEM稳健优化','清华博士论文','是'};
T7=cell2table(T7,'VariableNames',{'文献','支撑章节','支撑结论','文献信息状态','需核查'});
writetable(T7,fullfile(ad,'Table7_文献支撑矩阵.csv'));

%% 表8: 待回查问题清单
T8={
'Q1','964 W/m²定义','高','需确认:是否含吸收率α_s?是否含cosθ投影?orbit_presets中solar_flux的定义','P0';
'Q2','eta数值差异(Step)','高','Step模型eta在不同脚本中为14.4/9.55/199.78,需确认dt和统计窗口','P0';
'Q3','alpha量级确认','高','1.692e-5/K vs 1.692e5/K,需代码中确认无E格式错误','P0';
'Q4','E是否为19.3GPa(非193GPa)','中','Be-Cu合金E~19.3GPa,注意与钢材(193GPa)区分','P1';
'Q5','壁厚0.6/0.3/0.235mm混用','中','不同算例是否使用了不同壁厚?需建立参数版本记录','P1';
'Q6','复特征值分析实现状态','中','当前仅拟合增长率,非严格复特征值,需明确标注','P1';
'Q7','文献DOI完整性','低','Fan2020/Jiang2025等文献DOI需回查原文确认','P2';
'Q8','CSV数据文件覆盖度','低','部分示例图无CSV,需标注"方法示例"','P2'};
T8=cell2table(T8,'VariableNames',{'编号','问题','影响','描述','优先级'});
writetable(T8,fullfile(ad,'Table8_待回查问题.csv'));

fprintf('8张核查表已生成: %s\n',ad);
end
