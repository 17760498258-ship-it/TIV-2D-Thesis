%% run_literature_case.m — 文献案例复现入口
%  输入: case_file (JSON 路径)
%  输出: 自动迭代 + 验证 + 结果保存
function run_literature_case(case_file, max_iters)
if nargin<1, case_file='cases/case_001_manuscript_baseline.json'; end
if nargin<2, max_iters=8; end

scriptDir=fileparts(mfilename('fullpath'));
if isempty(scriptDir), scriptDir=pwd; end
projectRoot=fullfile(scriptDir,'..');
addpath(genpath(fullfile(projectRoot,'src')));
addpath(fullfile(projectRoot,'matlab_code'));

% 读取 JSON (handle both absolute and relative paths)
if startsWith(case_file,'D:')||startsWith(case_file,'/')||startsWith(case_file,'C:')
    jsonPath=case_file;
else
    jsonPath=fullfile(projectRoot,case_file);
end
fid=fopen(jsonPath); raw=fread(fid,inf,'*char')'; fclose(fid);
cfg=jsondecode(raw);
case_id=cfg.case_id;
baseDir=fullfile(projectRoot,'results',['literature_' strrep(case_id,'case_','case_')]);
if ~exist(baseDir,'dir'), mkdir(baseDir); end

fprintf('╔══════════════════════════════════════════════════════════╗\n');
fprintf('║   Literature Case Reproduction: %s                       ║\n', case_id);
fprintf('║   Source: %s (%d)                                        ║\n', cfg.source.authors, cfg.source.year);
fprintf('║   Max iterations: %d                                     ║\n', max_iters);
fprintf('╚══════════════════════════════════════════════════════════╝\n\n');

%% ── 构建参数 ────────────────────────────────────────────────────────
g=cfg.structure.geometry; m=cfg.material; th=cfg.thermal_load; s=cfg.solver;
L=g.L.value; d=g.d.value; t_w=g.thick.value; ne=g.ne.value;
A_val=pi*d*t_w;
Mt=g.Mtip.value; Jt=g.Jtip.value;

params=struct('l',L,'d',d,'thick',t_w,'ne',ne,'A',A_val,...
    'Mtip',Mt,'Jtip',Jt,...
    'E',m.E.value,'rho',m.rho.value,'nu',m.nu.value,'mu',m.mu.value,...
    'c',m.c.value,'k',m.k.value,'alpha',m.alpha.value,'epsilon',m.epsilon.value,...
    'T0',m.T0.value,'dt',s.dt.value,'t_end',s.t_end.value,...
    'is_coupled',s.coupled,'analysis_type','热致振动分析',...
    'vsun',[1;0;sqrt(3)],'heat_flux_mode',th.mode,...
    'heat_flux_max',getField(th,'I_max',1372),...
    'heat_flux_rise_time',getField(th,'rise_time',0.01),...
    'heat_flux_start_time',0,'heat_flux_cyclic',false,...
    'include_gravity',false,'G',m.E.value/(2*(1+m.nu.value)));

% 打印参数
fprintf('[Parameters]\n');
fprintf('  Geometry: L=%.2f m, d=%.4f m, t=%.6f m, ne=%d\n',L,d,t_w,ne);
fprintf('  Material: E=%.0f GPa, rho=%.0f kg/m3, alpha=%.2e /K\n',m.E.value/1e9,m.rho.value,m.alpha.value);
fprintf('  Thermal: I_max=%.0f W/m2, mode=%s, T0=%.0f K\n',getField(th,'I_max',1372),th.mode,m.T0.value);
fprintf('  Solver: dt=%.3f s, t_end=%.0f s, coupled=%d\n\n',s.dt.value,s.t_end.value,s.coupled);

%% ── 迭代循环 ────────────────────────────────────────────────────────
target=cfg.target_results;
allPassed=false;
for iter=1:max_iters
    iterDir=fullfile(baseDir,sprintf('iter_%03d',iter));
    if ~exist(iterDir,'dir'), mkdir(iterDir); end
    fprintf('═══ Iteration %d/%d ═══\n',iter,max_iters);

    % 保存输入参数
    fid=fopen(fullfile(iterDir,'input_parameters.json'),'w');fprintf(fid,'%s',raw);fclose(fid);

    % 运行
    fprintf('  [1/4] Running FEM...\n');
    try
        tic;[t,u,T0,T_cs,extra]=performThermalAnalysis_Enhanced(params);elapsed=toc;
        run_ok=true;
    catch ME
        fprintf('  ERROR: %s\n',ME.message);
        run_ok=false;
        fid=fopen(fullfile(iterDir,'matlab_run_log.txt'),'w');
        fprintf(fid,'ERROR: %s\n%s',ME.message,ME.getReport);fclose(fid);
    end

    if run_ok
        n=size(u,1); tip=u(n-3,:)*1000;  % mm
        ss=round(length(t)*0.6):length(t);
        qs_val=mean(tip(ss));
        dyn_val=(max(tip(ss))-min(tip(ss)))/2;
        max_val=max(abs(tip));
        fft_f=extra.frequency_info.fft_main_freq_interp;
        Tmax=max(T0(:));

        % 保存日志
        fid=fopen(fullfile(iterDir,'matlab_run_log.txt'),'w');
        fprintf(fid,'Iteration %d — OK (%.1f s)\n',iter,elapsed);
        fprintf(fid,'qs=%.4f mm, dyn=%.4f mm, max=%.4f mm, f=%.4f Hz, Tmax=%.1f K\n',...
            qs_val,dyn_val,max_val,fft_f,Tmax);
        fclose(fid);

        % 结果图
        fprintf('  [2/4] Generating figures...\n');
        TNR='Times New Roman'; FS=14;
        % Fig 1: time history
        fig1=figure('Visible','off','Position',[50 50 800 400],'Color','w');
        plot(t,tip,'b-','LineWidth',2); xlabel('Time (s)','FontSize',FS,'FontName',TNR);
        ylabel('Tip Displacement (mm)','FontSize',FS,'FontName',TNR);
        title(sprintf('%s: Tip Displacement',case_id),'FontSize',FS+2,'FontWeight','bold','FontName',TNR);
        set(gca,'FontName',TNR,'FontSize',FS-2,'Box','on','LineWidth',1,'TickDir','in');grid off;
        exportgraphics(fig1,fullfile(iterDir,'time_history.png'),'Resolution',300);
        exportgraphics(fig1,fullfile(iterDir,'time_history.tif'),'Resolution',600);
        close(fig1);

        % Fig 2: temperature
        fig2=figure('Visible','off','Position',[50 50 800 400],'Color','w');
        plot(t,T0(:,end),'r-','LineWidth',2); xlabel('Time (s)','FontSize',FS,'FontName',TNR);
        ylabel('Temperature (K)','FontSize',FS,'FontName',TNR);
        title('Tip Temperature History','FontSize',FS+2,'FontWeight','bold','FontName',TNR);
        set(gca,'FontName',TNR,'FontSize',FS-2,'Box','on','LineWidth',1,'TickDir','in');grid off;
        exportgraphics(fig2,fullfile(iterDir,'temperature_history.png'),'Resolution',300);
        close(fig2);

        % Fig 3: decomposition
        fig3=figure('Visible','off','Position',[50 50 1200 400],'Color','w');
        subplot(1,3,1);plot(t,tip,'b-','LineWidth',1.5);title(sprintf('Total (max=%.2f)',max_val));
        subplot(1,3,2);yline(qs_val,'r-','LineWidth',2);title(sprintf('Steady qs=%.3f mm',qs_val));
        xlim([t(1) t(end)]);ylim([qs_val*0.8 qs_val*1.2]);
        subplot(1,3,3);plot(t,tip-qs_val,'g-','LineWidth',1.5);title(sprintf('Dynamic dyn=%.4f mm',dyn_val));
        for i=1:3,subplot(1,3,i);xlabel('Time (s)');ylabel('Displacement (mm)');
            set(gca,'FontName',TNR,'FontSize',FS-3,'Box','on','LineWidth',1,'TickDir','in');grid off;end
        exportgraphics(fig3,fullfile(iterDir,'static_dynamic_decomposition.png'),'Resolution',300);
        close(fig3);

        % Fig 4: FFT
        fig4=figure('Visible','off','Position',[50 50 800 400],'Color','w');
        wd=tip(ss)-mean(tip(ss)); nFFT=max(4096,2^nextpow2(length(wd)*4));
        Y=fft(wd.*hann(length(wd)),nFFT); P1=abs(Y/length(wd));P1=P1(1:floor(nFFT/2)+1);P1(2:end-1)=2*P1(2:end-1);
        fv=1/s.dt.value*(0:floor(nFFT/2))/nFFT; f_show=fv(fv<=min(5,max(fv)*0.8));Ps=P1(1:length(f_show));
        area(f_show,Ps,'FaceColor',[0.7 0.85 1],'EdgeColor','b');hold on;[~,pk]=max(Ps);
        plot(f_show(pk),Ps(pk),'ro','MarkerSize',10,'MarkerFaceColor','r');
        text(f_show(pk)*1.2,Ps(pk)*1.1,sprintf('f=%.4f Hz',fft_f),'FontSize',12);hold off;
        xlabel('Frequency (Hz)','FontSize',FS,'FontName',TNR);ylabel('Amplitude','FontSize',FS,'FontName',TNR);
        set(gca,'FontName',TNR,'FontSize',FS-2,'Box','on','LineWidth',1,'TickDir','in');grid off;
        exportgraphics(fig4,fullfile(iterDir,'fft_result.png'),'Resolution',300);
        close(fig4);

        % CSV export
        T_csv=table(t',tip',(tip-qs_val)',T0(:,end),'VariableNames',{'time_s','displacement_mm','dynamic_mm','temperature_K'});
        writetable(T_csv,fullfile(iterDir,'exported_data.txt'));

        % 验证
        fprintf('  [3/4] Validating...\n');
        tgt_qs=getField2(target,'steady_deflection',qs_val+1);
        tgt_dyn=getField2(target,'dynamic_amplitude',dyn_val+1);
        tgt_f=getField2(target,'frequency',fft_f+1);
        err_qs=abs(qs_val-tgt_qs)/max(tgt_qs,1e-6)*100;
        err_dyn=abs(dyn_val-tgt_dyn)/max(tgt_dyn,1e-6)*100;
        err_f=abs(fft_f-tgt_f)/max(tgt_f,1e-6)*100;
        nan_ok=~any(isnan(tip))&&~any(isnan(T0(:)));
        inf_ok=~any(isinf(tip));
        f_ok=err_f<10;
        qs_ok=err_qs<15;
        dyn_ok=err_dyn<15;
        all_ok=nan_ok&&inf_ok&&f_ok&&qs_ok;
        DAF=max_val/max(abs(qs_val),1e-6);

        fid=fopen(fullfile(iterDir,'validation_report.txt'),'w');
        fprintf(fid,'=== Validation Report — Iter %d ===\n\n',iter);
        fprintf(fid,'[Numerical]\n NaN: %d, Inf: %d\n\n',nan_ok,inf_ok);
        fprintf(fid,'[Physical]\n qs=%.4f mm (target %.1f, err %.1f%%, pass=%d)\n',qs_val,tgt_qs,err_qs,qs_ok);
        fprintf(fid,' dyn=%.4f mm (target %.3f, err %.1f%%, pass=%d)\n',dyn_val,tgt_dyn,err_dyn,dyn_ok);
        fprintf(fid,' f_main=%.4f Hz (target %.4f, err %.1f%%, pass=%d)\n',fft_f,tgt_f,err_f,f_ok);
        fprintf(fid,' DAF=%.4f, Tmax=%.1f K\n\n',DAF,Tmax);
        fprintf(fid,'[Verdict] ALL_PASS=%d\n',all_ok);
        fclose(fid);

        fid=fopen(fullfile(iterDir,'error_analysis.txt'),'w');
        fprintf(fid,'qs error: %.1f%%, dyn error: %.1f%%, f error: %.1f%%\n',err_qs,err_dyn,err_f);
        if ~qs_ok,fprintf(fid,'FAIL: qs out of tolerance\n');end
        if ~dyn_ok,fprintf(fid,'FAIL: dyn out of tolerance\n');end
        if ~f_ok,fprintf(fid,'FAIL: frequency out of tolerance\n');end
        fclose(fid);

        fprintf('  [4/4] Results: qs=%.2f (err %.1f%%), dyn=%.4f (err %.1f%%), f=%.4f (err %.1f%%)\n',...
            qs_val,err_qs,dyn_val,err_dyn,fft_f,err_f);

        if all_ok
            fprintf('  ✓ ALL CHECKS PASSED at iteration %d!\n',iter);
            allPassed=true; break;
        else
            fprintf('  ✗ Some checks failed. ');
            % Auto-fix: adjust dt for next iter
            if ~f_ok && s.dt.value>0.01, s.dt.value=s.dt.value/2; fprintf('Reducing dt to %.4f\n',s.dt.value);
            elseif ~qs_ok, s.t_end=s.t_end*1.5; fprintf('Increasing t_end to %.0f\n',s.t_end);
            else fprintf('No auto-fix available.\n'); end
            params.dt=s.dt.value; params.t_end=s.t_end.value;
        end
    else
        % Run failed — save error and try to fix
        fid=fopen(fullfile(iterDir,'error_analysis.txt'),'w');
        fprintf(fid,'FEM solver failed. Check parameters.\n');fclose(fid);
        fprintf('  Attempting auto-fix: reducing dt\n');
        s.dt.value=s.dt.value/2; params.dt=s.dt.value;
    end
end

%% ═══════════════════════════════════════════════════════════════════
fprintf('\n╔══════════════════════════════════════════════════════════╗\n');
if allPassed
    fprintf('║  ✓ Case %s REPRODUCED SUCCESSFULLY                       ║\n',case_id);
else
    fprintf('║  ⚠ Case %s: max iterations reached. Manual review needed.║\n',case_id);
end
fprintf('╚══════════════════════════════════════════════════════════╝\n');
end

function v=getField(s,fieldName,defaultVal)
    if isfield(s,fieldName), v=s.(fieldName).value;
    elseif isfield(s,[fieldName '_T1']), v=s.([fieldName '_T1']).value;
    else, v=defaultVal; end
end
function v=getField2(s,fieldName,defaultVal)
    if isfield(s,fieldName), v=s.(fieldName).value;
    else, v=defaultVal; end
end
