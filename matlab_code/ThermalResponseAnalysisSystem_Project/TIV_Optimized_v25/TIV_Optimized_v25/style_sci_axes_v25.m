function style_sci_axes_v25(ax)
%STYLE_SCI_AXES_V25 Consistent journal axes without forcing a color scheme.
set(ax,'Box','on','LineWidth',0.8,'FontName','Times New Roman','FontSize',9, ...
    'TickDir','in','TickLength',[0.012 0.012],'Color','w','XColor','k','YColor','k');
ax.GridAlpha=0.12; ax.MinorGridAlpha=0.06;
ax.Title.FontName='Times New Roman'; ax.Title.FontSize=10; ax.Title.FontWeight='bold';
ax.XLabel.FontName='Times New Roman'; ax.XLabel.FontSize=9.5;
ax.YLabel.FontName='Times New Roman'; ax.YLabel.FontSize=9.5;
end
