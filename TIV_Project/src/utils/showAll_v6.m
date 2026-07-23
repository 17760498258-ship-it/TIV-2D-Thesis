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
nX = nx+1; nY = ny+1; nSteps = length(t_vec);
Lx = R.caseDef.geometry.Lx; Ly = R.caseDef.geometry.Ly;
[X2,Y2] = meshgrid(linspace(0,Lx,nX), linspace(0,Ly,nY));
nidC = max(1, min((round(nY/2)-1)*nX+round(nX/2), mesh.nNodes));
nidK = max(1, min(nX*nY, mesh.nNodes));
nidM = max(1, min(nX*round(nY/2), mesh.nNodes));
T_avg = R.thermal.T_avg; T_top = R.thermal.T_top; T_bot = R.thermal.T_bot;
W_total = R.dyn.W_total * 1000;  % mm
W_qs    = R.dyn.W_qs * 1000;
W_dyn   = R.dyn.W_dyn * 1000;
q_t     = R.heatFluxTimeHistory;
stable_idx = max(1,round(nSteps*0.4)):nSteps;

%% Tab1: Overview (3 axes)
cla(axO1); plot(axO1,t_vec,q_t,'r-','LineWidth',2);
xlabel(axO1,'Time (s)'); ylabel(axO1,'W/m^2'); title(axO1,'Heat Flux q(t)');
cla(axO2); hold(axO2,'on');
plot(axO2,t_vec,W_total(nidK,:),'b-','LineWidth',2,'DisplayName','w_{corner}');
plot(axO2,t_vec,W_qs(nidK,:),'r--','LineWidth',1.5,'DisplayName','w_{qs}');
plot(axO2,t_vec,W_dyn(nidK,:),'g-.','LineWidth',1,'DisplayName','w_{dyn}');
hold(axO2,'off'); legend(axO2,'Location','best');
xlabel(axO2,'Time (s)'); ylabel(axO2,'mm'); title(axO2,'Displacement w_{corner}(t)');
cla(axO3); hold(axO3,'on');
plot(axO3,t_vec,T_avg(nidC,:),'r-','LineWidth',2,'DisplayName','Center');
plot(axO3,t_vec,T_avg(nidK,:),'b--','LineWidth',2,'DisplayName','Corner');
plot(axO3,t_vec,T_top(nidC,:),'m:','LineWidth',1,'DisplayName','Top (center)');
plot(axO3,t_vec,T_bot(nidC,:),'c:','LineWidth',1,'DisplayName','Bot (center)');
hold(axO3,'off'); legend(axO3,'Location','best');
xlabel(axO3,'Time (s)'); ylabel(axO3,'K'); title(axO3,'Temperature T(t)');

%% Tab2: Time History (2 axes)
cla(axTH1); hold(axTH1,'on');
plot(axTH1,t_vec,W_total(nidC,:),'b-','LineWidth',2,'DisplayName','Center');
plot(axTH1,t_vec,W_total(nidM,:),'g-.','LineWidth',1.5,'DisplayName','Mid-edge');
plot(axTH1,t_vec,W_total(nidK,:),'r--','LineWidth',2,'DisplayName','Corner');
plot(axTH1,t_vec,max(abs(W_total),[],1),'k-','LineWidth',1.5,'DisplayName','Max');
hold(axTH1,'off'); legend(axTH1,'Location','best');
xlabel(axTH1,'Time (s)'); ylabel(axTH1,'mm'); title(axTH1,'Multi-Point Displacement');
cla(axTH2); hold(axTH2,'on');
plot(axTH2,t_vec,W_total(nidK,:),'b-','LineWidth',1.5,'DisplayName','Total');
qs_corner_val = mean(W_total(nidK,stable_idx));
yline(axTH2,qs_corner_val,'r--','LineWidth',1.5,'DisplayName',sprintf('qs=%.1f mm',qs_corner_val));
plot(axTH2,t_vec,W_dyn(nidK,:),'g-','LineWidth',1,'DisplayName','Dynamic');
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
dTmax = R.thermal.dT_max;
plot(axTP2,t_vec,dTmax*ones(1,nSteps),'k:','LineWidth',1,'DisplayName',sprintf('Max=%.4f K',dTmax));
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
title(axFC2,sprintf('Temperature at t=%.1f s',t_vec(end)));

%% Tab5: FFT (1 axis)
cla(axFFT); validF = R.frequency.freq > 0.05 & R.frequency.freq <= min(20,max(R.frequency.freq)*0.8);
fs = R.frequency.freq(validF); Ps = R.frequency.amplitude(1:sum(validF));
area(axFFT,fs,Ps,'FaceColor',[0.7 0.85 1],'EdgeColor','b'); hold(axFFT,'on');
[~,pk] = max(Ps);
if ~isempty(pk) && pk <= length(fs)
    plot(axFFT,fs(pk),Ps(pk),'ro','MarkerSize',10,'MarkerFaceColor','r');
    text(axFFT,fs(pk)*1.2,Ps(pk)*1.1,sprintf('f=%.3f Hz',R.frequency.f_main),'FontSize',12);
end
if isfield(R,'modal') && ~isnan(R.modal.f1)
    xline(axFFT,R.modal.f1,'r--','LineWidth',1.2);
    text(axFFT,R.modal.f1*1.05,max(Ps)*0.85,sprintf('f_1=%.2f',R.modal.f1),'Color','r','FontSize',10);
end
hold(axFFT,'off');
xlabel(axFFT,'Frequency (Hz)'); ylabel(axFFT,'Amplitude (mm)');
title(axFFT,sprintf('FFT Spectrum (f_{main}=%.3f Hz)',R.frequency.f_main));

%% Tab6: Decomposition (3 axes)
cla(axDC1); plot(axDC1,t_vec,W_total(nidK,:),'b-','LineWidth',1.5);
xlabel(axDC1,'Time (s)'); ylabel(axDC1,'mm'); title(axDC1,'Total w_{corner}(t)');
cla(axDC2); plot(axDC2,t_vec,W_qs(nidK,:),'r-','LineWidth',2);
xlabel(axDC2,'Time (s)'); ylabel(axDC2,'mm');
title(axDC2,sprintf('Quasi-Static (mean=%.2f mm)',qs_corner_val));
cla(axDC3); plot(axDC3,t_vec,W_dyn(nidK,:),'g-','LineWidth',1.5);
xlabel(axDC3,'Time (s)'); ylabel(axDC3,'mm');
dyn_amp_val = (max(W_total(nidK,stable_idx))-min(W_total(nidK,stable_idx)))/2;
title(axDC3,sprintf('Dynamic (amp=%.3f mm)',dyn_amp_val));

%% Tab12: Data Table
resTbl.Data = {...
    '═══ TIV Results v6 ═══','','';...
    'Status',R.status,'';...
    'f1 (Hz)',sprintf('%.3f',R.modal.f1),'';...
    'T_max (K)',sprintf('%.1f',R.thermal.T_max),'';...
    'T_min (K)',sprintf('%.1f',R.thermal.T_min),'';...
    'dT_max (K)',sprintf('%.4f',R.thermal.dT_max),'';...
    'DAF_point',sprintf('%.3f',R.DAF.point),'';...
    'DAF_field',sprintf('%.3f',R.DAF.field),'';...
    'DAF_theory',sprintf('%.3f',R.DAF.theoretical),'';...
    'Boley B_eff',sprintf('%.2f',R.boley.B_effective),'';...
    'tau_th (s)',sprintf('%.4f',R.boley.tau_th),'';...
    'Identity resid',sprintf('%.2e',R.dyn.identity_residual_max),'';...
    'Energy resid',sprintf('%.2e',R.thermal.maxEnergyResidual),'';...
    'Elapsed (s)',sprintf('%.1f',R.elapsed),''};

%% Tab13: Report
repTxt.Value = strsplit(R.summary,'\n');
tg.SelectedTab = t1; drawnow;
end
