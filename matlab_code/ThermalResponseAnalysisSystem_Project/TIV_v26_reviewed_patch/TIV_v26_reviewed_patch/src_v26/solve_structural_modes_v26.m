function modal = solve_structural_modes_v26(params, options)
%SOLVE_STRUCTURAL_MODES_V26 Planar Euler-Bernoulli cantilever modal solver.
% Exact annular section, consistent mass, tip mass and tip rotary inertia.
if nargin<2, options=struct(); end
if ~isfield(options,'n_modes'), options.n_modes=8; end
req={'l','d','thick','ne','E','rho'};
for k=1:numel(req)
    if ~isfield(params,req{k}) || ~isfinite(params.(req{k}))
        error('TIV:v26:ModalInput','Missing/invalid modal input %s.',req{k});
    end
end
L=params.l; D=params.d; t=params.thick; ne=round(params.ne); Di=D-2*t;
if L<=0||D<=0||t<=0||Di<=0||ne<2||params.E<=0||params.rho<=0
    error('TIV:v26:ModalInput','Invalid beam geometry or material input.');
end
A=pi/4*(D^2-Di^2); I=pi/64*(D^4-Di^4); le=L/ne; nd=2*(ne+1);
K=zeros(nd); M=zeros(nd);
Ke=params.E*I/le^3*[12 6*le -12 6*le;6*le 4*le^2 -6*le 2*le^2;-12 -6*le 12 -6*le;6*le 2*le^2 -6*le 4*le^2];
Me=params.rho*A*le/420*[156 22*le 54 -13*le;22*le 4*le^2 13*le -3*le^2;54 13*le 156 -22*le;-13*le -3*le^2 -22*le 4*le^2];
for e=1:ne
    idx=(2*e-1):(2*e+2);
    K(idx,idx)=K(idx,idx)+Ke;
    M(idx,idx)=M(idx,idx)+Me;
end
Mtip=0;Jtip=0;
if isfield(params,'Mtip')&&isfinite(params.Mtip),Mtip=max(params.Mtip,0);end
if isfield(params,'Jtip')&&isfinite(params.Jtip),Jtip=max(params.Jtip,0);end
M(end-1,end-1)=M(end-1,end-1)+Mtip;M(end,end)=M(end,end)+Jtip;
free=3:nd; Kr=K(free,free);Mr=M(free,free);
if rcond(Mr)<1e-14,error('TIV:v26:ModalMass','Reduced mass matrix is singular/ill-conditioned.');end
[V,Dv]=eig((Kr+Kr.')/2,(Mr+Mr.')/2,'vector');lam=real(Dv);ok=isfinite(lam)&lam>0;lam=lam(ok);V=real(V(:,ok));[lam,ix]=sort(lam);V=V(:,ix);
nm=min(options.n_modes,numel(lam));lam=lam(1:nm);V=V(:,1:nm);res=nan(nm,1);
for j=1:nm
    V(:,j)=V(:,j)/sqrt(real(V(:,j).'*Mr*V(:,j)));
    res(j)=norm(Kr*V(:,j)-lam(j)*Mr*V(:,j))/(norm(Kr*V(:,j))+lam(j)*norm(Mr*V(:,j))+realmin);
end
modal=struct();modal.frequencies=sqrt(lam)/(2*pi);modal.omega=sqrt(lam);modal.modes=V;
modal.K=Kr;modal.M=Mr;modal.eigen_residual=res;modal.free_dofs=free;
modal.A=A;modal.I=I;modal.beam_mass=params.rho*A*L;modal.model='Euler-Bernoulli planar cantilever';
modal.analysis_level='STRUCTURAL_MODAL_SCREENING';
end
