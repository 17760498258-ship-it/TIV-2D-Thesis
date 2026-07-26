function out = simulate_lumped_temperature_v28(t,q,params,options)
%SIMULATE_LUMPED_TEMPERATURE_V28 Synthetic average-temperature benchmark.
%   This is a reduced-order verification model, not experimental evidence.
%   It integrates
%     dT/dt = a_s*g*q/(pi*rho*c*h)
%             - epsilon*sigma*(T^4-T_bg^4)/(rho*c*h)
%   where g is the projected solar-incidence factor for a circular tube.

if nargin<4, options=struct(); end
t=double(t(:)); q=double(q(:));
if numel(t)~=numel(q) || numel(t)<3 || any(~isfinite(t)) || ...
        any(~isfinite(q)) || any(diff(t)<=0)
    error('TIV:Inverse:SyntheticInput', ...
        't and q must be finite equal-length vectors on a strictly increasing grid.');
end

rho=local_positive(params,'rho');
c=local_positive(params,'c');
h=local_positive(params,'thick');
epsilon=local_unit(params,'epsilon');
T0=local_option(options,'T0',local_field(params,'T0',290));
Tbg=local_option(options,'T_background',T0);
absorptivity=local_option(options,'absorptivity', ...
    local_field(params,'solar_absorptivity',0.5));
validateattributes(absorptivity,{'numeric'},{'scalar','finite','>=',0,'<=',1});
g=local_option(options,'incidence_factor',local_incidence_factor(params));
validateattributes(g,{'numeric'},{'scalar','finite','>=',0,'<=',1});

sigma=5.670374419e-8;
capacity=rho*c*h;
input_gain=absorptivity*g/(pi*capacity);
rad_gain=epsilon*sigma/capacity;

T=zeros(size(t));
T(1)=T0;
for i=1:numel(t)-1
    dt=t(i+1)-t(i);
    q0=q(i); q1=q(i+1); qm=0.5*(q0+q1);
    f=@(temp,flux) input_gain*flux-rad_gain*(temp.^4-Tbg^4);
    k1=f(T(i),q0);
    k2=f(T(i)+0.5*dt*k1,qm);
    k3=f(T(i)+0.5*dt*k2,qm);
    k4=f(T(i)+dt*k3,q1);
    T(i+1)=T(i)+dt*(k1+2*k2+2*k3+k4)/6;
end

noise_std=local_option(options,'noise_std',0);
validateattributes(noise_std,{'numeric'},{'scalar','finite','nonnegative'});
Tobs=T;
if noise_std>0
    old_rng=rng;
    cleanup=onCleanup(@()rng(old_rng)); %#ok<NASGU>
    rng(local_option(options,'seed',2801),'twister');
    Tobs=T+noise_std*randn(size(T));
end

out=struct();
out.t=t;
out.q=q;
out.T_true=T;
out.T_observed=Tobs;
out.noise_std=noise_std;
out.capacity_areal=capacity;
out.input_gain=input_gain;
out.radiation_gain=rad_gain;
out.absorptivity=absorptivity;
out.incidence_factor=g;
out.T_background=Tbg;
out.data_level='SYNTHETIC_REDUCED_ORDER_BENCHMARK';
out.valid=all(isfinite(T)) && all(T>0);
end

function g=local_incidence_factor(params)
vs=local_field(params,'vsun',[1;0;0]);
vs=double(vs(:));
if numel(vs)~=3 || any(~isfinite(vs)) || norm(vs)<=eps
    error('TIV:Inverse:SunVector','params.vsun must be a finite nonzero 3-vector.');
end
beam_axis=[1;0;0];
cos_axis=abs(dot(beam_axis,vs)/(norm(vs)));
g=sqrt(max(0,1-min(1,cos_axis)^2));
end

function v=local_positive(s,name)
v=local_field(s,name,NaN);
validateattributes(v,{'numeric'},{'scalar','finite','positive'},mfilename,name);
end

function v=local_unit(s,name)
v=local_field(s,name,NaN);
validateattributes(v,{'numeric'},{'scalar','finite','>=',0,'<=',1},mfilename,name);
end

function v=local_field(s,name,default)
if isstruct(s) && isfield(s,name) && ~isempty(s.(name))
    v=s.(name);
else
    v=default;
end
end

function v=local_option(s,name,default)
v=local_field(s,name,default);
end
