addpath(genpath('D:\CC——matlab\TIV_manuscript_Code\matlab_code'));
p = debug_default_params();
try
    N_func = @(x) p.Mtip*9.81 + p.rho*p.A*9.81*(p.l - x);
    r = solve_prestressed_modal(p, N_func);
    fprintf('FEM f1 = %.6f Hz, valid = %d, n_modes = %d\n', r.f1_hz, r.valid, r.n_modes);
    fprintf('Warning: %s\n', r.warning);
catch ME
    fprintf('ERROR: %s\n', ME.message);
    fprintf('%s\n', ME.getReport);
end

function p = debug_default_params()
p.l=5.91; p.d=0.02184; p.thick=0.000235; p.ne=10;
p.A=pi/4*(p.d^2-(p.d-2*p.thick)^2); p.Mtip=5; p.Jtip=200;
p.E=193e9; p.rho=7010; p.nu=0.3; p.G=p.E/(2*(1+p.nu)); p.mu=0.02;
p.c=502; p.k=16.61; p.alpha=1.613e-5; p.epsilon=0.13; p.T0=173;
end
