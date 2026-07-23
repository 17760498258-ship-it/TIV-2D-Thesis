addpath(genpath('D:\CC——matlab\TIV_manuscript_Code\matlab_code'));
p = local_bp();
r = compute_boley_screening_v22(p, struct('n_dense', 50));
T = r.table;
fprintf('=== Table Classification ===\n');
for i = 1:height(T)
    if abs(T.B_RSS_eng(i) - 10) < 0.02 || (T.tau_r_s(i) > 12 && T.tau_r_s(i) < 15)
        fprintf('tau_r=%.1f B=%.4f region=%s\n', T.tau_r_s(i), T.B_RSS_eng(i), T.ScreeningRegion{i});
    end
end
has_old = false;
for i = 1:height(T)
    if contains(T.ScreeningRegion{i}, 'Quasi-static (B>=10)') || contains(T.ScreeningRegion{i}, 'Transition (1<=B<10)')
        fprintf('OLD: %s\n', T.ScreeningRegion{i}); has_old = true;
    end
end
if ~has_old, fprintf('No old strings — ALL CLEAN\n'); end

fprintf('\n--- GUI ---\n');
try
    ThermalResponseAnalysisSystem_v22(); pause(2);
    close(findall(0,'Type','figure')); fprintf('GUI_OK\n');
catch ME, fprintf('GUI_ERR: %s\n', ME.message); end

function p = local_bp()
p.l=5.91; p.d=0.02184; p.thick=0.000235; p.ne=10;
p.A=pi/4*(p.d^2-(p.d-2*p.thick)^2); p.Mtip=5; p.Jtip=200;
p.E=193e9; p.rho=7010; p.nu=0.3; p.G=p.E/(2*(1+p.nu)); p.mu=0.02;
p.c=502; p.k=16.61; p.alpha=1.613e-5; p.epsilon=0.13; p.T0=173;
p.dt=0.1; p.t_end=1000; p.is_coupled=true; p.heat_flux_mode='sinusoidal';
p.heat_flux_max=1372; p.heat_flux_rise_time=100; p.cross_section_type='closed';
end
