function esc=detect_escape_time_v21(t,tip_disp_dynamic,modal,options)
% [v21.1] Fixed: total window=3T not 6T, strict sustain reset, transient-aware noise
if nargin<4,options=struct();end
T_struct=1/modal.frequencies(1);
n_pw=3;nm=3;maa=1e-6;sp=5;
if isfield(options,'n_periods_window'),n_pw=options.n_periods_window;end
if isfield(options,'noise_multiplier'),nm=options.noise_multiplier;end
if isfield(options,'min_abs_amp'),maa=options.min_abs_amp;end
if isfield(options,'sustain_periods'),sp=options.sustain_periods;end
esc=struct();esc.has_escape=false;esc.t_esc=NaN;esc.valid=true;
t=t(:)';tip_disp_dynamic=tip_disp_dynamic(:)';Nt=length(t);
if Nt<10;esc.severity='insufficient data';esc.warning='<10 points';return;end
dt=t(2)-t(1);
tip_dyn=tip_disp_dynamic-mean(tip_disp_dynamic);
% Envelope: TOTAL window = n_pw * T_struct (half on each side)
half_ws=max(3,round(n_pw*T_struct/(2*dt)));half_ws=min(half_ws,round(Nt/10));
amp_env=zeros(1,Nt);for i=1:Nt;s=max(1,i-half_ws);e=min(Nt,i+half_ws);amp_env(i)=std(tip_dyn(s:e));end
% Noise: first 20%, check for strong transient
ni=max(1,round(Nt*0.2));
if ni>50&&std(diff(amp_env(1:ni)))>3*std(amp_env(1:ni))
  ns=max(1,round(Nt*0.15));ne2=min(ns+round(Nt*0.15),Nt);
  An=mean(amp_env(ns:ne2));As=std(amp_env(ns:ne2));
else;An=mean(amp_env(1:ni));As=std(amp_env(1:ni));end
At=max(An+nm*As,maa);esc.A_noise=An;esc.A_noise_std=As;esc.A_threshold=At;esc.amp_envelope=amp_env;
% Detection: STRICT reset to 0 when below threshold
ss=round(sp*T_struct/dt);sc=0;
for i=ni:Nt;if amp_env(i)>At;sc=sc+1;if sc>=ss&&~esc.has_escape;esc.has_escape=true;esc.t_esc_idx=i-sc+1;esc.t_esc=t(esc.t_esc_idx);esc.A_escape=amp_env(esc.t_esc_idx);end;else;sc=0;end;end
% Growth rates
if esc.has_escape;id=1:esc.t_esc_idx;ip=esc.t_esc_idx:Nt;
if length(id)>5;p=polyfit(t(id),log(max(amp_env(id),1e-20)),1);esc.growth_dormant=p(1);else;esc.growth_dormant=0;end
if length(ip)>5;p=polyfit(t(ip),log(max(amp_env(ip),1e-20)),1);esc.growth_post=p(1);else;esc.growth_post=0;end
esc.dormant_ratio=esc.t_esc/t(end);
else;esc.growth_dormant=0;esc.growth_post=0;esc.dormant_ratio=1;end
% Severity
if~esc.has_escape;esc.severity='no escape detected in simulation';esc.warning='t_esc=NaN (not 0). Does NOT mean structure is safe.';
elseif esc.dormant_ratio<0.3;esc.severity='early escape';
elseif esc.dormant_ratio<0.7;esc.severity='mid escape';else;esc.severity='late escape';end
esc.dt=dt;esc.T_struct=T_struct;esc.half_ws=half_ws;esc.sustain_samples=ss;
end
