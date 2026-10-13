function test_tiv_2d_gui_functional(exportRoot)
% Functional smoke test of every visible GUI operation button.

if nargin<1
    exportRoot = fullfile(tempdir,'TIV_GUI_functional_export');
end
if ~exist(exportRoot,'dir')
    mkdir(exportRoot);
end

fprintf('=== test_tiv_2d_gui_functional ===\n');
fig = TIV_2D_GUI();
cleanupFigure = onCleanup(@()deleteIfValid(fig));
fig.Visible = 'off';
pathAudit = getappdata(fig,'TIVPathAudit');
assert(isempty(pathAudit.missing) && isempty(pathAudit.foreign), ...
    'GUI path bootstrap audit failed.');
setappdata(fig,'TIVFastValidation',true);
setappdata(fig,'TIVExportRoot',exportRoot);

setNumeric(fig,'input_nx',4);
setNumeric(fig,'input_ny',2);
setNumeric(fig,'input_dt',0.02);
setNumeric(fig,'input_t_end',0.6);
setNumeric(fig,'input_tau_r',0.2);

invoke(fig,'button_preview');
assertStatus(fig,'Preview:');
report = findobj(fig,'Tag','result_report');
assert(~isempty(report.Value),'Preview did not populate the report tab.');
fprintf('PASS: Preview.\n');

invoke(fig,'button_run');
assertStatus(fig,'Done');
store = getappdata(fig,'TIVStore');
assert(~isempty(store.R) && strcmp(store.R.status,'OK'),...
    'Run did not store a successful result.');
assert(store.R.thermal.maxEnergyResidual<1e-7,...
    'Run result failed the energy-balance check.');
assert(store.R.physicsAudit.allPassed, ...
    'Run result failed the physics-curve audit.');
assert(store.R.dyn.energy.maxRelativeResidual<5e-5, ...
    'Run result failed the mechanical energy-work audit.');
fprintf('PASS: Run and result rendering.\n');

setDropdown(fig,'input_spatial_model','HALF_X');
invoke(fig,'button_run');
assertStatus(fig,'Done');
store = getappdata(fig,'TIVStore');
assert(store.R.physicsAudit.spatialTemperatureSpreadMax_K>1e-8, ...
    'Half-plate illumination did not produce an in-plane temperature field.');
heatBalanceAxes=findobj(fig,'Tag','axes_heat_balance');
assert(numel(findobj(heatBalanceAxes,'Type','Line'))>=3, ...
    'Physics Audit heat-balance curves were not rendered.');
fprintf('PASS: Nonuniform 2D heating and physics-audit curves.\n');

invoke(fig,'button_frequency_energy');
assertStatus(fig,'Frequency energy done.');
store = getappdata(fig,'TIVStore');
assert(~isempty(store.freq) && ~isempty(store.freq.f),...
    'Frequency Energy did not store a spectrum.');
dfPhysical = store.freq.physicalFrequencyResolution_Hz;
assert(abs(store.R.frequency.f_main-store.R.modal.f1)<=dfPhysical, ...
    'The finite-record response peak is not consistent with mode 1.');
assert(abs(dfPhysical-1/(store.R.t_vec(end)-store.R.t_vec(1)))<1e-12, ...
    'The displayed physical frequency resolution is inconsistent.');
assert(store.freq.responseEnergyRatio(1)>store.freq.inputEnergyRatio(1), ...
    'Mode-1 response energy should exceed the smooth-ramp input share.');
fprintf('PASS: Frequency Energy.\n');

invoke(fig,'button_export');
assertStatus(fig,'Exported:');
exportDir = getappdata(fig,'TIVLastExportDir');
required = {'displacement_timeseries.csv','temperature_timeseries.csv', ...
    'heatflux_energy_timeseries.csv','mechanical_energy_timeseries.csv', ...
    'summary.txt','results.mat'};
for idx=1:numel(required)
    assert(isfile(fullfile(exportDir,required{idx})),...
        'Export is missing %s.',required{idx});
end
fprintf('PASS: Export (%d files).\n',numel(required));

invoke(fig,'button_multi_model');
assertStatus(fig,'Multi-model done:');
fluxAxes = findobj(fig,'Tag','axes_model_heatflux');
stepLine = findNamedLine(fluxAxes,'Step');
rampLine = findNamedLine(fluxAxes,'Linear ramp');
sineLine = findNamedLine(fluxAxes,'Half-sine ramp');
exponentialLine = findNamedLine(fluxAxes,'Exponential ramp');
plateau = max(stepLine.YData);
assert(abs(stepLine.YData(1)-plateau)<1e-12, ...
    'STEP heat flux does not jump to the projected plateau.');
for transitionLine = [rampLine,sineLine,exponentialLine]
    assert(abs(transitionLine.YData(1))<1e-12 && ...
        all(diff(transitionLine.YData)>=-1e-10) && ...
        abs(transitionLine.YData(end)-plateau)<1e-10, ...
        'A transition heat-flux curve violates its endpoint/monotonic logic.');
end
fprintf('PASS: Multi-Model.\n');

invoke(fig,'button_bc_compare');
assertStatus(fig,'BC comparison done.');
frequencyAxes = findobj(fig,'Tag','axes_bc_frequency');
frequencyBars = findobj(frequencyAxes,'Type','Bar');
frequencies = frequencyBars.YData;
assert(all(isfinite(frequencies) & frequencies>0), ...
    'BC comparison contains an invalid fundamental frequency.');
assert(frequencies(1)==min(frequencies), ...
    'The cantilever should be the most flexible listed boundary case.');
assert(frequencies(4)>frequencies(2), ...
    'Fully clamped edges should be stiffer than movable simple supports.');
fprintf('PASS: BC Compare.\n');

invoke(fig,'button_sensitivity');
assertStatus(fig,'Sensitivity scan done.');
cteAxes = findobj(fig,'Tag','axes_sensitivity_cte');
cteLine = findobj(cteAxes,'Type','Line');
cteSlope = cteLine.YData./cteLine.XData;
assert((max(cteSlope)-min(cteSlope))/max(mean(cteSlope),eps)<1e-8, ...
    'CTE sensitivity is not linear in the linear thermoelastic model.');
thicknessAxes = findobj(fig,'Tag','axes_sensitivity_thickness');
thicknessLine = findobj(thicknessAxes,'Type','Line');
assert(all(isfinite(thicknessLine.YData) & thicknessLine.YData>0) && ...
    range(thicknessLine.YData)>1e-10, ...
    'Thickness sensitivity is invalid or insensitive.');
fprintf('PASS: Sensitivity.\n');

invoke(fig,'button_daf_scan');
assertStatus(fig,'DAF-alpha done:');
store = getappdata(fig,'TIVStore');
assert(~isempty(store.da) && sum(store.da.valid)>=3,...
    'DAF scan produced too few valid points.');
assert(all(store.da.firstModeReference>=1-1e-12 & ...
    store.da.firstModeReference<=2+1e-12), ...
    'First-mode DAF reference violates the [1,2] transition bounds.');
assert(store.da.firstModeReference(1)>=store.da.firstModeReference(end), ...
    'The long-ramp reference does not approach the quasi-static limit.');
assert(all(store.da.DAF_point(store.da.valid)>0), ...
    'The finite-record FEM response ratio is non-positive.');
fprintf('PASS: DAF-alpha scan.\n');

invoke(fig,'button_clear');
assertStatus(fig,'Cleared.');
store = getappdata(fig,'TIVStore');
assert(isempty(store.R),'Clear did not reset the stored result.');
fprintf('PASS: Clear.\n');

fprintf('ALL GUI FUNCTIONAL TESTS PASSED.\n');
clear cleanupFigure;
deleteIfValid(fig);
end

function setNumeric(fig,tag,value)
control = findobj(fig,'Tag',tag);
assert(isscalar(control),'Control %s was not found uniquely.',tag);
control.Value = value;
if ~isempty(control.ValueChangedFcn)
    feval(control.ValueChangedFcn,control,[]);
end
end

function setDropdown(fig,tag,value)
control = findobj(fig,'Tag',tag);
assert(isscalar(control),'Control %s was not found uniquely.',tag);
control.Value = value;
if ~isempty(control.ValueChangedFcn)
    feval(control.ValueChangedFcn,control,[]);
end
end

function invoke(fig,tag)
button = findobj(fig,'Tag',tag);
assert(isscalar(button),'Button %s was not found uniquely.',tag);
feval(button.ButtonPushedFcn,button,[]);
drawnow;
status = string(findobj(fig,'Tag','status_label').Text);
assert(~startsWith(status,["Error:","Preview error:","Export failed:", ...
    "Multi-model error:","BC comparison error:","Sensitivity error:", ...
    "DAF-alpha error:","Frequency energy error:"]),...
    'GUI callback %s failed: %s',tag,status);
end

function assertStatus(fig,prefix)
status = string(findobj(fig,'Tag','status_label').Text);
normalized = replace(status,'α','alpha');
assert(startsWith(normalized,string(prefix)),...
    'Unexpected GUI status. Expected "%s...", got "%s".',prefix,status);
end

function line = findNamedLine(axesHandle,displayName)
lines = findobj(axesHandle,'Type','Line');
names = string(get(lines,'DisplayName'));
line = lines(names==string(displayName));
assert(isscalar(line),'Line %s was not found uniquely.',displayName);
end

function deleteIfValid(fig)
if ~isempty(fig) && isvalid(fig)
    delete(fig);
end
end
