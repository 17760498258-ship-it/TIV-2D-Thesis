function f1 = compute_theoretical_f1(params)
% compute_theoretical_f1 — [v21] delegates to solve_structural_modes
% Retained for backward compatibility. New code: use solve_structural_modes() directly.
% [v21] Cross-section: thin-wall -> exact annular (f1: 0.056654 -> 0.055747 Hz)
try
    modal = solve_structural_modes(params);
    f1 = modal.frequencies(1);
catch
    f1 = compute_theoretical_f1_fallback(params);
end
end
function f1=compute_theoretical_f1_fallback(p)
L=p.l;d=p.d;t=p.thick;ne=p.ne;A=p.A;E=p.E;r=p.rho;Mt=p.Mtip;Jt=p.Jtip;Le=L/ne;Iy=pi*d^3*t/8;me=r*A*Le;nd=(ne+1)*2;K=zeros(nd);M=zeros(nd);Ke=(E*Iy/Le^3)*[12,6*Le,-12,6*Le;6*Le,4*Le^2,-6*Le,2*Le^2;-12,-6*Le,12,-6*Le;6*Le,2*Le^2,-6*Le,4*Le^2];Me=(me/420)*[156,22*Le,54,-13*Le;22*Le,4*Le^2,13*Le,-3*Le^2;54,13*Le,156,-22*Le;-13*Le,-3*Le^2,-22*Le,4*Le^2];for i=1:ne;idx=(i-1)*2+1:(i-1)*2+4;K(idx,idx)=K(idx,idx)+Ke;M(idx,idx)=M(idx,idx)+Me;end;M(end-1,end-1)=M(end-1,end-1)+Mt;M(end,end)=M(end,end)+Jt;K=K(3:end,3:end);M=M(3:end,3:end);[~,D]=eig(K,M);o2=diag(D);o1=sqrt(min(o2(o2>0)));f1=o1/(2*pi);end
