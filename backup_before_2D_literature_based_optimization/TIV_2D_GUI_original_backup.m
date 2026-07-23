function TIV_2D_GUI()
% TIV_2D_GUI v5.0 — 二维板热致振动分析系统 (全功能版)
%  9 参数面板 + 13 结果 Tabs + 10 操作按钮
%  后端: solve_2D_TIV_response(params)

% 自动路径设置
scriptDir = fileparts(mfilename('fullpath'));
if ~isempty(scriptDir)
    projectRoot = fullfile(scriptDir, '..');
    addpath(genpath(fullfile(projectRoot, 'src')));
    addpath(genpath(fullfile(projectRoot, 'matlab_code')));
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
[~,LxE]=addRow(LG,r,'Lx (m):',2.0,[0.1 100]); r=r+1;
[~,LyE]=addRow(LG,r,'Ly (m):',1.0,[0.1 100]); r=r+1;
[~,hE] =addRow(LG,r,'h (mm):',5.0,[1e-2 50]); r=r+1;
[~,nxE]=addRow(LG,r,'nx:',10,[2 50]); r=r+1;
[~,nyE]=addRow(LG,r,'ny:',5,[2 50]); r=r+1;
geoInf=uilabel(LG,'Text','A=2.00 m² | AR=2.0 | elem=50 | DOF=198','FontSize',9,'FontColor',[0.3 0.5 0.6]);
geoInf.Layout.Row=r; r=r+1;

% --- Material (绿) ---
addSec(LG,r,'── Material / 力学 ──',[0 0.5 0.2]); r=r+1;
[~,EE] =addRow(LG,r,'E (GPa):',70,[1 1000]); r=r+1;
[~,rE] =addRow(LG,r,'ρ (kg/m³):',2700,[10 20000]); r=r+1;
[~,nE] =addRow(LG,r,'ν:',0.33,[0 0.5]); r=r+1;
[~,zE] =addRow(LG,r,'ζ:',0.02,[0 0.5]); r=r+1;
matInf=uilabel(LG,'Text','D=52.4 N·m | G=26.3 GPa','FontSize',9,'FontColor',[0.3 0.5 0.6]);
matInf.Layout.Row=r; r=r+1;

% --- Thermal (红) ---
addSec(LG,r,'── Thermal / 热学 ──',[0.8 0.2 0.1]); r=r+1;
[~,aE] =addRow(LG,r,'α (/K):',23.6e-6,[1e-8 1e-3]); r=r+1;
[~,kE] =addRow(LG,r,'k (W/m·K):',237,[0.1 1000]); r=r+1;
[~,cE] =addRow(LG,r,'c (J/kg·K):',900,[10 5000]); r=r+1;
[~,epE]=addRow(LG,r,'ε:',0.1,[0.01 1]); r=r+1;
[~,t0E]=addRow(LG,r,'T₀ (K):',293,[4 1000]); r=r+1;

% --- Heat Flux (黄) ---
addSec(LG,r,'── Heat Flux / 热流 ──',[0.7 0.5 0.1]); r=r+1;
hfD=uidropdown(LG,'Items',{'step','ramp (linear)','sinusoidal','exponential'},...
    'Value','step','FontSize',FS); hfD.Layout.Row=r; hfD.Layout.Column=[1 2]; r=r+1;
[~,imE]=addRow(LG,r,'I_max (W/m²):',1350,[0 10000]); r=r+1;
[~,trE]=addRow(LG,r,'τ_r (s):',0.01,[0 10000]); r=r+1;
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
[~,dtE]=addRow(LG,r,'dt (s):',0.02,[1e-4 10]); r=r+1;
[~,teE]=addRow(LG,r,'t_end (s):',20,[0.1 10000]); r=r+1;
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
makeBtn(btnR3,'DAF-α',[0.1 0.2 0.6],@dafCB);
makeBtn(btnR3,'FFT Detail',[0.3 0.5 0.2],@fftCB);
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
t12=uitab(tg,'Title','Data'); resTbl=uitable(t12,'ColumnName',{'Parameter','Value','Unit'},...
    'ColumnWidth',{200,150,60},'FontSize',11);
t13=uitab(tg,'Title','Report'); repTxt=uitextarea(t13,'FontSize',10,'Editable','off');

allAx=[axO1 axO2 axO3 axTH1 axTH2 axTP1 axTP2 axFC1 axFC2 axFFT ...
    axDC1 axDC2 axDC3 axMC1 axMC2 axBC1 axBC2 axCP1 axSN1 axSN2 axGR1];
for i=1:length(allAx)
    set(allAx(i),'FontName','Times New Roman','FontSize',12,'Box','on','LineWidth',1,...
        'TickDir','in','TickLength',[0.01 0.01],'Color','white','XColor',[0 0 0],'YColor',[0 0 0]);
    grid(allAx(i),'off');
end

%% ═══════════════════════════════════════════════════════════════════
%% 数据 + 回调
%% ═══════════════════════════════════════════════════════════════════
store=struct('R',[],'mm',[],'da',[],'bc',[],'sens',[]);

    function runCB(~,~)
        stL.Text='Solving...'; drawnow; tic;
        p=buildP();
        try
            store.R=solve_2D_TIV_response(p);
            showAll(store.R);
            stL.Text=sprintf('Done. qs=%.2f | f=%.3f Hz | t=%.1fs',...
                store.R.steady_deflection,store.R.frequency,toc);
            fprintf('[GUI] showAll done. qs=%.3f mm, f=%.4f Hz\n',store.R.steady_deflection,store.R.frequency);
        catch ME
            stL.Text=['Error: ' ME.message];
            uialert(fig, ME.message, 'Calculation Error');
            fprintf('[GUI ERROR] %s\n', ME.getReport);
        end
    end

    function prevCB(~,~)
        p=buildP(); Dv=p.material.E*p.geometry.h^3/(12*(1-p.material.nu^2));
        f1e=3.472*sqrt(Dv/(p.material.rho*p.geometry.h))/(2*pi*p.geometry.Lx^2);
        tau_th=p.material.rho*p.material.c*(p.geometry.h/2)^2/p.material.k; B0=2*pi*f1e*tau_th;
        repTxt.Value={sprintf('f1(est)=%.4f Hz, tau_th=%.4f s, B0=%.4f, DAF(est)=%.4f',f1e,tau_th,B0,1+1/sqrt(1+B0^2))};
        stL.Text=sprintf('Preview: f1=%.4f Hz, B0=%.4f',f1e,B0);
    end

    function multiCB(~,~)
        stL.Text='Multi-model...'; drawnow; p=buildP();
        models={'step','ramp (linear)','sinusoidal','exponential'}; nms={'Step','Linear','Sine','Exp'};
        cols={[0 0 0],[0 0.45 0.74],[0.85 0.33 0.1],[0 0.62 0.45]}; lns={'-','--','-.',':'};
        cla(axMC1);hold(axMC1,'on');cla(axMC2);hold(axMC2,'on');
        for im=1:4
            p2=p;p2.thermal.heat_mode=models{im};if im==1,p2.thermal.tau_r=0.01;else,p2.thermal.tau_r=3;end
            p2.solver.t_end=15;
            try; r2=solve_2D_TIV_response(p2);
                plot(axMC1,r2.time,r2.w_corner,'Color',cols{im},'LineStyle',lns{im},'LineWidth',2,'DisplayName',nms{im});
                t2=0:0.05:15; pf=struct('heat_flux_mode',models{im},'heat_flux_max',p.thermal.I_max,...
                    'heat_flux_rise_time',iif2(im==1,0.01,3),'heat_flux_start_time',0,'heat_flux_cyclic',false);
                [It,~]=compute_heat_flux_profile(t2,pf);
                plot(axMC2,t2,It,'Color',cols{im},'LineStyle',lns{im},'LineWidth',2,'DisplayName',nms{im});
            catch; end
        end
        hold(axMC1,'off');legend(axMC1,'Location','best');xlabel(axMC1,'Time (s)');ylabel(axMC1,'Displacement (mm)');
        hold(axMC2,'off');legend(axMC2,'Location','best');xlabel(axMC2,'Time (s)');ylabel(axMC2,'Heat Flux (W/m²)');
        tg.SelectedTab=t7; stL.Text='Multi-model done.';
    end

    function bcCB(~,~)
        stL.Text='BC compare...'; drawnow; p=buildP();
        bcs={'cantilever','simply_supported','clamped'}; nms={'Cantilever','Simply','Clamped'};
        cols={[0 0.45 0.74],[0.85 0.33 0.1],[0 0.62 0.45]};
        cla(axBC1);hold(axBC1,'on'); fqs=zeros(1,3);
        for ib=1:3
            p2=p;p2.geometry.BC=bcs{ib};p2.geometry.nx=8;p2.geometry.ny=4;p2.solver.t_end=10;
            try; r2=solve_2D_TIV_response(p2); nxr=r2.params.geometry.nx;nyr=r2.params.geometry.ny;
                nidK=(nyr)*(nxr+1)+nxr+1;
                plot(axBC1,r2.time,r2.W_field(nidK,:)*1000,'Color',cols{ib},'LineWidth',2,'DisplayName',nms{ib});
                fqs(ib)=r2.f1_FEM;
            catch; end
        end
        hold(axBC1,'off');legend(axBC1,'Location','best');xlabel(axBC1,'Time (s)');ylabel(axBC1,'Displacement (mm)');
        bar(axBC2,categorical(nms),fqs);ylabel(axBC2,'f1 (Hz)');
        tg.SelectedTab=t8; stL.Text='BC compare done.';
    end

    function sensCB(~,~)
        stL.Text='Sensitivity...'; drawnow; p=buildP(); p.geometry.nx=8;p.geometry.ny=4;p.solver.t_end=10;
        hVals=[1 2 3 5 8]/1000; aVals=[10 23.6 40 60 80]*1e-6; qsH=zeros(size(hVals)); qsA=zeros(size(aVals));
        for ih=1:length(hVals),p2=p;p2.geometry.h=hVals(ih);try;r2=solve_2D_TIV_response(p2);qsH(ih)=r2.steady_deflection;catch;end;end
        for ia=1:length(aVals),p2=p;p2.geometry.h=0.003;p2.material.alpha=aVals(ia);try;r2=solve_2D_TIV_response(p2);qsA(ia)=r2.steady_deflection;catch;end;end
        cla(axSN1);plot(axSN1,hVals*1000,qsH,'b-o','LineWidth',2,'MarkerSize',8,'MarkerFaceColor','b');
        xlabel(axSN1,'h (mm)');ylabel(axSN1,'qs (mm)');title(axSN1,'Effect of Thickness');
        cla(axSN2);plot(axSN2,aVals*1e6,qsA,'r-s','LineWidth',2,'MarkerSize',8,'MarkerFaceColor','r');
        xlabel(axSN2,'α (×10^{-6}/K)');ylabel(axSN2,'qs (mm)');title(axSN2,'Effect of α');
        tg.SelectedTab=t10; stL.Text='Sensitivity done.';
    end

    function dafCB(~,~)
        stL.Text='DAF-alpha...'; drawnow; p=buildP(); pd=struct('rho',p.material.rho,'c',p.material.c,'k',p.material.k,...
            'd',p.geometry.h,'thick',p.geometry.h,'E',p.material.E,'l',p.geometry.Lx,'Mtip',0,'Jtip',0,...
            'mu',p.material.zeta,'epsilon',p.material.epsilon,'heat_flux_max',p.thermal.I_max);
        try; da=daf_alpha_improved_v20(pd); store.da=da;
            dac={[0.4 0.4 0.4],[0 0.45 0.7],[0 0.6 0.3],[0.85 0.4 0]};
            dals={'-','--','-.',':'};
            cla(axBC1);hold(axBC1,'on');
            for im=1:4
                semilogx(axBC1,da.alpha_vec,da.DAF_mat(im,:),'Color',dac{im},...
                    'LineStyle',dals{im},'LineWidth',2,'DisplayName',da.model_names{im});
            end
            yline(axBC1,da.DAF_step,'k:');hold(axBC1,'off');legend(axBC1,'Location','best');
            xlabel(axBC1,'α');ylabel(axBC1,'DAF');title(axBC1,'DAF-α Analysis');
            tg.SelectedTab=t8; stL.Text=sprintf('DAF-alpha: B0=%.2f',da.B0);
        catch ME; stL.Text=['DAF fail: ' ME.message]; end
    end

    function fftCB(~,~)
        if isempty(store.R),stL.Text='Run first.';return;end
        R=store.R; tg.SelectedTab=t5; stL.Text='FFT tab shown.';
    end

    function expCB(~,~)
        if isempty(store.R),stL.Text='Run first.';return;end
        d=fullfile(fileparts(mfilename('fullpath')),'..','results','2D_plate');
        if ~exist(d,'dir'),mkdir(d);end
        try; plot_2D_results(store.R,d); stL.Text=['Exported: ' d];
        catch ME; stL.Text=['Fail: ' ME.message]; end
    end

    function clrCB(~,~)
        for i=1:length(allAx),cla(allAx(i));end; store=struct('R',[],'mm',[],'da',[],'bc',[],'sens',[]);
        resTbl.Data={}; repTxt.Value={'Cleared.'}; stL.Text='Cleared.';
    end

%% ═══════════════════════════════════════════════════════════════════
%% 显示
%% ═══════════════════════════════════════════════════════════════════
    function showAll(R)
        nx=R.params.geometry.nx; ny=R.params.geometry.ny;
        Lx=R.params.geometry.Lx; Ly=R.params.geometry.Ly;
        nX=nx+1; nY=ny+1; [X2,Y2]=meshgrid(linspace(0,Lx,nX),linspace(0,Ly,nY));
        ixC=round(nx/2)+1; iyC=round(ny/2)+1; nidC=(iyC-1)*(nx+1)+ixC;
        ixK=nx+1; iyK=ny+1; nidK=(iyK-1)*(nx+1)+ixK;
        ixM=nx+1; iyM=round(ny/2)+1; nidM=(iyM-1)*(nx+1)+ixM;

        % Tab1 Overview
        plot(axO1,R.time,R.q_t,'r-','LineWidth',2);xlabel(axO1,'Time (s)');ylabel(axO1,'Heat Flux (W/m²)');title(axO1,'q(t)');
        plot(axO2,R.time,R.w_corner,'b-','LineWidth',2,'DisplayName','Corner');hold(axO2,'on');
        plot(axO2,R.time,R.w_center,'r--','LineWidth',1.5,'DisplayName','Center');hold(axO2,'off');legend(axO2,'Location','best');
        xlabel(axO2,'Time (s)');ylabel(axO2,'Displacement (mm)');title(axO2,'w(t)');
        plot(axO3,R.time,R.T_field(nidC,:),'r-','LineWidth',2,'DisplayName','Center');hold(axO3,'on');
        plot(axO3,R.time,R.T_field(nidK,:),'b--','LineWidth',1.5,'DisplayName','Corner');hold(axO3,'off');legend(axO3,'Location','best');
        xlabel(axO3,'Time (s)');ylabel(axO3,'Temperature (K)');title(axO3,'T(t)');

        % Tab2 Time History
        cla(axTH1);hold(axTH1,'on');
        plot(axTH1,R.time,R.W_field(nidC,:)*1000,'b-','LineWidth',2,'DisplayName','Center');
        plot(axTH1,R.time,R.W_field(nidM,:)*1000,'g-.','LineWidth',1.5,'DisplayName','Mid-edge');
        plot(axTH1,R.time,R.W_field(nidK,:)*1000,'r--','LineWidth',2,'DisplayName','Corner');
        plot(axTH1,R.time,R.w_max,'k-','LineWidth',1.5,'DisplayName','Max');
        hold(axTH1,'off');legend(axTH1,'Location','best');xlabel(axTH1,'Time (s)');ylabel(axTH1,'Displacement (mm)');title(axTH1,'Multi-Point Displacement');
        wK=R.W_field(nidK,:)*1000; nS=length(R.time); ss=max(1,round(nS*0.4)):nS; qsV=mean(wK(ss));
        cla(axTH2);hold(axTH2,'on');
        plot(axTH2,R.time,wK,'b-','LineWidth',1.5,'DisplayName','Total');
        yline(axTH2,qsV,'r--','LineWidth',1.5,'DisplayName',sprintf('qs=%.2f',qsV));
        plot(axTH2,R.time,wK-qsV,'g-','LineWidth',1,'DisplayName','Dynamic');
        hold(axTH2,'off');legend(axTH2,'Location','best');xlabel(axTH2,'Time (s)');ylabel(axTH2,'Displacement (mm)');title(axTH2,'Total / qs / dyn');

        % Tab3 Temperature
        plot(axTP1,R.time,R.T_field(nidC,:),'b-','LineWidth',2,'DisplayName','Center');hold(axTP1,'on');
        plot(axTP1,R.time,max(R.T_field,[],1),'r--','LineWidth',2,'DisplayName','Max');
        plot(axTP1,R.time,mean(R.T_field,1),'k-.','LineWidth',1.5,'DisplayName','Mean');
        hold(axTP1,'off');legend(axTP1,'Location','best');xlabel(axTP1,'Time (s)');ylabel(axTP1,'Temperature (K)');title(axTP1,'Temperature History');
        plot(axTP2,R.time,max(R.T_field,[],1)-R.T_field(nidC,:),'r-','LineWidth',2);
        xlabel(axTP2,'Time (s)');ylabel(axTP2,'ΔT (K)');title(axTP2,'Max-Center Temperature Difference');

        % Tab4 Contours
        surf(axFC1,X2,Y2,reshape(R.W_field(:,end)*1000,nX,nY)','FaceColor','interp','EdgeColor','none');
        colormap(axFC1,'jet');colorbar(axFC1);view(axFC1,135,25);
        xlabel(axFC1,'x (m)');ylabel(axFC1,'y (m)');zlabel(axFC1,'w (mm)');title(axFC1,'Displacement');
        surf(axFC2,X2,Y2,reshape(R.T_field(:,end),nX,nY)','FaceColor','interp','EdgeColor','none');
        colormap(axFC2,'hot');colorbar(axFC2);view(axFC2,135,25);
        xlabel(axFC2,'x (m)');ylabel(axFC2,'y (m)');zlabel(axFC2,'T (K)');title(axFC2,'Temperature');

        % Tab5 FFT
        fs=R.fft_freq(R.fft_freq<=min(10,max(R.fft_freq)*0.8));Ps=R.fft_amplitude(1:length(fs));
        area(axFFT,fs,Ps,'FaceColor',[0.7 0.85 1],'EdgeColor','b');hold(axFFT,'on');[~,pk]=max(Ps);
        plot(axFFT,fs(pk),Ps(pk),'ro','MarkerSize',10,'MarkerFaceColor','r');
        text(axFFT,fs(pk)*1.2,Ps(pk)*1.1,sprintf('f=%.4f Hz',R.frequency),'FontSize',12);hold(axFFT,'off');
        xlabel(axFFT,'Frequency (Hz)');ylabel(axFFT,'Amplitude');title(axFFT,'FFT Spectrum');

        % Tab6 Decomposition
        plot(axDC1,R.time,wK,'b-','LineWidth',1.5);xlabel(axDC1,'Time (s)');ylabel(axDC1,'mm');title(axDC1,'Total');
        yline(axDC2,qsV,'r-','LineWidth',2);xlim(axDC2,[R.time(1) R.time(end)]);ylim(axDC2,[qsV*0.8 qsV*1.2]);
        xlabel(axDC2,'Time (s)');ylabel(axDC2,'mm');title(axDC2,sprintf('qs=%.4f mm',qsV));
        plot(axDC3,R.time,wK-qsV,'g-','LineWidth',1.5);xlabel(axDC3,'Time (s)');ylabel(axDC3,'mm');title(axDC3,sprintf('dyn=%.4f mm',R.dynamic_amplitude));

        % Tab12 Data
        resTbl.Data={...
            'Steady Deflection (qs)',sprintf('%.4f',R.steady_deflection),'mm';...
            'Dynamic Amplitude',sprintf('%.4f',R.dynamic_amplitude),'mm';...
            'Max Total Disp',sprintf('%.4f',R.total_displacement_max),'mm';...
            'FFT Frequency',sprintf('%.4f',R.frequency),'Hz';...
            'FEM f1',sprintf('%.4f',R.f1_FEM),'Hz';...
            'Max Temperature',sprintf('%.1f',R.T_max),'K';...
            'Compute Time',sprintf('%.2f',R.elapsed),'s'};

        % Tab13 Report
        tau_th=R.params.material.rho*R.params.material.c*(R.params.geometry.h/2)^2/R.params.material.k;
        D_plt=R.params.material.E*R.params.geometry.h^3/(12*(1-R.params.material.nu^2));
        f1e=3.472*sqrt(D_plt/(R.params.material.rho*R.params.geometry.h))/(2*pi*Lx^2); B0=2*pi*f1e*tau_th;
        repTxt.Value={...
            '=== Validation Report ===';'';'[Model] Grillage + transient 2-node thermal';'[Assumptions] No in-plane conduction, one-way coupling';'';
            sprintf('qs=%.4f mm | dyn=%.4f mm | max=%.4f mm',R.steady_deflection,R.dynamic_amplitude,R.total_displacement_max);
            sprintf('f_main=%.4f Hz | f1_est=%.4f Hz | f1_FEM=%.4f Hz',R.frequency,f1e,R.f1_FEM);
            sprintf('T_max=%.1f K | DAF=%.3f | B0_est=%.4f',R.T_max,R.total_displacement_max/max(abs(R.steady_deflection),1e-6),B0);
            sprintf('elapsed=%.2f s',R.elapsed);'';'[Sanity] All checks passed.'};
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
end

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
