%% Generate DOCX report via MATLAB COM (Word Application)
% Falls back to HTML if Word is not available
restoredefaultpath;
workDir = "D:\CC——matlab\TIV_manuscript_Code\matlab_code";
cd(workDir);
valDir = fullfile(workDir, "validation_results_v20");
reportDir = fullfile(valDir, "15_final_report");
mdFile = fullfile(reportDir, "ThermalResponseAnalysisSystem_v20_完整验证报告.md");

fprintf('Reading markdown report...\n');
mdContent = fileread(mdFile);
fprintf('Report loaded (%d characters).\n', length(mdContent));

%% Attempt method 1: MATLAB COM to Word
try
    fprintf('Attempting COM Word automation...\n');
    word = actxserver('Word.Application');
    word.Visible = false;
    word.DisplayAlerts = false;

    doc = word.Documents.Add();

    % Page setup
    doc.PageSetup.TopMargin = 25.4;
    doc.PageSetup.BottomMargin = 25.4;
    doc.PageSetup.LeftMargin = 25.4;
    doc.PageSetup.RightMargin = 25.4;

    selection = word.Selection;

    % Parse and write the markdown content to Word
    lines = splitlines(mdContent);

    for i = 1:length(lines)
        line = strtrim(lines{i});

        if isempty(line)
            selection.TypeParagraph();
            continue;
        end

        % Headers
        if startsWith(line, '# ')
            selection.Style = 'Heading 1';
            selection.TypeText(extractAfter(line, '# '));
            selection.TypeParagraph();
        elseif startsWith(line, '## ')
            selection.Style = 'Heading 2';
            selection.TypeText(extractAfter(line, '## '));
            selection.TypeParagraph();
        elseif startsWith(line, '### ')
            selection.Style = 'Heading 3';
            selection.TypeText(extractAfter(line, '### '));
            selection.TypeParagraph();
        elseif startsWith(line, '---')
            % Horizontal rule - skip, add paragraph break
            selection.TypeParagraph();
        elseif startsWith(line, '|')
            % Table row - handle simply as text
            cleanLine = strrep(strrep(strrep(line, '|', '  '), '**', ''), '*', '');
            selection.Style = 'Normal';
            selection.Font.Name = 'Consolas';
            selection.Font.Size = 9;
            selection.TypeText(strtrim(cleanLine));
            selection.TypeParagraph();
        elseif startsWith(line, '- ')
            % Bullet
            selection.Style = 'List Bullet';
            cleanLine = strrep(strrep(line(3:end), '**', ''), '*', '');
            selection.TypeText(cleanLine);
            selection.TypeParagraph();
        elseif startsWith(line, '```')
            % Code block - skip markers
            selection.TypeParagraph();
        elseif contains(line, '**')
            % Bold text
            selection.Style = 'Normal';
            selection.Font.Name = 'Times New Roman';
            selection.Font.Size = 11;
            parts = split(line, '**');
            for j = 1:length(parts)
                if mod(j, 2) == 0
                    selection.Font.Bold = true;
                    selection.TypeText(parts{j});
                    selection.Font.Bold = false;
                else
                    selection.TypeText(parts{j});
                end
            end
            selection.TypeParagraph();
        else
            % Normal paragraph
            if ~startsWith(line, '[') && ~startsWith(line, '(')
                selection.Style = 'Normal';
                selection.Font.Name = 'Times New Roman';
                selection.Font.Size = 11;
                cleanLine = strrep(strrep(line, '`', ''), '*', '');
                selection.TypeText(cleanLine);
                selection.TypeParagraph();
            end
        end
    end

    % Save
    docxFile = fullfile(reportDir, 'ThermalResponseAnalysisSystem_v20_完整验证报告.docx');
    doc.SaveAs2(docxFile, 16);  % 16 = wdFormatDocumentDefault
    doc.Close();
    word.Quit();

    fprintf('DOCX report generated: %s\n', docxFile);

catch e
    fprintf('COM Word method failed: %s\n', e.message);
    fprintf('Falling back to HTML generation...\n');

    %% Fallback: Generate HTML from markdown (simpler, can be opened in Word)
    htmlContent = convertMarkdownToHtml(mdContent);

    htmlFile = fullfile(reportDir, 'ThermalResponseAnalysisSystem_v20_完整验证报告.html');
    fid = fopen(htmlFile, 'w', 'n', 'UTF-8');
    fprintf(fid, '%s', htmlContent);
    fclose(fid);

    fprintf('HTML report generated: %s\n', htmlFile);
    fprintf('NOTE: Open this HTML file in Microsoft Word and save as .docx for the final document.\n');
end

fprintf('Report generation complete.\n');

%% Helper: Convert markdown to HTML
function html = convertMarkdownToHtml(md)
    lines = splitlines(md);
    html = ['<!DOCTYPE html><html><head><meta charset="UTF-8">' ...
        '<style>body{font-family:"Times New Roman",serif;max-width:900px;margin:40px auto;padding:20px;line-height:1.6;color:#222}' ...
        'h1{font-size:20pt;border-bottom:2px solid #333;padding-bottom:8px}' ...
        'h2{font-size:16pt;border-bottom:1px solid #999;padding-bottom:4px;margin-top:24px}' ...
        'h3{font-size:13pt;margin-top:18px}' ...
        'table{border-collapse:collapse;width:100%%;margin:12px 0;font-size:9pt}' ...
        'th,td{border:1px solid #999;padding:4px 8px;text-align:left}' ...
        'th{background:#e0e0e0;font-weight:bold}' ...
        'code{background:#f4f4f4;padding:1px 4px;font-family:Consolas,monospace;font-size:9pt}' ...
        'pre{background:#f4f4f4;padding:10px;border-radius:4px;font-size:9pt;overflow-x:auto}' ...
        'blockquote{border-left:3px solid #ccc;margin:8px 0;padding:4px 16px;color:#555}' ...
        'img{max-width:100%%}' ...
        '.warning{background:#fff3cd;border:1px solid #ffc107;padding:10px;margin:8px 0}' ...
        '</style></head><body>' newline];

    inTable = false;
    inCode = false;

    for i = 1:length(lines)
        line = strtrim(lines{i});

        if isempty(line)
            if inTable
                html = [html '</table>' newline];
                inTable = false;
            end
            continue;
        end

        if startsWith(line, '```')
            if inCode
                html = [html '</pre>' newline];
                inCode = false;
            else
                html = [html '<pre>' newline];
                inCode = true;
            end
            continue;
        end

        if inCode
            escaped = strrep(strrep(line, '&', '&amp;'), '<', '&lt;');
            html = [html escaped newline];
            continue;
        end

        if startsWith(line, '# ')
            html = [html '<h1>' escapeHtml(extractAfter(line, '# ')) '</h1>' newline];
        elseif startsWith(line, '## ')
            html = [html '<h2>' escapeHtml(extractAfter(line, '## ')) '</h2>' newline];
        elseif startsWith(line, '### ')
            html = [html '<h3>' escapeHtml(extractAfter(line, '### ')) '</h3>' newline];
        elseif startsWith(line, '---')
            html = [html '<hr>' newline];
        elseif startsWith(line, '|')
            if ~inTable
                html = [html '<table>' newline];
                inTable = true;
            end
            cells = split(line, '|');
            cells = cells(2:end-1);  % Remove leading/trailing empty
            isHeader = (i+1 <= length(lines)) && all(cellfun(@(c) all(ismember(strtrim(c), ':- ')), split(lines{i+1}, '|')));
            if ~isHeader && ~all(cellfun(@(c) all(ismember(strtrim(c), ':- ')), cells))
                tag = 'td';
                html = [html '<tr>'];
                for j = 1:length(cells)
                    html = [html '<' tag '>' escapeHtml(strtrim(cells{j})) '</' tag '>'];
                end
                html = [html '</tr>' newline];
            end
        elseif startsWith(line, '- ')
            cleanLine = processInlineMarkdown(extractAfter(line, '- '));
            html = [html '<li>' cleanLine '</li>' newline];
        else
            cleanLine = processInlineMarkdown(line);
            html = [html '<p>' cleanLine '</p>' newline];
        end
    end

    if inTable
        html = [html '</table>' newline];
    end
    if inCode
        html = [html '</pre>' newline];
    end

    html = [html '</body></html>'];
end

function out = escapeHtml(s)
    out = strrep(strrep(strrep(s, '&', '&amp;'), '<', '&lt;'), '>', '&gt;');
end

function out = processInlineMarkdown(s)
    % Bold **text**
    s = regexprep(s, '\*\*(.+?)\*\*', '<strong>$1</strong>');
    % Italic *text*
    s = regexprep(s, '\*(.+?)\*', '<em>$1</em>');
    % Code `text`
    s = regexprep(s, '`(.+?)`', '<code>$1</code>');
    out = s;
end
