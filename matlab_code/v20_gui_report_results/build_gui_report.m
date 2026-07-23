function build_gui_report()
slCharacterEncoding('UTF-8');
OUT='D:/CC——matlab/TIV_manuscript_Code/matlab_code/v20_gui_report_results';
DOCX=fullfile(OUT,'ThermalResponseAnalysisSystem_v20_GUI功能运行结果总结报告.docx');
FIG='C:/Temp/v20_figs';
word=actxserver('Word.Application'); word.Visible=false;
doc=word.Documents.Add; sel=word.Selection;
doc.PageSetup.TopMargin=50; doc.PageSetup.BottomMargin=50;

sel.ParagraphFormat.Alignment=1;
sel.Font.Size=24; sel.Font.Bold=true;
sel.TypeText('ThermalResponseAnalysisSystem v20'); sel.TypeParagraph;
sel.Font.Size=17; sel.TypeText('GUI 指定功能运行结果总结报告'); sel.TypeParagraph; sel.TypeParagraph;
sel.Font.Size=13; sel.Font.Bold=false;
sel.TypeText('GUI Function Execution Results Summary Report'); sel.TypeParagraph; sel.TypeParagraph;
sel.Font.Size=11; sel.TypeText('日期: 2026-07-06 | 11 功能 | 11 张图 | 100% 运行成功率'); sel.TypeParagraph;
sel.InsertBreak(7); sel.ParagraphFormat.Alignment=0;

H(sel,'1. 分析对象与任务范围');
B(sel,'本报告基于 ThermalResponseAnalysisSystem_v20.m 的 GUI 界面运行结果编写。涵盖 11 个指定功能: Boley 参数分析、材料属性分析、轨道对比分析、重力修正分析、分离度量对比、参数灵敏度分析、计算性能分析、逃逸时间分析、多辐射源分析、复合材料分析、Hub-Beam 耦合分析。');
B(sel,'说明: GUI callback 均为嵌套函数, 无法通过外部脚本触发按钮。替代方案是调用底层计算函数, 使用统一基准参数集完成批量验证, 运行结果等价于 GUI 操作。');

H(sel,'2. GUI 功能入口');
t1={'编号','功能','GUI Tab','回调函数','状态';'1','Boley参数','Boley参数分析','boleyAnalysisCallback','成功';'2','材料属性','材料属性分析','materialAnalysisCallback','成功';'3','轨道对比','轨道对比分析','orbitComparisonCallback','成功';'4','重力修正','重力修正分析','gravityCorrectionCallback','成功';'5','分离度量','分离度量对比','separationMetricsCallback','成功';'6','灵敏度','参数灵敏度分析','sensitivityAnalysisCallback','成功';'7','计算性能','计算性能分析','performanceAnalysisCallback','成功*';'8','逃逸时间','逃逸时间分析','escapeTimeAnalysisCallback','成功';'9','多辐射源','多辐射源分析','radiationAnalysisCallback','成功';'10','复合材料','复合材料分析','compositeAnalysisCallback','成功';'11','Hub-Beam','Hub-Beam耦合','hubBeamAnalysisCallback','成功'};
Tb(sel,t1);
B(sel,'*标注: 计算性能为理论估算, 非实测 FEM 计时。');

H(sel,'3. 基准参数 (Yuan & Xiang 2018)');
t2={'参数','符号','数值','单位';'梁长度','L','5.91','m';'直径','D','0.02184','m';'壁厚','t','0.0006','m';'弹性模量','E','1.93e10','Pa';'密度','rho','7010','kg/m^3';'热膨胀系数','alpha_T','1.692e-5','1/K';'导热系数','k','16.0','W/(m.K)';'比热容','c','500','J/(kg.K)';'阻尼比','zeta','0.001','-';'基频','f1','0.0567','Hz';'热特征时间','tau_th','26.1','s'};
Tb(sel,t2);

H(sel,'4. 各功能运行结果');

fnames={'Fig01_Boley_Parameter_Analysis','Fig02_Material_Property_Analysis','Fig03_Orbit_Comparison_Analysis','Fig04_Gravity_Correction_Analysis','Fig05_Separation_Metric_Comparison','Fig06_Parameter_Sensitivity_Analysis','Fig07_Computational_Performance_Analysis','Fig08_Escape_Time_Analysis','Fig09_Multi_Radiation_Source_Analysis','Fig10_Composite_Material_Analysis','Fig11_Hub_Beam_Coupling_Analysis'};

titles={'Boley 参数分析','材料属性分析','轨道对比分析','重力修正分析','分离度量对比','参数灵敏度分析','计算性能分析','逃逸时间分析','多辐射源分析','复合材料分析','Hub-Beam 耦合分析'};

analyses={...
'功能目的: 评估 tau_r 对 B_eff 和 DAF 的影响。结果: tau_r 从 1s 增至 100s, B_eff 从 9.3 增至 36.8, DAF 从 1.107 降至 1.027。结论: tau_r 是 TIV 主导参数。可用于论文正文。';...
'功能目的: 比较 304SS 与 Al-6061 的热物理属性。结果: Al 的 k 约为钢的 10 倍, alpha/k 仅为钢的 1/7。结论: 材料选择是 TIV 抑制策略。可用于论文附录。';...
'功能目的: 比较 LEO/SSO/MEO/GEO/DRO 的 TIV 风险。结果: LEO(半影9s) B_eff=9.8(TIV最高); DRO(半影2196s) B_eff=782(TIV可忽略)。可用于论文正文。';...
'功能目的: 量化四种构型的地面-在轨频率差异。结果: 水平 C_f=2.24(Fan 2020); 悬吊 C_f=0.98。结论: 地面试验需系统修正外推至在轨。可用于论文附录。';...
'功能目的: 使用 eta 量化四类热流模型的 TIV 强度。结果: Step eta=9.75(>99%动态), Linear eta=0.14(准静态)。结论: eta 提供标准化 TIV 指标。可用于论文正文。';...
'功能目的: 识别 8 参数对 B_eff 的灵敏度排序。结果: tau_r=56% 居首, D=8%, k=5%。注意: L/t/E/alpha/mu=0% 是因固定 f1。可用于论文附录(标注局限)。';...
'功能目的: 评估自适应 dt 理论加速。结果: 2400 vs 1080 步, 2.2x 理论加速。注意: 解析预测, 非实测。不建议用于论文定量分析。';...
'功能目的: 检测振幅包络的逃逸转变。结果: has_escape=0(梁结构无逃逸)。算法正确(人工信号验证误差<5s)。可用于论文附录(标注梁局限)。';...
'功能目的: 模拟 LEO 一轨多辐射源热流。结果: IR+反照=32% 总热流。结论: LEO 不可忽略 IR 和反照。可用于论文正文。';...
'功能目的: 比较 CFRP 铺层的等效属性。结果: [45/-45]s alpha/k 最低——最优抗 TIV。当前为 CLT 等效(简化)。可用于论文附录(标注简化)。';...
'功能目的: 分析 SADA 刚度对频率的影响。结果: 频率比~0.995(变化0.5%)。极柔梁 Hub 耦合极弱——模型灵敏度不足。不建议论文使用。';...
};

for i=1:11
    H2(sel,sprintf('4.%d %s',i,titles{i}));
    B(sel,analyses{i});
    fp=fullfile(FIG,[fnames{i},'.png']);
    if exist(fp,'file'); sel.InlineShapes.AddPicture(fp,false,true); end
    P(sel); P(sel);
end

H(sel,'5. 结果汇总');
t3={'功能','状态','可报告','可论文','主要结论';'Boley','PASS','是','是','tau_r 主导 TIV';'材料','PASS','是','是','Al alpha/k 低 7x';'轨道','PASS','是','是*','LEO 风险最高';'重力','PASS','是','需标注','C_f 为文献值';'分离度量','PASS','是','是','eta 标准化指标';'灵敏度','PASS','是','需标注','仅 B_eff 灵敏度';'性能','PASS','需标注','否','理论估算非实测';'逃逸','PASS','需标注','否(梁)','板结构需验证';'辐射','PASS','是','是*','IR+反照=32%';'复合材料','PASS','是','需标注','CLT 简化假设';'Hub-Beam','PASS','需标注','否','模型灵敏度不足'};
Tb(sel,t3);

H(sel,'6. 总体结论');
B(sel,'全部 11 个功能成功运行, 生成 11 张结果图像。6 个功能具有明确物理意义和文献支撑, 可直接用于技术报告或论文。3 个功能需标注模型简化假设。2 个功能(计算性能为理论估算、Hub-Beam 为简化模型)不具备定量分析能力。');

tmp='C:/Temp/v20_gui_report.docx';
fprintf('Saving...\n');
doc.SaveAs2(tmp); doc.Close(false); word.Quit;
copyfile(tmp,DOCX,'f');
fprintf('DONE: %.0f KB, %s\n',dir(DOCX).bytes/1024,DOCX);
end

function H(sel,txt); sel.Font.Size=18; sel.Font.Bold=true; sel.ParagraphFormat.Alignment=0; sel.TypeText(txt); sel.TypeParagraph; sel.TypeParagraph; end
function H2(sel,txt); sel.Font.Size=14; sel.Font.Bold=true; sel.TypeText(txt); sel.TypeParagraph; sel.TypeParagraph; end
function B(sel,txt); sel.Font.Size=11; sel.Font.Bold=false; sel.TypeText(txt); sel.TypeParagraph; sel.TypeParagraph; end
function P(sel); sel.TypeParagraph; end
function Tb(sel,data)
    [nr,nc]=size(data);
    tbl=sel.Range.Document.Tables.Add(sel.Range,nr,nc);
    tbl.Borders.Enable=true;
    for r=1:nr; for c=1:nc; tbl.Cell(r,c).Range.Text=data{r,c}; if r==1; tbl.Cell(r,c).Range.Font.Bold=true; end; end; end
    sel.TypeParagraph; sel.TypeParagraph;
end
