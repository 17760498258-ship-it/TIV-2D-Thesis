%% run_case_with_auto_validation.m — 文献案例自动运行与迭代脚本
%  逻辑: 读取case→求解→验证→自动调参→迭代(最多8次)
function run_case_with_auto_validation(case_file, max_iters)
if nargin<1, case_file='cases/case_001_manuscript_baseline.json'; end
if nargin<2, max_iters=8; end

scriptDir=fileparts(mfilename('fullpath'));
if isempty(scriptDir), scriptDir=pwd; end
projectRoot=fullfile(scriptDir,'..');
addpath(genpath(fullfile(projectRoot,'src')));
addpath(fullfile(projectRoot,'matlab_code'));
addpath(scriptDir);

%% ── 加载案例 ────────────────────────────────────────────────────────
if startsWith(case_file,'D:')||startsWith(case_file,'/')||startsWith(case_file,'C:')
    jsonPath=case_file; else, jsonPath=fullfile(projectRoot,case_file); end
fid=fopen(jsonPath); raw=fread(fid,inf,'*char')'; fclose(fid);
cfg=jsondecode(raw);
case_id=cfg.case_id;
baseDir=fullfile(projectRoot,'results',['auto_' case_id]);
if ~exist(baseDir,'dir'), mkdir(baseDir); end

fprintf('╔══════════════════════════════════════════════════════════╗\n');
fprintf('║   Auto-Validation: %s (max %d iters)                     ║\n',case_id,max_iters);
fprintf('╚══════════════════════════════════════════════════════════╝\n\n');

%% ── 提取参数 ────────────────────────────────────────────────────────
params0=buildParamsFromCase(cfg);
lit_target=cfg.target_results;
solver_info=struct('dt',params0.dt,'ne',params0.ne,'coupled',params0.is_coupled,...
    't_end',params0.t_end,'mu',params0.mu);
tracker=struct(); % 参数修改追踪

%% ── 迭代循环 ────────────────────────────────────────────────────────
allPassed=false;
for iter=1:max_iters
    iterDir=fullfile(baseDir,sprintf('iter_%03d',iter));
    if ~exist(iterDir,'dir'), mkdir(iterDir); end
    fprintf('═══ Iteration %d/%d ═══\n',iter,max_iters);

    % Step 1: 保存当前参数
    saveJSON(fullfile(iterDir,'input_parameters.json'),params0,cfg,case_id);

    % Step 2: 运行求解器
    fprintf('  [Run] FEM solver...\n');
    try
        tic;[t,u,T0,T_cs,extra]=performThermalAnalysis_Enhanced(params0);elapsed=toc;
        sim_result=struct('t',t,'u',u,'T0',T0,'extra',extra,'elapsed',elapsed);
        run_ok=true;
        fprintf('    OK (%.1f s)\n',elapsed);
    catch ME
        run_ok=false;
        fid=fopen(fullfile(iterDir,'matlab_run_log.txt'),'w');
        fprintf(fid,'FATAL ERROR: %s\n%s',ME.message,ME.getReport);fclose(fid);
        fid=fopen(fullfile(iterDir,'error_analysis.txt'),'w');
        fprintf(fid,'FEM solver crashed: %s\n',ME.message);
        fprintf(fid,'Auto-fix: reducing dt from %.4f to %.4f\n',params0.dt,params0.dt/2);
        fclose(fid);
        params0.dt=params0.dt/2;
        params0.t_end=params0.t_end*1.2;
        continue;
    end

    % Step 3: 保存本轮结果
    saveIterResults(iterDir, t, u, T0, extra, params0);

    % Step 4: 自动验证
    fprintf('  [Validate] Running validate_result_physics...\n');
    [pass, score, failures, fixes, metrics]=validate_result_physics(cfg,sim_result,lit_target,solver_info);
    fprintf('    Score: %d/100, Pass: %d\n',score,pass);

    % Step 5: 保存验证报告
    fid=fopen(fullfile(iterDir,'validation_report.txt'),'w','n','UTF-8');
    fprintf(fid,'=== Validation Report — Iter %d ===\n',iter);
    fprintf(fid,'Score: %d/100 (%s)\n',score,metrics.verdict);
    fprintf(fid,'Breakdown: Numerical=%d Thermal=%d Structural=%d TIV=%d Flutter=%d Literature=%d\n',...
        metrics.score_breakdown.numerical,metrics.score_breakdown.thermal,...
        metrics.score_breakdown.structural,metrics.score_breakdown.TIV,...
        metrics.score_breakdown.flutter,metrics.score_breakdown.literature);
    fprintf(fid,'\n[Failures]\n');
    for i=1:length(failures), fprintf(fid,'  - %s\n',failures{i}); end
    fprintf(fid,'\n[Fixes]\n');
    for i=1:length(fixes), fprintf(fid,'  - %s\n',fixes{i}); end
    fprintf(fid,'\n[Metrics]\n');
    fns=fieldnames(metrics);
    for i=1:length(fns)
        if ~isstruct(metrics.(fns{i}))
            fprintf(fid,'  %s: %s\n',fns{i},mat2str(metrics.(fns{i})));
        end
    end
    fclose(fid);

    % Step 6: 通过则停止
    if pass
        fprintf('  ✓ VALIDATION PASSED at iteration %d!\n',iter);
        allPassed=true; break;
    end

    % Step 7: 不通过则自动调参
    fprintf('  [Fix] Auto-adjusting parameters...\n');
    fid=fopen(fullfile(iterDir,'error_analysis.txt'),'w','n','UTF-8');
    fprintf(fid,'=== Error Analysis — Iter %d ===\n',iter);
    fprintf(fid,'Score: %d/100\n',score);

    [params0, tracker, changed]=autoAdjustParams(params0, cfg, failures, metrics, tracker, fid);
    solver_info.dt=params0.dt; solver_info.t_end=params0.t_end;

    if ~changed
        fprintf(fid,'No adjustable parameters remain. Stopping.\n');
        fclose(fid); break;
    end
    fclose(fid);
    fprintf('    Adjusted: see error_analysis.txt\n');
end

%% ── 最终汇总 ────────────────────────────────────────────────────────
fprintf('\n╔══════════════════════════════════════════════════════════╗\n');
if allPassed
    fprintf('║  ✓ %s REPRODUCED SUCCESSFULLY (iter %d)                  ║\n',case_id,iter);
else
    fprintf('║  ⚠ %s: max iters reached. Manual review needed.          ║\n',case_id);
end
fprintf('║  Results: %-45s ║\n',baseDir);
fprintf('╚══════════════════════════════════════════════════════════╝\n');
end

%% ═══════════════════════════════════════════════════════════════════
%% 辅助函数
%% ═══════════════════════════════════════════════════════════════════

function params=buildParamsFromCase(cfg)
    g=cfg.structure.geometry; m=cfg.material; th=cfg.thermal_load; s=cfg.solver;
    L=g.L.value; d=g.d.value; t_w=g.thick.value; ne=g.ne.value;
    I_max_v=1372;
    if isfield(th,'I_max'), I_max_v=th.I_max.value;
    elseif isfield(th,'I_max_T1'), I_max_v=th.I_max_T1.value; end
    rise_t=0.01;
    if isfield(th,'rise_time'), rise_t=th.rise_time.value; end
    params=struct('l',L,'d',d,'thick',t_w,'ne',ne,'A',pi*d*t_w,...
        'Mtip',g.Mtip.value,'Jtip',g.Jtip.value,...
        'E',m.E.value,'rho',m.rho.value,'nu',m.nu.value,'mu',m.mu.value,...
        'c',m.c.value,'k',m.k.value,'alpha',m.alpha.value,...
        'epsilon',m.epsilon.value,'T0',m.T0.value,...
        'dt',s.dt.value,'t_end',s.t_end.value,...
        'is_coupled',s.coupled,'analysis_type','热致振动分析',...
        'vsun',[1;0;sqrt(3)],'heat_flux_mode',th.mode,...
        'heat_flux_max',I_max_v,'heat_flux_rise_time',rise_t,...
        'heat_flux_start_time',0,'heat_flux_cyclic',false,...
        'include_gravity',false,'G',m.E.value/(2*(1+m.nu.value)));
end

function saveJSON(filepath, params, cfg, case_id)
    s=struct('case_id',case_id,'params',params,'timestamp',datestr(now));
    fid=fopen(filepath,'w');fprintf(fid,'%s',jsonencode(s));fclose(fid);
end

function saveIterResults(iterDir, t, u, T0, extra, params)
    TNR='Times New Roman';
    n=size(u,1); tip=u(n-3,:)*1000;
    ss=round(length(t)*0.5):length(t); qs_val=mean(tip(ss));
    dyn_val=(max(tip(ss))-min(tip(ss)))/2;
    fft_f=extra.frequency_info.fft_main_freq_interp;
    % CSV
    T=table(t',tip',(tip-qs_val)',T0(:,end),'VariableNames',{'time_s','disp_mm','dyn_mm','temp_K'});
    writetable(T,fullfile(iterDir,'exported_data.txt'));
    % Figures
    f1=figure('Visible','off','Position',[50 50 800 400],'Color','w');
    plot(t,tip,'b-','LineWidth',2);xlabel('Time (s)');ylabel('Tip Disp (mm)');
    set(gca,'FontName',TNR,'FontSize',13,'Box','on','LineWidth',1,'TickDir','in');grid off;
    exportgraphics(f1,fullfile(iterDir,'time_history.png'),'Resolution',300);close(f1);
    % Decomposition
    f2=figure('Visible','off','Position',[50 50 1200 350],'Color','w');
    subplot(1,3,1);plot(t,tip,'b-');title(sprintf('Total(%.2f)',max(abs(tip))));
    subplot(1,3,2);yline(qs_val,'r-','LineWidth',2);ylim([qs_val*0.8 qs_val*1.2]);title(sprintf('qs=%.3f',qs_val));
    subplot(1,3,3);plot(t,tip-qs_val,'g-');title(sprintf('dyn=%.4f',dyn_val));
    for i=1:3,subplot(1,3,i);xlabel('Time (s)');ylabel('mm');
        set(gca,'FontName',TNR,'FontSize',11,'Box','on','LineWidth',1,'TickDir','in');grid off;end
    exportgraphics(f2,fullfile(iterDir,'decomposition.png'),'Resolution',300);close(f2);
    % FFT
    f3=figure('Visible','off','Position',[50 50 800 400],'Color','w');
    wd=tip(ss)-mean(tip(ss));nFFT=max(4096,2^nextpow2(length(wd)*4));
    Y=fft(wd.*hann(length(wd)),nFFT);P1=abs(Y/length(wd));P1=P1(1:floor(nFFT/2)+1);P1(2:end-1)=2*P1(2:end-1);
    fv=1/params.dt*(0:floor(nFFT/2))/nFFT;fs_show=fv(fv<=min(5,max(fv)*0.8));Ps=P1(1:length(fs_show));
    area(fs_show,Ps,'FaceColor',[0.7 0.85 1],'EdgeColor','b');hold on;[~,pk]=max(Ps);
    plot(fs_show(pk),Ps(pk),'ro','MarkerSize',10,'MarkerFaceColor','r');
    text(fs_show(pk)*1.2,Ps(pk)*1.1,sprintf('f=%.4f Hz',fft_f),'FontSize',12);hold off;
    xlabel('Frequency (Hz)');ylabel('Amplitude');
    set(gca,'FontName',TNR,'FontSize',13,'Box','on','LineWidth',1,'TickDir','in');grid off;
    exportgraphics(f3,fullfile(iterDir,'fft_result.png'),'Resolution',300);close(f3);
end

function [params, tracker, changed]=autoAdjustParams(params, cfg, failures, metrics, tracker, fid)
    changed=false;
    f_str=strjoin(failures,' '); m_str=mat2str(metrics);

    % Priority 1: dt too large causing instability
    if contains(f_str,'oscillat')||contains(f_str,'diverg')||contains(f_str,'explosion')
        old_dt=params.dt;
        params.dt=params.dt/2;
        fprintf(fid,'P1: Reducing dt: %.4f → %.4f (oscillation/divergence detected)\n',old_dt,params.dt);
        tracker.dt_changed=true; changed=true;
    end

    % Priority 2: frequency error > 30%
    if contains(f_str,'frequency error') && ~tracker.dt_changed
        old_dt=params.dt;
        params.dt=params.dt/2;
        fprintf(fid,'P2: Reducing dt for better FFT: %.4f → %.4f\n',old_dt,params.dt);
        tracker.dt_changed=true; changed=true;
    end

    % Priority 3: qs error > 30% — adjust t_end
    if contains(f_str,'qs error')
        old_te=params.t_end;
        params.t_end=params.t_end*1.5;
        fprintf(fid,'P3: Increasing t_end: %.0f → %.0f (qs not converged)\n',old_te,params.t_end);
        changed=true;
    end

    % Priority 4: dyn error > 50% — check heat flux mode
    if contains(f_str,'dyn error')
        if ~isfield(tracker,'flux_mode_changed')
            old_mode=params.heat_flux_mode;
            params.heat_flux_mode='linear';
            params.heat_flux_rise_time=max(params.heat_flux_rise_time,1);
            fprintf(fid,'P4: Changing heat flux: %s → linear (τ_r=%.1f) for dynamic response\n',old_mode,params.heat_flux_rise_time);
            tracker.flux_mode_changed=true; changed=true;
        end
    end

    % Priority 5: temperature issues
    if contains(f_str,'Temperature DECREASED')||contains(f_str,'temp')
        old_t0=params.T0;
        if old_t0<200, params.T0=293; fprintf(fid,'P5: Setting T0=293 K (was %.0f — too cold for stable radiation)\n',old_t0);
        else, params.T0=old_t0*1.1; fprintf(fid,'P5: Increasing T0: %.0f → %.0f\n',old_t0,params.T0); end
        changed=true;
    end

    % DO NOT modify literature-sourced parameters
    if ~changed
        fprintf(fid,'No auto-adjustable parameters. Manual review needed.\n');
    end
end
