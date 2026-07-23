function esc = detect_escape_time(t, tip_disp, dt_or_params)
% [v21] delegates to detect_escape_time_v21(). Uses structural period-based window.
try
    % Need modal for structural period. Derive from signal if possible.
    if length(t)>10; dt_val=t(2)-t(1); else; dt_val=0.1; end
    % Build minimal params for modal computation
    p.l=5.91; p.d=0.02184; p.thick=0.000235; p.ne=10; p.E=193e9; p.rho=7010; p.nu=0.3; p.Mtip=5; p.Jtip=200;
    modal = solve_structural_modes(p);
    esc = detect_escape_time_v21(t, tip_disp, modal);
catch
    esc = detect_escape_time_fallback(t, tip_disp, dt_or_params);
end
end
function esc=detect_escape_time_fallback(t,td,dt)
esc=struct();esc.has_escape=false;esc.t_esc=NaN;N=length(t);if N<50;esc.warning='insufficient data';return;end;ws=max(20,round(N/50));ae=zeros(1,N);for i=1:N;s=max(1,i-ws);e=min(N,i+ws);ae(i)=std(td(s:e));end;ni=max(1,round(N*0.2));An=mean(ae(1:ni))+2*std(ae(1:ni));esc.A_noise=An;At=3*An;esc.A_threshold=At;sc=0;sn=max(5,round(N*0.02));for i=ni:N;if ae(i)>At;sc=sc+1;if sc>=sn&&~esc.has_escape;esc.has_escape=true;esc.t_esc_idx=i-sn+1;esc.t_esc=t(esc.t_esc_idx);esc.A_escape=ae(esc.t_esc_idx);end;else;sc=0;end;end;if esc.has_escape;id=1:esc.t_esc_idx;ip=esc.t_esc_idx:N;if length(id)>5;p=polyfit(t(id),log(max(ae(id),1e-20)),1);esc.growth_dormant=p(1);else;esc.growth_dormant=0;end;if length(ip)>5;p=polyfit(t(ip),log(max(ae(ip),1e-20)),1);esc.growth_post=p(1);else;esc.growth_post=0;end;esc.dormant_ratio=esc.t_esc/t(end);else;esc.growth_dormant=0;esc.growth_post=0;esc.dormant_ratio=1;end;if~esc.has_escape;esc.severity='no-escape';esc.warning='no escape detected in simulation';elseif esc.dormant_ratio<0.3;esc.severity='early';elseif esc.dormant_ratio<0.7;esc.severity='mid';else;esc.severity='late';end;esc.amp_envelope=ae;esc.dt=dt;end
