function result=compute_escape_analysis_v25(params,modal,options)
% Compatibility entry; the analysis is growth rate and threshold-event time.
if nargin<2,modal=[];end
if nargin<3,options=struct();end
result=compute_growth_event_analysis_v25(params,modal,options);
end
