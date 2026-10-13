%% showAll_v6.m — Complete GUI result rendering (all tabs)
%  Fills: Overview, Time History, Temperature, Contours, FFT,
%         Decomposition, Data, Report
function showAll_v6(R, axO1,axO2,axO3, axTH1,axTH2, axTP1,axTP2, ...
        axFC1,axFC2, axFFT, axDC1,axDC2,axDC3, resTbl, repTxt, tg, t1)
if ~strcmp(R.status,'OK')
    repTxt.Value = {'COMPUTATION FAILED', strjoin(R.failures,'; ')};
    return;
end
t_vec = R.t_vec; mesh = R.mesh;
nx = R.caseDef.mesh.nx; ny = R.caseDef.mesh.ny;
nX = nx+1; nY = ny+1;
Lx = R.caseDef.geometry.Lx; Ly = R.caseDef.geometry.Ly;
[X2,Y2] = meshgrid(linspace(0,Lx,nX), linspace(0,Ly,nY));
if isfield(R,'observation') && isfield(R.observation,'primaryObs')
    obs = R.observation;
else
    obs = select_observation_nodes_2d(mesh,R.caseDef.boundary.type,Lx,Ly);
end
nidC = obs.centerNode;
nidP = obs.primaryObs;
nidM = obs.freeEdgeMidNode;
primaryLabel = obs.primaryLabel;
T_avg = R.thermal.T_avg; T_top = R.thermal.T_top; T_bot = R.thermal.T_bot;
W_total = R.dyn.W_total * 1000;  % mm
W_qs    = R.dyn.W_qs * 1000;
W_dyn   = R.dyn.W_dyn * 1000;
q_t     = R.heatFluxTimeHistory;
if isfield(R,'heatFluxAudit')
    q_nominal = R.heatFluxAudit.nominalIncident;
    q_absorbed = R.heatFluxAudit.absorbedTotal;
else
    q_nominal = q_t;
    q_absorbed = q_t;
end

%% Tab1: Overview (3 axes)
cla(axO1); hold(axO1,'on');
plot(axO1,t_vec,q_nominal,'k:','LineWidth',1.5,'DisplayName','Nominal solar');
plot(axO1,t_vec,q_t,'r-','LineWidth',2,'DisplayName','Projected incident');
plot(axO1,t_vec,q_absorbed,'b--','LineWidth',1.8,'DisplayName','Absorbed by plate');
hold(axO1,'off'); legend(axO1,'Location','best');
qPlotMax=max(q_nominal);
if qPlotMax>0, ylim(axO1,[0,1.05*qPlotMax]); end
xlabel(axO1,'Time (s)'); ylabel(axO1,'W/m^2');
title(axO1,'Heat-Flux Definitions');
cla(axO2); hold(axO2,'on');
plot(axO2,t_vec,W_total(nidP,:),'b-','LineWidth',2,...
    'DisplayName',[primaryLabel ' total']);
plot(axO2,t_vec,W_qs(nidP,:),'r--','LineWidth',1.5,...
    'DisplayName',[primaryLabel ' quasi-static']);
plot(axO2,t_vec,W_dyn(nidP,:),'g-.','LineWidth',1,...
    'DisplayName',[primaryLabel ' dynamic']);
hold(axO2,'off'); legend(axO2,'Location','best');
xlabel(axO2,'Time (s)'); ylabel(axO2,'mm');
title(axO2,sprintf('Primary Displacement: %s',primaryLabel));
cla(axO3); hold(axO3,'on');
plot(axO3,t_vec,T_avg(nidC,:),'r-','LineWidth',2,'DisplayName','Center');
plot(axO3,t_vec,T_avg(nidP,:),'b--','LineWidth',2,...
    'DisplayName',['Primary: ' primaryLabel]);
plot(axO3,t_vec,T_top(nidC,:),'m:','LineWidth',1,'DisplayName','Top (center)');
plot(axO3,t_vec,T_bot(nidC,:),'c:','LineWidth',1,'DisplayName','Bot (center)');
hold(axO3,'off'); legend(axO3,'Location','best');
xlabel(axO3,'Time (s)'); ylabel(axO3,'K'); title(axO3,'Temperature T(t)');

%% Tab2: Time History (2 axes)
cla(axTH1); hold(axTH1,'on');
plot(axTH1,t_vec,W_total(nidC,:),'b-','LineWidth',2,'DisplayName','Center');
plot(axTH1,t_vec,W_total(nidM,:),'g-.','LineWidth',1.5,'DisplayName','Mid-edge');
plot(axTH1,t_vec,W_total(nidP,:),'r--','LineWidth',2,...
    'DisplayName',['Primary: ' primaryLabel]);
plot(axTH1,t_vec,max(abs(W_total),[],1),'k-','LineWidth',1.5,...
    'DisplayName','Max |w|');
hold(axTH1,'off'); legend(axTH1,'Location','best');
xlabel(axTH1,'Time (s)'); ylabel(axTH1,'mm'); title(axTH1,'Multi-Point Displacement');
cla(axTH2); hold(axTH2,'on');
plot(axTH2,t_vec,W_total(nidP,:),'b-','LineWidth',1.5,'DisplayName','Total');
plot(axTH2,t_vec,W_qs(nidP,:),'r--','LineWidth',1.5,'DisplayName','Quasi-static');
plot(axTH2,t_vec,W_dyn(nidP,:),'g-','LineWidth',1,'DisplayName','Dynamic');
hold(axTH2,'off'); legend(axTH2,'Location','best');
xlabel(axTH2,'Time (s)'); ylabel(axTH2,'mm'); title(axTH2,'Total / qs / dyn');

%% Tab3: Temperature (2 axes)
cla(axTP1); hold(axTP1,'on');
plot(axTP1,t_vec,T_avg(nidC,:),'b-','LineWidth',2,'DisplayName','Center');
plot(axTP1,t_vec,max(T_avg,[],1),'r--','LineWidth',2,'DisplayName','Max');
plot(axTP1,t_vec,mean(T_avg,1),'k-.','LineWidth',1.5,'DisplayName','Mean');
hold(axTP1,'off'); legend(axTP1,'Location','best');
xlabel(axTP1,'Time (s)'); ylabel(axTP1,'K'); title(axTP1,'Temperature History');
cla(axTP2); hold(axTP2,'on');
dT_thickness = T_top(nidC,:) - T_bot(nidC,:);
plot(axTP2,t_vec,dT_thickness,'r-','LineWidth',2,'DisplayName','Center \DeltaT');
dT_field_history = max(abs(T_top-T_bot),[],1);
plot(axTP2,t_vec,dT_field_history,'k--','LineWidth',1.5, ...
    'DisplayName','Instantaneous field max |\DeltaT|');
hold(axTP2,'off'); legend(axTP2,'Location','best');
xlabel(axTP2,'Time (s)'); ylabel(axTP2,'\DeltaT (K)'); title(axTP2,'Through-Thickness \DeltaT');

%% Tab4: Contours (2 axes)
cla(axFC1); surf(axFC1,X2,Y2,reshape(W_total(:,end),nX,nY)','FaceColor','interp','EdgeColor','none');
colormap(axFC1,'parula'); colorbar(axFC1); view(axFC1,135,25);
xlabel(axFC1,'x'); ylabel(axFC1,'y'); zlabel(axFC1,'w (mm)');
title(axFC1,sprintf('Displacement at t=%.1f s',t_vec(end)));
cla(axFC2); surf(axFC2,X2,Y2,reshape(T_avg(:,end),nX,nY)','FaceColor','interp','EdgeColor','none');
colormap(axFC2,'hot'); colorbar(axFC2); view(axFC2,135,25);
xlabel(axFC2,'x'); ylabel(axFC2,'y'); zlabel(axFC2,'T (K)');
temperatureSpread=max(T_avg(:,end))-min(T_avg(:,end));
if strcmp(R.heatFluxAudit.spatialModel,'UNIFORM')
    fieldNote='uniform input: flat T(x,y) expected';
else
    fieldNote=sprintf('spatial spread %.3g K',temperatureSpread);
end
title(axFC2,sprintf('Temperature at t=%.1f s (%s)',t_vec(end),fieldNote));

%% Tab5: FFT (1 axis)
cla(axFFT);
validF = R.frequency.freq > 0.05 & ...
    R.frequency.freq <= min(20,max(R.frequency.freq)*0.8);
fs = R.frequency.freq(validF);
Ps = R.frequency.amplitude(validF);
if isempty(fs)
    text(axFFT,0.5,0.5,'Insufficient frequency samples',...
        'HorizontalAlignment','center');
else
    area(axFFT,fs,Ps,'FaceColor',[0.7 0.85 1],'EdgeColor','b');
    hold(axFFT,'on');
    [~,pk] = max(Ps);
    plot(axFFT,fs(pk),Ps(pk),'ro','MarkerSize',10,'MarkerFaceColor','r');
    text(axFFT,fs(pk),Ps(pk)*1.08,sprintf('f=%.3f Hz',R.frequency.f_main),...
        'FontSize',11);
    if isfield(R,'modal') && ~isnan(R.modal.f1)
        xline(axFFT,R.modal.f1,'r--','LineWidth',1.2);
    end
    hold(axFFT,'off');
end
xlabel(axFFT,'Frequency (Hz)'); ylabel(axFFT,'Amplitude (mm)');
title(axFFT,sprintf('FFT of %s Dynamic Response (f_{main}=%.3f Hz)',...
    primaryLabel,R.frequency.f_main));

%% Tab6: Decomposition (3 axes)
cla(axDC1); plot(axDC1,t_vec,W_total(nidP,:),'b-','LineWidth',1.5);
xlabel(axDC1,'Time (s)'); ylabel(axDC1,'mm');
title(axDC1,['Total: ' primaryLabel]);
cla(axDC2); plot(axDC2,t_vec,W_qs(nidP,:),'r-','LineWidth',2);
xlabel(axDC2,'Time (s)'); ylabel(axDC2,'mm');
title(axDC2,'Time-Varying Quasi-Static K^{-1}F_T(t)');
cla(axDC3); plot(axDC3,t_vec,W_dyn(nidP,:),'g-','LineWidth',1.5);
xlabel(axDC3,'Time (s)'); ylabel(axDC3,'mm');
dyn_amp_val = max(abs(W_dyn(nidP,:)));
title(axDC3,sprintf('Dynamic Residual (max |w_{dyn}|=%.3f mm)',dyn_amp_val));

%% Tab12: Data Table
resTbl.Data = {...
    '═══ TIV Results v5.4 ═══','','';...
    'Status',R.status,'';...
    'Primary point',sprintf('%s (node %d)',primaryLabel,nidP),'';...
    'f1 (Hz)',sprintf('%.3f',R.modal.f1),'';...
    'q nominal plateau',sprintf('%.1f',R.caseDef.heatFlux.qMax),'W/m²';...
    'q projected plateau',sprintf('%.1f',R.heatFluxAudit.plateauProjected),'W/m²';...
    'q absorbed plateau',sprintf('%.1f',R.heatFluxAudit.plateauAbsorbed),'W/m²';...
    'spatial heat model',R.heatFluxAudit.spatialModel,'';...
    'illuminated area factor',sprintf('%.4f',R.heatFluxAudit.spatialAreaFactor),'';...
    'q radiation at T0',sprintf('%.1f',R.heatFluxAudit.radiationAtInitialTemperature),'W/m²';...
    'q net at T0',sprintf('%.1f',R.heatFluxAudit.netAtInitialTemperature),'W/m²';...
    'T radiative equilibrium',sprintf('%.2f',R.heatFluxAudit.radiativeEquilibriumTemperature),'K';...
    'Tavg final max',sprintf('%.3f',R.thermal.T_avg_final_max),'K';...
    'Tavg final min',sprintf('%.3f',R.thermal.T_avg_final_min),'K';...
    'Tavg history max',sprintf('%.3f',R.thermal.T_avg_peak_max),'K';...
    'Tavg history min',sprintf('%.3f',R.thermal.T_avg_peak_min),'K';...
    'dT final max',sprintf('%.4f',R.thermal.dT_final_max),'K';...
    'dT history peak',sprintf('%.4f',R.thermal.dT_peak_max),'K';...
    'finite-record response ratio (point)',sprintf('%.3f',R.DAF.point),'';...
    'finite-record response ratio (field)',sprintf('%.3f',R.DAF.field),'';...
    'first-mode screening reference',sprintf('%.3f',R.DAF.screening),'';...
    'Boley sqrt(tau/T1)',sprintf('%.2f',R.boley.B_sqrt),'';...
    'omega1*tau_th',sprintf('%.2f',R.boley.omegaTau),'';...
    'transition filter',sprintf('%.4f',R.boley.transitionFilter),'';...
    'thermal-gradient filter',sprintf('%.4f',R.boley.gradientFilter),'';...
    'tau_th (s)',sprintf('%.4f',R.boley.tau_th),'';...
    'Damping target',sprintf('%.4f',R.modal.dampingRatio),'';...
    'Identity resid',sprintf('%.2e',R.dyn.identity_residual_max),'';...
    'Energy resid',sprintf('%.2e',R.thermal.maxEnergyResidual),'';...
    'Mechanical energy resid',sprintf('%.2e',R.dyn.energy.maxRelativeResidual),'';...
    'Physics audit',R.physicsAudit.status,'';...
    'Elapsed (s)',sprintf('%.1f',R.elapsed),''};

%% Tab13: Report
repTxt.Value = strsplit(R.summary,'\n');
tg.SelectedTab = t1; drawnow;
end
