function files = plot_material_sci_v25(result, out_dir)
%PLOT_MATERIAL_SCI_V25 Export traceable material-property screening figures.
% Discrete material categories are shown with point-line markers rather than
% area-dominant columns. Grey markers identify non-publication datasets.
if nargin < 2 || isempty(out_dir)
    out_dir = fullfile(pwd,'results_v25','material');
end
if ~exist(out_dir,'dir'), mkdir(out_dir); end

names = string(result.mat_defs(:,2));
x = 1:numel(names);
valid = isfinite(result.rho);
pub = logical(result.mat_pub);

fig = figure('Visible','off','Color','w','Units','centimeters', ...
    'Position',[2 2 18 13],'Renderer','painters');
t = tiledlayout(fig,2,2,'TileSpacing','compact','Padding','compact');

ax1 = nexttile(t,1); hold(ax1,'on');
plot_group(ax1,x,result.a_ref,valid,pub);
set(ax1,'YScale','log');
ylabel(ax1,'Thermal diffusivity, a (m^2 s^{-1})');
title(ax1,'(a) Thermal diffusivity');

ax2 = nexttile(t,2); hold(ax2,'on');
plot_group(ax2,x,result.alpha_ref*1e6,valid,pub);
yline(ax2,0,'k:','HandleVisibility','off');
ylabel(ax2,'CTE, \alpha (10^{-6} K^{-1})');
title(ax2,'(b) Coefficient of thermal expansion');

ax3 = nexttile(t,3); hold(ax3,'on');
plot_group(ax3,x,result.sm_ref/1e6,valid,pub);
ylabel(ax3,'Specific modulus, E/\rho (10^6 m^2 s^{-2})');
title(ax3,'(c) Specific modulus');

ax4 = nexttile(t,4); hold(ax4,'on');
plot_group(ax4,x,result.B_RSS(:),isfinite(result.B_RSS(:)),pub);
yline(ax4,1,'k:','B=1','HandleVisibility','off');
yline(ax4,10,'k--','B=10','HandleVisibility','off');
set(ax4,'YScale','log');
ylabel(ax4,'B_{RSS} (screening only)');
title(ax4,'(d) Time-scale screening');

axs=[ax1 ax2 ax3 ax4];
for ax=axs
    set(ax,'Box','on','LineWidth',0.8,'FontName','Times New Roman', ...
        'FontSize',9,'TickDir','in','XTick',x,'XTickLabel',names, ...
        'XLim',[0.5 numel(x)+0.5],'Color','w');
    xtickangle(ax,25); grid(ax,'on'); ax.GridAlpha=0.12;
end
legend(ax1,{'Traceable / publication-use','Estimated / incomplete'}, ...
    'Location','best','Box','off','FontName','Times New Roman','FontSize',8);
sgtitle(t,sprintf('Material-property audit at T = %.0f K',result.T_ref), ...
    'FontName','Times New Roman','FontSize',11,'FontWeight','bold');

base = fullfile(out_dir,'material_property_audit_v25');
files.pdf=[base '.pdf']; files.tiff=[base '.tif']; files.png=[base '.png'];
try
    exportgraphics(fig,files.pdf,'ContentType','vector');
    exportgraphics(fig,files.tiff,'Resolution',600);
    exportgraphics(fig,files.png,'Resolution',600);
catch
    print(fig,files.pdf,'-dpdf','-painters');
    print(fig,files.tiff,'-dtiff','-r600');
    print(fig,files.png,'-dpng','-r600');
end

% Raw-data export with provenance flags.
T = table(names(:),result.rho(:),result.a_ref(:),result.alpha_ref(:), ...
    result.sm_ref(:),result.f1(:),result.tau_th(:),result.B_RSS(:), ...
    pub(:),string(result.mat_status(:)),string(result.mat_sources(:)), ...
    'VariableNames',{'Material','rho_kg_m3','diffusivity_m2_s','CTE_1_K', ...
    'specific_modulus_m2_s2','f1_Hz','tau_T_s','B_RSS','PublicationDataset', ...
    'ValidationStatus','Source'});
files.csv=[base '.csv']; writetable(T,files.csv);
close(fig);
end

function plot_group(ax,x,y,valid,pub)
y = y(:).'; valid=valid(:).'; pub=pub(:).';
ip=find(valid & pub); in=find(valid & ~pub);
if ~isempty(ip)
    plot(ax,x(ip),y(ip),'o-','LineWidth',1.2,'MarkerSize',6, ...
        'MarkerFaceColor','w','DisplayName','Traceable / publication-use');
end
if ~isempty(in)
    plot(ax,x(in),y(in),'s--','LineWidth',1.0,'MarkerSize',6, ...
        'MarkerFaceColor',[0.75 0.75 0.75],'DisplayName','Estimated / incomplete');
end
end
