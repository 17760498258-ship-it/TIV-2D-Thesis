function fig = TIV_2D_GUI()
% TIV_2D_GUI v5.5 — literature-traceable 2D plate TIV analysis
% 主链: 2.5D 双表面热 FEM → 一致热载荷 → Mindlin Q4 → Newmark
% 说明: 当前版本是单向顺序热-结构耦合，不包含结构变形对热流的反馈。

%% 路径
% Always derive the project root from this file instead of the current
% working directory. Put this project's source tree first so an older TIV
% copy already present on the MATLAB path cannot shadow dependencies.
guiFile = mfilename('fullpath');
if isempty(guiFile)
    error('TIV_2D_GUI:PathBootstrap', ...
        'Cannot determine the full path of TIV_2D_GUI.m.');
end
scriptDir = fileparts(guiFile);
projectRoot = fileparts(scriptDir);
srcRoot = fullfile(projectRoot, 'src');
if ~isfolder(srcRoot)
    error('TIV_2D_GUI:PathBootstrap', ...
        'Project source directory was not found: %s', srcRoot);
end
addpath(genpath(srcRoot), '-begin');
legacyDir = fullfile(projectRoot, 'matlab_code');
if isfolder(legacyDir)
    addpath(legacyDir, '-end');
end
rehash path;

requiredFunctions = { ...
    'run_tiv_2d_case', ...
    'build_rectangular_plate_mesh', ...
    'assemble_thermal_2d', ...
    'solve_transient_heat_2d', ...
    'assemble_plate_system', ...
    'define_plate_boundary', ...
    'solve_plate_transient', ...
    'compute_tiv_screening_metrics', ...
    'showAll_v6', ...
    'export_results_2d'};
pathAudit = struct('projectRoot', projectRoot, 'srcRoot', srcRoot, ...
    'resolved', struct(), 'missing', {{}}, 'foreign', {{}});
for dependencyIdx = 1:numel(requiredFunctions)
    dependencyName = requiredFunctions{dependencyIdx};
    dependencyFile = which(dependencyName);
    pathAudit.resolved.(dependencyName) = dependencyFile;
    if isempty(dependencyFile)
        pathAudit.missing{end+1} = dependencyName;
    elseif ~startsWith(dependencyFile, [srcRoot filesep], ...
            'IgnoreCase', true)
        pathAudit.foreign{end+1} = sprintf('%s -> %s', ...
            dependencyName, dependencyFile);
    end
end
if ~isempty(pathAudit.missing)
    error('TIV_2D_GUI:MissingDependency', ...
        ['Required project functions are unavailable after path setup: %s\n' ...
         'Expected source root: %s'], ...
        strjoin(pathAudit.missing, ', '), srcRoot);
end
if ~isempty(pathAudit.foreign)
    error('TIV_2D_GUI:ForeignDependency', ...
        ['Another TIV copy is shadowing this project:\n%s\n' ...
         'Expected source root: %s'], ...
        strjoin(pathAudit.foreign, newline), srcRoot);
end

%% 主界面
fig = uifigure('Name','Plate TIV Analysis v5.5 — 二维板热致振动分析',...
    'Position',[10 10 1700 950],'Resize','on','Color',[0.94 0.94 0.94]);
fig.Tag='TIV_2D_GUI_v5_5';
setappdata(fig, 'TIVPathAudit', pathAudit);
mainGrid = uigridlayout(fig,[1,2],...
    'ColumnWidth',{430,'1x'},'Padding',[4 4 4 4],'ColumnSpacing',4);

leftGrid = uigridlayout(mainGrid,[2,1],...
    'RowHeight',{'1x',135},'Padding',[0 0 0 0],'RowSpacing',4);
leftGrid.Layout.Row=1; leftGrid.Layout.Column=1;

LP = uipanel(leftGrid,'Title',' Parameters / 参数 ','FontSize',12,...
    'FontWeight','bold','BackgroundColor',[0.96 0.96 0.98],...
    'Scrollable','on');
LP.Layout.Row=1; LP.Layout.Column=1;
LG = uigridlayout(LP,[76,1],'RowHeight',repmat({22},1,76),...
    'Padding',[6 4 6 4],'RowSpacing',3);
r=1; FS=10;

% Geometry
addSec(LG,r,'── Geometry / 几何 ──',[0 0.3 0.6]); r=r+1;
[~,LxE]=addRow(LG,r,'Lx (m):',1.0,[0.1 100]); r=r+1;
[~,LyE]=addRow(LG,r,'Ly (m):',0.5,[0.1 100]); r=r+1;
[~,hE] =addRow(LG,r,'h (mm):',5.0,[1e-2 50]); r=r+1;
[~,nxE]=addRow(LG,r,'nx:',10,[2 50]); r=r+1;
[~,nyE]=addRow(LG,r,'ny:',5,[2 50]); r=r+1;
nxE.ValueDisplayFormat='%.0f'; nyE.ValueDisplayFormat='%.0f';
geoInf=uilabel(LG,'Text','','FontSize',9,'FontColor',[0.3 0.5 0.6]);
geoInf.Layout.Row=r; r=r+1;

% Material
addSec(LG,r,'── Material / 力学 ──',[0 0.5 0.2]); r=r+1;
[~,EE] =addRow(LG,r,'E (GPa):',8,[1 1000]); r=r+1;
[~,rE] =addRow(LG,r,'ρ (kg/m³):',1800,[10 20000]); r=r+1;
[~,nE] =addRow(LG,r,'ν:',0.3,[0 0.499]); r=r+1;
[~,zE] =addRow(LG,r,'ζ:',0.03,[0 0.5]); r=r+1;
matInf=uilabel(LG,'Text','','FontSize',9,'FontColor',[0.3 0.5 0.6]);
matInf.Layout.Row=r; r=r+1;

% Thermal
addSec(LG,r,'── Thermal / 热学 ──',[0.8 0.2 0.1]); r=r+1;
[~,aE] =addRow(LG,r,'α_T (/K):',40e-6,[1e-8 1e-3]); r=r+1;
[~,kE] =addRow(LG,r,'k (W/m·K):',0.6,[0.01 1000]); r=r+1;
[~,cE] =addRow(LG,r,'c_p (J/kg·K):',1000,[10 5000]); r=r+1;
[~,asE]=addRow(LG,r,'α_solar:',0.5,[0 1]); r=r+1;
[~,epE]=addRow(LG,r,'ε_IR:',0.7,[0.01 1]); r=r+1;
[~,t0E]=addRow(LG,r,'T₀=T_ref (K):',293,[4 1000]); r=r+1;
[~,tsE]=addRow(LG,r,'T_space (K):',4,[0 500]); r=r+1;
asE.Tooltip='顶面太阳吸收率；吸收热流为 α_solar·q_incident';
epE.Tooltip='顶面与底面的红外发射率';
tsE.Tooltip='深空辐射背景温度';

% Heat flux
addSec(LG,r,'── Heat Flux / 热流 ──',[0.7 0.5 0.1]); r=r+1;
hfD=uidropdown(LG,...
    'Items',{'step / 阶跃','linear ramp / 线性过渡',...
             'half-sine ramp / 半正弦过渡','exponential ramp / 指数过渡'},...
    'ItemsData',{'STEP','RAMP','SINUSOIDAL','EXPONENTIAL'},...
    'Value','RAMP','FontSize',FS);
hfD.Layout.Row=r; hfD.Layout.Column=[1 2]; r=r+1;
spD=uidropdown(LG,...
    'Items',{'Uniform full plate',...
             'Prescribed x-gradient (2D benchmark)',...
             'Prescribed y-gradient (2D benchmark)',...
             'Half illuminated: x >= Lx/2',...
             'Half illuminated: y >= Ly/2'},...
    'ItemsData',{'UNIFORM','GRADIENT_X','GRADIENT_Y','HALF_X','HALF_Y'},...
    'Value','UNIFORM','FontSize',FS);
spD.Layout.Row=r; spD.Layout.Column=[1 2]; r=r+1;
spD.Tooltip=['Spatial illumination benchmark. A flat plate under an ' ...
    'unobstructed distant Sun is uniformly illuminated; gradient/half ' ...
    'modes represent prescribed shadowing tests.'];
[~,imE]=addRow(LG,r,'q_inc,max (W/m²):',1400,[0 10000]); r=r+1;
[~,trE]=addRow(LG,r,'τ_r (s):',8,[0 10000]); r=r+1;
[~,saE]=addRow(LG,r,'Sun θ_n (°):',60,[0 180]); r=r+1;
hfNote=uilabel(LG,'Text','单次明暗过渡；非均匀选项用于二维导热/遮挡基准',...
    'FontSize',9,'FontColor',[0.45 0.35 0.1]);
hfNote.Layout.Row=r; hfNote.Layout.Column=[1 2]; r=r+1;
fluxInf=uilabel(LG,'Text','','FontSize',9,'FontColor',[0.65 0.2 0.05],...
    'HorizontalAlignment','left');
fluxInf.Layout.Row=r; fluxInf.Layout.Column=[1 2]; r=r+1;
saE.Tooltip='太阳光与板面法向夹角；有效入射热流乘以 max(cos θ_n,0)';

% Boundary
addSec(LG,r,'── Boundary / 边界 ──',[0.3 0.3 0.7]); r=r+1;
bcD=uidropdown(LG,...
    'Items',{'Cantilever / CFFF',...
             'Simply supported — in-plane movable',...
             'Simply supported — in-plane immovable',...
             'Fully clamped / CCCC',...
             'Two opposite edges clamped / CFCF'},...
    'ItemsData',{'CFFF','SSSS_MOVABLE','SSSS_IMMOVABLE',...
                 'CCCC_MOVABLE_INPLANE','CFCF'},...
    'Value','CFFF','FontSize',FS);
bcD.Layout.Row=r; bcD.Layout.Column=[1 2]; r=r+1;

% Gravity
addSec(LG,r,'── Gravity / 重力 ──',[0.5 0.5 0.5]); r=r+1;
grC=uicheckbox(LG,'Text','Include Gravity (g=9.81 m/s²)',...
    'Value',false,'FontSize',FS);
grC.Layout.Row=r; r=r+1;

% Solver
addSec(LG,r,'── Solver / 求解 ──',[0.2 0.6 0.2]); r=r+1;
[~,dtE]=addRow(LG,r,'dt (s):',0.02,[1e-4 10]); r=r+1;
[~,teE]=addRow(LG,r,'t_end (s):',25,[0.1 10000]); r=r+1;
cpC=uicheckbox(LG,'Text','One-way thermal → structure',...
    'Value',true,'Enable','off','FontSize',FS);
cpC.Layout.Row=r; r=r+1;
cpC.Tooltip='当前后端只支持单向顺序耦合；尚未实现结构变形对热边界的反馈';

% Observation
addSec(LG,r,'── Observe / 观测 ──',[0.4 0.4 0.4]); r=r+1;
obsGrid=uigridlayout(LG,[1,3],'Padding',[0 0 0 0]);
obsGrid.Layout.Row=r; obsGrid.Layout.Column=[1 2];
ocC=uicheckbox(obsGrid,'Text','Center','Value',true,'FontSize',FS-1);
ocK=uicheckbox(obsGrid,'Text','Primary','Value',true,'FontSize',FS-1);
ocM=uicheckbox(obsGrid,'Text','Mid-edge','Value',true,'FontSize',FS-1);

% Fixed operation footer (kept visible while the parameter panel scrolls)
opPanel=uipanel(leftGrid,'Title',' Operations / 操作 ','FontSize',11,...
    'FontWeight','bold','BackgroundColor',[0.95 0.95 0.97]);
opPanel.Layout.Row=2; opPanel.Layout.Column=1;
opGrid=uigridlayout(opPanel,[4,1],...
    'RowHeight',{25,25,25,22},'Padding',[5 3 5 3],'RowSpacing',3);
btnR1=uigridlayout(opGrid,[1,3],'ColumnWidth',{'1x','1x','1x'},...
    'Padding',[0 0 0 0],'ColumnSpacing',4);
btnR1.Layout.Row=1;
btnRun=makeBtn(btnR1,'▶ Run',[0.2 0.7 0.3],@runCB);
btnPreview=makeBtn(btnR1,'Preview',[0.7 0.6 0.2],@prevCB);
btnClear=makeBtn(btnR1,'Clear',[0.8 0.2 0.2],@clrCB);
btnR2=uigridlayout(opGrid,[1,3],'ColumnWidth',{'1x','1x','1x'},...
    'Padding',[0 0 0 0],'ColumnSpacing',4);
btnR2.Layout.Row=2;
btnMulti=makeBtn(btnR2,'Multi-Model',[0.1 0.5 0.7],@multiCB);
btnBC=makeBtn(btnR2,'BC Compare',[0.5 0.3 0.6],@bcCB);
btnSens=makeBtn(btnR2,'Sensitivity',[0.1 0.6 0.5],@sensCB);
btnR3=uigridlayout(opGrid,[1,3],'ColumnWidth',{'1x','1x','1x'},...
    'Padding',[0 0 0 0],'ColumnSpacing',4);
btnR3.Layout.Row=3;
btnDAF=makeBtn(btnR3,'DAF-α 2D',[0.1 0.2 0.6],@dafCB);
btnFreq=makeBtn(btnR3,'Freq Energy',[0.3 0.5 0.2],@freqEnergyCB);
btnExport=makeBtn(btnR3,'Export',[0.2 0.5 0.8],@expCB);

stL=uilabel(opGrid,'Text','Ready. Press ▶ Run.','FontSize',10,...
    'FontColor',[0.3 0.3 0.3]);
stL.Layout.Row=4;

% Stable component tags support reproducible GUI tests and scripted studies.
LxE.Tag='input_Lx'; LyE.Tag='input_Ly'; hE.Tag='input_h_mm';
nxE.Tag='input_nx'; nyE.Tag='input_ny'; EE.Tag='input_E_GPa';
rE.Tag='input_rho'; nE.Tag='input_nu'; zE.Tag='input_zeta';
aE.Tag='input_alpha_T'; kE.Tag='input_k'; cE.Tag='input_cp';
asE.Tag='input_alpha_solar'; epE.Tag='input_epsilon_IR';
t0E.Tag='input_T0'; tsE.Tag='input_Tspace';
hfD.Tag='input_heat_model'; imE.Tag='input_q_nominal';
spD.Tag='input_spatial_model';
trE.Tag='input_tau_r'; saE.Tag='input_sun_angle_normal';
bcD.Tag='input_boundary'; grC.Tag='input_gravity';
dtE.Tag='input_dt'; teE.Tag='input_t_end';
ocC.Tag='observe_center'; ocK.Tag='observe_primary'; ocM.Tag='observe_mid_edge';
btnRun.Tag='button_run'; btnPreview.Tag='button_preview';
btnClear.Tag='button_clear'; btnMulti.Tag='button_multi_model';
btnBC.Tag='button_bc_compare'; btnSens.Tag='button_sensitivity';
btnDAF.Tag='button_daf_scan'; btnFreq.Tag='button_frequency_energy';
btnExport.Tag='button_export'; stL.Tag='status_label';

%% 结果页签
RP=uipanel(mainGrid,'Title',' Results / 结果 ','FontSize',12,...
    'FontWeight','bold','BackgroundColor',[0.98 0.98 0.98]);
RP.Layout.Row=1; RP.Layout.Column=2;
tg=uitabgroup(RP);
tg.Tag='result_tabs';

    function [t,ax]=newTab2(nAx)
        t=uitab(tg,'Title',''); ax=cell(1,nAx);
        if nAx==1
            g=uigridlayout(t,[1,1],'Padding',[3 3 3 3]); ax{1}=uiaxes(g);
        elseif nAx==2
            g=uigridlayout(t,[2,1],'RowHeight',{'1x','1x'},'Padding',[3 3 3 3]);
            ax{1}=uiaxes(g); ax{2}=uiaxes(g);
        elseif nAx==3
            g=uigridlayout(t,[1,3],'Padding',[3 3 3 3]);
            for jAx=1:3, ax{jAx}=uiaxes(g); end
        elseif nAx==4
            g=uigridlayout(t,[2,2],'Padding',[3 3 3 3]);
            for jAx=1:4, ax{jAx}=uiaxes(g); end
        else
            error('TIV_2D_GUI:newTab2','Unsupported axes count: %d',nAx);
        end
    end

[t1,a1]=newTab2(3); t1.Title='Overview';
axO1=a1{1}; axO2=a1{2}; axO3=a1{3};
[t2,a2]=newTab2(2); t2.Title='Time History';
axTH1=a2{1}; axTH2=a2{2};
[t3,a3]=newTab2(2); t3.Title='Temperature';
axTP1=a3{1}; axTP2=a3{2};
[t4,a4]=newTab2(2); t4.Title='Field Contours';
axFC1=a4{1}; axFC2=a4{2};
[t5,a5]=newTab2(1); t5.Title='FFT'; axFFT=a5{1};
[t6,a6]=newTab2(3); t6.Title='Decomposition';
axDC1=a6{1}; axDC2=a6{2}; axDC3=a6{3};
[t7,a7]=newTab2(2); t7.Title='Model Compare';
axMC1=a7{1}; axMC2=a7{2};
axMC1.Tag='axes_model_response';
axMC2.Tag='axes_model_heatflux';
[t8,a8]=newTab2(2); t8.Title='BC Effects';
axBC1=a8{1}; axBC2=a8{2};
axBC1.Tag='axes_bc_response';
axBC2.Tag='axes_bc_frequency';
[t9,a9]=newTab2(1); t9.Title='Coupling'; axCP1=a9{1};
[t10,a10]=newTab2(2); t10.Title='Sensitivity';
axSN1=a10{1}; axSN2=a10{2};
axSN1.Tag='axes_sensitivity_thickness';
axSN2.Tag='axes_sensitivity_cte';
[t11,a11]=newTab2(1); t11.Title='Gravity'; axGR1=a11{1};
[t14,a14]=newTab2(3); t14.Title='DAF-α (2D)';
axDA1=a14{1}; axDA2=a14{2}; axDA3=a14{3};
axDA1.Tag='axes_daf_dynamic_scale';
axDA3.Tag='axes_daf_thermal_scale';
[t15,a15]=newTab2(4); t15.Title='Freq Energy';
axFE1=a15{1}; axFE2=a15{2}; axFE3=a15{3}; axFE4=a15{4};
axFE1.Tag='axes_input_spectrum';
axFE2.Tag='axes_response_spectrum';
axFE3.Tag='axes_modal_band_energy';
[t16,a16]=newTab2(3); t16.Title='Physics Audit';
axPA1=a16{1}; axPA2=a16{2}; axPA3=a16{3};
axPA1.Tag='axes_heat_balance';
axPA2.Tag='axes_mechanical_energy';
axPA3.Tag='axes_conservation_residual';
t12=uitab(tg,'Title','Data');
resTbl=uitable(t12,'ColumnName',{'Parameter','Value','Unit'},...
    'ColumnWidth',{220,170,80},'FontSize',11);
resTbl.Tag='result_table';
t13=uitab(tg,'Title','Report');
repTxt=uitextarea(t13,'FontSize',10,'Editable','off');
repTxt.Tag='result_report';

allAx=[axO1 axO2 axO3 axTH1 axTH2 axTP1 axTP2 axFC1 axFC2 axFFT ...
    axDC1 axDC2 axDC3 axMC1 axMC2 axBC1 axBC2 axCP1 axSN1 axSN2 ...
    axGR1 axDA1 axDA2 axDA3 axFE1 axFE2 axFE3 axFE4];
allAx=[allAx axPA1 axPA2 axPA3];
for styleIdx=1:numel(allAx)
    set(allAx(styleIdx),'FontName','Times New Roman','FontSize',12,...
        'Box','on','LineWidth',1,'TickDir','in',...
        'TickLength',[0.01 0.01],'Color','white',...
        'XColor',[0 0 0],'YColor',[0 0 0]);
    grid(allAx(styleIdx),'off');
end

allButtons=[btnRun btnPreview btnClear btnMulti btnBC btnSens btnDAF btnFreq btnExport];
store=struct('R',[],'da',[],'freq',[],'lastParams',[]);
setappdata(fig,'TIVStore',store);

% 参数联动
derivedFields=[LxE LyE hE nxE nyE EE nE asE epE t0E tsE imE saE];
for ifld=1:numel(derivedFields)
    derivedFields(ifld).ValueChangedFcn=@derivedCB;
end
spD.ValueChangedFcn=@derivedCB;
ocC.ValueChangedFcn=@observationCB;
ocK.ValueChangedFcn=@observationCB;
ocM.ValueChangedFcn=@observationCB;
updateDerivedDisplay();

%% 回调
    function runCB(~,~)
        setBusy(true,'Solving...');
        busyGuard=onCleanup(@()setBusy(false,''));
        solveTimer=tic;
        try
            p=buildP();
            validateInputs(p);
            R=runCaseChecked(p);
            store.R=R; store.lastParams=p;
            syncStore();
            showAll_v6(R,axO1,axO2,axO3,axTH1,axTH2,axTP1,axTP2,...
                axFC1,axFC2,axFFT,axDC1,axDC2,axDC3,resTbl,repTxt,tg,t1);
            showAdditionalTabs(R);
            applyObservationSelection();
            stL.Text=sprintf(['Done | ratio %.3f | f1 %.2f Hz | ' ...
                'Tfinal %.1f K | dTpk %.3f K | audit %s | %.1f s'],...
                R.DAF.point,R.modal.f1,R.thermal.T_avg_final_max,...
                R.thermal.dT_peak_max,R.physicsAudit.status,toc(solveTimer));
            stL.Tooltip=sprintf(['Successful run: response ratio=%.6f, f1=%.6f Hz, ' ...
                'Tavg final max=%.6f K, thickness-gradient peak=%.6f K.'],...
                R.DAF.point,R.modal.f1,R.thermal.T_avg_final_max,...
                R.thermal.dT_peak_max);
        catch ME
            stL.Text=['Error: ' ME.message];
            uialert(fig,ME.message,'Calculation Error');
            fprintf('[GUI ERROR] %s\n',ME.getReport);
        end
    end

    function prevCB(~,~)
        try
            p=buildP(); validateInputs(p);
            f1e=estimateF1(p);
            tauTh=p.material.rho*p.material.cp*(p.geometry.h/2)^2/p.material.kz;
            screening=compute_tiv_screening_metrics(tauTh,f1e, ...
                p.heatFlux.riseTime,p.heatFlux.temporalModel);
            T1=screening.T1;
            timeRatio=screening.timeRatio;
            bSqrt=screening.B_sqrt;
            filterIndex=screening.omegaTau;
            dafScreen=screening.DAF_firstModeReference;
            periodSteps=T1/p.solver.dt;
            riseSteps=p.heatFlux.riseTime/p.solver.dt;
            [qProjected,qAbsorbed,qRadiation,qNet,teq]=heatAuditFromP(p);
            notes={...
                '══ Screening Preview / 快速估算 ══';...
                sprintf('f1(est)=%.4f Hz | T1=%.4f s',f1e,T1);...
                sprintf('tau_th=%.4f s | tau_th/T1=%.2f | B_sqrt=%.2f',tauTh,timeRatio,bSqrt);...
                sprintf(['omega1*tau_th=%.2f | transition filter=%.4f | ' ...
                    'gradient filter=%.4f'],filterIndex, ...
                    screening.transitionFilter,screening.gradientFilter);...
                sprintf('first-mode reference ratio=%.4f (%s)', ...
                    dafScreen,screening.regime);...
                sprintf('q: nominal %.1f -> projected %.1f -> absorbed %.1f W/m2',...
                    p.heatFlux.qMax,qProjected,qAbsorbed);...
                sprintf('At T0: radiation %.1f | net %.1f W/m2 | Teq %.1f K',...
                    qRadiation,qNet,teq);...
                sprintf('Time resolution: %.1f steps/T1 | %.1f steps/tau_r',periodSteps,riseSteps);...
                ['注：f1 为边界相关薄板/梁估算；一阶参考值不是二维板精确解，' ...
                 '最终以 FEM Run、能量审计与收敛性结果为准。']};
            if periodSteps<20
                notes{end+1}='⚠ 建议减小 dt，使每个一阶周期至少约 20 个时间步。';
            end
            if ~strcmp(p.heatFlux.temporalModel,'STEP') && riseSteps<10
                notes{end+1}='⚠ 建议减小 dt，使热流过渡至少约 10 个时间步。';
            end
            repTxt.Value=notes;
            stL.Text=sprintf('Preview: f1≈%.3f Hz | q_abs≈%.1f W/m² | net@T0≈%.1f W/m²',...
                f1e,qAbsorbed,qNet);
            tg.SelectedTab=t13;
        catch ME
            stL.Text=['Preview error: ' ME.message];
            uialert(fig,ME.message,'Input Error');
        end
    end

    function multiCB(~,~)
        setBusy(true,'Multi-model comparison...');
        busyGuard=onCleanup(@()setBusy(false,''));
        try
            baseCase=buildP(); validateInputs(baseCase);
            models={'STEP','RAMP','SINUSOIDAL','EXPONENTIAL'};
            names={'Step','Linear ramp','Half-sine ramp','Exponential ramp'};
            cols={[0 0 0],[0 0.45 0.74],[0.85 0.33 0.1],[0 0.62 0.45]};
            styles={'-','--','-.',':'};
            cla(axMC1); hold(axMC1,'on'); cla(axMC2); hold(axMC2,'on');
            nValid=0;
            for imod=1:numel(models)
                stL.Text=sprintf('Multi-model %d/%d...',imod,numel(models)); drawnow;
                ci=baseCase;
                ci.heatFlux.temporalModel=models{imod};
                ci.heatFlux.riseTime=trE.Value;
                ci.solver.tEnd=min(baseCase.solver.tEnd,30);
                try
                    ri=runCaseChecked(ci);
                    obs=resultObservation(ri); nid=obs.primaryObs;
                    plot(axMC1,ri.t_vec,ri.dyn.W_total(nid,:)*1000,...
                        'Color',cols{imod},'LineStyle',styles{imod},...
                        'LineWidth',2,'DisplayName',names{imod});
                    plot(axMC2,ri.t_vec,ri.heatFluxTimeHistory,...
                        'Color',cols{imod},'LineStyle',styles{imod},...
                        'LineWidth',2,'DisplayName',names{imod});
                    nValid=nValid+1;
                catch ME
                    fprintf('[GUI] Multi-model %s failed: %s\n',names{imod},ME.message);
                    plot(axMC1,NaN,NaN,'x','Color',cols{imod},...
                        'DisplayName',[names{imod} ' FAILED']);
                end
            end
            hold(axMC1,'off'); hold(axMC2,'off');
            legend(axMC1,'Location','best'); legend(axMC2,'Location','best');
            xlabel(axMC1,'Time (s)'); ylabel(axMC1,'Primary displacement (mm)');
            title(axMC1,'Temporal Model Comparison');
            xlabel(axMC2,'Time (s)'); ylabel(axMC2,'Incident Heat Flux (W/m^2)');
            title(axMC2,'Applied Heat-Flux Histories');
            tg.SelectedTab=t7;
            stL.Text=sprintf('Multi-model done: %d/%d valid.',nValid,numel(models));
        catch ME
            stL.Text=['Multi-model error: ' ME.message];
            uialert(fig,ME.message,'Multi-Model Error');
        end
    end

    function bcCB(~,~)
        setBusy(true,'Boundary-condition comparison...');
        busyGuard=onCleanup(@()setBusy(false,''));
        try
            baseCase=buildP(); validateInputs(baseCase);
            bcs={'CFFF','SSSS_MOVABLE','SSSS_IMMOVABLE',...
                 'CCCC_MOVABLE_INPLANE','CFCF'};
            names={'CFFF','SSSS movable','SSSS immovable','CCCC','CFCF'};
            cols=lines(numel(bcs));
            fqs=nan(1,numel(bcs));
            cla(axBC1); hold(axBC1,'on');
            for ibc=1:numel(bcs)
                stL.Text=sprintf('BC compare %d/%d...',ibc,numel(bcs)); drawnow;
                ci=baseCase; ci.boundary.type=bcs{ibc};
                ci.mesh.nx=min(baseCase.mesh.nx,10);
                ci.mesh.ny=min(baseCase.mesh.ny,6);
                ci.solver.tEnd=min(baseCase.solver.tEnd,15);
                try
                    ri=runCaseChecked(ci);
                    obs=resultObservation(ri); nid=obs.primaryObs;
                    plot(axBC1,ri.t_vec,ri.dyn.W_total(nid,:)*1000,...
                        'Color',cols(ibc,:),'LineWidth',2,...
                        'DisplayName',sprintf('%s (%s)',names{ibc},obs.primaryLabel));
                    fqs(ibc)=ri.modal.f1;
                catch ME
                    fprintf('[GUI] BC %s failed: %s\n',names{ibc},ME.message);
                end
            end
            hold(axBC1,'off'); legend(axBC1,'Location','best');
            xlabel(axBC1,'Time (s)'); ylabel(axBC1,'Primary displacement (mm)');
            title(axBC1,'BC-Specific Primary Responses');
            cla(axBC2); bar(axBC2,categorical(names),fqs);
            ylabel(axBC2,'f_1 (Hz)'); title(axBC2,'Fundamental Frequency');
            tg.SelectedTab=t8; stL.Text='BC comparison done.';
        catch ME
            stL.Text=['BC comparison error: ' ME.message];
            uialert(fig,ME.message,'Boundary Comparison Error');
        end
    end

    function sensCB(~,~)
        setBusy(true,'Sensitivity scan...');
        busyGuard=onCleanup(@()setBusy(false,''));
        try
            baseCase=buildP(); validateInputs(baseCase);
            baseCase.mesh.nx=min(baseCase.mesh.nx,8);
            baseCase.mesh.ny=min(baseCase.mesh.ny,4);
            baseCase.solver.tEnd=min(baseCase.solver.tEnd,10);
            hVals=[1 2 3 5 8]/1000;
            aVals=[10 23.6 40 60 80]*1e-6;
            wMaxH=nan(size(hVals)); wMaxA=nan(size(aVals));
            for ih=1:numel(hVals)
                stL.Text=sprintf('Thickness sensitivity %d/%d...',ih,numel(hVals)); drawnow;
                ci=baseCase; ci.geometry.h=hVals(ih);
                try
                    ri=runCaseChecked(ci);
                    wMaxH(ih)=max(abs(ri.dyn.W_total(:)))*1000;
                catch ME
                    fprintf('[GUI] h sensitivity failed: %s\n',ME.message);
                end
            end
            for ia=1:numel(aVals)
                stL.Text=sprintf('CTE sensitivity %d/%d...',ia,numel(aVals)); drawnow;
                ci=baseCase; ci.material.alpha=aVals(ia);
                try
                    ri=runCaseChecked(ci);
                    wMaxA(ia)=max(abs(ri.dyn.W_total(:)))*1000;
                catch ME
                    fprintf('[GUI] alpha sensitivity failed: %s\n',ME.message);
                end
            end
            cla(axSN1); plot(axSN1,hVals*1000,wMaxH,'b-o',...
                'LineWidth',2,'MarkerSize',8,'MarkerFaceColor','b');
            xlabel(axSN1,'h (mm)'); ylabel(axSN1,'Max field |w| (mm)');
            title(axSN1,'Thickness Sensitivity'); grid(axSN1,'on');
            cla(axSN2); plot(axSN2,aVals*1e6,wMaxA,'r-s',...
                'LineWidth',2,'MarkerSize',8,'MarkerFaceColor','r');
            xlabel(axSN2,'\alpha_T (\times10^{-6}/K)');
            ylabel(axSN2,'Max field |w| (mm)');
            title(axSN2,'CTE Sensitivity'); grid(axSN2,'on');
            tg.SelectedTab=t10; stL.Text='Sensitivity scan done.';
        catch ME
            stL.Text=['Sensitivity error: ' ME.message];
            uialert(fig,ME.message,'Sensitivity Error');
        end
    end

    function dafCB(~,~)
        if isempty(store.R)
            stL.Text='Run first, then DAF-α.'; return;
        end
        setBusy(true,'DAF-α scan...');
        busyGuard=onCleanup(@()setBusy(false,''));
        try
            R=store.R; cd=R.caseDef;
            f1=R.modal.f1; T1=1/max(f1,0.01);
            tauTh=R.boley.tau_th;
            tauMin=max(T1/25,1e-4);
            tauMax=max(30*T1,5*tauTh);
            nScan=12;
            if isappdata(fig,'TIVFastValidation') && ...
                    logical(getappdata(fig,'TIVFastValidation'))
                nScan=4;
                tauMax=min(tauMax,3*T1);
            end
            tauList=logspace(log10(tauMin),log10(tauMax),nScan);
            dafVals=nan(size(tauList));
            referenceVals=nan(size(tauList));
            errMsgs=cell(size(tauList));
            for idaf=1:numel(tauList)
                tauR=tauList(idaf);
                screeningPoint=compute_tiv_screening_metrics( ...
                    tauTh,f1,tauR,'RAMP');
                referenceVals(idaf)=screeningPoint.DAF_firstModeReference;
                ci=cd;
                ci.heatFlux.riseTime=tauR;
                ci.heatFlux.temporalModel='RAMP';
                ci.solver.tEnd=tauR+max(8*T1,min(2*tauTh,30*T1));
                dtTarget=min([cd.solver.dt,T1/40,tauR/10]);
                dtFloor=min(T1/250,tauR/10);
                ci.solver.dt=max(dtTarget,dtFloor);
                stL.Text=sprintf('DAF scan %d/%d | tau_r=%.3g s | dt=%.3g s',...
                    idaf,numel(tauList),tauR,ci.solver.dt);
                drawnow;
                try
                    ri=runCaseChecked(ci);
                    dafVals(idaf)=ri.DAF.point;
                catch ME
                    errMsgs{idaf}=ME.message;
                end
            end
            alphaDyn=tauList/T1;
            alphaTh=tauList/max(tauTh,eps);
            valid=isfinite(dafVals);
            store.da=struct('tauRise',tauList,'alpha_dyn',alphaDyn,...
                'alpha_th',alphaTh,'DAF_point',dafVals,...
                'firstModeReference',referenceVals,...
                'tau_th',tauTh,'f1_FEM',f1,'valid',valid,'errors',{errMsgs});
            syncStore();

            cla(axDA1);
            if any(valid)
                semilogx(axDA1,alphaDyn(valid),dafVals(valid),'b-o',...
                    'LineWidth',2,'MarkerSize',6,'MarkerFaceColor','b', ...
                    'DisplayName','2D FEM finite-record ratio');
                hold(axDA1,'on');
                semilogx(axDA1,alphaDyn,referenceVals,'k--', ...
                    'LineWidth',1.5,'DisplayName','First-mode reference');
                hold(axDA1,'off');
                legend(axDA1,'Location','best');
            end
            xlabel(axDA1,'\alpha_{dyn}=\tau_r/T_1');
            ylabel(axDA1,'DAF_{primary}');
            title(axDA1,sprintf('DAF-\\alpha_{dyn} | f_1=%.3f Hz',f1));
            grid(axDA1,'on');

            cla(axDA2); axis(axDA2,'off'); hold(axDA2,'on');
            text(axDA2,0.05,0.92,sprintf('Primary point: %s',R.observation.primaryLabel),'FontSize',11);
            text(axDA2,0.05,0.76,sprintf('f1=%.4f Hz | T1=%.4f s',f1,T1),'FontSize',11);
            text(axDA2,0.05,0.60,sprintf('tau_th=%.4f s | B_sqrt=%.2f | omega1*tau_th=%.2f',...
                tauTh,R.boley.B_sqrt,R.boley.omegaTau),'FontSize',11);
            text(axDA2,0.05,0.44,sprintf('First-mode ref=%.4f | FEM ratio=%.4f',...
                R.boley.DAF_firstModeReference,R.DAF.point),'FontSize',11);
            text(axDA2,0.05,0.28,sprintf('Valid scan points: %d/%d',sum(valid),numel(valid)),'FontSize',11);
            if any(~valid)
                text(axDA2,0.05,0.12,'Failed points retained as NaN','FontSize',10,'Color','r');
            end
            hold(axDA2,'off');

            cla(axDA3);
            if any(valid)
                semilogx(axDA3,alphaTh(valid),dafVals(valid),'r-s',...
                    'LineWidth',2,'MarkerSize',6,'MarkerFaceColor','r', ...
                    'DisplayName','2D FEM finite-record ratio');
                hold(axDA3,'on');
                semilogx(axDA3,alphaTh,referenceVals,'k--', ...
                    'LineWidth',1.5,'DisplayName','First-mode reference');
                hold(axDA3,'off');
                legend(axDA3,'Location','best');
            end
            xlabel(axDA3,'\alpha_{th}=\tau_r/\tau_{th}');
            ylabel(axDA3,'DAF_{primary}');
            title(axDA3,sprintf('DAF-\\alpha_{th} | \\tau_{th}=%.4f s',tauTh));
            grid(axDA3,'on');
            tg.SelectedTab=t14;
            stL.Text=sprintf('DAF-α done: %d/%d valid.',sum(valid),numel(valid));
        catch ME
            stL.Text=['DAF-α error: ' ME.message];
            uialert(fig,ME.message,'DAF-α Error');
            fprintf('[GUI] DAF error: %s\n',ME.getReport);
        end
    end

    function freqEnergyCB(~,~)
        if isempty(store.R)
            stL.Text='Run first, then Freq Energy.'; return;
        end
        try
            R=store.R; obs=resultObservation(R); nid=obs.primaryObs;
            dt=R.t_vec(2)-R.t_vec(1);
            [fq,Aq]=computeSpectrumGui(R.heatFluxTimeHistory,dt);
            [fw,Aw]=computeSpectrumGui(R.dyn.W_dyn(nid,:)*1000,dt);
            fn=R.modal.frequencies(:)';
            nModes=min(6,numel(fn)); fn=fn(1:nModes);
            recordLength=R.t_vec(end)-R.t_vec(1);
            physicalResolution=1/max(recordLength,eps);
            qRatio=modalBandRatios(fq,Aq,fn);
            wRatio=modalBandRatios(fw,Aw,fn);
            store.freq=struct('f',fw,'heatFluxAmplitude',Aq,...
                'responseAmplitude',Aw,'naturalFrequencies',fn,...
                'inputEnergyRatio',qRatio,'responseEnergyRatio',wRatio, ...
                'recordLength_s',recordLength, ...
                'physicalFrequencyResolution_Hz',physicalResolution);
            syncStore();

            qMask=fq>0 & fq<=min(5,max(fq));
            cla(axFE1); area(axFE1,fq(qMask),Aq(qMask),...
                'FaceColor',[1 0.75 0.75],'EdgeColor','r');
            xlabel(axFE1,'Frequency (Hz)'); ylabel(axFE1,'|Q(f)|');
            title(axFE1,'Finite-Record Heat-Flux Spectrum (Hann Window)');

            wMask=fw>0 & fw<=min(5,max(fw));
            cla(axFE2); area(axFE2,fw(wMask),Aw(wMask),...
                'FaceColor',[0.7 0.85 1],'EdgeColor','b');
            hold(axFE2,'on');
            for imode=1:nModes
                xline(axFE2,fn(imode),'--','Color',[0.8 0.2 0.2]);
            end
            hold(axFE2,'off');
            xlabel(axFE2,'Frequency (Hz)'); ylabel(axFE2,'|W_{dyn}(f)| (mm)');
            title(axFE2,sprintf('%s Finite-Record Dynamic Spectrum',obs.primaryLabel));

            cla(axFE3);
            bar(axFE3,1:nModes,[qRatio(:),wRatio(:)],'grouped');
            xlabel(axFE3,'Mode #'); ylabel(axFE3,'Band energy ratio (%)');
            title(axFE3,'Energy within \pm15% Modal Bands');
            legend(axFE3,{'Heat-flux input','Dynamic response'},'Location','best');

            cla(axFE4); axis(axFE4,'off'); hold(axFE4,'on');
            text(axFE4,0.05,0.88,sprintf('Observation: %s (node %d)',obs.primaryLabel,nid),'FontSize',11);
            text(axFE4,0.05,0.70,sprintf('f1(FEM)=%.4f Hz | f_main(FFT)=%.4f Hz',...
                R.modal.f1,R.frequency.f_main),'FontSize',11);
            text(axFE4,0.05,0.52,sprintf('Input energy near f1: %.2f%%',qRatio(1)),'FontSize',11);
            text(axFE4,0.05,0.34,sprintf('Response energy near f1: %.2f%%',wRatio(1)),'FontSize',11);
            text(axFE4,0.05,0.16,sprintf( ...
                'Nyquist=%.2f Hz | physical df~%.3f Hz | ratio=%.3f', ...
                1/(2*dt),physicalResolution,R.DAF.point),'FontSize',11);
            hold(axFE4,'off');
            tg.SelectedTab=t15;
            stL.Text=sprintf('Frequency energy done. f1-band response=%.2f%%',wRatio(1));
        catch ME
            stL.Text=['Frequency energy error: ' ME.message];
            uialert(fig,ME.message,'Frequency Analysis Error');
            fprintf('[GUI] Frequency error: %s\n',ME.getReport);
        end
    end

    function expCB(~,~)
        if isempty(store.R)
            stL.Text='Run first, then Export.'; return;
        end
        if isappdata(fig,'TIVExportRoot')
            exportRoot=getappdata(fig,'TIVExportRoot');
        else
            exportRoot=fullfile(projectRoot,'results','2D_plate');
        end
        runStamp=char(datetime('now','Format','yyyyMMdd_HHmmss_SSS'));
        outDir=fullfile(exportRoot,runStamp);
        if ~exist(outDir,'dir'), mkdir(outDir); end
        try
            if exist('export_results_2d','file')
                export_results_2d(store.R,outDir);
            else
                plot_2D_results(store.R,outDir);
            end
            setappdata(fig,'TIVLastExportDir',outDir);
            stL.Text=['Exported: ' outDir];
        catch ME
            stL.Text=['Export failed: ' ME.message];
            uialert(fig,ME.message,'Export Error');
        end
    end

    function clrCB(~,~)
        for clearIdx=1:numel(allAx), safeClear(allAx(clearIdx)); end
        store=struct('R',[],'da',[],'freq',[],'lastParams',[]);
        syncStore();
        resTbl.Data={}; repTxt.Value={'Cleared.'}; stL.Text='Cleared.';
    end

    function derivedCB(src,~)
        if isequal(src,nxE) || isequal(src,nyE)
            src.Value=round(src.Value);
        end
        updateDerivedDisplay();
    end

    function observationCB(~,~)
        if ~isempty(store.R), applyObservationSelection(); end
    end

%% GUI helpers
    function p=buildP()
        p.geometry.Lx=LxE.Value;
        p.geometry.Ly=LyE.Value;
        p.geometry.h=hE.Value/1000;
        p.mesh.nx=round(nxE.Value);
        p.mesh.ny=round(nyE.Value);

        p.material.E=EE.Value*1e9;
        p.material.rho=rE.Value;
        p.material.nu=nE.Value;
        p.material.alpha=aE.Value;
        p.material.kx=kE.Value;
        p.material.ky=kE.Value;
        p.material.kz=kE.Value;
        p.material.cp=cE.Value;
        p.material.epsilon=epE.Value;

        p.surface.top.absorptivity=asE.Value;
        p.surface.top.emissivity=epE.Value;
        p.surface.bottom.absorptivity=0;
        p.surface.bottom.emissivity=epE.Value;

        p.thermal.T0=t0E.Value;
        p.thermal.T_initial=t0E.Value;
        p.thermal.T_ref=t0E.Value;
        p.thermal.T_space=tsE.Value;

        p.heatFlux.temporalModel=hfD.Value;
        p.heatFlux.spatialModel=spD.Value;
        p.heatFlux.qMax=imE.Value;
        p.heatFlux.startTime=0;
        p.heatFlux.riseTime=trE.Value;
        p.heatFlux.sunAngleDeg=saE.Value;

        p.boundary.type=bcD.Value;
        p.solver.dt=dtE.Value;
        p.solver.tEnd=teE.Value;
        p.solver.radiationModel='NONLINEAR_T4';
        p.analysis.couplingMode='ONE_WAY_SEQUENTIAL';
        p.analysis.structuralModel='LINEAR_MINDLIN';

        p.damping.type='RAYLEIGH';
        p.damping.model='RAYLEIGH';
        p.damping.zeta=zE.Value;

        p.gravity.enabled=grC.Value;
        p.gravity.g_value=9.81*double(grC.Value);

        p.observation.showCenter=ocC.Value;
        p.observation.showPrimary=ocK.Value;
        p.observation.showMidEdge=ocM.Value;
        p.metadata.guiVersion='5.5';
    end

    function validateInputs(p)
        if p.solver.tEnd<=p.solver.dt
            error('TIV_2D_GUI:TimeRange',...
                't_end 必须大于 dt，并至少包含两个时间步。');
        end
        if p.mesh.nx<2 || p.mesh.ny<2
            error('TIV_2D_GUI:Mesh','nx 和 ny 必须至少为 2。');
        end
        if p.thermal.T_space>p.thermal.T0
            warning('T_space > T0: 深空背景将对板产生净加热，而非冷却。');
        end
        if ~strcmp(p.heatFlux.temporalModel,'STEP') && p.heatFlux.riseTime<=0
            error('TIV_2D_GUI:RiseTime','非阶跃热流的 τ_r 必须大于 0。');
        end
    end

    function R=runCaseChecked(p)
        R=run_tiv_2d_case(p);
        if ~isfield(R,'status') || ~strcmp(R.status,'OK')
            msg='Unknown solver failure';
            if isfield(R,'failures') && ~isempty(R.failures)
                msg=strjoin(R.failures,'; ');
            end
            error('TIV_2D_GUI:SolverFailed','%s',msg);
        end
    end

    function f1e=estimateF1(p)
        D=p.material.E*p.geometry.h^3/(12*(1-p.material.nu^2));
        waveScale=sqrt(D/(p.material.rho*p.geometry.h));
        fSS=(pi/2)*waveScale*(1/p.geometry.Lx^2+1/p.geometry.Ly^2);
        switch upper(p.boundary.type)
            case 'CFFF'
                beta1=1.875104068711961;
                f1e=beta1^2*waveScale/(2*pi*p.geometry.Lx^2);
            case {'SSSS_MOVABLE','SSSS_IMMOVABLE'}
                f1e=fSS;
            case {'CCCC_MOVABLE_INPLANE','CCCC_IMMOVABLE'}
                f1e=1.5*fSS;
            case 'CFCF'
                f1e=1.25*fSS;
            otherwise
                f1e=fSS;
        end
    end

    function updateDerivedDisplay()
        Lx=LxE.Value; Ly=LyE.Value; h=hE.Value/1000;
        nx=round(nxE.Value); ny=round(nyE.Value);
        area=Lx*Ly; nElem=nx*ny; nNodes=(nx+1)*(ny+1); nDOF=5*nNodes;
        Eval=EE.Value*1e9; nu=nE.Value;
        G=Eval/(2*(1+nu));
        D=Eval*h^3/(12*(1-nu^2));
        geoInf.Text=sprintf('A=%.3g m² | AR=%.3g | elem=%d | DOF=%d',...
            area,Lx/max(Ly,eps),nElem,nDOF);
        matInf.Text=sprintf('D=%.3g N·m | G=%.3g GPa',D,G/1e9);
        pAudit=buildP();
        [qProjected,qAbsorbed,qRadiation,qNet,~]=heatAuditFromP(pAudit);
        fluxInf.Text=sprintf(['%s | avg proj %.0f | abs %.0f | ' ...
            'rad0 %.0f | net %.0f W/m²'],...
            char(spD.Value),...
            qProjected,qAbsorbed,qRadiation,qNet);
        if qNet<0
            fluxInf.FontColor=[0.1 0.35 0.75];
            fluxInf.Tooltip='当前平台值在初始温度下为净冷却；这不是求解器符号错误。';
        else
            fluxInf.FontColor=[0.75 0.2 0.05];
            fluxInf.Tooltip='当前平台值在初始温度下为净加热。';
        end
    end

    function [qProjected,qAbsorbed,qRadiation,qNet,teq]=heatAuditFromP(p)
        sigmaSB=5.67e-8;
        cosineFactor=max(cosd(p.heatFlux.sunAngleDeg),0);
        switch upper(p.heatFlux.spatialModel)
            case 'UNIFORM'
                spatialAreaFactor=1;
            case {'GRADIENT_X','GRADIENT_Y','HALF_X','HALF_Y'}
                spatialAreaFactor=0.5;
            otherwise
                error('TIV_2D_GUI:SpatialHeatFlux', ...
                    'Unknown spatial heat-flux model "%s".', ...
                    p.heatFlux.spatialModel);
        end
        qProjected=p.heatFlux.qMax*cosineFactor*spatialAreaFactor;
        alphaSum=p.surface.top.absorptivity+p.surface.bottom.absorptivity;
        epsilonSum=p.surface.top.emissivity+p.surface.bottom.emissivity;
        qAbsorbed=alphaSum*qProjected;
        qRadiation=epsilonSum*sigmaSB*...
            (p.thermal.T0^4-p.thermal.T_space^4);
        qNet=qAbsorbed-qRadiation;
        if epsilonSum>0
            teq=(qAbsorbed/(epsilonSum*sigmaSB)+p.thermal.T_space^4)^0.25;
        else
            teq=NaN;
        end
    end

    function syncStore()
        setappdata(fig,'TIVStore',store);
    end

    function setBusy(isBusy,message)
        state='on';
        if isBusy, state='off'; end
        for ibtn=1:numel(allButtons)
            allButtons(ibtn).Enable=state;
        end
        if isBusy
            stL.Text=message; drawnow;
        end
    end

    function safeClear(ax)
        tab=ancestor(ax,'uitab');
        cla(ax);
        if ~isempty(tab)
            cb=findall(tab,'Type','ColorBar');
            if ~isempty(cb), delete(cb); end
        end
    end

    function obs=resultObservation(R)
        if isfield(R,'observation') && isfield(R.observation,'primaryObs')
            obs=R.observation;
        else
            obs=select_observation_nodes_2d(R.mesh,R.caseDef.boundary.type,...
                R.caseDef.geometry.Lx,R.caseDef.geometry.Ly);
        end
    end

    function showAdditionalTabs(R)
        obs=resultObservation(R); nid=obs.primaryObs;
        t=R.t_vec;
        dT=R.thermal.T_top(nid,:)-R.thermal.T_bot(nid,:);
        wqs=R.dyn.W_qs(nid,:)*1000;
        cla(axCP1);
        yyaxis(axCP1,'left');
        plot(axCP1,t,dT,'r-','LineWidth',2);
        ylabel(axCP1,'T_{top}-T_{bottom} (K)');
        yyaxis(axCP1,'right');
        plot(axCP1,t,wqs,'b--','LineWidth',2);
        ylabel(axCP1,'Quasi-static w (mm)');
        xlabel(axCP1,'Time (s)');
        title(axCP1,sprintf('One-Way Transfer: Thermal Gradient \\rightarrow %s Deflection',...
            obs.primaryLabel));
        grid(axCP1,'on');

        cla(axGR1);
        if isfield(R.dyn,'W_gravity') && any(abs(R.dyn.W_gravity)>0)
            wg=R.dyn.W_gravity(nid)*1000;
            hold(axGR1,'on');
            plot(axGR1,t,R.dyn.W_total(nid,:)*1000,'k-','LineWidth',2,...
                'DisplayName','Total response');
            plot(axGR1,t,R.dyn.W_qs(nid,:)*1000,'r--','LineWidth',1.5,...
                'DisplayName','Thermal quasi-static');
            yline(axGR1,wg,'b-.','LineWidth',1.5,...
                'DisplayName',sprintf('Gravity static offset = %.3g mm',wg));
            hold(axGR1,'off'); legend(axGR1,'Location','best');
            xlabel(axGR1,'Time (s)'); ylabel(axGR1,'Displacement (mm)');
            title(axGR1,sprintf('Gravity Contribution at %s',obs.primaryLabel));
        else
            axis(axGR1,'off');
            text(axGR1,0.5,0.55,'Gravity disabled for this run',...
                'HorizontalAlignment','center','FontSize',14);
            text(axGR1,0.5,0.42,'Enable “Include Gravity” and rerun to populate this tab.',...
                'HorizontalAlignment','center','FontSize',11);
        end

        hf=R.heatFluxAudit;
        cla(axPA1); hold(axPA1,'on');
        plot(axPA1,t,hf.absorbedTotal,'r-','LineWidth',2, ...
            'DisplayName','Absorbed solar');
        plot(axPA1,t,hf.radiatedIntervalAverage,'b--','LineWidth',1.5, ...
            'DisplayName','Radiated to space');
        plot(axPA1,t,hf.netIntervalAverage,'k-','LineWidth',1.5, ...
            'DisplayName','Net surface input');
        yline(axPA1,0,':','Color',[0.35 0.35 0.35], ...
            'HandleVisibility','off');
        hold(axPA1,'off'); legend(axPA1,'Location','best');
        xlabel(axPA1,'Time (s)'); ylabel(axPA1,'Area-average heat flux (W/m^2)');
        title(axPA1,sprintf('Heat Balance: %s (area factor %.3f)', ...
            hf.spatialModel,hf.spatialAreaFactor));
        grid(axPA1,'on');

        me=R.dyn.energy;
        cla(axPA2); hold(axPA2,'on');
        plot(axPA2,t,me.kinetic_J,'b-','LineWidth',1.5, ...
            'DisplayName','Kinetic');
        plot(axPA2,t,me.strain_J,'r-','LineWidth',1.5, ...
            'DisplayName','Strain');
        plot(axPA2,t,me.dampingDissipation_J,'g--','LineWidth',1.5, ...
            'DisplayName','Damping dissipation');
        plot(axPA2,t,me.externalWork_J,'k:','LineWidth',2, ...
            'DisplayName','External work');
        hold(axPA2,'off'); legend(axPA2,'Location','best');
        xlabel(axPA2,'Time (s)'); ylabel(axPA2,'Energy / work (J)');
        title(axPA2,'Mechanical Energy-Work Consistency');
        grid(axPA2,'on');

        cla(axPA3); hold(axPA3,'on');
        semilogy(axPA3,t,max(R.thermal.energyBalance.residual,realmin), ...
            'r-','LineWidth',1.5,'DisplayName','Thermal');
        semilogy(axPA3,t,max(me.balanceRelative,realmin), ...
            'b--','LineWidth',1.5,'DisplayName','Mechanical');
        hold(axPA3,'off'); legend(axPA3,'Location','best');
        xlabel(axPA3,'Time (s)'); ylabel(axPA3,'Relative residual');
        title(axPA3,sprintf('Conservation Audit: %s',R.physicsAudit.status));
        grid(axPA3,'on');
    end

    function applyObservationSelection()
        setNamedLineVisibility(axTH1,'Center',ocC.Value);
        setNamedLineVisibility(axTH1,'Primary',ocK.Value);
        setNamedLineVisibility(axTH1,'Mid-edge',ocM.Value);
        setNamedLineVisibility(axO3,'Center',ocC.Value);
        setNamedLineVisibility(axO3,'Primary',ocK.Value);
        legend(axTH1,'show'); legend(axO3,'show');
        drawnow;
    end

    function setNamedLineVisibility(ax,nameFragment,isVisible)
        vis='off'; if isVisible, vis='on'; end
        linesInAxes=findall(ax,'Type','Line');
        for iline=1:numel(linesInAxes)
            dn=linesInAxes(iline).DisplayName;
            if ~isempty(dn) && contains(dn,nameFragment,'IgnoreCase',true)
                linesInAxes(iline).Visible=vis;
            end
        end
    end

    function [freq,amp]=computeSpectrumGui(signal,dt)
        signal=double(signal(:)');
        n=numel(signal);
        if n<4 || ~isfinite(dt) || dt<=0
            error('TIV_2D_GUI:FFT','FFT 至少需要 4 个等时间间隔样本。');
        end
        signal=signal-mean(signal);
        win=0.5-0.5*cos(2*pi*(0:n-1)/(n-1));
        nFFT=max(4096,2^nextpow2(4*n));
        Y=fft(signal.*win,nFFT);
        nHalf=floor(nFFT/2)+1;
        amp=2*abs(Y(1:nHalf))/max(sum(win),eps);
        amp(1)=amp(1)/2;
        if rem(nFFT,2)==0, amp(end)=amp(end)/2; end
        freq=(0:nHalf-1)/(nFFT*dt);
    end

    function ratios=modalBandRatios(freq,amp,fn)
        total=trapz(freq,amp.^2);
        df=freq(2)-freq(1);
        ratios=zeros(size(fn));
        for imode=1:numel(fn)
            halfWidth=max(0.15*fn(imode),2*df);
            mask=freq>=max(0,fn(imode)-halfWidth) & ...
                 freq<=fn(imode)+halfWidth;
            ratios(imode)=100*trapz(freq(mask),amp(mask).^2)/max(total,eps);
        end
    end
end

%% UI construction helpers
function addSec(parent,r,textValue,color)
l=uilabel(parent,'Text',textValue,'FontWeight','bold',...
    'FontSize',11,'FontColor',color);
l.Layout.Row=r;
end

function [lb,fd]=addRow(parent,r,labelValue,val,lim)
g=uigridlayout(parent,[1,2],'ColumnWidth',{115,'1x'},'Padding',[0 0 0 0]);
g.Layout.Row=r; g.Layout.Column=[1 2];
lb=uilabel(g,'Text',labelValue,'FontSize',10,'HorizontalAlignment','right');
fd=uieditfield(g,'numeric','Value',val,'Limits',lim,'FontSize',10);
end

function b=makeBtn(parent,textValue,color,cb)
b=uibutton(parent,'Text',textValue,'ButtonPushedFcn',cb,...
    'BackgroundColor',color,'FontSize',10,'FontWeight','bold',...
    'FontColor','white');
end
