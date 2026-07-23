function exported = plot_material_sci_optimized(result, out_dir)
%PLOT_MATERIAL_SCI_OPTIMIZED  Export SCI-quality figures for material analysis
% Phase 3 stub: exports bar charts and CSV data. Full SCI rendering deferred.

if nargin < 2 || isempty(out_dir)
    out_dir = fullfile(fileparts(mfilename('fullpath')), 'results', 'material_analysis');
end
if ~exist(out_dir, 'dir'), mkdir(out_dir); end

exported = struct();
exported.pdf = '';
exported.tif = '';
exported.csv = '';
ts = datestr(now, 'yyyymmdd_HHMMSS');

%% Export CSV data
try
    csv_path = fullfile(out_dir, sprintf('material_summary_%s.csv', ts));
    if isfield(result, 'display_table') && istable(result.display_table)
        writetable(result.display_table, csv_path);
    elseif isfield(result, 'table') && istable(result.table)
        writetable(result.table, csv_path);
    end
    exported.csv = csv_path;
catch ME
    warning('Material:CSVExportFailed', 'CSV export: %s', ME.message);
end

%% Export summary text
try
    txt_path = fullfile(out_dir, sprintf('material_summary_%s.txt', ts));
    if isfield(result, 'summary') && ~isempty(result.summary)
        fid = fopen(txt_path, 'w', 'n', 'UTF-8');
        if iscell(result.summary)
            for i = 1:numel(result.summary)
                fprintf(fid, '%s\n', result.summary{i});
            end
        else
            fprintf(fid, '%s\n', char(result.summary));
        end
        fclose(fid);
    end
catch
end

%% PDF figure export
try
    fig = figure('Visible', 'off', 'Position', [100,100,1200,900], ...
        'PaperPositionMode', 'auto');
    tiledlayout(2,2, 'TileSpacing', 'compact', 'Padding', 'compact');

    ax1 = nexttile;
    bar(ax1, 1:length(result.names), result.thermal_diffusivity);
    set(ax1, 'XTickLabel', result.names, 'YScale', 'log');
    title(ax1, '(a) Thermal Diffusivity'); ylabel(ax1, 'a (m^2/s)');

    ax2 = nexttile;
    bar(ax2, 1:length(result.names), result.alpha*1e6);
    set(ax2, 'XTickLabel', result.names);
    title(ax2, '(b) CTE'); ylabel(ax2, '\alpha (10^{-6}/K)');

    ax3 = nexttile;
    bar(ax3, 1:length(result.names), result.specific_modulus/1e6);
    set(ax3, 'XTickLabel', result.names);
    title(ax3, '(c) Specific Modulus'); ylabel(ax3, 'E/\rho (10^6 m^2/s^2)');

    ax4 = nexttile;
    bar(ax4, 1:length(result.names), result.f1);
    set(ax4, 'XTickLabel', result.names);
    title(ax4, '(d) Fundamental Frequency'); ylabel(ax4, 'f_1 (Hz)');

    pdf_path = fullfile(out_dir, sprintf('material_audit_%s.pdf', ts));
    exportgraphics(fig, pdf_path, 'ContentType', 'vector');
    exported.pdf = pdf_path;
    close(fig);
catch ME
    warning('Material:PDFExportFailed', 'PDF export: %s', ME.message);
end

fprintf('[Material SCI] Exported to: %s\n', out_dir);
end
