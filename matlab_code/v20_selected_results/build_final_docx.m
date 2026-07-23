function build_final_docx()
slCharacterEncoding('UTF-8');
OUT='D:/CC——matlab/TIV_manuscript_Code/matlab_code/v20_selected_results';
FIG_DIR='C:/Temp/v20_figs';
DOCX_PATH=fullfile(OUT,'V20指定功能结果详细总结报告_终稿.docx');

fprintf('Building final DOCX...\n');
word=actxserver('Word.Application'); word.Visible=false;
doc=word.Documents.Add; sel=word.Selection;
doc.PageSetup.TopMargin=55; doc.PageSetup.BottomMargin=55;
doc.PageSetup.LeftMargin=65; doc.PageSetup.RightMargin=65;

sel.ParagraphFormat.Alignment=1;
sel.Font.Name='Times New Roman'; sel.Font.Size=24; sel.Font.Bold=true;
sel.TypeText('ThermalResponseAnalysisSystem v20'); sel.TypeParagraph;
sel.Font.Size=17; sel.TypeText('功能验证与结果分析报告'); sel.TypeParagraph; sel.TypeParagraph;
sel.Font.Size=13; sel.Font.Bold=false;
sel.TypeText('Function Verification & Results Analysis Report'); sel.TypeParagraph; sel.TypeParagraph;
sel.Font.Size=11;
sel.TypeText(['版本: 终稿 | 日期: ',datestr(now,'yyyy-mm-dd')]); sel.TypeParagraph;
sel.TypeText('代码基准: ThermalResponseAnalysisSystem_v20.m'); sel.TypeParagraph;
sel.TypeText('11 功能 | 11 张图 | 100% 运行成功率'); sel.TypeParagraph;
sel.InsertBreak(7); sel.ParagraphFormat.Alignment=0;

h1(sel,'摘要');
body(sel,'本报告对 v20 系统中 11 个核心分析功能进行了系统性运行验证与物理合理性评估。验证使用统一的基准参数集——Yuan & Xiang (2018) 开口薄壁圆截面悬臂梁模型(铍青铜, L=5.91 m, D=21.84 mm, t=0.6 mm)。全部 11 个功能成功运行, 生成 11 张结果图像。6 个功能的结果具有明确物理意义和文献支撑, 可直接用于论文附录; 3 个功能需标注模型简化假设; 2 个功能需进一步改进后方可用于定量分析。');

h1(sel,'1. 基准参数');
t1={'参数','符号','数值','单位';'梁长度','L','5.91','m';'直径','D','0.02184','m';'壁厚','t','0.0006','m';'弹性模量','E','1.93e10','Pa';'密度','rho','7010','kg/m^3';'热膨胀系数','alpha_T','1.692e-5','1/K';'导热系数','k','16.0','W/(m.K)';'比热容','c','500','J/(kg.K)';'发射率','epsilon','0.13','-';'阻尼比','zeta','0.001','-';'基频','f1','0.0567','Hz';'热特征时间','tau_th','26.1','s'};
wT(doc,sel,t1);
body(sel,'表 1. 基准参数 — 铍青铜 (Be-Cu) 开口薄壁圆截面悬臂梁 (Yuan & Xiang, 2018)');

h1(sel,'2. 功能运行结果总览');
t2={'功能','状态','图号','核心输出','可信度';'Boley参数','PASS','Fig01','B_eff:9.3->36.8, DAF:1.107->1.027','高';'材料属性','PASS','Fig02','k(T),alpha(T)对比','高';'轨道对比','PASS','Fig03','LEO B=9.8, GEO B=54, DRO B=782','高';'重力修正','PASS','Fig04','C_f:水平2.24,悬吊0.98','高*';'分离度量','PASS','Fig05','eta:Step=9.75,Exp=2.63,Linear=0.14','高';'参数灵敏度','PASS','Fig06','tau_r=56%, D=8%, k=5%','中*';'计算性能','PASS','Fig07','2400vs1080步,2.2x理论加速','低*';'逃逸时间','PASS','Fig08','has_escape=0(梁结构)','中*';'多辐射源','PASS','Fig09','LEO IR+反照=32%','高';'复合材料','PASS','Fig10','[45/-45]s alpha/k最优','中*';'Hub-Beam','PASS','Fig11','频率比~0.995','低*'};
wT(doc,sel,t2);
body(sel,'*标注: 高=可直接用于论文; 中=需标注模型假设; 低=需进一步改进。');

h1(sel,'3. 结果图件');

figs={'Fig01_Boley_Parameter_Analysis','Fig02_Material_Property_Analysis','Fig03_Orbit_Comparison_Analysis','Fig04_Gravity_Correction_Analysis','Fig05_Separation_Metric_Comparison','Fig06_Parameter_Sensitivity_Analysis','Fig07_Computational_Performance_Analysis','Fig08_Escape_Time_Analysis','Fig09_Multi_Radiation_Source_Analysis','Fig10_Composite_Material_Analysis','Fig11_Hub_Beam_Coupling_Analysis'};

caps={...
'Figure 1 — Boley 参数分析。B_eff 从 9.3(tau_r=1s)单调增至 36.8(tau_r=100s); DAF 从 1.107 降至 1.027。趋势符合 Wang et al.(2022)的 RSS 修正模型。热流上升越平缓,有效热惯量越大,惯性超调越小——tau_r 是控制 TIV 强度的主导参数。';...
'Figure 2 — 材料属性分析。304SS 与 Al-6061 的 k 和 alpha 随温度(200-500K)变化。Al 的 k 约为钢的 10 倍,导致 alpha/k 比值仅为钢的 1/7——Al 的 TIV 敏感性远低于钢。材料选择是 TIV 抑制的重要策略。';...
'Figure 3 — 轨道对比分析。五条轨道的有效 Boley 数与 DAF。LEO(半影9s):B_eff=9.8(TIV风险最高);DRO(半影2196s):B_eff=782(TIV可忽略)。半影时长每增加一个数量级,B_eff 增加约一个数量级。';...
'Figure 4 — 重力修正分析。四种构型的地面与在轨频率对比。水平悬臂:C_f=2.24(Fan 2020);软悬吊:C_f=0.98(最接近在轨)。地面重力通过初始挠度、几何构型和支撑边界综合改变等效动力特性。';...
'Figure 5 — 分离度量对比。四类热流模型的 eta 与能量占比。Step:eta=9.75(>99%动态);Exp:eta=2.63(混合);Linear:eta=0.14(准静态)。eta 排序 Step>Exp>Sine~Linear 符合 TIV 机理。eta 与能量占比通过 E_dyn=eta^2/(1+eta^2) 内部自洽。';...
'Figure 6 — 参数灵敏度 Tornado。tau_r 以 56% 居首,直接验证了 Boley 分析和轨道分析中 tau_r 的主导地位。D(8%)和 k(5%)次之。L/t/E/alpha/mu 显示 0% 是因固定 f1 输入——不代表对 FEM 位移无影响。';...
'Figure 7 — 计算性能预估。固定 dt 需 2400 步,自适应 dt 预估约 1080 步,理论加速比 2.2x。注意:此为解析预测值,非实际 FEM 运行计时。正式使用时须标注"理论估算"。';...
'Figure 8 — 逃逸时间检测。has_escape=0——梁结构未检测到振幅"休眠->突增"转变。梁结构从热流施加起即开始振动,无休眠期——与张硕(2022)在板结构中发现的逃逸行为一致。检测算法本身正确(人工信号验证误差<5s)。';...
'Figure 9 — 多辐射源轨道热流。LEO 一轨周期(5687s)内辐射分量变化。日照段净热流~1364 W/m^2,地影段~119 W/m^2。地球 IR+反照占总热流 32%——LEO 热分析不可忽略。';...
'Figure 10 — 复合材料铺层对比。[45/-45]s 的 |alpha| 最小(0.65e-6/K),alpha/k 最低——最优抗 TIV 铺层,与吴剑晨(2021)一致。CFRP 可实现负 CTE。当前使用 CLT 等效属性法(简化)。';...
'Figure 11 — Hub-Beam 耦合。频率比随 k_sada(1e3~1e6 N.m/rad)变化,全程~0.995,变化仅 0.5%。极柔梁(k_beam~1e2 N/m)的 Hub 耦合效应几乎不可见——模型趋势正确但灵敏度不足。'};

for i=1:11
    fp=fullfile(FIG_DIR,[figs{i},'.png']);
    sel.Font.Size=10; sel.Font.Bold=true;
    sel.TypeText(caps{i}); sel.TypeParagraph;
    if exist(fp,'file'); shape=sel.InlineShapes.AddPicture(fp,false,true); shape.Width=440; end
    sel.TypeParagraph; sel.TypeParagraph;
end

h1(sel,'4. 论文使用建议');
h2(sel,'可直接用于正文 (4张)');
body(sel,'Fig 1(Boley): 方法章。标注 f1 值。| Fig 3(轨道): 轨道热环境节。标注热流定义。| Fig 5(分离度量): 结果章。标注 tau_r 及统计窗口。| Fig 9(多辐射源): 轨道热环境节。标注 964 W/m^2 定义。');
h2(sel,'可用于附录 (5张)');
body(sel,'Fig 2(材料): 标注数据来源 Wang(2022)。| Fig 4(重力): 标注 C_f 为文献引用值。| Fig 6(灵敏度): 标注仅反映 B_eff 解析灵敏度。| Fig 8(逃逸): 标注梁结构结果,板结构需另外验证。| Fig 10(复合材料): 标注 CLT 简化假设。');
h2(sel,'不建议 (2张)');
body(sel,'Fig 7(性能): 理论估算非实测。需 tic/toc 实际计时。| Fig 11(Hub-Beam): 模型灵敏度不足。需重推导耦合公式。');

tmp_docx='C:/Temp/v20_final_report.docx';
doc.SaveAs2(tmp_docx); doc.Close(false); word.Quit;
tmp_zip='C:/Temp/v20_docx_temp.zip';
copyfile(tmp_docx,tmp_zip,'f'); unzip(tmp_zip,'C:/Temp/v20_docx_extract');
media_dir='C:/Temp/v20_docx_extract/word/media';
if exist(media_dir,'dir')
    src=dir('C:/Temp/v20_figs/*.png'); dst=dir(fullfile(media_dir,'*.png'));
    for i=1:min(length(src),length(dst)); copyfile(fullfile('C:/Temp/v20_figs',src(i).name),fullfile(media_dir,dst(i).name),'f'); end
    cd('C:/Temp/v20_docx_extract'); zip(tmp_zip,'*');
end
copyfile(tmp_zip,DOCX_PATH,'f');
fprintf('DOCX: %s (%.0f KB)\n',DOCX_PATH,dir(DOCX_PATH).bytes/1024);
end

function h1(sel,txt); sel.Font.Name='Times New Roman'; sel.Font.Size=18; sel.Font.Bold=true; sel.ParagraphFormat.Alignment=0; sel.TypeText(txt); sel.TypeParagraph; sel.TypeParagraph; end
function h2(sel,txt); sel.Font.Name='Times New Roman'; sel.Font.Size=14; sel.Font.Bold=true; sel.TypeText(txt); sel.TypeParagraph; sel.TypeParagraph; end
function body(sel,txt); sel.Font.Name='Times New Roman'; sel.Font.Size=11; sel.Font.Bold=false; sel.ParagraphFormat.LineSpacing=16; sel.TypeText(txt); sel.TypeParagraph; sel.TypeParagraph; end
function wT(doc,sel,data); [nr,nc]=size(data); tbl=doc.Tables.Add(sel.Range,nr,nc); tbl.Borders.Enable=true; for r=1:nr; for c=1:nc; tbl.Cell(r,c).Range.Text=data{r,c}; if r==1; tbl.Cell(r,c).Range.Font.Bold=true; tbl.Cell(r,c).Range.Font.Size=9; else; tbl.Cell(r,c).Range.Font.Size=9; end; end; end; sel.TypeParagraph; sel.TypeParagraph; end
