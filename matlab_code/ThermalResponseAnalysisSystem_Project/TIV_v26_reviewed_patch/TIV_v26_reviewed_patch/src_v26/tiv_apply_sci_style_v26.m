function tiv_apply_sci_style_v26(ax)
%TIV_APPLY_SCI_STYLE_V26 Consistent journal-style axes.
if isempty(ax) || ~isvalid(ax), return; end
set(ax,'Box','on','LineWidth',0.85,'FontName','Times New Roman', ...
    'FontSize',9.5,'TickDir','in','TickLength',[0.012 0.012], ...
    'Color','white','XColor',[0 0 0],'YColor',[0 0 0], ...
    'GridColor',[0.75 0.75 0.75],'GridAlpha',0.16, ...
    'MinorGridAlpha',0.08,'Layer','top');
ax.Title.FontName='Times New Roman'; ax.Title.FontSize=10.5;
ax.Title.FontWeight='normal';
ax.XLabel.FontName='Times New Roman'; ax.XLabel.FontSize=10;
ax.YLabel.FontName='Times New Roman'; ax.YLabel.FontSize=10;
try, ax.Toolbar.Visible='off'; catch, end
end
