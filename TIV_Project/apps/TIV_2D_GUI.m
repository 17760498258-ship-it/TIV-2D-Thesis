function TIV_2D_GUI()
% TIV_2D_GUI v5.2 — 二维板热致振动分析系统 (TIV_Project)
%  左: 参数面板 | 右: 15 Tabs
%  后端: src/model_2D/performThermalAnalysis2D_Enhanced.m
%  判据: src/model_2D/coupling/compute_2d_daf_zones.m
%  路径: genpath(src/) 递归覆盖所有子模块

% 自动路径设置 (v5.2 — TIV_Project 结构)
scriptDir = fileparts(mfilename('fullpath'));
if ~isempty(scriptDir)
    projectRoot = fullfile(scriptDir, '..');
    % 递归添加 src/ 所有子目录 (覆盖 model_2D/thermal, coupling, stability 等)
    addpath(genpath(fullfile(projectRoot, 'src')));
    % 兼容旧路径 (低优先级)
    if exist(fullfile(projectRoot, 'matlab_code'), 'dir')
        addpath(fullfile(projectRoot, 'matlab_code'));
    end
end

fig = uifigure('Name','Plate TIV Analysis v5.0 — 二维板热致振动分析',...
    'Position',[10 10 1700 950],'Resize','on','Color',[0.94 0.94 0.94]);
mainGrid = uigridlayout(fig,[1,2],'ColumnWidth',{420,'1x'},'Padding',[4 4 4 4],'ColumnSpacing',4);

%% ═══════════════════════════════════════════════════════════════════
%% LEFT: 9 参数面板 (Scrollable, 彩色)
%% ═══════════════════════════════════════════════════════════════════
LP = uipanel(mainGrid,'Title',' Parameters / 参数 ','FontSize',12,'FontWeight','bold',...
    'BackgroundColor',[0.96 0.96 0.98],'Scrollable','on');
LP.Layout.Row=1; LP.Layout.Column=1;
LG = uigridlayout(LP,[70,1],'RowHeight',repmat({22},1,70),'Padding',[6 4 6 4],'RowSpacing',3);
r=1;
FS=10;

% --- Geometry (蓝) ---
addSec(LG,r,'── Geometry / 几何 ──',[0 0.3 0.6]); r=r+1;
[~,LxE]=addRow(LG,r,'Lx (m):',1.0,[0.1 100]); r=r+1;
[~,LyE]=addRow(LG,r,'Ly (m):',0.5,[0.1 100]); r=r+1;
[~,hE] =addRow(LG,r,'h (mm):',5.0,[1e-2 50]); r=r+1;
[~,nxE]=addRow(LG,r,'nx:',10,[2 50]); r=r+1;
[~,nyE]=addRow(LG,r,'ny:',5,[2 50]); r=r+1;
geoInf=uilabel(LG,'Text','A=2.00 m² | AR=2.0 | elem=50 | DOF=198','FontSize',9,'FontColor',[0.3 0.5 0.6]);
geoInf.Layout.Row=r; r=r+1;

% --- Material (绿) ---
addSec(LG,r,'── Material / 力学 ──',[0 0.5 0.2]); r=r+1;
[~,EE] =addRow(LG,r,'E (GPa):',8,[1 1000]); r=r+1;
[~,rE] =addRow(LG,r,'ρ (kg/m³):',1800,[10 20000]); r=r+1;
[~,nE] =addRow(LG,r,'ν:',0.3,[0 0.5]); r=r+1;
[~,zE] =addRow(LG,r,'ζ:',0.03,[0 0.5]); r=r+1;
matInf=uilabel(LG,'Text','D=52.4 N·m | G=26.3 GPa','FontSize',9,'FontColor',[0.3 0.5 0.6]);
matInf.Layout.Row=r; r=r+1;

% --- Thermal (红) ---
addSec(LG,r,'── Thermal / 热学 ──',[0.8 0.2 0.1]); r=r+1;
[~,aE] =addRow(LG,r,'α (/K):',40e-6,[1e-8 1e-3]); r=r+1;
[~,kE] =addRow(LG,r,'k (W/m·K):',0.6,[0.1 1000]); r=r+1;
[~,cE] =addRow(LG,r,'c (J/kg·K):',1000,[10 5000]); r=r+1;
[~,epE]=addRow(LG,r,'ε:',0.7,[0.01 1]); r=r+1;
[~,t0E]=addRow(LG,r,'T₀ (K):',293,[4 1000]); r=r+1;

% --- Heat Flux (黄) ---
addSec(LG,r,'── Heat Flux / 热流 ──',[0.7 0.5 0.1]); r=r+1;
hfD=uidropdown(LG,'Items',{'step','ramp (linear)','sinusoidal','exponential'},...
    'Value','ramp (linear)','FontSize',FS); hfD.Layout.Row=r; hfD.Layout.Column=[1 2]; r=r+1;
[~,imE]=addRow(LG,r,'I_max (W/m²):',1400,[0 10000]); r=r+1;
[~,trE]=addRow(LG,r,'τ_r (s):',8,[0 10000]); r=r+1;
[~,saE]=addRow(LG,r,'Sun θ (°):',60,[0 180]); r=r+1;
[~,orE]=addRow(LG,r,'Orbit T (s):',5400,[100 100000]); r=r+1;

% --- BC (蓝灰) ---
addSec(LG,r,'── Boundary / 边界 ──',[0.3 0.3 0.7]); r=r+1;
bcD=uidropdown(LG,'Items',{'cantilever','simply_supported','clamped','cfcf'},...
    'Value','cantilever','FontSize',FS); bcD.Layout.Row=r; bcD.Layout.Column=[1 2]; r=r+1;

% --- Gravity (灰) ---
addSec(LG,r,'── Gravity / 重力 ──',[0.5 0.5 0.5]); r=r+1;
grC=uicheckbox(LG,'Text','Include Gravity (g=9.81 m/s²)','Value',false,'FontSize',FS);
grC.Layout.Row=r; r=r+1;

% --- Solver (绿黄) ---
addSec(LG,r,'── Solver / 求解 ──',[0.2 0.6 0.2]); r=r+1;
[~,dtE]=addRow(LG,r,'dt (s):',0.05,[1e-4 10]); r=r+1;
[~,teE]=addRow(LG,r,'t_end (s):',25,[0.1 10000]); r=r+1;
cpC=uicheckbox(LG,'Text','Coupled','Value',true,'FontSize',FS);
cpC.Layout.Row=r; r=r+1;

% --- Observation (白灰) ---
addSec(LG,r,'── Observe / 观测 ──',[0.4 0.4 0.4]); r=r+1;
obsGrid=uigridlayout(LG,[1,3],'Padding',[0 0 0 0]); obsGrid.Layout.Row=r; obsGrid.Layout.Column=[1 2]; r=r+1;
ocC=uicheckbox(obsGrid,'Text','Center','Value',true,'FontSize',FS-1);
ocK=uicheckbox(obsGrid,'Text','Corner','Value',true,'FontSize',FS-1);
ocM=uicheckbox(obsGrid,'Text','Mid','Value',true,'FontSize',FS-1);

% --- Operations (10 按钮) ---
addSec(LG,r,'── Operations / 操作 ──',[0 0 0]); r=r+1;
btnW=102; btnH=26; btnG=3;
btnR1=uigridlayout(LG,[1,3],'ColumnWidth',{btnW,btnW,btnW},'Padding',[0 0 0 0]);
btnR1.Layout.Row=r; btnR1.Layout.Column=[1 2]; r=r+1;
makeBtn(btnR1,'▶ Run',[0.2 0.7 0.3],@runCB);
makeBtn(btnR1,'Preview',[0.7 0.6 0.2],@prevCB);
makeBtn(btnR1,'Clear',[0.8 0.2 0.2],@clrCB);
btnR2=uigridlayout(LG,[1,3],'ColumnWidth',{btnW,btnW,btnW},'Padding',[0 0 0 0]);
btnR2.Layout.Row=r; btnR2.Layout.Column=[1 2]; r=r+1;
makeBtn(btnR2,'Multi-Model',[0.1 0.5 0.7],@multiCB);
makeBtn(btnR2,'BC Compare',[0.5 0.3 0.6],@bcCB);
makeBtn(btnR2,'Sensitivity',[0.1 0.6 0.5],@sensCB);
btnR3=uigridlayout(LG,[1,3],'ColumnWidth',{btnW,btnW,btnW},'Padding',[0 0 0 0]);
btnR3.Layout.Row=r; btnR3.Layout.Column=[1 2]; r=r+1;
makeBtn(btnR3,'DAF-α 2D',[0.1 0.2 0.6],@dafCB);
makeBtn(btnR3,'Freq Energy',[0.3 0.5 0.2],@freqEnergyCB);
makeBtn(btnR3,'Export',[0.2 0.5 0.8],@expCB);

% --- Status ---
stL=uilabel(LG,'Text','Ready. Press ▶ Run.','FontSize',10,'FontColor',[0.3 0.3 0.3]);
stL.Layout.Row=r;

%% ═══════════════════════════════════════════════════════════════════
%% RIGHT: 13 Tabs
%% ═══════════════════════════════════════════════════════════════════
RP=uipanel(mainGrid,'Title',' Results / 结果 ','FontSize',12,'FontWeight','bold',...
    'BackgroundColor',[0.98 0.98 0.98]);
RP.Layout.Row=1; RP.Layout.Column=2;
tg=uitabgroup(RP);

% Tab creation helper
function [t,ax]=newTab2(nAx)
    t=uitab(tg,'Title',''); ax=cell(1,nAx);
    if nAx==1, g=uigridlayout(t,[1,1],'Padding',[3 3 3 3]);ax{1}=uiaxes(g);
    elseif nAx==2, g=uigridlayout(t,[2,1],'RowHeight',{'1x','1x'},'Padding',[3 3 3 3]);ax{1}=uiaxes(g);ax{2}=uiaxes(g);
    elseif nAx==3, g=uigridlayout(t,[1,3],'Padding',[3 3 3 3]);for i=1:3,ax{i}=uiaxes(g);end
    elseif nAx==4, g=uigridlayout(t,[2,2],'Padding',[3 3 3 3]);for i=1:4,ax{i}=uiaxes(g);end
    end
end

[t1,a1]=newTab2(3); t1.Title='Overview';
axO1=a1{1};axO2=a1{2};axO3=a1{3};
[t2,a2]=newTab2(2); t2.Title='Time History';
axTH1=a2{1};axTH2=a2{2};
[t3,a3]=newTab2(2); t3.Title='Temperature';
axTP1=a3{1};axTP2=a3{2};
[t4,a4]=newTab2(2); t4.Title='Field Contours';
axFC1=a4{1};axFC2=a4{2};
[t5,a5]=newTab2(1); t5.Title='FFT';
axFFT=a5{1};
[t6,a6]=newTab2(3); t6.Title='Decomposition';
axDC1=a6{1};axDC2=a6{2};axDC3=a6{3};
[t7,a7]=newTab2(2); t7.Title='Model Compare';
axMC1=a7{1};axMC2=a7{2};
[t8,a8]=newTab2(2); t8.Title='BC Effects';
axBC1=a8{1};axBC2=a8{2};
[t9,a9]=newTab2(1); t9.Title='Coupling';
axCP1=a9{1};
[t10,a10]=newTab2(2); t10.Title='Sensitivity';
axSN1=a10{1};axSN2=a10{2};
[t11,a11]=newTab2(1); t11.Title='Gravity';
axGR1=a11{1};
[t14,a14]=newTab2(3); t14.Title='DAF-α (2D)';      axDA1=a14{1};axDA2=a14{2};axDA3=a14{3};
[t15,a15]=newTab2(4); t15.Title='Freq Energy';      axFE1=a15{1};axFE2=a15{2};axFE3=a15{3};axFE4=a15{4};
t12=uitab(tg,'Title','Data'); resTbl=uitable(t12,'ColumnName',{'Parameter','Value','Unit'},...
    'ColumnWidth',{200,150,60},'FontSize',11);
t13=uitab(tg,'Title','Report'); repTxt=uitextarea(t13,'FontSize',10,'Editable','off');

allAx=[axO1 axO2 axO3 axTH1 axTH2 axTP1 axTP2 axFC1 axFC2 axFFT ...
    axDC1 axDC2 axDC3 axMC1 axMC2 axBC1 axBC2 axCP1 axSN1 axSN2 axGR1 axDA1 axDA2 axDA3 axFE1 axFE2 axFE3 axFE4];
for i=1:length(allAx)
    set(allAx(i),'FontName','Times New Roman','FontSize',12,'Box','on','LineWidth',1,...
        'TickDir','in','TickLength',[0.01 0.01],'Color','white','XColor',[0 0 0],'YColor',[0 0 0]);
    grid(allAx(i),'off');
end

%% ═══════════════════════════════════════════════════════════════════
%% 数据 + 回调
%% ═══════════════════════════════════════════════════════════════════
store=struct('R',[],'da',[],'freq',[]);

    function safeClear(ax)
        cla(ax);
        pnl=ancestor(ax,'uipanel');
        if isempty(pnl), pnl=ancestor(ax,'uitab'); end
        if ~isempty(pnl)
            cb=findobj(pnl,'Type','matlab.graphics.illustration.ColorBar');
            if ~isempty(cb), delete(cb); end
        end
    end

    function runCB(~,~)
        stL.Text='Solving...'; drawnow; tic;
        cd=build_case_def_2d();
        try
            store.R=run_tiv_2d_case(cd);
            if strcmp(store.R.status,'OK'), showAll_v6(store.R); end
            stL.Text=sprintf('Done. qs=%.1fmm | DAF=%.3f | f1=%.2fHz | t=%.1fs',...
                store.R.quasiStatic.qs_corner,store.R.DAF.DAF_corner,...
                store.R.modal.f1,toc);
            fprintf('[GUI] Done. qs=%.2f mm, DAF=%.3f, f1=%.2f Hz\n',...
                store.R.quasiStatic.qs_corner,store.R.DAF.DAF_corner,store.R.modal.f1);
        catch ME
            stL.Text=['Error: ' ME.message];
            uialert(fig, ME.message, 'Calculation Error');
            fprintf('[GUI ERROR] %s\n', ME.getReport);
        end
    end

    function prevCB(~,~)
        cd=build_case_def_2d(); Dv=p.material.E*p.geometry.h^3/(12*(1-p.material.nu^2));
        f1e=3.472*sqrt(Dv/(p.material.rho*p.geometry.h))/(2*pi*p.geometry.Lx^2);
        tau_th=p.material.rho*p.material.c*(p.geometry.h/2)^2/p.material.k; B0=2*pi*f1e*tau_th;
        repTxt.Value={sprintf('f1(est)=%.4f Hz, tau_th=%.4f s, B0=%.4f, DAF(est)=%.4f',f1e,tau_th,B0,1+1/sqrt(1+B0^2))};
        stL.Text=sprintf('Preview: f1=%.4f Hz, B0=%.4f',f1e,B0);
    end

    function multiCB(~,~)
        stL.Text='Multi-model...'; drawnow; cd=build_case_def_2d();
        models={'step','ramp (linear)','sinusoidal','exponential'}; nms={'Step','Linear','Sine','Exp'};
        cols={[0 0 0],[0 0.45 0.74],[0.85 0.33 0.1],[0 0.62 0.45]}; lns={'-','--','-.',':'};
        cla(axMC1);hold(axMC1,'on');cla(axMC2);hold(axMC2,'on');
        for im=1:4
            p2=p;p2.thermal.heat_mode=models{im};if im==1,p2.thermal.tau_r=0.01;else,p2.thermal.tau_r=3;end
            p2.solver.t_end=15;
            try; r2=performThermalAnalysis2D_Enhanced(p2);
                plot(axMC1,r2.time.t,r2.displacement.w_corner,'Color',cols{im},'LineStyle',lns{im},'LineWidth',2,'DisplayName',nms{im});
                plot(axMC2,r2.time.t,r2.heatFlux.q_t,'Color',cols{im},'LineStyle',lns{im},'LineWidth',2,'DisplayName',nms{im});
            catch; end
        end
        hold(axMC1,'off');legend(axMC1,'Location','best');xlabel(axMC1,'Time (s)');ylabel(axMC1,'Displacement (mm)');
        hold(axMC2,'off');legend(axMC2,'Location','best');xlabel(axMC2,'Time (s)');ylabel(axMC2,'Heat Flux (W/m²)');
        tg.SelectedTab=t7; stL.Text='Multi-model done.';
    end

    function bcCB(~,~)
        stL.Text='BC compare...'; drawnow; cd=build_case_def_2d();
        bcs={'cantilever','simply_supported','clamped'}; nms={'Cantilever','Simply','Clamped'};
        cols={[0 0.45 0.74],[0.85 0.33 0.1],[0 0.62 0.45]};
        cla(axBC1);hold(axBC1,'on'); fqs=zeros(1,3);
        for ib=1:3
            p2=p;p2.geometry.BC=bcs{ib};p2.geometry.nx=8;p2.geometry.ny=4;p2.solver.t_end=10;
            try; r2=performThermalAnalysis2D_Enhanced(p2);
                nxr=r2.params_used.geometry.nx;nyr=r2.params_used.geometry.ny;
                nidK=(nyr)*(nxr+1)+nxr+1;
                plot(axBC1,r2.time.t,r2.displacement.W_field(nidK,:)*1000,'Color',cols{ib},'LineWidth',2,'DisplayName',nms{ib});
                fqs(ib)=r2.modal.f1;
            catch; end
        end
        hold(axBC1,'off');legend(axBC1,'Location','best');xlabel(axBC1,'Time (s)');ylabel(axBC1,'Displacement (mm)');
        bar(axBC2,categorical(nms),fqs);ylabel(axBC2,'f1 (Hz)');
        tg.SelectedTab=t8; stL.Text='BC compare done.';
    end

    function sensCB(~,~)
        stL.Text='Sensitivity...'; drawnow; cd=build_case_def_2d(); p.geometry.nx=8;p.geometry.ny=4;p.solver.t_end=10;
        hVals=[1 2 3 5 8]/1000; aVals=[10 23.6 40 60 80]*1e-6; qsH=zeros(size(hVals)); qsA=zeros(size(aVals));
        for ih=1:length(hVals),p2=p;p2.geometry.h=hVals(ih);try;r2=performThermalAnalysis2D_Enhanced(p2);qsH(ih)=r2.quasiStatic.qs_corner;catch;end;end
        for ia=1:length(aVals),p2=p;p2.geometry.h=0.003;p2.material.alpha=aVals(ia);try;r2=performThermalAnalysis2D_Enhanced(p2);qsA(ia)=r2.quasiStatic.qs_corner;catch;end;end
        cla(axSN1);plot(axSN1,hVals*1000,qsH,'b-o','LineWidth',2,'MarkerSize',8,'MarkerFaceColor','b');
        xlabel(axSN1,'h (mm)');ylabel(axSN1,'qs (mm)');title(axSN1,'Effect of Thickness');
        cla(axSN2);plot(axSN2,aVals*1e6,qsA,'r-s','LineWidth',2,'MarkerSize',8,'MarkerFaceColor','r');
        xlabel(axSN2,'α (×10^{-6}/K)');ylabel(axSN2,'qs (mm)');title(axSN2,'Effect of α');
        tg.SelectedTab=t10; stL.Text='Sensitivity done.';
    end

    function dafCB(~,~)
        stL.Text='DAF-alpha (2D)...'; drawnow;
        if isempty(store.R), stL.Text='Run first.'; return; end
        R=store.R;
        try
            tauRiseList=logspace(-3,2,50);
            pu=R.params_used;
            pPlate.Lx=pu.geometry.Lx; pPlate.Ly=pu.geometry.Ly; pPlate.h=pu.geometry.h;
            pPlate.nx=min(pu.geometry.nx,8); pPlate.ny=min(pu.geometry.ny,4);
            pPlate.BC=pu.geometry.BC; pPlate.E=pu.material.E; pPlate.rho=pu.material.rho;
            pPlate.nu=pu.material.nu; pPlate.alpha_T=pu.material.alpha;
            pPlate.k=pu.material.k; pPlate.c=pu.material.c;
            pPlate.epsilon=pu.material.epsilon; pPlate.zeta=pu.material.zeta;
            pTherm.I_max=pu.thermal.I_max; pTherm.sun_angle=pu.thermal.sun_angle;
            pTherm.T0=pu.thermal.T0; pTherm.heat_mode='ramp';
            sOpt.dt=pu.solver.dt; sOpt.t_end=min(pu.solver.t_end,15);
            sOpt.enable_inplane=true; sOpt.enable_radiation=true; sOpt.verbose=false;
            da=computeDAFAlpha2D(tauRiseList,pPlate,pTherm,sOpt);
            store.da=da;
            % Dedicated DAF-α Tab (t14)
            safeClear(axDA1);
            semilogx(axDA1,da.alpha_dyn,da.DAF_corner,'b-o','LineWidth',2,'MarkerSize',6,'MarkerFaceColor','b');
            hold(axDA1,'on');
            semilogx(axDA1,da.alpha_dyn,da.DAF_est,'g--','LineWidth',1.5);
            hold(axDA1,'off'); legend(axDA1,{'DAF_{corner}','DAF_{est}'},'Location','best','FontSize',10);
            xlabel(axDA1,'\alpha_{dyn} = \tau_r / T_1'); ylabel(axDA1,'DAF');
            title(axDA1,sprintf('2D DAF-\\alpha (f1=%.2fHz, B=%.1f)',da.f1_FEM,da.Boley_B),'FontSize',13);
            % Subplot 2: regime text
            safeClear(axDA2); axis(axDA2,'off'); hold(axDA2,'on');
            if isfield(R,'criterion')
                text(axDA2,0.05,0.9,sprintf('Regime: R%d — %s',R.criterion.regimeID,R.criterion.regimeNameCN),'FontSize',13,'FontWeight','bold');
                text(axDA2,0.05,0.7,sprintf('alpha-dyn=%.2f  alpha-th=%.2f  TIV=%d  QS=%d',R.criterion.alpha_dyn_val,R.criterion.alpha_th_val,R.criterion.isTIVDominated,R.criterion.isQuasiStaticDominated),'FontSize',11);
                if ~isempty(R.criterion.warningMessage)
                    text(axDA2,0.05,0.45,R.criterion.warningMessage,'FontSize',10,'Color','r');
                end
            end
            hold(axDA2,'off');
            % Subplot 3: DAF-α (α_th)
            safeClear(axDA3);
            semilogx(axDA3,da.alpha_th,da.DAF_corner,'b-o','LineWidth',2,'MarkerSize',6,'MarkerFaceColor','b');
            hold(axDA3,'on');
            semilogx(axDA3,da.alpha_th,da.DAF_max,'k-^','LineWidth',2,'MarkerSize',6,'MarkerFaceColor','k');
            hold(axDA3,'off'); legend(axDA3,{'DAF_{corner}','DAF_{max}'},'Location','best','FontSize',10);
            xlabel(axDA3,'\alpha_{th} = \tau_r / \tau_{thickness}'); ylabel(axDA3,'DAF');
            title(axDA3,sprintf('DAF-\\alpha (Thermal) | \\tau_{th}=%.2fs',da.tau_th),'FontSize',12);
            tg.SelectedTab=t14; stL.Text=sprintf('2D DAF-alpha done. B=%.1f',da.Boley_B);
        catch ME; stL.Text=['DAF fail: ' ME.message]; end
    end

    function freqEnergyCB(~,~)
        stL.Text='Frequency Energy...'; drawnow;
        if isempty(store.R), stL.Text='Run first.'; return; end
        R=store.R;
        try
            sd.t=R.time.t; sd.q_heatFlux=R.heatFlux.q_t; sd.w_center=R.displacement.w_center;
            sd.w_corner=R.displacement.w_corner; sd.modelType=R.heatFlux.modelType;
            mp.naturalFrequencies=R.frequency.naturalFreqs;
            if isempty(mp.naturalFrequencies)||all(isnan(mp.naturalFrequencies))
                mp.naturalFrequencies=[R.modal.f1,R.modal.f2,R.modal.f3];
                mp.naturalFrequencies=mp.naturalFrequencies(~isnan(mp.naturalFrequencies));
            end
            mp.dampingRatio=R.modal.dampingRatio;
            fr=computeFrequencyEnergy2D(sd,mp,struct('deltaF_frac',0.15,'verbose',false));
            store.freq=fr;
            safeClear(axFE1); safeClear(axFE2); safeClear(axFE3); safeClear(axFE4);
            % Subplot 1: heat flux spectrum
            if ~isempty(fr.spectrum_q)
                fc=fr.f_axis(fr.f_axis<=min(5,max(fr.f_axis)*0.5)); sc=fr.spectrum_q(1:length(fc));
                area(axFE1,fc,sc,'FaceColor',[1 0.7 0.7],'EdgeColor','r');
            end
            xlabel(axFE1,'Frequency (Hz)'); ylabel(axFE1,'|Q(f)|'); title(axFE1,'Heat Flux Spectrum','FontSize',12);
            % Subplot 2: displacement spectrum with mode markers
            if ~isempty(fr.spectrum_wc)
                fc2=fr.f_axis(fr.f_axis<=min(5,max(fr.f_axis)*0.5)); sc2=fr.spectrum_wc(1:length(fc2));
                area(axFE2,fc2,sc2,'FaceColor',[0.7 0.85 1],'EdgeColor','b'); hold(axFE2,'on');
                for j=1:length(fr.naturalFrequencies)
                    if fr.naturalFrequencies(j)<=max(fc2)
                        xline(axFE2,fr.naturalFrequencies(j),'r--','LineWidth',1.2);
                        text(axFE2,fr.naturalFrequencies(j)*1.05,max(sc2)*0.9,sprintf('f_%d',j),'FontSize',9,'Color','r');
                    end
                end
                hold(axFE2,'off');
            end
            xlabel(axFE2,'Frequency (Hz)'); ylabel(axFE2,'|W(f)|'); title(axFE2,'Displacement Spectrum','FontSize',12);
            % Subplot 3: modal energy bars
            bar(axFE3,1:length(fr.energyRatio_response_near_fi),fr.energyRatio_response_near_fi,'FaceColor',[0.3 0.6 0.9]);
            xlabel(axFE3,'Mode #'); ylabel(axFE3,'Energy Ratio (%)'); title(axFE3,'Modal Energy','FontSize',12);
            % Subplot 4: diagnostic text
            axis(axFE4,'off'); hold(axFE4,'on');
            text(axFE4,0.05,0.9,sprintf('f1=%.3fHz f2=%.3fHz',fr.naturalFrequencies(1),fr.naturalFrequencies(2)),'FontSize',11);
            text(axFE4,0.05,0.75,sprintf('E_f1=%.2f%% Eff(1)=%.3f',fr.energyRatio_response_near_fi(1),fr.modalEfficiency(1)),'FontSize',11);
            text(axFE4,0.05,0.6,'|R(w)| = |Q(w)|*|H_multi(w)|','FontSize',10);
            hold(axFE4,'off');
            tg.SelectedTab=t15; stL.Text=sprintf('Freq Energy done. E_f1=%.2f%%',fr.energyRatio_response_near_fi(1));
        catch ME; stL.Text=['Freq fail: ' ME.message]; end
    end

    function fftCB(~,~)
        if isempty(store.R),stL.Text='Run first.';return;end
        R=store.R; tg.SelectedTab=t5; stL.Text='FFT tab shown.';
    end

    function expCB(~,~)
        if isempty(store.R),stL.Text='Run first.';return;end
        d=fullfile(fileparts(mfilename('fullpath')),'..','results','2D_plate');
        if ~exist(d,'dir'),mkdir(d);end
        try
            if exist('export_results_2d','file')
                export_results_2d(store.R, d);
            else
                plot_2D_results(store.R, d);
            end
            stL.Text=['Exported: ' d];
        catch ME; stL.Text=['Export fail: ' ME.message]; end
    end

    function clrCB(~,~)
        for i=1:length(allAx),safeClear(allAx(i));end; store=struct('R',[],'da',[],'freq',[]);
        resTbl.Data={}; repTxt.Value={'Cleared.'}; stL.Text='Cleared.';
    end

%% ═══════════════════════════════════════════════════════════════════
%% 显示
%% ═══════════════════════════════════════════════════════════════════
    function showAll(R)
        % 适配新 results 结构体
        t_vec = R.time.t;
        nx = R.params_used.geometry.nx; ny = R.params_used.geometry.ny;
        Lx = R.mesh.Lx; Ly = R.mesh.Ly;
        nX = nx+1; nY = ny+1;
        [X2,Y2] = meshgrid(linspace(0,Lx,nX),linspace(0,Ly,nY));
        ixC=round(nx/2)+1; iyC=round(ny/2)+1; nidC=(iyC-1)*(nx+1)+ixC;
        ixK=nx+1; iyK=ny+1; nidK=(iyK-1)*(nx+1)+ixK;
        ixM=nx+1; iyM=round(ny/2)+1; nidM=(iyM-1)*(nx+1)+ixM;
        q_t = R.heatFlux.q_t; w_c = R.displacement.w_corner;
        w_ctr = R.displacement.w_center; w_mx = R.displacement.w_max;
        W_field = R.displacement.W_field; T_avg = R.temperature.T_avg;
        qsV = R.quasiStatic.qs_corner; dynAmp = R.dynamic.dyn_amp;
        dyn_c = R.dynamic.dyn_corner;

        % Tab1 Overview [FIXED: cla + total/qs/dyn三条线 + w_corner主显示]
        cla(axO1); plot(axO1,t_vec,q_t,'r-','LineWidth',2);
        xlabel(axO1,'Time (s)');ylabel(axO1,'Heat Flux (W/m²)');title(axO1,'q(t)');
        cla(axO2);hold(axO2,'on');
        plot(axO2,t_vec,w_c,'b-','LineWidth',2,'DisplayName','Corner Total');
        yline(axO2,qsV,'r--','LineWidth',1.5,'DisplayName',sprintf('qs=%.1f',qsV));
        plot(axO2,t_vec,dyn_c,'g-','LineWidth',1.2,'DisplayName',sprintf('Dyn(amp=%.1f)',dynAmp));
        hold(axO2,'off');legend(axO2,'Location','best');
        xlabel(axO2,'Time (s)');ylabel(axO2,'Displacement (mm)');title(axO2,'w_{corner}(t): Total / qs / dyn');
        cla(axO3);hold(axO3,'on');
        plot(axO3,t_vec,T_avg(nidC,:),'r-','LineWidth',2,'DisplayName','Center');
        plot(axO3,t_vec,T_avg(nidK,:),'b--','LineWidth',1.5,'DisplayName','Corner');
        hold(axO3,'off');legend(axO3,'Location','best');
        xlabel(axO3,'Time (s)');ylabel(axO3,'Temperature (K)');title(axO3,'T(t)');

        % Tab2 Time History
        cla(axTH1);hold(axTH1,'on');
        plot(axTH1,t_vec,W_field(nidC,:)*1000,'b-','LineWidth',2,'DisplayName','Center');
        plot(axTH1,t_vec,W_field(nidM,:)*1000,'g-.','LineWidth',1.5,'DisplayName','Mid-edge');
        plot(axTH1,t_vec,W_field(nidK,:)*1000,'r--','LineWidth',2,'DisplayName','Corner');
        plot(axTH1,t_vec,w_mx,'k-','LineWidth',1.5,'DisplayName','Max');
        hold(axTH1,'off');legend(axTH1,'Location','best');xlabel(axTH1,'Time (s)');ylabel(axTH1,'Displacement (mm)');title(axTH1,'Multi-Point Displacement');
        cla(axTH2);hold(axTH2,'on');
        plot(axTH2,t_vec,w_c,'b-','LineWidth',1.5,'DisplayName','Total');
        yline(axTH2,qsV,'r--','LineWidth',1.5,'DisplayName',sprintf('qs=%.1f',qsV));
        plot(axTH2,t_vec,dyn_c,'g-','LineWidth',1.2,'DisplayName','Dynamic');
        hold(axTH2,'off');legend(axTH2,'Location','best');xlabel(axTH2,'Time (s)');ylabel(axTH2,'Displacement (mm)');title(axTH2,'Total / qs / dyn');

        % Tab3 Temperature
        cla(axTP1);hold(axTP1,'on');
        plot(axTP1,t_vec,T_avg(nidC,:),'b-','LineWidth',2,'DisplayName','Center');
        plot(axTP1,t_vec,max(T_avg,[],1),'r--','LineWidth',2,'DisplayName','Max');
        plot(axTP1,t_vec,mean(T_avg,1),'k-.','LineWidth',1.5,'DisplayName','Mean');
        hold(axTP1,'off');legend(axTP1,'Location','best');xlabel(axTP1,'Time (s)');ylabel(axTP1,'Temperature (K)');title(axTP1,'Temperature History');
        cla(axTP2);
        plot(axTP2,t_vec,max(T_avg,[],1)-T_avg(nidC,:),'r-','LineWidth',2);
        xlabel(axTP2,'Time (s)');ylabel(axTP2,'ΔT (K)');title(axTP2,'Max-Center Temperature Difference');

        % Tab4 Contours
        cla(axFC1);
        surf(axFC1,X2,Y2,reshape(W_field(:,end)*1000,nX,nY)','FaceColor','interp','EdgeColor','none');
        colormap(axFC1,'jet');colorbar(axFC1);view(axFC1,135,25);
        xlabel(axFC1,'x (m)');ylabel(axFC1,'y (m)');zlabel(axFC1,'w (mm)');title(axFC1,'Displacement');
        cla(axFC2);
        surf(axFC2,X2,Y2,reshape(T_avg(:,end),nX,nY)','FaceColor','interp','EdgeColor','none');
        colormap(axFC2,'hot');colorbar(axFC2);view(axFC2,135,25);
        xlabel(axFC2,'x (m)');ylabel(axFC2,'y (m)');zlabel(axFC2,'T (K)');title(axFC2,'Temperature');

        % Tab5 FFT
        cla(axFFT);
        fs=R.fft.freq(R.fft.freq<=min(10,max(R.fft.freq)*0.8));Ps=R.fft.P1(1:length(fs));
        area(axFFT,fs,Ps,'FaceColor',[0.7 0.85 1],'EdgeColor','b');hold(axFFT,'on');[~,pk]=max(Ps);
        plot(axFFT,fs(pk),Ps(pk),'ro','MarkerSize',10,'MarkerFaceColor','r');
        f_main=R.fft.f_main; if ~isnan(f_main), text(axFFT,fs(pk)*1.2,Ps(pk)*1.1,sprintf('f=%.4f Hz',f_main),'FontSize',12); end
        hold(axFFT,'off');
        xlabel(axFFT,'Frequency (Hz)');ylabel(axFFT,'Amplitude');title(axFFT,'FFT Spectrum (Corner Dynamic)');

        % Tab6 Decomposition
        cla(axDC1); cla(axDC2); cla(axDC3);
        plot(axDC1,t_vec,w_c,'b-','LineWidth',1.5);xlabel(axDC1,'Time (s)');ylabel(axDC1,'mm');title(axDC1,'Total');
        yline(axDC2,qsV,'r-','LineWidth',2);xlim(axDC2,[t_vec(1) t_vec(end)]);ylim(axDC2,[qsV*0.8 qsV*1.2]);
        xlabel(axDC2,'Time (s)');ylabel(axDC2,'mm');title(axDC2,sprintf('qs=%.4f mm',qsV));
        plot(axDC3,t_vec,dyn_c,'g-','LineWidth',1.5);xlabel(axDC3,'Time (s)');ylabel(axDC3,'mm');title(axDC3,sprintf('dyn=%.4f mm',dynAmp));

        % Tab12 Data
        critStr = 'N/A'; critWarning = '';
        if isfield(R,'criterion')
            critStr = sprintf('R%d: %s',R.criterion.regimeID,R.criterion.regimeNameCN);
            if ~isempty(R.criterion.warningMessage)
                critWarning = R.criterion.warningMessage;
            end
        end
        resTbl.Data={...
            '══ DAF-α Criterion ══','','';...
            'Regime',critStr,'';...
            'Mechanism',R.criterion.mainMechanism,'';...
            'TIV Dominated',sprintf('%d',R.criterion.isTIVDominated),'';...
            'QS Dominated',sprintf('%d',R.criterion.isQuasiStaticDominated),'';...
            '═══════════════','','';...
            'Steady Deflection (qs)',sprintf('%.2f',qsV),'mm';...
            'Dynamic Overshoot',sprintf('%.2f',dynAmp),'mm';...
            'Max Total Disp',sprintf('%.2f',max(w_mx)),'mm';...
            'DAF_corner',sprintf('%.4f',R.DAF.DAF_corner),'-';...
            'Boley B',sprintf('%.2f',R.Boley.B),'-';...
            'Max Temperature',sprintf('%.1f',R.temperature.T_max),'K';...
            'Compute Time',sprintf('%.2f',R.elapsed_total),'s'};

        % Tab13 Report
        dynLabel = 'Dynamic Overshoot';
        if isfield(R,'criterion') && R.criterion.isQuasiStaticDominated
            dynLabel = 'Transient Bending Overshoot (NOT TIV resonance)';
        end
        critStr2 = 'N/A';
        if isfield(R,'criterion'), critStr2=sprintf('R%d: %s',R.criterion.regimeID,R.criterion.regimeNameCN); end
        repLines = {...
            '═══ TIV Analysis Report ═══';'';
            sprintf('Regime: %s',critStr2);'';
            sprintf('qs=%.2f mm | %s=%.2f mm | max=%.2f mm',qsV,dynLabel,dynAmp,max(w_mx));
            sprintf('f1=%.4f Hz | B=%.2f | tau_th=%.4f s',R.modal.f1,R.Boley.B,R.Boley.tau_th);
            sprintf('DAF=%.4f | dT_max=%.4f K | T_max=%.1f K',R.DAF.DAF_corner,R.temperature.dT_max,R.temperature.T_max);
            sprintf('elapsed=%.2f s',R.elapsed_total);'';
            '[Model] Transient 2-node thermal + Grillage FEM + Newmark'};
        % Append criterion explanation if available
        if isfield(R,'criterion') && ~isempty(R.criterion.explanationText)
            critLines = strsplit(R.criterion.explanationText,'\n');
            repLines = [repLines; {''; '═══ DAF-α Criterion ═══'}; critLines'];
        end
        repTxt.Value = repLines;
        tg.SelectedTab=t1;
        drawnow;  % force GUI render
    end

%% ═══════════════════════════════════════════════════════════════════
%% 工具
%% ═══════════════════════════════════════════════════════════════════
    function p=buildP()
        p.geometry.Lx=LxE.Value; p.geometry.Ly=LyE.Value; p.geometry.h=hE.Value/1000;
        p.geometry.nx=round(nxE.Value); p.geometry.ny=round(nyE.Value); p.geometry.BC=bcD.Value;
        p.material.E=EE.Value*1e9; p.material.rho=rE.Value; p.material.nu=nE.Value;
        p.material.alpha=aE.Value; p.material.k=kE.Value; p.material.c=cE.Value;
        p.material.epsilon=epE.Value; p.material.zeta=zE.Value;
        p.thermal.heat_mode=hfD.Value; p.thermal.I_max=imE.Value;
        p.thermal.tau_r=trE.Value; p.thermal.sun_angle=saE.Value; p.thermal.T0=t0E.Value;
        p.solver.dt=dtE.Value; p.solver.t_end=teE.Value; p.solver.coupled=cpC.Value;
    end
    function cd=build_case_def_2d()
    cd.geometry.Lx=LxE.Value; cd.geometry.Ly=LyE.Value; cd.geometry.h=hE.Value/1000;
    cd.mesh.nx=round(nxE.Value); cd.mesh.ny=round(nyE.Value);
    cd.material.E=EE.Value*1e9; cd.material.nu=nE.Value; cd.material.rho=rE.Value;
    cd.material.alpha=aE.Value; cd.material.kx=kE.Value; cd.material.ky=kE.Value;
    cd.material.kz=kE.Value; cd.material.cp=cE.Value;
    cd.surface.top.absorptivity=0.5; cd.surface.top.emissivity=epE.Value;
    cd.surface.bottom.absorptivity=0; cd.surface.bottom.emissivity=epE.Value;
    cd.boundary.type=bcD.Value;
    cd.thermal.T0=t0E.Value;
    hfVal=hfD.Value; if contains(hfVal,'ramp')||contains(hfVal,'linear'); hm='RAMP';
    elseif contains(hfVal,'sin'); hm='SINUSOIDAL'; elseif contains(hfVal,'exp'); hm='EXPONENTIAL';
    else hm='STEP'; end
    cd.heatFlux.temporalModel=hm; cd.heatFlux.qMax=imE.Value;
    cd.heatFlux.startTime=0; cd.heatFlux.riseTime=trE.Value;
    cd.heatFlux.sunAngleDeg=saE.Value;
    cd.solver.dt=dtE.Value; cd.solver.tEnd=teE.Value;
    cd.solver.radiationModel='NONLINEAR_T4';
    cd.gravity.enabled=grC.Value; if cd.gravity.enabled, cd.gravity.g_value=9.81; end
    cd.damping.type='RAYLEIGH'; cd.damping.a0=0.1; cd.damping.a1=1e-5;
    end  % build_case_def_2d

    function showAll_v6(R)
        if ~strcmp(R.status,'OK')
            repTxt.Value={'COMPUTATION FAILED',strjoin(R.failures,'; ')};
            return;
        end
        t_vec=R.t_vec; mesh=R.mesh; nx=R.caseDef.mesh.nx; ny=R.caseDef.mesh.ny;
        nX=nx+1; nY=ny+1; Lx=R.caseDef.geometry.Lx; Ly=R.caseDef.geometry.Ly;
        [X2,Y2]=meshgrid(linspace(0,Lx,nX),linspace(0,Ly,nY));
        nidC=(round(nY/2)-1)*nX+round(nX/2); nidK=nX*nY; nidC=max(1,min(nidC,mesh.nNodes)); nidK=max(1,min(nidK,mesh.nNodes));
        T_avg=R.thermal.T_avg; W_total=R.dyn.W_total*1000; q_t=R.heatFluxTimeHistory;
        %% Tab1 Overview
        cla(axO1); plot(axO1,t_vec,R.heatFluxTimeHistory,'r-','LineWidth',2);
        xlabel(axO1,'Time (s)'); ylabel(axO1,'Heat Flux'); title(axO1,'q(t)');
        cla(axO2); plot(axO2,t_vec,W_total(nidK,:),'b-','LineWidth',2);
        xlabel(axO2,'Time (s)'); ylabel(axO2,'mm'); title(axO2,'w_{corner}(t)');
        cla(axO3); plot(axO3,t_vec,T_avg(nidC,:),'r-',t_vec,T_avg(nidK,:),'b--','LineWidth',2);
        xlabel(axO3,'Time (s)'); ylabel(axO3,'K'); title(axO3,'T(t)'); legend(axO3,'Center','Corner');
        %% Tab4 Contours
        cla(axFC1); surf(axFC1,X2,Y2,reshape(W_total(:,end),nX,nY)','FaceColor','interp','EdgeColor','none');
        colormap(axFC1,'parula'); colorbar(axFC1); view(axFC1,135,25);
        xlabel(axFC1,'x'); ylabel(axFC1,'y'); zlabel(axFC1,'w (mm)'); title(axFC1,'Displacement');
        cla(axFC2); surf(axFC2,X2,Y2,reshape(T_avg(:,end),nX,nY)','FaceColor','interp','EdgeColor','none');
        colormap(axFC2,'hot'); colorbar(axFC2); view(axFC2,135,25);
        xlabel(axFC2,'x'); ylabel(axFC2,'y'); zlabel(axFC2,'T (K)'); title(axFC2,'Temperature');
        %% Tab5 FFT
        cla(axFFT); fs=R.frequency.freq(R.frequency.freq<=min(10,max(R.frequency.freq)*0.8));
        Ps=R.frequency.amplitude(1:length(fs));
        area(axFFT,fs,Ps,'FaceColor',[0.7 0.85 1],'EdgeColor','b');
        xlabel(axFFT,'Hz'); ylabel(axFFT,'Amp');
        title(axFFT,sprintf('FFT (f=%.3f Hz)',R.frequency.f_main));
        %% Tab12 Data
        resTbl.Data={...
            '═══ TIV Results v6 ═══','','';...
            'Status',R.status,'';...
            'f1 (Hz)',sprintf('%.3f',R.modal.f1),'';...
            'T_max (K)',sprintf('%.1f',R.thermal.T_max),'';...
            'DAF_point',sprintf('%.3f',R.DAF.point),'';...
            'DAF_field',sprintf('%.3f',R.DAF.field),'';...
            'DAF_theory',sprintf('%.3f',R.DAF.theoretical),'';...
            'Boley B_eff',sprintf('%.2f',R.boley.B_effective),'';...
            'Identity resid',sprintf('%.2e',R.dyn.identity_residual_max),'';...
            'Elapsed (s)',sprintf('%.1f',R.elapsed),''};
        %% Tab13 Report
        repTxt.Value=strsplit(R.summary,'\n');
        tg.SelectedTab=t1; drawnow;
    end

end  % TIV_2D_GUI main function

%% ═══════════════════════════════════════════════════════════════════
%% Local utility functions (outside main, no access to UI handles)
%% ═══════════════════════════════════════════════════════════════════
function addSec(parent,r,text,color)
    l=uilabel(parent,'Text',text,'FontWeight','bold','FontSize',11,'FontColor',color);
    l.Layout.Row=r;
end
function [lb,fd]=addRow(parent,r,label,val,lim)
    g=uigridlayout(parent,[1,2],'ColumnWidth',{100,'1x'},'Padding',[0 0 0 0]);
    g.Layout.Row=r; g.Layout.Column=[1 2];
    lb=uilabel(g,'Text',label,'FontSize',10,'HorizontalAlignment','right');
    fd=uieditfield(g,'numeric','Value',val,'Limits',lim,'FontSize',10);
end
function makeBtn(parent,text,color,cb)
    uibutton(parent,'Text',text,'ButtonPushedFcn',cb,'BackgroundColor',color,...
        'FontSize',10,'FontWeight','bold','FontColor','white');
end
function s=iif2(cond,t,f),if cond,s=t;else,s=f;end,end
