function report=run_code_analyzer_v26()
%RUN_CODE_ANALYZER_V26 Run MATLAB Code Analyzer over the patch package.
root=fileparts(fileparts(mfilename('fullpath')));files=dir(fullfile(root,'**','*.m'));
rows=cell(0,5);
for k=1:numel(files)
    f=fullfile(files(k).folder,files(k).name);msg=checkcode(f,'-id');
    for j=1:numel(msg)
        rows(end+1,:)={f,msg(j).line,msg(j).column,msg(j).id,msg(j).message}; %#ok<AGROW>
    end
end
report=cell2table(rows,'VariableNames',{'File','Line','Column','ID','Message'});disp(report);
end
