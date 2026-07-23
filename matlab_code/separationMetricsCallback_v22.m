%% ===== 分离度量对比分析回调 (v22 修正版) =====
function separationMetricsCallback(~, ~)
% 四类热流模式下的动静态分离度量。
% 修复内容：
% 1) 失败工况不再默认为0%动态/100%静态；
% 2) 直接用求解器返回的总位移和准静态位移重新计算指标；
% 3) 图(c)改为“位移均方贡献”，不再误称机械能；
% 4) 同时报告瞬态和稳态动态占比；
% 5) 所有异常均保留完整错误信息。

    params = getAnalysisParamsSafe();
    f1 = compute_theoretical_f1(params);

    models = {'constant','linear','sinusoidal','exponential'};
    model_labels = {'阶跃 Step','线性 Linear','正弦 Sine','指数 Exp'};
    nM = numel(models);

    eta_arr = nan(1,nM);
    DAF_ext = nan(1,nM);
    DAF_theory = nan(1,nM);
    RMS_st_arr = nan(1,nM);
    RMS_dyn_arr = nan(1,nM);
    dyn_trans_pct = nan(1,nM);
    dyn_steady_pct = nan(1,nM);
    class_arr = repmat({'计算失败'},1,nM);
    valid_arr = false(1,nM);
    alert_arr = false(1,nM);
    error_msg = strings(1,nM);
    window_text = strings(1,nM);

    T1 = 1 / max(f1, eps);
    required_end = params.heat_flux_start_time + ...
        params.heat_flux_rise_time + 8*T1;

    for i = 1:nM
        ps = params;
        ps.heat_flux_mode = models{i};
        ps.t_end = max([200, params.t_end, required_end]);
        ps.analysis_type = '热致振动分析';

        try
            [t_i, u_i, ~, ~, extra] = performThermalAnalysis_Enhanced(ps);

            if ~isfield(extra,'displacement_info') || isempty(extra.displacement_info)
                error('TIV:SeparationGUI:MissingDisplacementInfo', ...
                    '求解器未返回 displacement_info。');
            end
            di = extra.displacement_info;
            if ~isfield(di,'tip_quasi_static') || isempty(di.tip_quasi_static)
                error('TIV:SeparationGUI:MissingQuasiStatic', ...
                    'displacement_info 中缺少 tip_quasi_static。');
            end

            nDof = size(u_i,1);
            tipDof = nDof - 3;
            if tipDof < 1
                error('TIV:SeparationGUI:BadTipDof', ...
                    '无法根据位移矩阵确定末端自由度。');
            end

            tip_total = u_i(tipDof,:);
            qs = di.tip_quasi_static;

            opts = struct();
            opts.f1 = f1;
            opts.heat_flux_start_time = ps.heat_flux_start_time;
            opts.heat_flux_rise_time = ps.heat_flux_rise_time;
            opts.transient_cycles = 5;
            opts.steady_cycles = 5;
            opts.primary_window = 'transient';
            opts.ratio_thresholds = [0.1,0.5];

            sm = compute_separation_metrics( ...
                tip_total, qs, t_i, ...
                extra.frequency_info.boley_number, opts);

            eta_arr(i) = sm.transient.RMS_ratio;
            DAF_ext(i) = sm.transient.DAF_extracted;
            DAF_theory(i) = sm.DAF_theory;
            RMS_st_arr(i) = 1000*sm.transient.RMS_static;
            RMS_dyn_arr(i) = 1000*sm.transient.RMS_dynamic;
            dyn_trans_pct(i) = 100*sm.transient.disp_sq_dynamic_fraction;
            dyn_steady_pct(i) = 100*sm.steady.disp_sq_dynamic_fraction;
            class_arr{i} = sm.separation_class;
            alert_arr(i) = sm.TIV_alert;
            valid_arr(i) = sm.transient.share_valid;
            window_text(i) = sprintf('Transient %.2f--%.2f s | Steady %.2f--%.2f s', ...
                sm.transient.window_start, sm.transient.window_end, ...
                sm.steady.window_start, sm.steady.window_end);

            if ~valid_arr(i)
                error_msg(i) = string(sm.transient.warning);
            end
        catch ME
            valid_arr(i) = false;
            class_arr{i} = '计算失败';
            error_msg(i) = string(getReport(ME,'extended','hyperlinks','off'));
            warning('TIV:SeparationGUI:CaseFailed', ...
                '%s 分离度量失败：%s', model_labels{i}, ME.message);
        end
    end

    % ==== (a) 瞬态 RMS 分离比 ====
    cla(ax_sep_eta);
    cols_s = [0.2,0.3,0.8; 0.2,0.6,0.4; 0.9,0.5,0.1; 0.6,0.2,0.6];
    b = bar(ax_sep_eta,1:nM,eta_arr,'FaceColor','flat');
    for i = 1:nM
        b.CData(i,:) = cols_s(i,:);
    end
    hold(ax_sep_eta,'on');
    yline(ax_sep_eta,0.1,'g--','工程分区 0.1','LineWidth',1);
    yline(ax_sep_eta,0.5,'r--','工程分区 0.5','LineWidth',1.2);
    set(ax_sep_eta,'XTick',1:nM,'XTickLabel',model_labels);
    ylabel(ax_sep_eta,'\eta_{trans}=RMS_{dyn}/RMS_{qs}');
    title(ax_sep_eta,'(a) Transient RMS Separation Ratio');
    grid(ax_sep_eta,'on');
    hold(ax_sep_eta,'off');

    % ==== (b) DAF ====
    cla(ax_sep_daf);
    Ydaf = [DAF_ext(:),DAF_theory(:)];
    b2 = bar(ax_sep_daf,1:nM,Ydaf,'grouped');
    b2(1).FaceColor = [0.3,0.5,0.8];
    b2(2).FaceColor = [0.9,0.6,0.2];
    set(ax_sep_daf,'XTick',1:nM,'XTickLabel',model_labels);
    legend(ax_sep_daf,{'DAF FEM提取','DAF解析参考'}, ...
        'Location','northwest','Box','off');
    title(ax_sep_daf,'(b) DAF: Transient FEM vs Analytical Reference');
    grid(ax_sep_daf,'on');

    % ==== (c) 瞬态位移均方贡献 ====
    cla(ax_sep_energy);
    static_trans_pct = 100 - dyn_trans_pct;
    Yms = [static_trans_pct(:),dyn_trans_pct(:)];
    b3 = bar(ax_sep_energy,1:nM,Yms,'stacked');
    b3(1).FaceColor = [0.5,0.7,0.5];
    b3(2).FaceColor = [0.9,0.4,0.3];
    set(ax_sep_energy,'XTick',1:nM,'XTickLabel',model_labels);
    legend(ax_sep_energy,{'准静态位移均方占比','动态位移均方占比'}, ...
        'Location','northeast','Box','off');
    ylim(ax_sep_energy,[0,105]);
    ylabel(ax_sep_energy,'Component mean-square share (%)');
    title(ax_sep_energy,'(c) Transient Displacement Mean-Square Partition');
    grid(ax_sep_energy,'on');
    hold(ax_sep_energy,'on');
    for i = 1:nM
        if valid_arr(i) && isfinite(dyn_trans_pct(i))
            text(ax_sep_energy,i,101,sprintf('Dyn %.4f%%',dyn_trans_pct(i)), ...
                'HorizontalAlignment','center','FontSize',8,'FontWeight','bold');
        else
            text(ax_sep_energy,i,50,'计算失败/无效', ...
                'Rotation',90,'HorizontalAlignment','center', ...
                'Color',[0.8,0,0],'FontWeight','bold');
        end
    end
    hold(ax_sep_energy,'off');

    % ==== (d) 汇总表 ====
    Tbl = cell(nM,9);
    for i = 1:nM
        Tbl{i,1} = model_labels{i};
        if valid_arr(i)
            Tbl{i,2} = sprintf('%.6f',RMS_st_arr(i));
            Tbl{i,3} = sprintf('%.6f',RMS_dyn_arr(i));
            Tbl{i,4} = sprintf('%.6f',eta_arr(i));
            Tbl{i,5} = sprintf('%.6f',DAF_ext(i));
            Tbl{i,6} = sprintf('%.6f',DAF_theory(i));
            Tbl{i,7} = sprintf('%.6f%%',dyn_trans_pct(i));
            Tbl{i,8} = sprintf('%.6f%%',dyn_steady_pct(i));
            Tbl{i,9} = class_arr{i};
        else
            Tbl(i,2:8) = {'--','--','--','--','--','--','--'};
            Tbl{i,9} = '计算失败/指标无效';
        end
    end
    sepResultTable.Data = Tbl;

    % ==== (e) 说明文本 ====
    lines = {
        '===== 动静态分离度量对比 v22 =====';
        '';
        sprintf('结构基频 f1 = %.6f Hz, T1 = %.3f s',f1,T1);
        '图(c)为位移分量均方贡献，不是结构机械能。';
        '主评价窗口：热流开始至上升结束后5个结构周期。';
        '稳态窗口：记录末端最后5个结构周期（最多占总时长50%）。';
        'η=0.1和0.5仅作为程序工程分区，不是热颤振阈值。';
        '';
        '--- 各模型结果 ---'};

    for i = 1:nM
        if valid_arr(i)
            lines{end+1,1} = sprintf( ...
                '%s: η_trans=%.6f, Dyn_trans=%.6f%%, Dyn_steady=%.6f%%, %s', ...
                model_labels{i},eta_arr(i),dyn_trans_pct(i),dyn_steady_pct(i),class_arr{i});
            lines{end+1,1} = char(window_text(i));
        else
            lines{end+1,1} = sprintf('%s: 计算失败或指标无效',model_labels{i});
            msg = char(error_msg(i));
            if numel(msg) > 450
                msg = [msg(1:450),' ...'];
            end
            lines{end+1,1} = msg;
        end
    end
    sepDetailText.Value = lines;

    tabGroup.SelectedTab = sepMetricsTab;

    valid_eta = eta_arr(isfinite(eta_arr));
    if isempty(valid_eta)
        statusText.Value = {'[分离度量] 全部工况失败。请查看详细错误信息。'};
        uialert(fig,'四类热流的分离度量均未成功，请查看详细错误信息。', ...
            '分离度量失败','Icon','error');
    else
        statusText.Value = {sprintf( ...
            '[分离度量] 成功 %d/%d | η_trans范围 %.6g--%.6g', ...
            nnz(valid_arr),nM,min(valid_eta),max(valid_eta))};
    end
end
