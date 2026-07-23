function sep=compute_separation_metrics(total,qs,t,B,options)
%COMPUTE_SEPARATION_METRICS Strict displacement mean-square decomposition.
if nargin<5,options=struct();end
total=double(total(:));qs=double(qs(:));t=double(t(:));
if numel(total)~=numel(qs)||numel(t)~=numel(total),error('TIV:Separation:LengthMismatch','Input lengths differ.');end
if numel(t)<8,error('TIV:Separation:TooFewSamples','At least 8 samples are required.');end
if any(~isfinite([total;qs;t])),error('TIV:Separation:NonFiniteInput','Inputs contain NaN/Inf.');end
if any(diff(t)<=0),error('TIV:Separation:NonMonotonicTime','Time must increase.');end
dyn=total-qs;rec=norm(total-qs-dyn)/max(norm(total),realmin);
f1=local_get(options,'f1',NaN);t0=local_get(options,'heat_flux_start_time',t(1));tr=local_get(options,'heat_flux_rise_time',0);
nt=local_get(options,'transient_cycles',5);ns=local_get(options,'steady_cycles',5);minPts=local_get(options,'minimum_window_points',8);
if isfinite(f1)&&f1>0,T=1/f1;idxT=t>=t0+tr&t<=min(t(end),t0+tr+nt*T);idxS=t>=max(t(1),t(end)-ns*T);else,idxT=t>=t0+tr;idxS=t>=t(round(.8*numel(t)));end
sep.overall=metric(true(size(t)));sep.transient=metric(idxT);sep.steady=metric(idxS);
primary=lower(string(local_get(options,'primary_window','transient')));if primary=="steady",p=sep.steady;elseif primary=="overall",p=sep.overall;else,p=sep.transient;end
sep.RMS_static=p.RMS_qs;sep.RMS_dynamic=p.RMS_dyn;sep.RMS_ratio=p.eta;
sep.DAF_theory=1+1/sqrt(1+B^2);sep.DAF_extracted=p.peak_resp_ratio;
sep.disp_sq_dynamic_fraction=p.C_dyn;sep.disp_sq_static_fraction=p.C_qs;
sep.energy_dynamic=100*p.C_dyn;sep.energy_static=100*p.C_qs;sep.reconstruction_error=rec;
sep.dynamic_component=dyn;sep.quasi_static_component=qs;sep.total_component=total;
 function w=metric(idx)
  if nnz(idx)<minPts,w=empty();return;end
  z=total(idx);q=qs(idx);d=dyn(idx);ms=mean(z.^2);rq=sqrt(mean(q.^2));rd=sqrt(mean(d.^2));floor=max(local_get(options,'reference_floor_abs',1e-12),local_get(options,'reference_floor_rel',1e-9)*max(abs(z)));
  w=struct('RMS_qs',rq,'RMS_dyn',rd,'eta',NaN,'ratio_valid',rq>floor,'metric_valid',ms>realmin, ...
   'C_qs',mean(q.^2)/max(ms,realmin),'C_dyn',mean(d.^2)/max(ms,realmin), ...
   'C_cross',2*mean(q.*d)/max(ms,realmin),'peak_resp_ratio',NaN, ...
   'disp_sq_dynamic_fraction',mean(d.^2)/max(ms,realmin));
  if w.ratio_valid,w.eta=rd/rq;w.peak_resp_ratio=max(abs(z))/max(max(abs(q)),floor);end
 end
 function w=empty(),w=struct('RMS_qs',NaN,'RMS_dyn',NaN,'eta',NaN,'ratio_valid',false,'metric_valid',false,'C_qs',NaN,'C_dyn',NaN,'C_cross',NaN,'peak_resp_ratio',NaN,'disp_sq_dynamic_fraction',NaN);end
end
function v=local_get(s,n,d),if isfield(s,n),v=s.(n);else,v=d;end,end
