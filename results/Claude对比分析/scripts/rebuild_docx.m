function rebuild_docx()
od='D:\CC——matlab\TIV_manuscript_Code\results\Claude对比分析';
fd=fullfile(od,'figures_redrawn_png');
rp=fullfile(od,'docs','v21_最终综合验证报告_图表增强版.docx');
fprintf('Building DOCX with margin-enhanced images...\n');

word=actxserver('Word.Application'); word.Visible=false;
doc=word.Documents.Add; sel=word.Selection;
doc.PageSetup.TopMargin=60; doc.PageSetup.BottomMargin=60;
doc.PageSetup.LeftMargin=72; doc.PageSetup.RightMargin=72;

% Cover
sel.ParagraphFormat.Alignment=1;
sel.Font.Name='Times New Roman'; sel.Font.Size=26; sel.Font.Bold=true;
sel.TypeText('空间柔性结构热致动态响应预测'); sel.TypeParagraph;
sel.Font.Size=20; sel.TypeText('v21 程序验证与研究报告'); sel.TypeParagraph; sel.TypeParagraph;
sel.Font.Size=14; sel.Font.Bold=false;
sel.TypeText('Thermal Response Analysis of Space Flexible Structures'); sel.TypeParagraph;
sel.TypeText('Final Validation Report — Enhanced Figures Edition'); sel.TypeParagraph; sel.TypeParagraph;
sel.Font.Size=12; sel.TypeText(['Date: ',datestr(now,'yyyy-mm-dd')]); sel.TypeParagraph;
sel.TypeText('Figure Specs: White bg | No grid | TNR | 600 DPI | 18-22pt labels | 18-22%% margins');
sel.InsertBreak(7);

%% Ch1
h1(sel,'Chapter 1  Executive Summary');
body(sel,'This report presents systematic research validation of Thermal Response Analysis System v21 across seven analysis directions. All figures are regenerated with journal-quality specifications: 600 DPI, pure white background, Times New Roman font, 18-22 pt axis labels, and 18-22% margins on all four sides.','Baseline structure (Yuan & Xiang 2018): L=5.91 m, D=21.84 mm, t=0.6 mm, E=19.3 GPa (Be-Cu), f1=0.057 Hz, tau_T=26.1 s, B0=33.7, DAF0=1.030.');

%% Ch2: A1-A5
h1(sel,'Chapter 2  Time-Domain Thermal-Structural Response');
body(sel,'Four heat flux models with unified line styles: Step=dark blue solid, Linear ramp=green dashed, Sinusoidal=orange dash-dot, Exponential=purple solid.','Each figure includes physical interpretation, engineering significance, and limitations.');

ins(sel,fd,'Fig_A1_HeatFlux','Figure 2.1: Heat flux q(t) comparison — four models. Step flux reaches 1350 W/m2 instantaneously; other models transition over tau_r=100 s.','Step flux is a conservative assumption and should not be equated to actual orbital eclipse heat flux.');
ins(sel,fd,'Fig_A2_DeltaT','Figure 2.2: Temperature difference DeltaT(t) comparison. DeltaT is the direct driver of thermal bending moment.','DeltaT time history from v21 Fourier-FEM temperature solver.');
ins(sel,fd,'Fig_A3_TotalDisp','Figure 2.3: Total tip displacement w_total(t) comparison. Step flux produces maximum overshoot (~100 mm peak); other models show minimal overshoot.','Total = quasi-static (thermal deformation) + dynamic (vibration).');
ins(sel,fd,'Fig_A4_DynamicDisp','Figure 2.4: Dynamic displacement w_dyn(t) comparison. Step: sustained vibration; Linear/Sine: negligible. tau_r is the dominant TIV control parameter.','Light gray y=0 baseline. Legend placed outside to avoid curve occlusion.');
ins(sel,fd,'Fig_A5_FFT','Figure 2.5: FFT spectrum comparison (0-0.3 Hz). Step model shows clear peak at f1=0.057 Hz (gray dashed line).','Fundamental bending mode dominates; amplitudes above 0.3 Hz are negligible.');

%% Ch3: B1-B3
h1(sel,'Chapter 3  Dynamic/Static Separation Method');
body(sel,'Definition: w_dyn(t) = w_total(t) - w_st(t). eta = RMS_dyn/RMS_st (steady-state window: final 30% of simulation). Classification: eta<0.1 quasi-static; 0.1-0.5 mixed; eta>=0.5 dynamic significant.','Han (2022) method provides standardized TIV metric directly from FEM displacement history.');

ins(sel,fd,'Fig_B1_Decomposition','Figure 3.1: Displacement decomposition — w_total (blue), w_st (gray dashed), w_dyn (red).','');
ins(sel,fd,'Fig_B2_Eta','Figure 3.2: Separation ratio eta comparison. Green dashed: eta=0.1 threshold; Red dashed: eta=0.5 (TIV alert). Labels rotated 30 degrees to prevent overlap.','');
ins(sel,fd,'Fig_B3_Energy','Figure 3.3: Energy partition — stacked bar chart (total 100%). Step: >99% dynamic; Linear/Sine: ~100% static.','');

%% Ch4: C1-C3
h1(sel,'Chapter 4  2D Parameter Risk Maps');
body(sel,'Single-parameter sensitivity cannot reveal coupling effects. 2D contour maps simultaneously show joint variation of two parameters.','All risk maps are generated from analytical effective Boley formulation (not FEM). LEO and GEO reference positions are marked with white squares.');

ins(sel,fd,'Fig_C1_RiskMap','Figure 4.1: TIV risk map — tau_r vs f1. Color: DAF-1 (TIV intensity proxy). Red zone (short tau_r + low f1) = high risk. LEO (tau_r=9s, f1=0.057Hz) in red zone.','Analytical model. LEO/GEO markers as white squares.');
ins(sel,fd,'Fig_C2_MaterialMap','Figure 4.2: Material-geometry design map — alpha/k vs D/t. Lower alpha/k = weaker thermal bending. Al-6061 significantly outperforms 304SS.','Analytical model. 304SS reference point marked.');
ins(sel,fd,'Fig_C3_DecayMap','Figure 4.3: Damping-rise time decay map — zeta vs tau_r. High damping + long tau_r = fastest decay. Two complementary TIV suppression strategies.','Analytical model.');

%% Ch5: D1-D3
h1(sel,'Chapter 5  Ground-to-Orbit Extrapolation');
body(sel,'Ground gravity alters equivalent structural dynamics through initial static deflection, geometric configuration, support boundary, and gravity direction — not simply "increases stiffness but decreases frequency".','Fan et al. (2020): horizontal cantilever f_orbit/f_ground = 2.24. Wang et al. (2022): soft suspension best approximates on-orbit conditions.');

ins(sel,fd,'Fig_D1_Frequency','Figure 5.1: Fundamental frequency comparison — four test configurations.','');
ins(sel,fd,'Fig_D2_GroundVsOrbit','Figure 5.2: Ground vs. on-orbit time-domain response. (a) Total displacement. (b) Dynamic displacement. Subfigures have equal width and consistent axis units.','');
ins(sel,fd,'Fig_D3_GravityCorrection','Figure 5.3: Gravity correction factor f_orbit/f_ground. Suspended ~0.98 (best ground simulation); Horizontal ~2.24 (Fan 2020).','');

%% Ch6: E1-E4
h1(sel,'Chapter 6  Thermal Flutter Stability Analysis');
body(sel,'TIV (forced transient response) vs. thermal flutter (self-excited instability) are fundamentally different. Flutter requires sigma>0 (positive growth rate) or DeltaE>0 (net energy input per cycle).','v21 has NOT yet implemented full complex eigenvalue analysis. Current sigma values are obtained from logarithmic fitting of FEM amplitude envelopes.');

ins(sel,fd,'Fig_E1_VibrationTypes','Figure 6.1: Four vibration response types — conceptual illustration. (a) Stable decay, (b) Sustained, (c) Divergent growth (flutter), (d) Limit cycle.','Conceptual illustration, not FEM output. Distinguish from true computational figures.');
ins(sel,fd,'Fig_E2_GrowthRate','Figure 6.2: Growth rate sigma vs. incident angle. sigma>0 region = unstable.','sigma from FEM amplitude envelope fitting, not rigorous eigenvalue analysis.');
ins(sel,fd,'Fig_E3_CriticalAngle','Figure 6.3: Critical flutter angle — closed vs. open section. Open section theta_cr = 95 degrees (much wider unstable range due to bending-torsion coupling).','');
ins(sel,fd,'Fig_E4_CriterionTable','Figure 6.4: Flutter criterion comparison table — Graham (1970), Yuan & Xiang (2018), Fan et al. (2017).','Literature compilation, not computational output.');

%% Ch7: F1-F3
h1(sel,'Chapter 7  Multi-Radiation Orbital Heat Flux Model');
body(sel,'q_total(t) = q_sun(t) + q_albedo(t) + q_IR(t) - q_rad(t). LEO: Earth IR + albedo = 32% of total flux (non-negligible). GEO/DRO: IR+albedo <1% (can approximate as pure solar).','Note: 964 W/m2 definition requires verification — whether absorption coefficient and cos(theta) projection factor have been included.');

ins(sel,fd,'Fig_F1_LEO_Radiation','Figure 7.1: LEO single-orbit radiation component time history. Dashed lines mark eclipse boundaries.','');
ins(sel,fd,'Fig_F2_Penumbra','Figure 7.2: Penumbra transition detail. (a) Exit eclipse. (b) Enter eclipse. LEO penumbra only 9s vs. GEO 150s — key reason for higher LEO TIV risk.','');
ins(sel,fd,'Fig_F3_IR_Impact','Figure 7.3: Impact of Earth IR + albedo on LEO total heat flux (+46%). GEO/DRO can approximate pure solar.','');

%% Ch8: G1-G4
h1(sel,'Chapter 8  Uncertainty Quantification');
body(sel,'Monte Carlo analysis: n=300 samples, 7 parameters with Gaussian distributions. B_eff 95% CI = [23.1, 48.7]. tau_r sensitivity ~85% (dominant).','Parameter distributions are assumed Gaussian (5-20% std of nominal). Results are methodological validation, not quantitative engineering acceptance criteria.');

ins(sel,fd,'Fig_G1_Histogram','Figure 8.1: B_eff distribution histogram. Red solid: mean. Red dashed: 95% CI boundaries.','');
ins(sel,fd,'Fig_G2_BoxPlot','Figure 8.2: eta box plots for different tau_r values. tau_r=1s: highest eta (near-step); tau_r=200s: lowest (quasi-static).','');
ins(sel,fd,'Fig_G3_Sensitivity','Figure 8.3: First-order sensitivity ranking (horizontal bar chart). tau_r dominates with correlation ~0.85.','');
ins(sel,fd,'Fig_G4_UncertaintyFlow','Figure 8.4: Uncertainty propagation workflow — 7-step process.','Conceptual illustration.');

%% Ch9
h1(sel,'Chapter 9  Conclusions and Engineering Recommendations');
body(sel,'Key conclusions: (1) tau_r is the dominant TIV parameter (sensitivity ~85%); (2) eta provides standardized FEM-extracted TIV metric; (3) 2D risk maps reveal parameter coupling; (4) ground tests require three correction factors for orbit extrapolation; (5) open sections have higher flutter risk due to bending-torsion coupling; (6) LEO requires multi-radiation modeling; (7) B_eff 95% CI = [23.1, 48.7], tau_r uncertainty dominates.','Engineering recommendations: Complete TIV analysis for LEO; prefer low alpha/k materials (Al > Steel, CFRP optimal); use soft suspension + gravity correction for ground tests; apply Yuan-Xiang dual criterion for open-section booms; prioritize accurate characterization of tau_r and k values and uncertainties.','Scope: Conclusions are valid only for the Yuan & Xiang (2018) baseline beam parameters (Be-Cu, open thin-walled section). Quantitative values (B_eff, DAF, eta) require recalculation for different structures. All figure data, CSV source files, and MATLAB scripts are preserved in the report directory for reproducibility.');

doc.SaveAs2(rp); doc.Close; word.Quit;
fprintf('DOCX saved: %s\n',rp);
end

function h1(sel,txt)
    sel.Font.Name='Times New Roman'; sel.Font.Size=18; sel.Font.Bold=true; sel.ParagraphFormat.Alignment=0;
    sel.TypeText(txt); sel.TypeParagraph; sel.TypeParagraph;
end
function body(sel,varargin)
    sel.Font.Name='Times New Roman'; sel.Font.Size=12; sel.Font.Bold=false; sel.ParagraphFormat.LineSpacing=16;
    for i=1:nargin-1; sel.TypeText(varargin{i}); sel.TypeParagraph; end; sel.TypeParagraph;
end
function ins(sel,fd,tag,caption,note)
    fp=fullfile(fd,[tag,'.png']);
    if exist(fp,'file')
        shape=sel.InlineShapes.AddPicture(fp,false,true); shape.Width=430;
    else; sel.TypeText(sprintf('[Figure not found: %s.png]',tag)); end
    sel.TypeParagraph;
    sel.Font.Name='Times New Roman'; sel.Font.Size=10; sel.Font.Bold=true; sel.TypeText(caption); sel.TypeParagraph;
    if ~isempty(note); sel.Font.Size=9; sel.Font.Italic=true; sel.TypeText(['Note: ',note]); sel.TypeParagraph; sel.Font.Italic=false; end
    sel.Font.Size=12; sel.Font.Bold=false; sel.TypeParagraph;
end
