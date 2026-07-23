addpath(genpath('D:\CC——matlab\TIV_manuscript_Code\matlab_code'));
fprintf('=== BOLEY RUNTIME VERIFICATION ===\n');

mainFile = which('ThermalResponseAnalysisSystem_v22');
fprintf('ACTIVE: %s\n', mainFile);

txt = fileread(mainFile);
checks = {'classify_boley_screening_region','Boundary near B=10','Large-B',...
    'BOLEY RUNTIME FIX V25','Validation Dashboard','updateBoleyRadiationState'};
all_ok = true;
for i = 1:numel(checks)
    if contains(txt, checks{i})
        fprintf('  OK: %s\n', checks{i});
    else
        fprintf('  MISS: %s\n', checks{i}); all_ok = false;
    end
end

% B=10 test
[~, c10] = classify_boley_screening_region(10);
assert(strcmp(c10,'B10_BOUNDARY'), 'B=10 must be B10_BOUNDARY');
fprintf('B=10 → B10_BOUNDARY OK\n');

[~, c15] = classify_boley_screening_region(15);
assert(strcmp(c15,'LARGE_B'), 'B=15 must be LARGE_B');
fprintf('B=15 → LARGE_B OK\n');

% Regression
p = local_bp();
r = evaluate_boley_v25(p);
fprintf('tau_cond=%.4f B_cla=%.4f DAF=%.6f\n', r.classical.tau_cond_s, r.classical.B, r.classical.DAF_step);
assert(abs(r.classical.tau_cond_s - 25.2637) < 0.001);
assert(abs(r.classical.B - 8.8492) < 0.001);
fprintf('Regression: PASS\n');

% GUI
try
    ThermalResponseAnalysisSystem_v22(); pause(2);
    close(findall(0,'Type','figure'));
    fprintf('GUI: OK\n');
catch ME
    fprintf('GUI: %s\n', ME.message);
end

fprintf('=== RESULT: %s ===\n', iif(all_ok,'PASS','FAIL'));

function p = local_bp()
p.l=5.91; p.d=0.02184; p.thick=0.000235; p.ne=10;
p.A=pi/4*(p.d^2-(p.d-2*p.thick)^2); p.Mtip=5; p.Jtip=200;
p.E=193e9; p.rho=7010; p.nu=0.3; p.G=p.E/(2*(1+p.nu)); p.mu=0.02;
p.c=502; p.k=16.61; p.alpha=1.613e-5; p.epsilon=0.13; p.T0=173;
p.dt=0.1; p.t_end=1000; p.is_coupled=true; p.heat_flux_mode='sinusoidal';
p.heat_flux_max=1372; p.heat_flux_rise_time=100; p.cross_section_type='closed';
end
function s = iif(c,t,f)
if c, s = t; else, s = f; end
end
