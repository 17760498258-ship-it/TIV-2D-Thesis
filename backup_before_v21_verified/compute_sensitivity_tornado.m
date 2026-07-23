function sens = compute_sensitivity_tornado(params, f1)
% [v21] delegates to compute_sensitivity_v21. Full backward-compatible field mapping.
try
    modal = solve_structural_modes(params);
    s = compute_sensitivity_v21(params, modal);
    % Map ALL old field names to v21 output for backward compatibility
    sens.names = s.param_names;
    sens.fields = s.param_fields;
    sens.units = {'m','m','m','GPa','/K','W/mK','-','s'};
    sens.base_values = zeros(1,length(s.param_names));
    for i=1:length(s.param_fields)
        if isfield(params,s.param_fields{i}); sens.base_values(i)=params.(s.param_fields{i}); end
    end
    sens.B_base = s.base.B;
    sens.DAF_base = s.base.DAF;
    sens.B_low = s.B_low;
    sens.B_high = s.B_high;
    sens.DAF_low = sens.DAF_base + s.S_DAF.*sens.DAF_base.*(-2*0.30);
    sens.DAF_high = sens.DAF_base + s.S_DAF.*sens.DAF_base.*(2*0.30);
    sens.delta_B_pct = abs(s.S_B).*2*0.30*100;
    sens.delta_DAF_pct = abs(s.S_DAF).*2*0.30*100;
    sens.ranking_B = s.rank_B;
    sens.ranking_DAF = s.rank_B;
    recs = cell(length(s.param_names),1);
    for i=1:length(s.param_names)
        ri = find(s.rank_B==i);
        if ri<=2; recs{i}=sprintf('[v21] Top sensitivity #%d',ri);
        elseif ri<=4; recs{i}=sprintf('[v21] Medium sensitivity #%d',ri);
        else; recs{i}=sprintf('[v21] Low sensitivity #%d',ri); end
    end
    sens.recommendations = recs;
    sens.f1 = s.base.f1;
    sens.params = params;
catch
    sens = compute_sensitivity_tornado_fallback(params, f1);
end
end
function s=compute_sensitivity_tornado_fallback(params,f1)
s.names={'L','D','t','E','alpha','k','mu','tau_r'};s.fields={'l','d','thick','E','alpha','k','mu','heat_flux_rise_time'};d=0.3;n=length(s.fields);bv=zeros(1,n);for i=1:n;if isfield(params,s.fields{i});bv(i)=params.(s.fields{i});end;end;s.base_values=bv;eb=compute_effective_boley_analytical(params,f1);b0=eb.B_effective;d0=eb.DAF_effective;s.B_low=zeros(1,n);s.B_high=zeros(1,n);s.DAF_low=zeros(1,n);s.DAF_high=zeros(1,n);s.delta_B_pct=zeros(1,n);s.delta_DAF_pct=zeros(1,n);for i=1:n;pl=params;ph=params;if bv(i)~=0;pl.(s.fields{i})=bv(i)*(1-d);ph.(s.fields{i})=bv(i)*(1+d);end;el=compute_effective_boley_analytical(pl,f1);eh=compute_effective_boley_analytical(ph,f1);s.B_low(i)=el.B_effective;s.B_high(i)=eh.B_effective;s.DAF_low(i)=el.DAF_effective;s.DAF_high(i)=eh.DAF_effective;s.delta_B_pct(i)=abs(s.B_high(i)-s.B_low(i))/max(b0,1e-6)*100;s.delta_DAF_pct(i)=abs(s.DAF_high(i)-s.DAF_low(i))/max(d0,1e-6)*100;end;[~,s.ranking_B]=sort(s.delta_B_pct,'descend');[~,s.ranking_DAF]=sort(s.delta_DAF_pct,'descend');s.B_base=b0;s.DAF_base=d0;s.f1=f1;s.params=params;s.units={'m','m','m','GPa','/K','W/mK','-','s'};s.recommendations=cell(n,1);for i=1:n;s.recommendations{i}='fallback';end;end
