%% plate_solver_2D_robust.m — 传统二维板热-结构耦合求解器 v3.0
%  本求解器基于传统梁网格FEM + 瞬态温度场，不包含ANCF方法。
%  阶段1目标：使二维代码具备可靠的传统板类热-结构耦合分析能力。
%
%  理论依据:
%    Boley (1956): 热致振动基础理论
%    Pandey & Pradyumna (2017): FEM板壳热致振动框架
%    Hamza-Cherif & Houmat (2012): 二维热传导模型
%
%  改进 (v3.0 vs v2.0):
%    - 温度场NaN检测与自动回退机制
%    - CFL稳定性自适应子步
%    - 面内热传导可开关 (enable_inplane)
%    - 辐射散热可开关 (enable_radiation)
%    - 显式Euler + 温度上下限保护
%    - 弹性力NaN检测
%
%  输入: pp (plate_params), I_sun_t (热流), t_vec (时间)
%  输出: result 结构体 (温度场+位移场+诊断)

function result = plate_solver_2D_robust(pp, I_sun_t, t_vec, options)

if nargin < 4, options = struct(); end
if ~isfield(options,'enable_inplane'),  options.enable_inplane  = true; end
if ~isfield(options,'enable_radiation'), options.enable_radiation = true; end
if ~isfield(options,'verbose'),         options.verbose = true; end

fprintf('══════════════════════════════════════════════════\n');
fprintf('  plate_solver_2D_robust v3.0 (传统板热-结构耦合)\n');
fprintf('══════════════════════════════════════════════════\n');
tic;

%% ── 参数提取 ──────────────────────────────────────────────────
g=pp.geom; m=pp.matl; th=pp.thermal; s=pp.solver;
mesh=pp.mesh; bc=pp.bc; obs=pp.obs;

Lx=g.Lx; Ly=g.Ly; h=g.h; nx=g.nx; ny=g.ny;
dx=g.dx; dy=g.dy; nNodes=g.nNodes; nDOF=g.nDOF;
nodeCoords=mesh.nodeCoords; nSteps=length(t_vec); dt_s=s.dt;

%% ═══════════════════════════════════════════════════════════
%%  Block 1: 瞬态温度场 (含面内热传导 + 辐射散热)
%% ═══════════════════════════════════════════════════════════
if options.verbose, fprintf('  [Block 1] 瞬态温度场...\n'); end

A_node=dx*dy; C_half=m.rho*m.c*(h/2);
k_cond=m.k/h; sigma_SB=5.67e-8; T_sp=4;

% CFL稳定性
alpha_diff = m.k/(m.rho*m.c);
dt_CFL = 0.2 * min(dx^2, dy^2) / max(alpha_diff, 1e-10);
nSub = max(1, ceil(dt_s / dt_CFL));
nSub = min(nSub, 200);  % 最大200子步
dt_sub = dt_s / nSub;

% 初始化
nNodesX=nx+1; nNodesY=ny+1;
T_top=ones(nNodes,nSteps)*th.T0; T_bot=ones(nNodes,nSteps)*th.T0;
T_avg=ones(nNodes,nSteps)*th.T0; T_diff=zeros(nNodes,nSteps);
nan_flag=false;

for ti=2:nSteps
    Tt=T_top(:,ti-1); Tb=T_bot(:,ti-1); I_cur=I_sun_t(ti);
    if any(isnan(Tt))||any(isnan(Tb)), nan_flag=true; break; end

    for sub=1:nSub
        Tt_safe=max(min(Tt,1000), 1);
        Tb_safe=max(min(Tb,1000), 1);

        Q_abs=th.a_sr*I_cur;
        if options.enable_radiation
            Q_rad_top=m.epsilon*sigma_SB*(Tt_safe.^4-T_sp^4);
            Q_rad_bot=m.epsilon*sigma_SB*(Tb_safe.^4-T_sp^4);
        else
            Q_rad_top=0; Q_rad_bot=0;
        end
        Q_cond=k_cond*(Tt-Tb);

        % 面内热传导 (5点Laplacian, 仅当enable_inplane=true)
        lap_Tt=zeros(nNodes,1); lap_Tb=zeros(nNodes,1);
        if options.enable_inplane
            Tt2D=reshape(Tt,nNodesX,nNodesY)';
            Tb2D=reshape(Tb,nNodesX,nNodesY)';
            for iy=2:nNodesY-1
                for ix=2:nNodesX-1
                    nid=(iy-1)*nNodesX+ix;
                    lap_Tt(nid)=(Tt2D(iy,ix+1)+Tt2D(iy,ix-1)-2*Tt2D(iy,ix))/dx^2 ...
                              +(Tt2D(iy+1,ix)+Tt2D(iy-1,ix)-2*Tt2D(iy,ix))/dy^2;
                    lap_Tb(nid)=(Tb2D(iy,ix+1)+Tb2D(iy,ix-1)-2*Tb2D(iy,ix))/dx^2 ...
                              +(Tb2D(iy+1,ix)+Tb2D(iy-1,ix)-2*Tb2D(iy,ix))/dy^2;
                end
            end
        end
        Q_cond_xy_t=m.k*lap_Tt; Q_cond_xy_b=m.k*lap_Tb;

        dT_top=(Q_abs-Q_rad_top-Q_cond+h*Q_cond_xy_t)*dt_sub/C_half;
        dT_bot=(-Q_rad_bot+Q_cond+h*Q_cond_xy_b)*dt_sub/C_half;

        Tt=Tt+dT_top; Tb=Tb+dT_bot;
        Tt=max(min(Tt,2000), 1); Tb=max(min(Tb,2000), 1);
    end

    if nan_flag, break; end
    T_top(:,ti)=Tt; T_bot(:,ti)=Tb;
    T_avg(:,ti)=(Tt+Tb)/2; T_diff(:,ti)=Tt-Tb;
end

if nan_flag
    warning('温度场出现NaN，回退到简化模式 (无面内传导)');
    % 回退: 仅厚度方向热传导
    T_top=ones(nNodes,nSteps)*th.T0; T_bot=ones(nNodes,nSteps)*th.T0;
    T_avg=ones(nNodes,nSteps)*th.T0; T_diff=zeros(nNodes,nSteps);
    for ti=2:nSteps
        Tt=T_top(:,ti-1); Tb=T_bot(:,ti-1); I_cur=I_sun_t(ti);
        Tt_s=max(min(Tt,1000),1); Tb_s=max(min(Tb,1000),1);
        Q_abs=th.a_sr*I_cur;
        if options.enable_radiation
            Q_rt=m.epsilon*sigma_SB*(Tt_s.^4-T_sp^4);
            Q_rb=m.epsilon*sigma_SB*(Tb_s.^4-T_sp^4);
        else, Q_rt=0; Q_rb=0; end
        Q_cd=k_cond*(Tt-Tb);
        Tt=Tt+(Q_abs-Q_rt-Q_cd)*dt_s/C_half;
        Tb=Tb+(-Q_rb+Q_cd)*dt_s/C_half;
        Tt=max(min(Tt,2000),1); Tb=max(min(Tb,2000),1);
        T_top(:,ti)=Tt; T_bot(:,ti)=Tb;
        T_avg(:,ti)=(Tt+Tb)/2; T_diff(:,ti)=Tt-Tb;
    end
end

T_max=max(T_avg(:,end)); T_min=min(T_avg(:,end));
T_diff_max=max(T_diff(:,end)); T_diff_min=min(T_diff(:,end));
if options.verbose
    fprintf('    T_avg: max=%.2fK, min=%.2fK | ΔT: max=%.4fK, min=%.4fK\n',...
        T_max,T_min,T_diff_max,T_diff_min);
end

%% ═══════════════════════════════════════════════════════════
%%  Block 2: 梁网格FEM + Newmark-β 结构动力学
%% ═══════════════════════════════════════════════════════════
if options.verbose, fprintf('  [Block 2] 结构动力学 (梁网格+Newmark)...\n'); end

I_pw=h^3/12; G_mat=m.E/(2*(1+m.nu));

K_global=sparse(nDOF,nDOF); M_global=sparse(nDOF,nDOF);
% x方向梁
for iy=1:(ny+1)
    for ix=1:nx
        n1=(iy-1)*(nx+1)+ix; n2=n1+1;
        I_beam=dy*I_pw; A_beam=dy*h;
        [Ke,Me]=beam_elem(dx,I_beam,A_beam,m.E,G_mat,m.rho,'xz');
        d1=3*(n1-1)+1; d2=3*(n2-1)+1;
        ed=[d1,d1+1,d1+2,d2,d2+1,d2+2];
        K_global(ed,ed)=K_global(ed,ed)+Ke;
        M_global(ed,ed)=M_global(ed,ed)+Me;
    end
end
% y方向梁
for ix=1:(nx+1)
    for iy=1:ny
        n1=(iy-1)*(nx+1)+ix; n2=n1+(nx+1);
        I_beam=dx*I_pw; A_beam=dx*h;
        [Ke,Me]=beam_elem(dy,I_beam,A_beam,m.E,G_mat,m.rho,'yz');
        d1=3*(n1-1)+1; d2=3*(n2-1)+1;
        ed=[d1,d1+1,d1+2,d2,d2+1,d2+2];
        K_global(ed,ed)=K_global(ed,ed)+Ke;
        M_global(ed,ed)=M_global(ed,ed)+Me;
    end
end

% 阻尼
C_global=sparse(nDOF,nDOF);
for i=1:nDOF
    if M_global(i,i)>0 && K_global(i,i)>0
        C_global(i,i)=2*m.zeta*sqrt(K_global(i,i)/M_global(i,i))*M_global(i,i);
    end
end

% Newmark
beta_n=0.25; gamma_n=0.5;
c0=1/(beta_n*dt_s^2); c1=gamma_n/(beta_n*dt_s);
c2=1/(beta_n*dt_s);   c3=1/(2*beta_n)-1;
c4=gamma_n/beta_n-1;  c5=dt_s*(gamma_n/(2*beta_n)-1);
c6=dt_s*(1-gamma_n);  c7=gamma_n*dt_s;

freeDOF=bc.freeDOF;
K_eff=K_global(freeDOF,freeDOF)+c0*M_global(freeDOF,freeDOF)+c1*C_global(freeDOF,freeDOF);

U=zeros(nDOF,nSteps); V=zeros(nDOF,nSteps); A_mat=zeros(nDOF,nSteps);

% 热弯矩系数 [Kirchhoff板: M_th=E*alpha*h^2/(12*(1-nu))*ΔT]
alpha_M=m.alpha*m.E*h^2/(12*(1-m.nu));

for ti=1:nSteps-1
    Td_now=T_diff(:,ti+1);
    F_th=zeros(nDOF,1);
    Td_abs=max(abs(Td_now));
    if Td_abs>1e-10 && ~any(isnan(Td_now))
        for iy=1:(ny+1)
            for ix=1:(nx+1)
                nid=(iy-1)*(nx+1)+ix;
                if nodeCoords(nid,2)<1e-8, continue; end
                M_th_node=alpha_M*Td_now(nid);
                if ix>1,    F_th(3*(nid-1)+1)=F_th(3*(nid-1)+1)+6*M_th_node*dy/dx; end
                if ix<nx+1, F_th(3*(nid-1)+1)=F_th(3*(nid-1)+1)+6*M_th_node*dy/dx; end
                if iy>1,    F_th(3*(nid-1)+1)=F_th(3*(nid-1)+1)+6*M_th_node*dx/dy; end
                if iy<ny+1, F_th(3*(nid-1)+1)=F_th(3*(nid-1)+1)+6*M_th_node*dx/dy; end
            end
        end
    end

    P_eff=F_th(freeDOF)...
        +M_global(freeDOF,freeDOF)*(c0*U(freeDOF,ti)+c2*V(freeDOF,ti)+c3*A_mat(freeDOF,ti))...
        +C_global(freeDOF,freeDOF)*(c1*U(freeDOF,ti)+c4*V(freeDOF,ti)+c5*A_mat(freeDOF,ti));

    U_new=K_eff\P_eff;
    if any(isnan(U_new))||any(isinf(U_new))
        warning('位移NaN, 使用上一步值');
        U(freeDOF,ti+1)=U(freeDOF,ti);
        A_mat(freeDOF,ti+1)=0; V(freeDOF,ti+1)=0;
    else
        U(freeDOF,ti+1)=U_new;
        A_mat(freeDOF,ti+1)=c0*(U(freeDOF,ti+1)-U(freeDOF,ti))-c2*V(freeDOF,ti)-c3*A_mat(freeDOF,ti);
        V(freeDOF,ti+1)=V(freeDOF,ti)+c6*A_mat(freeDOF,ti)+c7*A_mat(freeDOF,ti+1);
    end
end

W_field=U(1:3:end,:);

%% ═══════════════════════════════════════════════════════════
%%  Block 3: FEM特征值 + Boley诊断
%% ═══════════════════════════════════════════════════════════
if options.verbose, fprintf('  [Block 3] 模态分析+Boley诊断...\n'); end
Kff=K_global(freeDOF,freeDOF); Mff=M_global(freeDOF,freeDOF);
try
    [~,D_eig]=eigs(Kff,Mff,4,'smallestabs');
    om2=sort(diag(D_eig)); om2=om2(om2>0);
    if ~isempty(om2), f_modes=sqrt(om2)/(2*pi); f1_FEM=f_modes(1); else f_modes=[]; f1_FEM=NaN; end
catch, f_modes=[]; f1_FEM=NaN;
end

tau_th=m.rho*m.c*(h/2)^2/m.k;
if ~isnan(f1_FEM)
    Boley_B=tau_th*2*pi*f1_FEM; DAF_est=1+1/sqrt(1+Boley_B^2);
    if Boley_B<1, bl='TIV显著 (B<1)';
    elseif Boley_B<10, bl='中等TIV (1≤B<10)';
    else bl='准静态为主 (B≥10)'; end
else
    Boley_B=NaN; DAF_est=NaN; bl='无法判定';
end
if options.verbose
    fprintf('    f1=%.4fHz, τ_th=%.4fs, B=%.2f, DAF_est=%.4f, [%s]\n',f1_FEM,tau_th,Boley_B,DAF_est,bl);
end

%% ═══════════════════════════════════════════════════════════
%%  Block 4: 后处理
%% ═══════════════════════════════════════════════════════════
if options.verbose, fprintf('  [Block 4] 后处理...\n'); end
w_center=W_field(obs.center,:)*1000; w_corner=W_field(obs.corner,:)*1000;
w_mid=W_field(obs.mid_edge,:)*1000; w_root=W_field(obs.root_mid,:)*1000;
w_max=max(abs(W_field),[],1)*1000;

stable_idx=max(1,round(nSteps*0.6)):nSteps;
qs_corner=mean(w_corner(stable_idx));
dyn_amp=(max(w_corner(stable_idx))-min(w_corner(stable_idx)))/2;
max_total=max(w_max(stable_idx));
DAF_actual=max_total/max(abs(qs_corner),1e-9);

% FFT
w_detrend=w_corner(stable_idx)-mean(w_corner(stable_idx));
nFFT=max(4096,2^nextpow2(length(w_detrend)*8));
Y=fft(w_detrend.*hann(length(w_detrend))',nFFT);
P2=abs(Y/length(w_detrend)); P1=P2(1:floor(nFFT/2)+1); P1(2:end-1)=2*P1(2:end-1);
Fs=1/dt_s; f_fft=Fs*(0:floor(nFFT/2))/nFFT;
valid=f_fft>0.1 & f_fft<min(50,Fs/2);
if any(valid)&&any(P1(valid)>1e-12)
    Pv=P1; Pv(~valid)=0; [~,pk]=max(Pv(2:end)); f_main=f_fft(pk+1);
else, f_main=NaN; pk=1;
end

elapsed=toc;
if options.verbose
    fprintf('    qs=%.4fmm | dyn=%.4fmm | max=%.4fmm | DAF=%.4f\n',qs_corner,dyn_amp,max_total,DAF_actual);
    fprintf('    耗时 %.2fs\n',elapsed);
end

%% ── 打包输出 ──────────────────────────────────────────────────
result=struct();
result.t=t_vec; result.W_field=W_field; result.T_field=T_avg;
result.T_top=T_top; result.T_bot=T_bot; result.T_diff=T_diff; result.I_sun=I_sun_t;
result.w_center=w_center; result.w_corner=w_corner; result.w_mid=w_mid;
result.w_root=w_root; result.w_max=w_max;
result.qs_corner=qs_corner; result.dyn_amp=dyn_amp; result.max_total=max_total;
result.DAF_actual=DAF_actual;
result.f_main=f_main; result.f1_FEM=f1_FEM; result.f_modes=f_modes;
result.f_fft=f_fft; result.P1=P1; result.pk_idx=pk;
result.tau_th=tau_th; result.Boley_B=Boley_B; result.DAF_est=DAF_est;
result.boley_level=bl;
result.T_max=T_max; result.T_min=T_min;
result.T_diff_max=T_diff_max; result.T_diff_min=T_diff_min;
result.elapsed=elapsed; result.pp=pp;
result.K=K_global; result.M=M_global; result.C=C_global; result.U=U;
result.X_mat=mesh.X; result.Y_mat=mesh.Y;
result.nan_flag=nan_flag;

fprintf('══════════════════════════════════════════════════\n');
fprintf('  plate_solver_2D_robust 完成!\n');
fprintf('══════════════════════════════════════════════════\n');
end

%% ── 局部函数: 梁单元 ────────────────────────────────────────────
function [Ke,Me]=beam_elem(L,I,A,E,G,rho,plane)
K4=(E*I/L^3)*[12,6*L,-12,6*L;6*L,4*L^2,-6*L,2*L^2;-12,-6*L,12,-6*L;6*L,2*L^2,-6*L,4*L^2];
M4=(rho*A*L/420)*[156,22*L,54,-13*L;22*L,4*L^2,13*L,-3*L^2;54,13*L,156,-22*L;-13*L,-3*L^2,-22*L,4*L^2];
Ke=zeros(6,6); Me=zeros(6,6);
if strcmp(plane,'xz'), idx=[1,3,4,6]; else, idx=[1,2,4,5]; end
for ii=1:4, for jj=1:4, Ke(idx(ii),idx(jj))=K4(ii,jj); Me(idx(ii),idx(jj))=M4(ii,jj); end, end
end
