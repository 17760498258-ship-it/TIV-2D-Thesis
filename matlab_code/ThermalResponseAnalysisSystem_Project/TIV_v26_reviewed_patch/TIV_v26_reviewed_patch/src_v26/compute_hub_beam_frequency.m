function hb=compute_hub_beam_frequency(params,f1_cantilever)
%COMPUTE_HUB_BEAM_FREQUENCY Backward-compatible single-point modal screen.
if nargin<2||isempty(f1_cantilever),f1_cantilever=tiv_call_modal_v26(params).frequencies(1);end
if ~isfield(params,'use_hub_coupling')||~params.use_hub_coupling
 hb=struct('has_coupling',false,'has_hub_coupling',false,'f1_hub',f1_cantilever, ...
  'freq_ratio',1,'B_ratio',1,'omega_hub',2*pi*f1_cantilever,'stability_note','cantilever reference');return;
end
I=local_get(params,'I_hub',NaN);k=local_get(params,'k_sada',NaN);
if ~(isfinite(I)&&I>0&&isfinite(k)&&k>0),error('TIV:v26:HubInput','Positive finite I_hub and k_sada are required.');end
r=compute_hub_beam_sweep_v26(params,struct('I_hub',I,'k_fixed',k,'k_values',k,'I_values',I));
hb=struct('has_coupling',r.valid_k(1),'has_hub_coupling',r.valid_k(1), ...
 'f1_hub',r.f_k(1),'freq_ratio',r.ratio_k(1),'B_ratio',r.ratio_k(1), ...
 'omega_hub',2*pi*r.f_k(1),'I_hub',I,'k_sada',k,'MAC',r.MAC_k(1), ...
 'hub_kinetic_pct',r.hub_pct(1),'beam_kinetic_pct',r.beam_pct(1), ...
 'closure_error_pct',r.closure_error_pct(1),'stability_note','planar modal screening');
end
function v=local_get(s,n,d),if isfield(s,n),v=s.(n);else,v=d;end,end
