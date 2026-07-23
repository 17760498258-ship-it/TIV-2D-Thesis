function result=compute_separation_comparison_v25(params)
%COMPUTE_SEPARATION_COMPARISON_V25 Unified quasi-static/dynamic comparison.
% The quasi-static history must be supplied by the thermo-structural solver.
% No moving-average fallback is used, because that would make the result
% filter-dependent and can suppress the first structural mode.
modal=solve_structural_modes_v25(params); f1=modal.frequencies(1); T1=1/f1;
models={'constant','linear','sinusoidal','exponential'}; labels={'Step','Linear','Sine','Exp'};
riseDef={'step (0 s)','linear ramp','quarter-sine transition','normalized exponential transition'};
n=numel(models); cases=cell(1,n);
for i=1:n
    ps=params; ps.heat_flux_mode=models{i};
    if strcmp(models{i},'constant'), rise=0; elseif strcmp(models{i},'exponential'), rise=ps.heat_flux_rise_time; else, rise=ps.heat_flux_rise_time; end
    ps.t_end=max(ps.t_end,ps.heat_flux_start_time+rise+10*T1);
    c=localEmpty(labels{i},models{i},riseDef{i},rise);
    try
        [t,u,~,~,extra]=performThermalAnalysis_Enhanced_v25(ps);
        tip=u(size(u,1)-3,:)';
        if ~isfield(extra,'displacement_info') || ~isfield(extra.displacement_info,'tip_quasi_static')
            error('TIV:Separation:MissingQS','Solver did not return tip_quasi_static. Filter fallback is disabled.');
        end
        qs=extra.displacement_info.tip_quasi_static(:);
        if numel(qs)~=numel(tip), error('TIV:Separation:LengthMismatch','tip_quasi_static length mismatch.'); end
        t=t(:); t0=ps.heat_flux_start_time;
        if nnz(t<t0)>=5, btot=median(tip(t<t0)); bqs=median(qs(t<t0)); else, btot=tip(1); bqs=qs(1); end
        total=tip-btot; qs=qs-bqs; dyn=total-qs;
        opt=struct('f1',f1,'heat_flux_start_time',t0,'heat_flux_rise_time',rise,...
            'transient_cycles',5,'steady_cycles',5,'primary_window','transient','ratio_thresholds',[0.1 0.5]);
        sep=compute_separation_metrics_v25(total,qs,t,NaN,opt);
        c.t=t; c.u_tot_rel=total; c.u_qs_rel=qs; c.u_dyn=dyn;
        c.rec_error=norm(total-qs-dyn)/max(norm(total),eps);
        c.post=localMap(sep.transient); c.late=localMap(sep.steady);
        c.valid=sep.metric_valid && c.rec_error<1e-10;
        c.resp_class=sep.separation_class;
        c.near_boundary=isfinite(c.post.eta) && any(abs(c.post.eta-[0.1 0.5])<0.02);
        if strcmp(models{i},'constant')
            b=evaluate_boley_v25(ps,modal);
            c.DAF_theory=b.DAF_theory_classical;
            c.DAF_ext=sep.transient.DAF_extracted;
            if isfinite(c.DAF_ext), c.DAF_err_pct=100*abs(c.DAF_theory-c.DAF_ext)/max(c.DAF_theory,eps); end
        end
    catch ME
        c.warning=ME.message;
    end
    cases{i}=c;
end
T=cell(n,12);
for i=1:n
    c=cases{i}; w=c.post;
    T{i,1}=c.name;T{i,2}=c.rise_def;T{i,3}=fmtmm(w.RMS_qs);T{i,4}=fmtmm(w.RMS_dyn);
    T{i,5}=fmt(w.eta);T{i,6}=c.resp_class;T{i,7}=fmt(c.DAF_theory);T{i,8}=fmt(c.DAF_ext);
    T{i,9}=fmtpct(w.P_dyn_comp);T{i,10}=fmtpct(100*w.C_dyn);T{i,11}=tf(c.valid,'OK','FAIL');T{i,12}=sprintf('%.2e',c.rec_error);
end
summary={'===== 准静态—动态位移分离 (v25) =====';'';
    sprintf('统一结构频率 f1=%.6f Hz；瞬态窗口为加载开始至上升结束+5T1。',f1);
    '准静态历史直接取自每个时间步的热载荷静力平衡结果。';
    '未提供准静态历史时返回 FAIL，不使用移动平均伪造。';
    'C_qs、C_dyn、C_cross 是位移均方分解项，不是机械能。';
    '严格关系：MS_total=MS_qs+MS_dyn+MS_cross，其中 MS_cross=2<q_s q_d>。';
    'Step 的 Boley DAF 仅作解析参考；非阶跃热流不强行套用该比值。'};
result=struct('version','v25','f1',f1,'T1',T1,'cases',{cases},'models',{models},'labels',{labels},'table',{T},'summary_cn',{summary});
end
function c=localEmpty(n,m,r,rt)
z=struct('RMS_qs',NaN,'RMS_dyn',NaN,'eta',NaN,'peak_dyn',NaN,'peak_resp_ratio',NaN,'C_qs',NaN,'C_dyn',NaN,'C_cross',NaN,'P_qs_comp',NaN,'P_dyn_comp',NaN,'window_start',NaN,'window_end',NaN,'MS_total',NaN,'MS_qs',NaN,'MS_dyn',NaN,'MS_cross',NaN);
c=struct('name',n,'model',m,'rise_def',r,'rise_equivalent',rt,'valid',false,'post',z,'late',z,'t',[],'u_tot_rel',[],'u_qs_rel',[],'u_dyn',[],'rec_error',NaN,'DAF_theory',NaN,'DAF_ext',NaN,'DAF_err_pct',NaN,'resp_class','INVALID','near_boundary',false,'warning','');
end
function w=localMap(m)
w=struct('RMS_qs',m.RMS_static,'RMS_dyn',m.RMS_dynamic,'eta',m.RMS_ratio,'peak_dyn',NaN,'peak_resp_ratio',m.DAF_extracted,'C_qs',m.disp_sq_static_fraction,'C_dyn',m.disp_sq_dynamic_fraction,'C_cross',m.disp_sq_cross_fraction,'P_qs_comp',100*m.disp_sq_static_fraction,'P_dyn_comp',100*m.disp_sq_dynamic_fraction,'window_start',m.window_start,'window_end',m.window_end,'MS_total',m.RMS_total^2,'MS_qs',m.mean_square_static,'MS_dyn',m.mean_square_dynamic,'MS_cross',m.mean_square_cross);
end
function s=fmt(x);if isfinite(x),s=sprintf('%.4f',x);else,s='N/A';end;end
function s=fmtmm(x);if isfinite(x),s=sprintf('%.4f',1000*x);else,s='N/A';end;end
function s=fmtpct(x);if isfinite(x),s=sprintf('%.4f%%',x);else,s='N/A';end;end
function s=tf(c,a,b);if c,s=a;else,s=b;end;end
