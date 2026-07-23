function build_docx_simple()
od='D:\CC——matlab\TIV_manuscript_Code\results\Claude对比分析';
fd=fullfile(od,'figures_redrawn_png');
rp=fullfile(od,'docs','v21_最终综合验证报告_图表增强版.docx');

fprintf('Building DOCX from: %s\n', fd);
% Verify images exist
figs={'Fig_A1_HeatFlux','Fig_A2_DeltaT','Fig_A3_TotalDisp','Fig_A4_DynamicDisp','Fig_A5_FFT',...
      'Fig_B1_Decomposition','Fig_B2_Eta','Fig_B3_Energy',...
      'Fig_C1_RiskMap','Fig_C2_MaterialMap','Fig_C3_DecayMap',...
      'Fig_D1_Frequency','Fig_D2_GroundVsOrbit','Fig_D3_GravityCorrection',...
      'Fig_E1_VibrationTypes','Fig_E2_GrowthRate','Fig_E3_CriticalAngle','Fig_E4_CriterionTable',...
      'Fig_F1_LEO_Radiation','Fig_F2_Penumbra','Fig_F3_IR_Impact',...
      'Fig_G1_Histogram','Fig_G2_BoxPlot','Fig_G3_Sensitivity','Fig_G4_UncertaintyFlow'};
nFigs=length(figs);
for i=1:nFigs
    fp=fullfile(fd,[figs{i},'.png']);
    if ~exist(fp,'file'); fprintf('MISSING: %s\n',figs{i}); end
end

word=actxserver('Word.Application'); word.Visible=false;
doc=word.Documents.Add; sel=word.Selection;
doc.PageSetup.TopMargin=50; doc.PageSetup.BottomMargin=50;
doc.PageSetup.LeftMargin=60; doc.PageSetup.RightMargin=60;

% Title
sel.ParagraphFormat.Alignment=1;
sel.Font.Name='Times New Roman'; sel.Font.Size=22; sel.Font.Bold=true;
sel.TypeText('Thermal Response Analysis of Space Flexible Structures'); sel.TypeParagraph;
sel.Font.Size=16; sel.TypeText('v21 Validation Report — Enhanced Figures Edition'); sel.TypeParagraph;
sel.TypeParagraph;
sel.Font.Size=11; sel.Font.Bold=false;
sel.TypeText(['Generated: ',datestr(now,'yyyy-mm-dd HH:MM')]); sel.TypeParagraph;
sel.TypeText(sprintf('Figures: %d | Format: White bg, No grid, TNR, 600 DPI, 18-22%% margins',nFigs));
sel.TypeParagraph; sel.InsertBreak(7);

captions={
'Fig A1: Heat flux q(t) — Step(blue solid), Linear(green dashed), Sine(orange dash-dot), Exp(purple solid).';
'Fig A2: Temperature difference DeltaT(t) — Four heat flux models.';
'Fig A3: Total tip displacement w_{total}(t) — Four models. Step overshoot ~100mm peak.';
'Fig A4: Dynamic displacement w_{dyn}(t). Light gray y=0 baseline. Legend outside to avoid occlusion.';
'Fig A5: FFT spectrum (0-0.3 Hz). Gray dashed: f1=0.057 Hz. Amplitudes above 0.3 Hz negligible.';
'Fig B1: Displacement decomposition. Blue: w_{total}, Gray dashed: w_{st}, Red: w_{dyn}.';
'Fig B2: Separation ratio eta. Green dashed: eta=0.1. Red dashed: eta=0.5 (TIV alert). Labels rotated 30deg.';
'Fig B3: Energy partition — stacked bar (100%% total). Step: >99%% dynamic; Linear/Sine: ~100%% static.';
'Fig C1: TIV risk map — tau_r vs f1. Color: DAF-1 (%%). LEO/GEO marked with white squares. (Analytical model)';
'Fig C2: Material-geometry design map — alpha/k vs D/t. Lower alpha/k = weaker thermal bending. (Analytical)';
'Fig C3: Damping-rise time decay map — zeta vs tau_r. High damping + long tau_r = fastest decay. (Analytical)';
'Fig D1: Fundamental frequency f1 — four ground test configurations.';
'Fig D2: Ground vs. on-orbit time-domain response. a) Total displacement. b) Dynamic displacement.';
'Fig D3: Gravity correction factor f_orbit/f_ground. Suspended ~0.98 (best); Horizontal ~2.24 (Fan 2020).';
'Fig E1: Vibration response types — conceptual illustration. (a) Stable decay, (b) Sustained, (c) Divergent growth, (d) Limit cycle. (Method demo)';
'Fig E2: Growth rate sigma vs. incident angle theta. sigma>0 = unstable region. From FEM envelope fitting.';
'Fig E3: Critical flutter angle — Closed section (~0deg) vs. Open section (~95deg).';
'Fig E4: Flutter criterion comparison — Graham(1970), Yuan-Xiang(2018), Fan et al.(2017). (Literature compilation)';
'Fig F1: LEO single-orbit radiation components. Dashed lines: eclipse boundaries. Solar(blue), Earth IR(red), Albedo(green), -Radiation(magenta).';
'Fig F2: Penumbra transition detail. a) Exit eclipse. b) Enter eclipse. LEO penumbra 9s vs GEO 150s.';
'Fig F3: Impact of Earth IR + albedo on LEO total flux (+46%%). GEO/DRO can approximate pure solar.';
'Fig G1: B_eff Monte Carlo distribution (n=300). Red solid: mean. Red dashed: 95%% CI bounds.';
'Fig G2: eta box plots for different tau_r. tau_r=1s: highest eta. tau_r=200s: lowest.';
'Fig G3: First-order sensitivity ranking (horizontal bar). tau_r dominates (|correlation| ~0.85).';
'Fig G4: Uncertainty propagation workflow — 7 steps from parameter definition to reporting. (Method demo).'};

for i=1:nFigs
    fp=fullfile(fd,[figs{i},'.png']);
    sel.Font.Name='Times New Roman'; sel.Font.Size=10; sel.Font.Bold=true;
    sel.TypeText(captions{i}); sel.TypeParagraph;
    if exist(fp,'file')
        shape=sel.InlineShapes.AddPicture(fp,false,true);
        shape.Width=430;
    else
        sel.TypeText(sprintf('[MISSING: %s.png]',figs{i}));
    end
    sel.TypeParagraph; sel.TypeParagraph;
end

fprintf('Saving...\n');
try
    doc.SaveAs2(rp);
catch
    % Fallback: save to temp ASCII path then copy
    tmp='C:\Temp\v21_report.docx';
    doc.SaveAs2(tmp);
    copyfile(tmp,rp,'f');
    delete(tmp);
end
doc.Close(false);
word.Quit;
fprintf('Done: %s (%d figures)\n',rp,nFigs);
end
