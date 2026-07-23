function sens=compute_sensitivity_tornado(params,f1)
% [v22] delegates to compute_sensitivity_v22 (three-level analysis)
try
  modal=solve_structural_modes(params);
  s=compute_sensitivity_v22(params,modal);
  sens=s;
catch ME
  warning('[v22 Sens] delegate: %s',ME.message);
  sens=struct(); sens.names={'L','D','t','E','alpha','k','mu','tau_r'};
  sens.B_base=0; sens.B_low=zeros(1,8); sens.B_high=zeros(1,8);
  sens.delta_B_pct=zeros(1,8); sens.ranking_B=1:8;
  sens.DAF_base=1; sens.DAF_low=ones(1,8); sens.DAF_high=ones(1,8);
  sens.recommendations=cell(1,8); sens.recommendations{1}='delegate failed';
end
end
