function validation = validate_boley_against_transient(params, options)
%VALIDATE_BOLEY_AGAINST_TRANSIENT Cross-check screening DAF with 1D FEM.
%
% For each heat-flux shape and rise time, this function executes
% performThermalAnalysis_Enhanced and compares the extracted full-record
% DAF=max|u_total|/max|u_quasi-static| with:
%   step: DAF=1+1/sqrt(1+B_classical^2)
%   other shapes: the code-defined RSS screening relation.
%
% This is an internal numerical cross-check, not experimental validation.

if nargin<2, options=struct(); end
[params,~]=normalize_tiv_params(params);
validate_tiv_parameters(params);
modal=solve_structural_modes(params);
b=evaluate_boley(params,modal);

riseTimes=[];
if isfield(options,'rise_times_s'), riseTimes=options.rise_times_s; end
if isempty(riseTimes)
    riseTimes=unique([0,max(params.heat_flux_rise_time,params.dt),b.tau_th_cond]);
end
validateattributes(riseTimes,{'numeric'},{'vector','finite','nonnegative'});
riseTimes=unique(double(riseTimes(:).'));

models={'constant','linear','sinusoidal','exponential'};
labels={'Step','Linear','Sine','Exponential'};
nR=numel(riseTimes); nM=numel(models);
DAF_fem=nan(nR,nM); DAF_screen=nan(nR,nM);
error_pct=nan(nR,nM); valid=false(nR,nM); errors=strings(nR,nM);
record_end_s=nan(nR,nM); elapsed_s=nan(nR,nM);

cycles=6;
if isfield(options,'post_rise_cycles'), cycles=options.post_rise_cycles; end
validateattributes(cycles,{'numeric'},{'scalar','finite','positive'});
T1=1/modal.frequencies(1);

for i=1:nR
    for j=1:nM
        ps=params;
        ps.heat_flux_mode=models{j};
        if strcmp(models{j},'constant')
            ps.heat_flux_rise_time=0;
        else
            ps.heat_flux_rise_time=riseTimes(i);
        end
        needed=ps.heat_flux_start_time+ps.heat_flux_rise_time+cycles*T1;
        preserveRecord=isfield(options,'preserve_user_record') && ...
            logical(options.preserve_user_record);
        if preserveRecord
            ps.t_end=max(ps.t_end,needed);
        else
            ps.t_end=needed;
        end
        record_end_s(i,j)=ps.t_end;
        try
            tic;
            [~,~,~,~,extra]=performThermalAnalysis_Enhanced(ps);
            elapsed_s(i,j)=toc;
            DAF_fem(i,j)=extra.displacement_info.amplification_factor;
            if strcmp(models{j},'constant')
                Bscreen=b.B_classical;
            else
                Bscreen=b.omega1*hypot(b.tau_th_classical,ps.heat_flux_rise_time);
            end
            DAF_screen(i,j)=1+1/sqrt(1+Bscreen^2);
            error_pct(i,j)=100*abs(DAF_fem(i,j)-DAF_screen(i,j))/DAF_screen(i,j);
            valid(i,j)=all(isfinite([DAF_fem(i,j),DAF_screen(i,j),error_pct(i,j)]));
        catch ME
            errors(i,j)=string(sprintf('%s: %s',ME.identifier,ME.message));
        end
    end
end

rows=nR*nM;
tbl=cell(rows,10);
r=0;
for i=1:nR
    for j=1:nM
        r=r+1;
        tbl(r,:)={labels{j},riseTimes(i),record_end_s(i,j), ...
            modal.frequencies(1),DAF_screen(i,j),DAF_fem(i,j), ...
            error_pct(i,j),elapsed_s(i,j),valid(i,j),char(errors(i,j))};
    end
end

validation=struct();
validation.status='ONE_DIMENSIONAL_TRANSIENT_CROSSCHECK';
validation.experimental_validation=false;
validation.models=models;
validation.labels=labels;
validation.rise_times_s=riseTimes;
validation.DAF_screen=DAF_screen;
validation.DAF_fem=DAF_fem;
validation.relative_error_pct=error_pct;
validation.valid=valid;
validation.errors=errors;
validation.record_end_s=record_end_s;
validation.elapsed_s=elapsed_s;
validation.table_headers={'Model','RiseTime_s','RecordEnd_s','f1_Hz', ...
    'DAF_Screen','DAF_FEM','RelativeError_pct','Elapsed_s','Valid','Error'};
validation.table=tbl;
validErrors=error_pct(valid);
if isempty(validErrors)
    validation.max_relative_error_pct=NaN;
    validation.mean_relative_error_pct=NaN;
else
    validation.max_relative_error_pct=max(validErrors,[],'omitnan');
    validation.mean_relative_error_pct=mean(validErrors,'omitnan');
end
validation.units=tiv_units_schema();
validation.note=['Cross-check uses the current reduced 1D solver. Error measures ' ...
    'model-form disagreement as well as numerical error; it is not an experimental accuracy claim.'];
end
