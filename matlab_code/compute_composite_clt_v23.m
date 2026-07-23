function result = compute_composite_clt_v23()
% compute_composite_clt_v23 — CLT screening with same total thickness (v23)
% Full ABD thermal solution. No silent fallback. chi_B unified.

same_t = 0.20;  % same total thickness [mm]
ply_t = same_t/4;  % 4 plies x 0.05mm each

% 6 layups — all 0.20mm total
layup_data = {
    {0,ply_t,'CFRP'; 0,ply_t,'CFRP'; 0,ply_t,'CFRP'; 0,ply_t,'CFRP'},            'UD [0]4';
    {90,ply_t,'CFRP'; 90,ply_t,'CFRP'; 90,ply_t,'CFRP'; 90,ply_t,'CFRP'},        'UD [90]4';
    {0,ply_t,'CFRP'; 90,ply_t,'CFRP'; 90,ply_t,'CFRP'; 0,ply_t,'CFRP'},          '[0/90]s';
    {45,ply_t,'CFRP'; -45,ply_t,'CFRP'; -45,ply_t,'CFRP'; 45,ply_t,'CFRP'},      '[+-45]s';
    {0,ply_t/2,'CFRP';45,ply_t/2,'CFRP';-45,ply_t/2,'CFRP';90,ply_t/2,'CFRP';...
     90,ply_t/2,'CFRP';-45,ply_t/2,'CFRP';45,ply_t/2,'CFRP';0,ply_t/2,'CFRP'},   '[0/+-45/90]s';
    {0,ply_t,'CFRP'; 90,ply_t,'CFRP'; 0,ply_t,'CFRP'; 90,ply_t,'CFRP'},          '[0/90/0/90]';
};

nL = size(layup_data,1); L_names = layup_data(:,2);

Ex=nan(1,nL);Ey=nan(1,nL);Gxy=nan(1,nL);
ax=nan(1,nL);ay=nan(1,nL);axy=nan(1,nL);
kx_th=nan(1,nL);ky_th=nan(1,nL);kxy_th=nan(1,nL);
chi_B=nan(1,nL);D11=nan(1,nL);
is_sym=false(1,nL);is_bal=false(1,nL);
t_mm=nan(1,nL);n_ply=zeros(1,nL);
valid=true(1,nL);warns=cell(1,nL);

for i = 1:nL
    try
        lam = laminate_CLT_v22(layup_data{i,1});
        Ex(i)=lam.E_eff_x/1e9;Ey(i)=lam.E_eff_y/1e9;Gxy(i)=lam.G_eff_xy/1e9;
        ax(i)=lam.alpha_eff_vec(1)*1e6;ay(i)=lam.alpha_eff_vec(2)*1e6;axy(i)=lam.alpha_eff_vec(3)*1e6;
        is_sym(i)=lam.is_symmetric;is_bal(i)=lam.is_balanced;
        D11(i)=lam.D(1,1);t_mm(i)=lam.total_thickness*1000;n_ply(i)=lam.n_plies;
        chi_B(i)=norm(lam.B,'fro')/max(sqrt(norm(lam.A,'fro')*norm(lam.D,'fro')),1e-20);
        % Full ABD thermal
        ABD=[lam.A lam.B; lam.B lam.D]; rhs=[lam.NT; lam.MT];
        if rcond(ABD)>1e-12
            fs=ABD\rhs; kx_th(i)=fs(4);ky_th(i)=fs(5);kxy_th(i)=fs(6);
        end
    catch ME
        valid(i)=false; warns{i}=ME.message;
    end
end

% Table (correctly mapped)
tbl=cell(nL,12);
for i=1:nL
    tbl{i,1}=L_names{i};tbl{i,2}=sprintf('%d',n_ply(i));tbl{i,3}=sprintf('%.2f',t_mm(i));
    tbl{i,4}=sprintf('%.1f',Ex(i));tbl{i,5}=sprintf('%.1f',Ey(i));tbl{i,6}=sprintf('%.1f',Gxy(i));
    tbl{i,7}=sprintf('%.1f',ax(i));tbl{i,8}=sprintf('%.1f',ay(i));
    tbl{i,9}=iif_c3(is_sym(i),'YES','NO');tbl{i,10}=iif_c3(is_bal(i),'YES','NO');
    tbl{i,11}=sprintf('%.1e',chi_B(i));tbl{i,12}=iif_c3(valid(i),'OK','FAIL');
end

% Summary
summary_cn={
    '===== 复合材料层合板CLT筛查 (v23) =====';'';
    sprintf('比较基准：相同总厚度 %.2f mm',same_t);'';
    '--- 关键说明 ---';
    '1. CTE剪切分量包含工程应变系数2。';
    '2. 非对称铺层使用完整ABD求解热曲率。';
    '3. chi_B = ||B||/sqrt(||A||·||D||) 为统一耦合指标。';
    '4. 对称铺层均匀温升kappa≈0。';
    '5. B≈0不等于无所有耦合（A16/D16可能非零）。';'';
    '--- 数据质量 ---';
    'CFRP E2,G12,alpha2为ESTIMATES。';
    '当前结果仅为CLT属性筛查，最终TIV需完整热-结构响应。';
};

result.L_names=L_names;result.Ex=Ex;result.Ey=Ey;result.Gxy=Gxy;
result.ax=ax;result.ay=ay;result.axy=axy;
result.kx_th=kx_th;result.ky_th=ky_th;result.kxy_th=kxy_th;
result.chi_B=chi_B;result.D11=D11;
result.is_sym=is_sym;result.is_bal=is_bal;
result.t_mm=t_mm;result.n_ply=n_ply;
result.valid=valid;result.warns=warns;
result.table=tbl;result.summary_cn=summary_cn;
result.same_t=same_t;
end

function s=iif_c3(cond,t,f)
if cond;s=t;else;s=f;end
end
