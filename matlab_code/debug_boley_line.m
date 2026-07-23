%% Debug script for evaluate_boley line 118
addpath(genpath('D:\CC——matlab\TIV_manuscript_Code\matlab_code'));

p.l=5.91; p.d=0.02184; p.thick=0.000235; p.ne=10; p.E=193e9; p.rho=7010; p.nu=0.3;
p.Mtip=5; p.Jtip=200; p.c=502; p.k=16.61; p.alpha=1.613e-5; p.epsilon=0.13;
p.T0=173; p.heat_flux_max=1372; p.heat_flux_rise_time=100; p.heat_flux_start_time=0;
p.vsun=[-1;0;sqrt(3)]; p.material_name='User'; p.use_temp_dependent=false; p.use_exp_tau=false;

m = solve_structural_modes(p);
fprintf('m.D=%.6f, m.frequencies(1)=%.6f\n', m.D, m.frequencies(1));

rho=p.rho; c_val=p.c; k_val=p.k; eps=p.epsilon; T0=p.T0;
R=m.D/2; sigma_SB=5.67e-8; I_sun=p.heat_flux_max; t_val=p.thick;

fprintf('rho=%.1f c=%.1f k=%.2f eps=%.2f T0=%.1f R=%.6f t=%.6f\n', ...
    rho, c_val, k_val, eps, T0, R, t_val);

tau_cond = rho * c_val * R^2 / k_val;
fprintf('tau_cond = %.4f (size: %dx%d)\n', tau_cond, size(tau_cond));

a_sr=0.5; ex=[1;0;0];
vsun_n = p.vsun / norm(p.vsun);
fprintf('vsun_n size: %dx%d\n', size(vsun_n));
fprintf('dot result: %.6f\n', dot(ex, vsun_n));

sin_theta_val = max(sin(acos(min(max(dot(ex,vsun_n),-1),1))),0.01);
fprintf('sin_theta = %.6f (size: %dx%d)\n', sin_theta_val, size(sin_theta_val));

T_solar = a_sr * I_sun * sin_theta_val / (pi * eps * sigma_SB);
fprintf('T_solar = %.2f (size: %dx%d)\n', T_solar, size(T_solar));

T0_4 = max(T0, 2.7)^4;
fprintf('max(T0,2.7)^4 = %.2f (size: %dx%d)\n', T0_4, size(T0_4));

dummy = (T_solar + T0_4);
fprintf('T_solar+T0^4 = %.2f (size: %dx%d)\n', dummy, size(dummy));

dummy2 = dummy^0.25;
fprintf('(...)^0.25 = %.4f (size: %dx%d)\n', dummy2, size(dummy2));

T_ss = max(dummy2, T0 + 1);
fprintf('T_ss = %.2f (size: %dx%d)\n', T_ss, size(T_ss));

rad_coeff_val = 4 * sigma_SB * eps * T_ss^3 / (rho * c_val * t_val);
fprintf('rad_coeff = %.8f (size: %dx%d)\n', rad_coeff_val, size(rad_coeff_val));

thresh = (1 / tau_cond) * 0.1;
fprintf('threshold = %.8f (size: %dx%d)\n', thresh, size(thresh));

try
    result = rad_coeff_val < thresh;
    fprintf('Comparison result: %d\n', result);
catch ME
    fprintf('ERROR at comparison: %s\n', ME.message);
end

fprintf('Debug complete.\n');
