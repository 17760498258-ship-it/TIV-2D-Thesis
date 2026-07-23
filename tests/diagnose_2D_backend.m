%% diagnose_2D_backend.m — 二维后端系统性诊断
%  逐步骤追踪: params → geometry → heat flux → temperature → thermal moment → displacement → postprocess
clear; clc;
scriptDir = fileparts(mfilename('fullpath'));
if isempty(scriptDir), scriptDir = pwd; end
addpath(genpath(fullfile(scriptDir, '..', 'src')));
addpath(genpath(fullfile(scriptDir, '..', 'matlab_code')));

outDir = fullfile(scriptDir, '..', 'results', '2D_debug', 'iter_01');
if ~exist(outDir,'dir'), mkdir(outDir); end

fprintf('╔══════════════════════════════════════════════════════════╗\n');
fprintf('║   二维后端系统性诊断 — Iter 01                          ║\n');
fprintf('╚══════════════════════════════════════════════════════════╝\n\n');

%% ── Step 0: 定义参数 ────────────────────────────────────────────────
fprintf('═══ Step 0: 参数定义 ═══\n');
p.geometry.Lx=1.0; p.geometry.Ly=0.5; p.geometry.h=0.002;
p.geometry.nx=10; p.geometry.ny=5; p.geometry.BC='cantilever';
p.material.E=70e9; p.material.rho=2700; p.material.nu=0.33;
p.material.alpha=23.6e-6; p.material.k=237; p.material.c=900;
p.material.epsilon=0.1; p.material.zeta=0.02;
p.thermal.heat_mode='step'; p.thermal.I_max=1372; p.thermal.tau_r=0.01;
p.thermal.sun_angle=60; p.thermal.T0=293;
p.solver.dt=0.01; p.solver.t_end=5; p.solver.coupled=true;

% 物理常数检查
fprintf('  板尺寸: %.2f×%.2f m, h=%.3f mm\n', p.geometry.Lx, p.geometry.Ly, p.geometry.h*1000);
fprintf('  长厚比 Lx/h = %.0f (薄板: >20)\n', p.geometry.Lx/p.geometry.h);
tau_th = p.material.rho*p.material.c*(p.geometry.h/2)^2/p.material.k;
D_plate = p.material.E*p.geometry.h^3/(12*(1-p.material.nu^2));
f1_est = 3.472*sqrt(D_plate/(p.material.rho*p.geometry.h))/(2*pi*p.geometry.Lx^2);
fprintf('  τ_th(板) = %.4f s (板厚方向热扩散时间)\n', tau_th);
fprintf('  D = %.4f N·m, f1_est = %.4f Hz\n', D_plate, f1_est);
fprintf('  B₀ = ω₁·τ_th = %.4f → %s\n', 2*pi*f1_est*tau_th, ...
    iif(2*pi*f1_est*tau_th>10,'准静态',iif(2*pi*f1_est*tau_th>1,'过渡','动态')));

%% ── Step 1: 热流时间历程 ────────────────────────────────────────────
fprintf('\n═══ Step 1: 热流 ═══\n');
t_vec = 0:p.solver.dt:p.solver.t_end;
nSteps = length(t_vec);
pp = plate_params('Lx',p.geometry.Lx,'Ly',p.geometry.Ly,'h',p.geometry.h,...
    'nx',p.geometry.nx,'ny',p.geometry.ny,'BC',p.geometry.BC,...
    'E',p.material.E,'rho',p.material.rho,'nu',p.material.nu,...
    'alpha',p.material.alpha,'k',p.material.k,'c',p.material.c,...
    'epsilon',p.material.epsilon,'zeta',p.material.zeta,...
    'dt',p.solver.dt,'t_end',p.solver.t_end,'T0',p.thermal.T0,...
    'I_max',p.thermal.I_max,'heat_mode',p.thermal.heat_mode);
[I_sun_t, sun_info] = plate_heat_flux(t_vec, pp, p.thermal.sun_angle);
fprintf('  I_max_raw=%.0f W/m², I_max_eff=%.1f W/m² (θ=%.0f°)\n', ...
    sun_info.I_max_raw, sun_info.I_max_eff, p.thermal.sun_angle);
fprintf('  Mean flux=%.1f W/m², t_end=%.1f s, dt=%.4f s, nSteps=%d\n', ...
    mean(I_sun_t), p.solver.t_end, p.solver.dt, nSteps);

%% ── Step 2: 温度场 (watch internals) ────────────────────────────────
fprintf('\n═══ Step 2: 温度场 (内部追踪) ═══\n');
g  = pp.geom; m = pp.matl; th = pp.thermal; s = pp.solver;
t_plate = g.h;
A_node = g.dx * g.dy;
C_half = m.rho * m.c * (t_plate/2);
k_cond = m.k / t_plate;
dt_sub = min(s.dt, 0.001); nSub = max(1, ceil(s.dt/dt_sub)); dt_sub = s.dt/nSub;

T_top = ones(g.nNodes, nSteps)*th.T0;
T_bot = ones(g.nNodes, nSteps)*th.T0;
for ti=2:nSteps
    Tt=T_top(:,ti-1); Tb=T_bot(:,ti-1); Ic=I_sun_t(ti);
    for sub=1:nSub
        Tts=max(Tt,10); Tbs=max(Tb,10);
        Qabs=th.a_sr*Ic;
        Qrt=m.epsilon*th.sigma_SB*(Tts.^4-th.T_space^4);
        Qrb=m.epsilon*th.sigma_SB*(Tbs.^4-th.T_space^4);
        Qc=k_cond*(Tt-Tb);
        Tt=Tt+(Qabs-Qrt-Qc)*dt_sub/C_half;
        Tb=Tb+(-Qrb+Qc)*dt_sub/C_half;
    end
    T_top(:,ti)=Tt; T_bot(:,ti)=Tb;
end
T_avg=(T_top+T_bot)/2; T_diff=T_top-T_bot;

% 诊断温度场
fprintf('  初始温度 T₀=%.0f K\n', th.T0);
fprintf('  末端 T_top=%.2f K, T_bot=%.2f K\n', T_top(1,end), T_bot(1,end));
fprintf('  最大 T_diff=%.4f K (t=%.2f s)\n', max(abs(T_diff(:))), t_vec(find(max(abs(T_diff(:)))==abs(T_diff(1,:)),1)));
fprintf('  T_avg max=%.2f K, min=%.2f K\n', max(T_avg(:)), min(T_avg(:)));
fprintf('  节点间温度差异: max-min=%.4f K\n', max(T_avg(:,end))-min(T_avg(:,end)));
fprintf('  ⚠ 所有节点温度相同 (无面内热传导) → 无空间温差\n');

% 热流诊断
fprintf('\n═══ 热流-温度诊断 ═══\n');
q_absorbed = th.a_sr * I_sun_t(end);
q_rad_top = m.epsilon*th.sigma_SB*(T_top(1,end)^4-th.T_space^4);
q_rad_bot = m.epsilon*th.sigma_SB*(T_bot(1,end)^4-th.T_space^4);
fprintf('  吸收热流: %.1f W/m²\n', q_absorbed);
fprintf('  顶面辐射: %.1f W/m², 底面辐射: %.1f W/m²\n', q_rad_top, q_rad_bot);
fprintf('  净加热: %.1f W/m²\n', q_absorbed-q_rad_top-q_rad_bot);

%% ── Step 3: 热弯矩 ──────────────────────────────────────────────────
fprintf('\n═══ Step 3: 热弯矩 ═══\n');
alpha_M = m.alpha*m.E*t_plate^2/12;
M_th_max = alpha_M * max(abs(T_diff(:)));
fprintf('  α_M_coeff = %.4e N·m/(m·K)\n', alpha_M);
fprintf('  最大热弯矩 M_th = %.4e N·m/m\n', M_th_max);
fprintf('  参考: 1N·m 弯矩在 1m 悬臂梁产生挠度 ML²/(2EI)\n');
I_beam = t_plate^3/12;
w_from_M = M_th_max * p.geometry.Lx^2 / (2 * m.E * I_beam);
fprintf('  等效梁挠度 ≈ %.4f mm\n', w_from_M*1000);

%% ── Step 4: 完整求解 ────────────────────────────────────────────────
fprintf('\n═══ Step 4: 完整求解 (solve_2D_TIV_response) ═══\n');
R = solve_2D_TIV_response(p);

fprintf('\n═══ 结果汇总 ═══\n');
fprintf('  steady_deflection (qs): %.6f mm\n', R.steady_deflection);
fprintf('  dynamic_amplitude (dyn): %.6f mm\n', R.dynamic_amplitude);
fprintf('  total_displacement_max: %.6f mm\n', R.total_displacement_max);
fprintf('  frequency (FFT): %.4f Hz\n', R.frequency);
fprintf('  f1_FEM: %.4f Hz\n', R.f1_FEM);
fprintf('  T_max: %.1f K\n', R.T_max);
fprintf('  DAF = max/qs = %.4f\n', R.total_displacement_max/max(abs(R.steady_deflection),1e-6));
fprintf('  elapsed: %.2f s\n', R.elapsed);

% 位移场诊断
W_end = R.W_field(:,end)*1000;
fprintf('\n═══ 位移场诊断 ═══\n');
fprintf('  末端位移范围: [%.6f, %.6f] mm\n', min(W_end), max(W_end));
fprintf('  位移空间变化: max-min = %.6f mm\n', max(W_end)-min(W_end));

% 温度场诊断
T_end = R.T_field(:,end);
fprintf('  温度范围: [%.2f, %.2f] K\n', min(T_end), max(T_end));
fprintf('  温度空间变化: max-min = %.4f K\n', max(T_end)-min(T_end));

%% ── Step 5: 保存诊断图和报告 ────────────────────────────────────────
fprintf('\n═══ Step 5: 保存诊断输出 ═══\n');

% Figure 1: 热流+温度+温差
fig1=figure('Visible','off','Position',[50 50 1400 800],'Color','w');
subplot(2,2,1); plot(t_vec,I_sun_t,'r-','LineWidth',2);
xlabel('Time (s)'); ylabel('Heat Flux (W/m²)'); title('Solar Heat Flux');
subplot(2,2,2); plot(t_vec,T_avg(1,:),'b-','LineWidth',2); hold on;
plot(t_vec,T_top(1,:),'r--','LineWidth',1); plot(t_vec,T_bot(1,:),'b--','LineWidth',1);
xlabel('Time (s)'); ylabel('Temperature (K)'); title('T_{top} / T_{avg} / T_{bot}');
legend('T_{avg}','T_{top}','T_{bot}');
subplot(2,2,3); plot(t_vec,T_diff(1,:),'k-','LineWidth',2);
xlabel('Time (s)'); ylabel('ΔT (K)'); title('Through-Thickness ΔT = T_{top} - T_{bot}');
subplot(2,2,4); plot(R.time,R.w_corner,'b-','LineWidth',2); hold on;
plot(R.time,R.w_center,'r--','LineWidth',1.5);
xlabel('Time (s)'); ylabel('Displacement (mm)'); title('Corner + Center Displacement');
legend('Corner','Center');
exportgraphics(fig1,fullfile(outDir,'diagnosis_thermal.png'),'Resolution',300);
close(fig1);

% Figure 2: 位移场+温度场
fig2=figure('Visible','off','Position',[50 50 1200 400],'Color','w');
nX=p.geometry.nx+1; nY=p.geometry.ny+1;
[X2,Y2]=meshgrid(linspace(0,p.geometry.Lx,nX),linspace(0,p.geometry.Ly,nY));
subplot(1,2,1);
surf(X2,Y2,reshape(R.W_field(:,end)*1000,nX,nY)','FaceColor','interp','EdgeColor','none');
colormap(gca,'jet'); colorbar; xlabel('x (m)'); ylabel('y (m)'); zlabel('w (mm)');
title('Displacement w(x,y) at t_{end}'); view(135,25);
subplot(1,2,2);
surf(X2,Y2,reshape(R.T_field(:,end),nX,nY)','FaceColor','interp','EdgeColor','none');
colormap(gca,'hot'); colorbar; xlabel('x (m)'); ylabel('y (m)'); zlabel('T (K)');
title('Temperature T(x,y) at t_{end}'); view(135,25);
exportgraphics(fig2,fullfile(outDir,'diagnosis_fields.png'),'Resolution',300);
close(fig2);

%% ── Step 6: 报告 ─────────────────────────────────────────────────────
fid=fopen(fullfile(outDir,'summary_report.txt'),'w','n','UTF-8');
fprintf(fid,'=== 2D Plate TIV Diagnosis — Iter 01 ===\n\n');
fprintf(fid,'[Parameters]\n');
fprintf(fid,'  Geometry: %.2f×%.2f m, h=%.3f mm, BC: %s\n',p.geometry.Lx,p.geometry.Ly,p.geometry.h*1000,p.geometry.BC);
fprintf(fid,'  Material: Al (E=%.0f GPa, k=%.0f W/m·K, α=%.2e /K)\n',p.material.E/1e9,p.material.k,p.material.alpha);
fprintf(fid,'  Thermal: I_max=%.0f W/m², mode=%s, θ=%.0f°\n',p.thermal.I_max,p.thermal.heat_mode,p.thermal.sun_angle);
fprintf(fid,'  Solver: dt=%.4f s, t_end=%.1f s, steps=%d\n\n',p.solver.dt,p.solver.t_end,nSteps);
fprintf(fid,'[Physical Constants]\n');
fprintf(fid,'  τ_th(plate) = %.4f s (through-thickness diffusion)\n',tau_th);
fprintf(fid,'  D_plate = %.4f N·m\n',D_plate);
fprintf(fid,'  f1_est = %.4f Hz, B0 = %.4f\n\n',f1_est,2*pi*f1_est*tau_th);
fprintf(fid,'[Temperature Results]\n');
fprintf(fid,'  T_avg range: [%.2f, %.2f] K\n',min(T_avg(:)),max(T_avg(:)));
fprintf(fid,'  T_diff max: %.4f K\n',max(abs(T_diff(:))));
fprintf(fid,'  Spatial ΔT (max-min at t_end): %.4f K\n',max(T_avg(:,end))-min(T_avg(:,end)));
fprintf(fid,'  ⚠ No in-plane conduction → uniform temperature\n\n');
fprintf(fid,'[Thermal Moment]\n');
fprintf(fid,'  α_M = %.4e N·m/(m·K)\n',alpha_M);
fprintf(fid,'  M_th_max = %.4e N·m/m\n',M_th_max);
fprintf(fid,'  Equivalent beam deflection: %.4f mm\n\n',w_from_M*1000);
fprintf(fid,'[Displacement Results]\n');
fprintf(fid,'  qs = %.6f mm (steady thermal deflection)\n',R.steady_deflection);
fprintf(fid,'  dyn = %.6f mm (dynamic vibration amplitude)\n',R.dynamic_amplitude);
fprintf(fid,'  max = %.6f mm (total displacement)\n',R.total_displacement_max);
fprintf(fid,'  f_main = %.4f Hz, f1_FEM = %.4f Hz\n',R.frequency,R.f1_FEM);
fprintf(fid,'  DAF = %.4f\n\n',R.total_displacement_max/max(abs(R.steady_deflection),1e-6));
fprintf(fid,'[Issues Identified]\n');
fprintf(fid,'  1. T_diff ≈ %.4f K — very small (Al thin plate)\n',max(abs(T_diff(:))));
fprintf(fid,'  2. No in-plane heat conduction → uniform T → no spatial M_th variation\n');
fprintf(fid,'  3. dyn ≈ 0 — heating is quasi-steady, no dynamic excitation\n');
fprintf(fid,'  4. f1_FEM=%.1f Hz — grillage stiffness is too high\n',R.f1_FEM);
fprintf(fid,'  5. f_main=%.1f Hz — FFT detects thermal drift, not structural vibration\n',R.frequency);
fprintf(fid,'  6. All nodes same T → W_field is uniform × cantilever shape\n\n');
fprintf(fid,'[Next Steps]\n');
fprintf(fid,'  - Add in-plane heat conduction for spatial T gradient\n');
fprintf(fid,'  - Or use thicker/lower-k material for larger T_diff\n');
fprintf(fid,'  - Increase t_end to capture full thermal transient\n');
fclose(fid);

fprintf('\n═══ 诊断输出保存至: %s ═══\n', outDir);
fprintf('  diagnosis_thermal.png, diagnosis_fields.png, summary_report.txt\n');
fprintf('╔══════════════════════════════════════════════════════════╗\n');
fprintf('║  诊断完成                                               ║\n');
fprintf('╚══════════════════════════════════════════════════════════╝\n');

function s=iif(cond,t,f),if cond,s=t;else,s=f;end,end
