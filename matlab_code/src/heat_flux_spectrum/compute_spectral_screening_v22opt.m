function r=compute_spectral_screening_v22opt(params,t,q,modal)
%COMPUTE_SPECTRAL_SCREENING_V22OPT Auditable heat-flux spectral screening.
% This function does not perform inverse heat-flux identification.

if nargin<4 || isempty(modal), modal=solve_structural_modes(params); end
t=double(t(:)); q=double(q(:));
if numel(t)~=numel(q) || numel(t)<16 || any(~isfinite(t)) || any(~isfinite(q))
    error('TIV:Spectral:Input','t and q must be finite vectors of equal length (N>=16).');
end
dt=median(diff(t));
if dt<=0 || max(abs(diff(t)-dt))>1e-6*dt
    error('TIV:Spectral:Sampling','A strictly increasing, approximately uniform time grid is required.');
end

n=numel(q);
fs=1/dt;
detrend_mode='constant';
if isfield(params,'spectral_detrend') && ~isempty(params.spectral_detrend)
    detrend_mode=lower(char(string(params.spectral_detrend)));
end
switch detrend_mode
    case {'none','off'}
        qd=q; detrend_mode='none';
    case {'constant','mean'}
        qd=detrend(q,'constant'); detrend_mode='constant';
    case 'linear'
        qd=detrend(q,'linear');
    otherwise
        error('TIV:Spectral:Detrend','spectral_detrend must be none, constant, or linear.');
end
w=0.5-0.5*cos(2*pi*(0:n-1)'/max(n-1,1));
nfft=2^nextpow2(max(n,256));
Q=fft(qd.*w,nfft);
npos=floor(nfft/2)+1;
P=abs(Q(1:npos)).^2/(fs*sum(w.^2));
if npos>2, P(2:end-1)=2*P(2:end-1); end
f=(0:npos-1)'*fs/nfft;
df=fs/nfft;
windowed_mean_square=sum((qd.*w).^2)/sum(w.^2);
psd_mean_square=sum(P)*df;
parseval_relative_error=abs(psd_mean_square-windowed_mean_square)/max(windowed_mean_square,realmin);

f1=modal.frequencies(1);
omega1=2*pi*f1;
zeta=max(params.mu,1e-6);
omega=2*pi*f;
Hmech=omega1^2./sqrt((omega1^2-omega.^2).^2+(2*zeta*omega1.*omega).^2);
tau_cond=params.rho*params.c*(params.d/2)^2/params.k;
Hthermal=1./sqrt(1+(omega*tau_cond).^2);
Hcombined=Hthermal.*Hmech;

thermal_energy=trapz(f,P.*Hthermal.^2);
dynamic_energy=trapz(f,P.*Hcombined.^2);
if thermal_energy<=realmin
    USF=NaN;
else
    USF=sqrt(dynamic_energy/thermal_energy);
end
Hres=Hmech/max(Hmech);
den=trapz(f,P);
if den<=realmin, SOF=NaN; else, SOF=trapz(f,P.*Hres.^2)/den; end

r=struct();
r.frequency=f;
r.heatFluxPSD=P;
r.mechanicalTransfer=Hmech;
r.thermalTransfer=Hthermal;
r.transferFunction=Hcombined;
r.USF=USF;
r.SOF=SOF;
r.f1=f1;
r.omega1=omega1;
r.tau_cond=tau_cond;
r.damping_ratio=zeta;
r.record_duration=t(end)-t(1);
r.record_resolution=1/max(r.record_duration,dt);
r.fft_bin_spacing=df;
r.frequency_resolution=r.record_resolution; % physical finite-record resolution
r.zero_padding_improves_resolution=false;
r.detrend_mode=detrend_mode;
r.window='Hann';
r.windowed_mean_square=windowed_mean_square;
r.psd_mean_square=psd_mean_square;
r.parseval_relative_error=parseval_relative_error;
r.data_level='SYNTHETIC_OR_USER_SUPPLIED_FLUX_SPECTRAL_SCREENING';
r.inverse_performed=false;
r.method_validated=false;
r.valid=isfinite(USF) && isfinite(SOF) && SOF>=0 && SOF<=1+1e-10 && parseval_relative_error<0.02;
r.note=['USF is RMS mechanical amplification after a first-order thermal filter. ', ...
    'SOF is a normalized spectral-overlap screen. Zero padding changes FFT bin spacing, not physical ', ...
    'resolution (approximately 1/record duration). Neither metric has experimental validation here.'];
end
