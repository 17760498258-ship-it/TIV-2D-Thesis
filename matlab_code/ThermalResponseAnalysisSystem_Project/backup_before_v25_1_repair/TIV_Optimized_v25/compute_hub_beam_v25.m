function result=compute_hub_beam_v25(params,modal,options)
%COMPUTE_HUB_BEAM_V25 Planar free-hub/beam/SADA modal screening.
% The beam root translation is attached to a fixed hub centre, while beam
% root rotation and hub rotation are independent DOFs connected by the SADA
% rotational spring. A zero rigid-body rotation mode is retained and then
% excluded from elastic-mode tracking. This is a method application, not a
% full reproduction of Jiang et al. (2025), because translational satellite
% motion, 3-D attitude and the full 6x6 SADA matrix are not coupled here.
if nargin<2||isempty(modal),modal=solve_structural_modes_v25(params);end
if nargin<3,options=struct();end
fref=modal.frequencies(1); oref=modal.omega(1);
use=true;if isfield(params,'use_hub_coupling'),use=logical(params.use_hub_coupling);end
Ih=NaN;if isfield(params,'I_hub'),Ih=params.I_hub;end
if isfield(options,'I_hub'),Ih=options.I_hub;end
if use && (~isfinite(Ih)||Ih<=0), error('TIV:Hub:InvalidInertia','I_hub must be explicitly specified and positive when hub coupling is enabled.'); end
if ~use && (~isfinite(Ih)||Ih<=0), Ih=NaN; end
k=NaN;if isfield(params,'k_sada'),k=params.k_sada;end
if isfield(options,'k_sada'),k=options.k_sada;end
if isfield(options,'k_sada_6x6'),K6=options.k_sada_6x6;k=K6(5,5);else,K6=diag([1e7 1e7 1e7 5000 50 5000]);end
if use && (~isfinite(k)||k<=0), error('TIV:Hub:InvalidSADA','k_sada must be explicitly specified and positive when hub coupling is enabled.'); end
if ~use && (~isfinite(k)||k<=0), k=NaN; end
result=struct('version','v25','valid',true,'has_coupling',use,'f1_cant',fref,'omega_cant',oref,...
 'I_hub',Ih,'k_sada_rot_y',k,'k_sada_6x6',K6,'analysis_level','PLANAR_FREE_HUB_BEAM_SADA_MODAL_SCREENING',...
 'is_jiang_replay',false,'warnings',{{}},'translation_coupling_included',false,'full_attitude_included',false);
if ~use
 result.f1_hub=fref;result.omega_hub=oref;result.freq_ratio=1;result.MAC=1;
 result.hub_kinetic_pct=0;result.beam_kinetic_pct=100;result.cross_coupling_pct=0;
 b=evaluate_boley_v25(params,modal);result.B_cantilever=b.B_screening_RSS;result.B_coupled=b.B_screening_RSS;
 result.DAF_coupled=b.DAF_screening_RSS;result.stability_note='No hub coupling; cantilever reference.';return
end
% Beam full DOFs are [w0 theta0 w1 theta1 ...]. Fix only w0.
Kb=modal.K_full(2:end,2:end);Mb=modal.M_full(2:end,2:end);nb=size(Kb,1);
M=blkdiag(Ih,Mb);K=zeros(nb+1);K(2:end,2:end)=Kb;
% spring 0.5*k*(theta_root-theta_hub)^2; theta_root is first beam DOF
K(1,1)=K(1,1)+k;K(2,2)=K(2,2)+k;K(1,2)=K(1,2)-k;K(2,1)=K(2,1)-k;
if rcond(M)<1e-14,error('TIV:Hub:SingularMass','Coupled mass matrix is singular.');end
[V,D]=eig((K+K')/2,(M+M')/2);lam=real(diag(D));finite=isfinite(lam)&lam>-1e-8;
V=V(:,finite);lam=lam(finite);[lam,ix]=sort(lam);V=V(:,ix);
rigid=lam<=max(1e-10,1e-9*max(lam));pos=find(~rigid & lam>0);
if isempty(pos),result.valid=false;result.warnings{end+1}='No positive elastic eigenvalue.';return,end
% Cantilever reference embedded into beam vector [theta0; cantilever active DOFs]
ref=[0;modal.modes(:,1)];ref=ref/sqrt(ref'*Mb*ref);
MACs=nan(size(pos));
for j=1:numel(pos)
 qb=V(2:end,pos(j)); den=qb'*Mb*qb;
 if den>eps,qb=qb/sqrt(den);MACs(j)=abs(ref'*Mb*qb)^2;end
end
[MAC,bj]=max(MACs);target=pos(bj);omega=sqrt(lam(target));freq=omega/(2*pi);v=V(:,target);v=v/sqrt(real(v'*M*v));
hubKE=100*real(Ih*v(1)^2);beamKE=100*real(v(2:end)'*Mb*v(2:end));
res=norm(K*v-lam(target)*M*v)/max(norm(K*v),eps);
result.M_hb=M;result.K_hb=K;result.f_vals=sqrt(lam(pos))/(2*pi);result.omega_vals=sqrt(lam(pos));
result.rigid_mode_count=nnz(rigid);result.tracked_mode_index=target;result.MAC=MAC;result.mode_id_valid=MAC>=0.8;
result.f1_hub=freq;result.omega_hub=omega;result.freq_ratio=freq/fref;
result.hub_kinetic_pct=hubKE;result.beam_kinetic_pct=beamKE;result.cross_coupling_pct=0;
result.participation_closure_error_pct=abs(hubKE+beamKE-100);result.eigen_residual=res;
result.mass_positive_definite=all(eig((M+M')/2)>0);result.mass_matrix_rank=rank(M);
b=evaluate_boley_v25(params,modal);tau=b.tau_eff_rss;
result.B_cantilever=b.B_screening_RSS;result.B_coupled=omega*tau;
result.DAF_coupled=1+1/sqrt(1+result.B_coupled^2);result.DAF_note='Boley/RSS screening only; not a time-domain coupled TIV DAF.';
if ~result.mode_id_valid,result.warnings{end+1}=sprintf('MAC=%.3f<0.8; target bending-mode identity is uncertain.',MAC);end
if result.participation_closure_error_pct>1e-6,result.warnings{end+1}=sprintf('Kinetic participation closure error %.3e%%.',result.participation_closure_error_pct);end
result.stability_note=sprintf(['Planar free-hub/SADA screening: f_ratio=%.5f, MAC=%.4f, ',...
 'Hub KE=%.2f%%, Beam KE=%.2f%%. Full Jiang reproduction requires 6-DOF hub translation/rotation, ',...
 'dual-wing geometry, orbital thermal loads and time-domain attitude response.'],result.freq_ratio,MAC,hubKE,beamKE);
end
