function filepath=write_result_table_v25(data,filepath,columnNames)
%WRITE_RESULT_TABLE_V25 Export MATLAB table/cell matrix without changing values.
if istable(data)
    T=data;
elseif iscell(data)
    if nargin<3||isempty(columnNames)
        columnNames=compose('Var%d',1:size(data,2));
    end
    columnNames=matlab.lang.makeUniqueStrings(matlab.lang.makeValidName(string(columnNames)));
    T=cell2table(data,'VariableNames',cellstr(columnNames));
else
    T=array2table(data);
end
[outdir,~,~]=fileparts(filepath);if ~isempty(outdir)&&~exist(outdir,'dir'),mkdir(outdir);end
writetable(T,filepath);
end
