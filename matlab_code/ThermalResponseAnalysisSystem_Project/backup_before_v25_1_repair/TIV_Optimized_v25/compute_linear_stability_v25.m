function ls=compute_linear_stability_v25(params,modal,options)
%COMPUTE_LINEAR_STABILITY_V25 Mechanical eigenvalue baseline only.
% A rigorous thermal-flutter eigenvalue requires the Jacobian of the fully
% coupled thermal-structural state equations. That Jacobian is not available
% in the current 1-D solver, so no artificial thermal stiffness is invented.
if nargin<2||isempty(modal),modal=solve_structural_modes_v25(params);end
if nargin<3,options=struct();end
cs='closed';if isfield(params,'cross_section_type'),cs=params.cross_section_type;end
if isfield(options,'cross_section_type'),cs=options.cross_section_type;end
zeta=0.02;if isfield(params,'mu'),zeta=params.mu;end
zeta=max(0,double(zeta));
nm=min(4,numel(modal.omega));w=modal.omega(1:nm);
ls=struct('version','v25','analysis_level','MECHANICAL_DAMPED_BASELINE_ONLY', ...
    'thermal_flutter_eigenproblem_implemented',false,'eigenvalues',[],'eigenvectors',[], ...
    'sigma_max',NaN,'flutter_frequency',NaN,'critical_mode',[],'mode_type','mechanical_baseline', ...
    'stability_margin',NaN,'warning','','gamma_comparison',struct());
if strcmpi(cs,'open')
    ls.analysis_level='NOT_IMPLEMENTED_OPEN_SECTION_THERMAL_FLUTTER';
    ls.warning=['Open-section bending-torsion thermal-flutter Jacobian is not implemented. ', ...
        'Yuan-Xiang-type thermal bimoment and coupled torsion states are required.'];
    return;
end
if zeta>=1
    root1=-w.*(zeta-sqrt(max(zeta^2-1,0)));root2=-w.*(zeta+sqrt(max(zeta^2-1,0)));
    ev=[root1(:);root2(:)];
else
    wd=w*sqrt(1-zeta^2);ev=[(-zeta*w+1i*wd).';(-zeta*w-1i*wd).'];ev=ev(:);
end
ls.eigenvalues=ev;ls.eigenvectors=eye(numel(ev));
[ls.sigma_max,ix]=max(real(ev));ls.flutter_frequency=abs(imag(ev(ix)));
ls.stability_margin=-ls.sigma_max;ls.critical_mode=ix;
ls.warning=['Only the damped mechanical baseline is computed. A negative sigma here ', ...
    'does not prove thermal stability because the thermal-state Jacobian is absent.'];
if isfield(options,'gamma_time_domain')&&isfinite(options.gamma_time_domain)
    gt=options.gamma_time_domain;ls.gamma_comparison.gamma_time_domain=gt;
    ls.gamma_comparison.sigma_mechanical=ls.sigma_max;
    if gt>0 && ls.sigma_max<0
        ls.gamma_comparison.agreement='POSITIVE_TIME_GROWTH_NOT_EXPLAINED_BY_MECHANICAL_BASELINE';
    elseif gt<0 && ls.sigma_max<0
        ls.gamma_comparison.agreement='BOTH_DECAYING_BUT_NOT_A_THERMAL_JACOBIAN_VALIDATION';
    else
        ls.gamma_comparison.agreement='INCONCLUSIVE';
    end
end
end
