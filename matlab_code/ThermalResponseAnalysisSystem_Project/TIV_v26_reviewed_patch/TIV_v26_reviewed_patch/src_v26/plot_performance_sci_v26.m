function files=plot_performance_sci_v26(r,outDir)
fig=figure('Color','w','Units','centimeters','Position',[2 2 18 12]);
tl=tiledlayout(fig,2,2,'TileSpacing','compact','Padding','compact');
ax=nexttile;hold(ax,'on');
for i=1:numel(r.labels)
    if ~isempty(r.time_history{i}),plot(ax,r.time_history{i},r.dt_history{i},'-','LineWidth',1.1,'DisplayName',r.labels{i});end
end
xlabel(ax,'Time (s)');ylabel(ax,'Actual time step (s)');title(ax,'(a) Solver-returned time-step history');legend(ax,'Box','off');tiv_apply_sci_style_v26(ax);
ax=nexttile;hold(ax,'on');
for i=1:numel(r.labels)
    if ~isempty(r.time_history{i})&&any(isfinite(r.temperature_rate_Ks{i})),semilogy(ax,r.time_history{i},max(abs(r.temperature_rate_Ks{i}),realmin),'-','LineWidth',1.1,'DisplayName',r.labels{i});end
end
xlabel(ax,'Time (s)');ylabel(ax,'|dT_{avg}/dt| (K s^{-1})');title(ax,'(b) Temperature-rate histories');legend(ax,'Box','off');tiv_apply_sci_style_v26(ax);
ax=nexttile;hold(ax,'on');x=1:numel(r.labels);plot(ax,x,r.n_steps,'o','LineStyle','none','MarkerFaceColor','w','DisplayName','Steps');set(ax,'XTick',x,'XTickLabel',r.labels);xtickangle(ax,20);ylabel(ax,'Actual integration steps');title(ax,'(c) Actual step count');tiv_apply_sci_style_v26(ax);
ax=nexttile;hold(ax,'on');plot(ax,x,r.wall_time_s,'o','LineStyle','none','MarkerFaceColor','w','DisplayName','Wall time');set(ax,'XTick',x,'XTickLabel',r.labels);xtickangle(ax,20);ylabel(ax,'Measured wall time (s)');title(ax,'(d) Measured runtime');tiv_apply_sci_style_v26(ax);
files=tiv_export_figure_v26(fig,outDir,'Performance_benchmark_v26',r.table);close(fig);
end
