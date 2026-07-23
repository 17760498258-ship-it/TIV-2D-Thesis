%% Replace materialAnalysisCallback in v22
cd('D:\CC——matlab\TIV_manuscript_Code\matlab_code');
c = fileread('ThermalResponseAnalysisSystem_v22.m');
oldM = '%% ===== 材料属性对比分析回调';
nextM = '%% ===== 轨道对比分析回调';
idx1 = strfind(c, oldM); idx2 = strfind(c, nextM);
if isempty(idx1) || isempty(idx2)
    fprintf('Markers not found.\n');
    return;
end
idx1 = idx1(1); idx2 = idx2(1);

newCB = fileread('new_material_callback_v22.txt');
if isempty(newCB)
    fprintf('New callback file not found.\n');
    return;
end

c = [c(1:idx1-1) newCB c(idx2:end)];
fid = fopen('ThermalResponseAnalysisSystem_v22.m', 'w');
fwrite(fid, c, 'char');
fclose(fid);
fprintf('Material callback replaced. Old=%d, New=%d chars.\n', idx2-idx1, length(newCB));
