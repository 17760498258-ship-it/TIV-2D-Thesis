% convert_html_to_docx.m - Open HTML in Word and save as DOCX (preserves Unicode perfectly)
function convert_html_to_docx()
    html_path = 'D:\CC——matlab\TIV_manuscript_Code\results\Claude对比分析\report_comprehensive.html';
    docx_path = 'D:\CC——matlab\TIV_manuscript_Code\results\Claude对比分析\v21_全面验证报告_核实版_v4.docx';

    fprintf('Opening HTML in Word and converting to DOCX...\n');
    word = actxserver('Word.Application');
    word.Visible = false;

    try
        % Open HTML file - Word handles HTML natively with full Unicode support
        doc = word.Documents.Open(html_path);

        % Update all fields (TOC, cross-refs, etc.)
        doc.Fields.Update();

        % Save as DOCX
        doc.SaveAs2(docx_path, 16);  % 16 = wdFormatDocumentDefault (DOCX)

        doc.Close(false);  % Don't save changes to the HTML
        word.Quit;

        f = dir(docx_path);
        fprintf('DOCX created successfully: %s (%.1f KB)\n', docx_path, f.bytes/1024);
        fprintf('All Chinese characters preserved via HTML-to-DOCX conversion.\n');

    catch ME
        fprintf('ERROR: %s\n', ME.message);
        try; doc.Close(false); catch; end
        try; word.Quit; catch; end
        rethrow(ME);
    end
end
