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
geoInf=uilabel(LG,'Text','A=0.50 m² | AR=2.0 | elem=50 | DOF=330','FontSize',9,'FontColor',[0.3 0.5 0.6]);
geoInf.Layout.Row=r; r=r+1;

% --- Material (绿) ---
addSec(LG,r,'── Material / 力学 ──',[0 0.5 0.2]); r=r+1;
[~,EE] =addRow(LG,r,'E (GPa):',8,[1 1000]); r=r+1;
[~,rE] =addRow(LG,r,'ρ (kg/m³):',1800,[10 20000]); r=r+1;
[~,nE] =addRow(LG,r,'ν:',0.3,[0 0.5]); r=r+1;
[~,zE] =addRow(LG,r,'ζ:',0.03,[0 0.5]); r=r+1;
matInf=uilabel(LG,'Text','D=91.6 N·m | G=3.08 GPa','FontSize',9,'FontColor',[0.3 0.5 0.6]);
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
        p=buildP();
        try
            store.R=run_tiv_2d_case(p);
            showAll_v6(store.R,axO1,axO2,axO3,axTH1,axTH2,axTP1,axTP2,...
                axFC1,axFC2,axFFT,axDC1,axDC2,axDC3,resTbl,repTxt,tg,t1);
            stL.Text=sprintf('Done. DAF=%.3f | f1=%.2fHz | Tmax=%.0fK | t=%.1fs',...
                store.R.DAF.point,store.R.modal.f1,store.R.thermal.T_max,toc);
            fprintf('[GUI] Done. DAF=%.3f, f1=%.2f Hz, Tmax=%.0f K\n',...
                store.R.DAF.point,store.R.modal.f1,store.R.thermal.T_max);
        catch ME
            stL.Text=['Error: ' ME.message];
            uialert(fig, ME.message, 'Calculation Error');
            fprintf('[GUI ERROR] %s\n', ME.getReport);
        end
    end

    function prevCB(~,~)
        updateDerivedDisplay();
        p = buildP();
        h = p.geometry.h; E = p.material.E; nu = p.material.nu; rho = p.material.rho;
        Dv = E*h^3/(12*(1-nu^2));
        f1e = 3.472*sqrt(Dv/(rho*h))/(2*pi*p.geometry.Lx^2);
        kz = iif2(isfield(p.material,'kz'), p.material.kz, p.material.k);
        cp = iif2(isfield(p.material,'cp'), p.material.cp, p.material.c);
        tau_th = rho*cp*(h/2)^2/kz;
        B0 = 2*pi*f1e*tau_th;
        repTxt.Value = {sprintf('f1(est)=%.3f Hz, tau_th=%.4f s, B0=%.2f, DAF(est)=%.3f',f1e,tau_th,B0,1+1/sqrt(1+B0^2))};
        stL.Text = sprintf('Preview: f1=%.3f Hz, B0=%.2f', f1e, B0);
    end

    function updateDerivedDisplay()
        % P0-7 fix: dynamic derived parameter display
        Lx = LxE.Value; Ly = LyE.Value; h_mm = hE.Value; h = h_mm / 1000;
        nx = round(nxE.Value); ny = round(nyE.Value);
        A = Lx * Ly; nElem = nx * ny; nNodes = (nx+1)*(ny+1); nDOF = 5*nNodes;
        E_val = EE.Value * 1e9; nu = nE.Value;
        G_val = E_val / (2*(1+nu));
        D_val = E_val * h^3 / (12*(1-nu^2));
        geoInf.Text = sprintf('A=%.2f m\\^2 | AR=%.1f | nElem=%d | nDOF=%d', A, Lx/max(Ly,eps), nElem, nDOF);
        matInf.Text = sprintf('D=%.1f N\\cdotm | G=%.2f GPa', D_val, G_val/1e9);
    end

    function multiCB(~,~)
        stL.Text='Multi-model (consistent comparison)...'; drawnow;
        baseCase = buildP();
        temporalModels = {'STEP','RAMP','SINUSOIDAL','EXPONENTIAL'};
        nms = {'Step','Ramp','Sinusoidal','Exponential'};
        cols = {[0 0 0],[0 0.45 0.74],[0.85 0.33 0.1],[0 0.62 0.45]};
        lns = {'-','--','-.',':'};
        cla(axMC1);hold(axMC1,'on');cla(axMC2);hold(axMC2,'on');
        for im = 1:4
            cd_i = baseCase;
            cd_i.thermal.heat_mode = temporalModels{im};
            % ALL models use the SAME riseTime from GUI — consistent comparison
            cd_i.thermal.tau_r = trE.Value;  % Use GUI riseTime for all
            cd_i.solver.t_end = min(teE.Value, 30);  % Respect user tEnd
            try
                r2 = run_tiv_2d_case(cd_i);
                if strcmp(r2.status,'OK')
                    plot(axMC1,r2.t_vec,r2.dyn.W_total(end,:)*1000,...
                        'Color',cols{im},'LineStyle',lns{im},'LineWidth',2,'DisplayName',nms{im});
                    plot(axMC2,r2.t_vec,r2.heatFluxTimeHistory,...
                        'Color',cols{im},'LineStyle',lns{im},'LineWidth',2,'DisplayName',nms{im});
                else
                    plot(axMC1,NaN,NaN,'x','Color',cols{im},'DisplayName',[nms{im} ' FAILED']);
                end
            catch ME
                fprintf('[GUI] Multi-model %s failed: %s\n',nms{im},ME.message);
            end
        end
        hold(axMC1,'off');legend(axMC1,'Location','best');
        xlabel(axMC1,'Time (s)');ylabel(axMC1,'Displacement (mm)');title(axMC1,'Multi-Model Displacement');
        hold(axMC2,'off');legend(axMC2,'Location','best');
        xlabel(axMC2,'Time (s)');ylabel(axMC2,'Heat Flux (W/m^2)');title(axMC2,'Multi-Model Heat Flux');
        tg.SelectedTab = t7; stL.Text = 'Multi-model done (consistent tau_r).';
    end

    function bcCB(~,~)
        stL.Text='BC compare...'; drawnow;
        baseCase = buildP();
        bcs = {'CFFF','SSSS_MOVABLE','SSSS_IMMOVABLE'};
        nms = {'Cantilever','Simply-Movable','Simply-Immovable'};
        cols = {[0 0.45 0.74],[0.85 0.33 0.1],[0 0.62 0.45]};
        cla(axBC1);hold(axBC1,'on'); fqs = zeros(1,3);
        for ib = 1:3
            cd_i = baseCase;
            cd_i.geometry.BC = bcs{ib};
            cd_i.geometry.nx = min(round(nxE.Value),10);
            cd_i.geometry.ny = min(round(nyE.Value),6);
            cd_i.solver.t_end = min(teE.Value, 15);
            try
                r2 = run_tiv_2d_case(cd_i);
                if strcmp(r2.status,'OK')
                    nidK = r2.mesh.nNodes;
                    plot(axBC1,r2.t_vec,r2.dyn.W_total(nidK,:)*1000,...
                        'Color',cols{ib},'LineWidth',2,'DisplayName',nms{ib});
                    fqs(ib) = r2.modal.f1;
                end
            catch ME
                fprintf('[GUI] BC %s failed: %s\n',nms{ib},ME.message);
                fqs(ib) = NaN;
            end
        end
        hold(axBC1,'off');legend(axBC1,'Location','best');
        xlabel(axBC1,'Time (s)');ylabel(axBC1,'Displacement (mm)');title(axBC1,'BC Effect on Displacement');
        bar(axBC2,categorical(nms),fqs);ylabel(axBC2,'f1 (Hz)');title(axBC2,'Fundamental Frequency');
        tg.SelectedTab = t8; stL.Text = 'BC compare done.';
    end

    function sensCB(~,~)
        stL.Text='Sensitivity scan...'; drawnow;
        baseCase = buildP();
        baseCase.geometry.nx = min(round(nxE.Value),8);
        baseCase.geometry.ny = min(round(nyE.Value),4);
        baseCase.solver.t_end = min(teE.Value, 10);
        hVals = [1 2 3 5 8]/1000;
        aVals = [10 23.6 40 60 80]*1e-6;
        wMax_h = zeros(size(hVals));
        wMax_a = zeros(size(aVals));
        for ih = 1:length(hVals)
            cd_i = baseCase; cd_i.geometry.h = hVals(ih);
            try; r2 = run_tiv_2d_case(cd_i);
                if strcmp(r2.status,'OK'), wMax_h(ih) = max(abs(r2.dyn.W_total(end,:)))*1000; end
            catch; wMax_h(ih) = NaN; end
        end
        for ia = 1:length(aVals)
            cd_i = baseCase; cd_i.material.alpha = aVals(ia);
            try; r2 = run_tiv_2d_case(cd_i);
                if strcmp(r2.status,'OK'), wMax_a(ia) = max(abs(r2.dyn.W_total(end,:)))*1000; end
            catch; wMax_a(ia) = NaN; end
        end
        cla(axSN1); plot(axSN1,hVals*1000,wMax_h,'b-o','LineWidth',2,'MarkerSize',8,'MarkerFaceColor','b');
        xlabel(axSN1,'h (mm)'); ylabel(axSN1,'Max |w| (mm)'); title(axSN1,'Effect of Thickness');
        grid(axSN1,'on');
        cla(axSN2); plot(axSN2,aVals*1e6,wMax_a,'r-s','LineWidth',2,'MarkerSize',8,'MarkerFaceColor','r');
        xlabel(axSN2,'\alpha (\times10^{-6}/K)'); ylabel(axSN2,'Max |w| (mm)'); title(axSN2,'Effect of CTE');
        grid(axSN2,'on');
        tg.SelectedTab = t10; stL.Text = 'Sensitivity done.';
    end

    function dafCB(~,~)
        stL.Text='DAF-alpha (2D scan)...'; drawnow;
        if isempty(store.R)
            stL.Text='Run first, then DAF-alpha.'; return;
        end
        R = store.R;
        try
            cd = R.caseDef;
            f1 = R.modal.f1;
            T1 = 1 / max(f1, 0.01);
            tau_th = R.boley.tau_th;

            % Log-spaced tauRise — use 15 points for speed
            tauRiseList = logspace(log10(max(T1/100, 0.01)), log10(max(50*T1, 5*tau_th)), 15);
            nDAF = length(tauRiseList);
            DAF_vals = zeros(1, nDAF);
            err_msgs = cell(1, nDAF);

            fprintf('[GUI] DAF scan: f1=%.3f Hz, T1=%.4f s, tau_th=%.4f s, %d points\n', f1, T1, tau_th, nDAF);

            for i = 1:nDAF
                cd_i = cd;
                cd_i.heatFlux.riseTime = tauRiseList(i);
                cd_i.heatFlux.temporalModel = 'RAMP';  % Ramp for DAF scan
                % tEnd: riseTime + 5*T1 to capture response (reduced from 10 for speed)
                cd_i.solver.tEnd = tauRiseList(i) + max(5*T1, 3*tau_th);
                % dt: resolve rise with at least 10 steps, lower bound T1/100
                cd_i.solver.dt = max(min(cd.solver.dt, min(T1/30, tauRiseList(i)/10)), T1/150);

                try
                    Ri = run_tiv_2d_case(cd_i);
                    if strcmp(Ri.status,'OK')
                        DAF_vals(i) = Ri.DAF.point;
                    else
                        DAF_vals(i) = NaN;
                        err_msgs{i} = sprintf('FAILED: %s', strjoin(Ri.failures,'; '));
                    end
                catch ME
                    DAF_vals(i) = NaN;
                    err_msgs{i} = ME.message;
                end
                stL.Text = sprintf('DAF scan %d/%d (tau_r=%.2e s)...', i, nDAF, tauRiseList(i));
                drawnow;
            end

            alpha_dyn_vals = tauRiseList / T1;
            alpha_th_vals  = tauRiseList / max(tau_th, eps);
            valid_pts = ~isnan(DAF_vals);

            store.da = struct('alpha_dyn',alpha_dyn_vals,'alpha_th',alpha_th_vals,...
                'DAF_corner',DAF_vals,'tau_th',tau_th,'f1_FEM',f1,'valid',valid_pts);

            % Subplot 1: DAF vs alpha_dyn
            cla(axDA1);
            if any(valid_pts)
                semilogx(axDA1,alpha_dyn_vals(valid_pts),DAF_vals(valid_pts),...
                    'b-o','LineWidth',2,'MarkerSize',6,'MarkerFaceColor','b');
            end
            xlabel(axDA1,'\alpha_{dyn} = \tau_r / T_1'); ylabel(axDA1,'DAF_{point}');
            title(axDA1,sprintf('2D DAF-\\alpha (f1=%.2f Hz, B_{eff}=%.1f)',f1,R.boley.B_effective),'FontSize',13);
            grid(axDA1,'on');

            % Subplot 2: diagnostic text
            cla(axDA2); axis(axDA2,'off'); hold(axDA2,'on');
            text(axDA2,0.05,0.95,sprintf('f1 = %.3f Hz, T1 = %.4f s',f1,T1),'FontSize',11);
            text(axDA2,0.05,0.80,sprintf('tau_{th} = %.4f s',tau_th),'FontSize',11);
            text(axDA2,0.05,0.65,sprintf('B_{eff} = %.2f, DAF_{theory} = %.3f',R.boley.B_effective,R.boley.DAF_theoretical),'FontSize',11);
            text(axDA2,0.05,0.50,sprintf('DAF_{point} = %.3f (from Run)',R.DAF.point),'FontSize',11);
            text(axDA2,0.05,0.35,sprintf('Scanned: %d tauRise, %d valid',nDAF,sum(valid_pts)),'FontSize',11);
            failed_idx = find(~valid_pts);
            if ~isempty(failed_idx)
                text(axDA2,0.05,0.20,sprintf('%d failed points',length(failed_idx)),'FontSize',10,'Color','r');
            end
            hold(axDA2,'off');

            % Subplot 3: DAF vs alpha_th
            cla(axDA3);
            if any(valid_pts)
                semilogx(axDA3,alpha_th_vals(valid_pts),DAF_vals(valid_pts),...
                    'r-s','LineWidth',2,'MarkerSize',6,'MarkerFaceColor','r');
            end
            xlabel(axDA3,'\alpha_{th} = \tau_r / \tau_{thickness}'); ylabel(axDA3,'DAF_{point}');
            title(axDA3,sprintf('DAF-\\alpha (Thermal) | \\tau_{th}=%.4f s',tau_th),'FontSize',12);
            grid(axDA3,'on');

            tg.SelectedTab = t14;
            stL.Text = sprintf('DAF-alpha done: %d/%d valid points', sum(valid_pts), nDAF);
        catch ME
            stL.Text = ['DAF fail: ' ME.message];
            fprintf('[GUI] DAF error: %s\n', ME.getReport);
        end
    end

    function freqEnergyCB(~,~)
        stL.Text='Frequency Energy...'; drawnow;
        if isempty(store.R), stL.Text='Run first, then Freq Energy.'; return; end
        R = store.R;
        try
            % FFT heat flux spectrum
            [fq, Pq] = compute_fft_quick(R.heatFluxTimeHistory, R.t_vec(2)-R.t_vec(1));
            [fw, Pw] = compute_fft_quick(R.dyn.W_total(end,:)*1000, R.t_vec(2)-R.t_vec(1));
            cla(axFE1); validQ = fq<=min(5,max(fq)*0.5);
            area(axFE1,fq(validQ),Pq(1:sum(validQ)),'FaceColor',[1 0.7 0.7],'EdgeColor','r');
            xlabel(axFE1,'Hz'); ylabel(axFE1,'|Q(f)|'); title(axFE1,'Heat Flux Spectrum');
            cla(axFE2); validW = fw<=min(5,max(fw)*0.5);
            area(axFE2,fw(validW),Pw(1:sum(validW)),'FaceColor',[0.7 0.85 1],'EdgeColor','b');
            hold(axFE2,'on');
            if ~isnan(R.modal.f1)
                xline(axFE2,R.modal.f1,'r--','LineWidth',1.2);
                text(axFE2,R.modal.f1*1.05,max(Pw)*0.9,sprintf('f_1=%.2f',R.modal.f1),'Color','r','FontSize',9);
            end
            hold(axFE2,'off');
            xlabel(axFE2,'Hz'); ylabel(axFE2,'|W(f)|'); title(axFE2,'Displacement Spectrum');
            % Modal energy
            cla(axFE3);
            if length(R.modal.frequencies) >= 2
                bar(axFE3,1:min(6,length(R.modal.frequencies)),R.modal.frequencies(1:min(6,end)));
                xlabel(axFE3,'Mode #'); ylabel(axFE3,'Frequency (Hz)'); title(axFE3,'Modal Frequencies');
            else
                text(0.5,0.5,'Insufficient modes','Parent',axFE3,'FontSize',12,'HorizontalAlignment','center');
            end
            cla(axFE4); axis(axFE4,'off'); hold(axFE4,'on');
            text(axFE4,0.05,0.9,sprintf('f1=%.3f Hz',R.modal.f1),'FontSize',11);
            text(axFE4,0.05,0.7,sprintf('f_main(FFT)=%.3f Hz',R.frequency.f_main),'FontSize',11);
            text(axFE4,0.05,0.5,sprintf('DAF=%.3f, B=%.1f',R.DAF.point,R.boley.B_effective),'FontSize',11);
            hold(axFE4,'off');
            tg.SelectedTab = t15;
            stL.Text = sprintf('Freq Energy done. f1=%.3f Hz', R.modal.f1);
        catch ME
            stL.Text = ['Freq fail: ' ME.message];
            fprintf('[GUI] Freq error: %s\n', ME.getReport);
        end
    end
    function [freq, amp] = compute_fft_quick(signal, dt)
        nS = length(signal);
        signal = signal - mean(signal);
        signal = signal .* hann(nS)';
        nFFT = max(4096, 2^nextpow2(nS*4));
        Y = fft(signal, nFFT);
        P2 = abs(Y/nS); amp = P2(1:floor(nFFT/2)+1); amp(2:end-1) = 2*amp(2:end-1);
        freq = (1/dt)*(0:floor(nFFT/2))/nFFT;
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
        p.thermal.T_ref=t0E.Value; p.thermal.T_space=4;
        p.thermal.T_initial=t0E.Value;
        p.surface.top.absorptivity=0.5; p.surface.top.emissivity=epE.Value;
        p.surface.bottom.absorptivity=0; p.surface.bottom.emissivity=epE.Value;
        p.solver.dt=dtE.Value; p.solver.t_end=teE.Value; p.solver.coupled=cpC.Value;
        p.damping.zeta=zE.Value; p.damping.model='RAYLEIGH_MASS_PROPORTIONAL';
        p.gravity.enabled=grC.Value;
        if grC.Value, p.gravity.g_value=9.81; else, p.gravity.g_value=0; end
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
