%% showAll_v6.m — 新版结果渲染 (独立函数, M5)
function showAll_v6(R, axO1,axO2,axO3,axFC1,axFC2,axFFT,resTbl,repTxt,tg,t1)
if ~strcmp(R.status,'OK')
    repTxt.Value = {'COMPUTATION FAILED', strjoin(R.failures,'; ')};
    return;
end
t_vec = R.t_vec; mesh = R.mesh;
nx = R.caseDef.mesh.nx; ny = R.caseDef.mesh.ny;
nX = nx+1; nY = ny+1;
Lx = R.caseDef.geometry.Lx; Ly = R.caseDef.geometry.Ly;
[X2,Y2] = meshgrid(linspace(0,Lx,nX), linspace(0,Ly,nY));
nidC = max(1, min((round(nY/2)-1)*nX+round(nX/2), mesh.nNodes));
nidK = max(1, min(nX*nY, mesh.nNodes));
T_avg = R.thermal.T_avg;
W_total = R.dyn.W_total * 1000;
q_t = R.heatFluxTimeHistory;
%% Overview
cla(axO1); plot(axO1,t_vec,q_t,'r-','LineWidth',2);
xlabel(axO1,'Time (s)'); ylabel(axO1,'W/m^2'); title(axO1,'q(t)');
cla(axO2); plot(axO2,t_vec,W_total(nidK,:),'b-','LineWidth',2);
xlabel(axO2,'Time (s)'); ylabel(axO2,'mm'); title(axO2,'w_{corner}(t)');
cla(axO3); plot(axO3,t_vec,T_avg(nidC,:),'r-',t_vec,T_avg(nidK,:),'b--','LineWidth',2);
xlabel(axO3,'Time (s)'); ylabel(axO3,'K'); title(axO3,'T(t)'); legend(axO3,'Center','Corner');
%% Contours
cla(axFC1); surf(axFC1,X2,Y2,reshape(W_total(:,end),nX,nY)','FaceColor','interp','EdgeColor','none');
colormap(axFC1,'parula'); colorbar(axFC1); view(axFC1,135,25);
xlabel(axFC1,'x'); ylabel(axFC1,'y'); zlabel(axFC1,'w (mm)'); title(axFC1,'Displacement');
cla(axFC2); surf(axFC2,X2,Y2,reshape(T_avg(:,end),nX,nY)','FaceColor','interp','EdgeColor','none');
colormap(axFC2,'hot'); colorbar(axFC2); view(axFC2,135,25);
xlabel(axFC2,'x'); ylabel(axFC2,'y'); zlabel(axFC2,'T (K)'); title(axFC2,'Temperature');
%% FFT
cla(axFFT); validF = R.frequency.freq <= min(10,max(R.frequency.freq)*0.8);
fs = R.frequency.freq(validF); Ps = R.frequency.amplitude(1:sum(validF));
area(axFFT,fs,Ps,'FaceColor',[0.7 0.85 1],'EdgeColor','b');
xlabel(axFFT,'Hz'); ylabel(axFFT,'Amp');
title(axFFT,sprintf('FFT (f=%.3f Hz)',R.frequency.f_main));
%% Data Table
resTbl.Data = {...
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
%% Report
repTxt.Value = strsplit(R.summary,'\n');
tg.SelectedTab = t1; drawnow;
end
