c = fileread('ThermalResponseAnalysisSystem_v22.m');
lines = splitlines(c);
funcLines = []; endLines = [];
for i = 1:length(lines)
    l = strtrim(lines{i});
    if contains(l, 'function ')
        funcLines(end+1) = i;
    end
    if strcmp(l, 'end') || strcmp(l, 'end;')
        endLines(end+1) = i;
    end
end
fprintf('Functions: %d, ends: %d\n', length(funcLines), length(endLines));
fprintf('End mismatch: %d\n', length(funcLines) - length(endLines) - 1);
% List last 10 lines
fprintf('Last 10 lines:\n');
for i = max(1,length(lines)-10):length(lines)
    fprintf('L%d: %s\n', i, lines{i});
end
% Check for functions without matching end
for i = 1:length(funcLines)
    fl = funcLines(i);
    % Find matching end
    has_end = false;
    for j = 1:length(endLines)
        if endLines(j) > fl
            has_end = true; break;
        end
    end
    if ~has_end
        fprintf('L%d NO MATCHING END: %s\n', fl, strtrim(lines{fl}));
    end
end
