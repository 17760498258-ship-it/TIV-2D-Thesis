function e = compute_eclipse_circular_v25(altitude_km,beta_deg)
% Approximate Earth eclipse geometry for a circular orbit.
% Finite solar angular radius is included. Valid for Earth-centred circular
% screening cases, not for CR3BP/DRO trajectories.
if nargin<2, beta_deg=0; end
Re=6378.137; mu=398600.4418; alphaSun=0.00465047;
r=Re+altitude_km; n=sqrt(mu/r^3); period=2*pi/n;
beta=deg2rad(beta_deg);
betaCrit=asin(Re/r);
if abs(beta)>=betaCrit
    umbra=0; pen=0; eclipse=false;
else
    % Point-Sun half angle with beta-angle correction.
    arg=sqrt(max(0,Re^2-r^2*sin(beta)^2))/(r*cos(beta));
    thetaPoint=asin(min(max(arg,0),1));
    thetaUmbra=max(thetaPoint-alphaSun,0);
    umbra=2*thetaUmbra/n;
    pen=2*alphaSun/n; % one entry or exit transition
    eclipse=true;
end
e=struct('period_s',period,'umbra_s',umbra,'penumbra_single_s',pen,...
    'beta_deg',beta_deg,'beta_crit_deg',rad2deg(betaCrit),'eclipse',eclipse,...
    'model','finite-sun circular Earth-orbit screening');
end
