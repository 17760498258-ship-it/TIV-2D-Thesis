function g=orbit_geometry_circular_beta0_v26(altitude_km,constants)
%ORBIT_GEOMETRY_CIRCULAR_BETA0_V26 Finite-Sun circular-orbit eclipse audit.
% Assumptions: spherical Earth, circular geocentric orbit, beta=0 deg,
% Sun at 1 AU, no atmosphere/refraction. penumbra_s is one transition.
if nargin<2,constants=struct();end
Re=local_get(constants,'earth_radius_m',6378.137e3);
mu=local_get(constants,'earth_mu_m3s2',3.986004418e14);
Rs=local_get(constants,'sun_radius_m',696340e3);
Dsun=local_get(constants,'sun_distance_m',149597870700);
validateattributes(altitude_km,{'numeric'},{'scalar','nonnegative','finite'});
r=Re+1000*altitude_km;T=2*pi*sqrt(r^3/mu);
alphaE=asin(Re/r);alphaS=asin(Rs/Dsun);
umbra=T*max(alphaE-alphaS,0)/pi;
pen=T*alphaS/pi;
g=struct('altitude_km',altitude_km,'radius_m',r,'period_s',T, ...
    'umbra_s',umbra,'penumbra_s',pen,'point_sun_shadow_s',T*alphaE/pi, ...
    'earth_angular_radius_rad',alphaE,'sun_angular_radius_rad',alphaS, ...
    'beta_deg',0,'assumptions','Circular spherical-Earth finite-Sun beta=0 geometry');
end
function v=local_get(s,n,d),if isfield(s,n),v=s.(n);else,v=d;end,end
