function create_pi_tests
% Save a new copy before modifying the Part 1 diagram.
base='XD3420_PI'; m='XD3420_PI_Tests';
assert(~bdIsLoaded(base) && ~bdIsLoaded(m) && ~isfile([m '.slx']))
load_system(base); save_system(base,[m '.slx']);
guard=onCleanup(@()close_system(m,0));
load_system('simulink'); load_system('fl_lib'); load_system('nesl_utility');
b=[m '/Speed PI'];
set_param(b,'P','0.0038','I','0.06','LimitOutput','on');
set_param(b,'LowerSaturationLimit','0','UpperSaturationLimit','12','AntiWindupMode','back-calculation','Kb','40');
set_param([m '/raw_voltage_V'],'VariableName','controller_V','Name','controller_V');
% Preserve the outgoing branches by replacing the reference block.
replace_block(m,'SearchDepth',1,'Name','Target rpm','simulink/Sources/From Workspace','noprompt');
set_param([m '/Target rpm'],'VariableName','[0 0;0.1 3000;5 3000]','Interpolate','off','OutputAfterFinalValue','Holding final value',...
    'SampleTime','0','Position',[20 245 110 285]);
add_block('simulink/Sources/From Workspace',[m '/Torque Nm'],'VariableName',...
    '[0 0;2 -0.008;3.5 0;5 0]','Interpolate','off','OutputAfterFinalValue','Holding final value','SampleTime','0','Position',[725 520 890 560]);
add_block(['nesl_utility/Simulink-PS' newline 'Converter'],[m '/Nm'],...
    'Unit','N*m','Position',[965 525 1000 555]);
add_block('fl_lib/Mechanical/Mechanical Sources/Ideal Torque Source',[m '/Load'],...
    'Position',[1090 440 1160 510]);
add_block('simulink/Sinks/To Workspace',[m '/load_Nm'],'VariableName','load_Nm',...
    'SaveFormat','Timeseries','MaxDataPoints','inf','ShowName','off','Position',[950 610 1080 640]);
add_line(m,'Torque Nm/1','Nm/1','autorouting','on')
add_line(m,'Torque Nm/1','load_Nm/1','autorouting','on')
ports=@(name)get_param([m '/' name],'PortHandles');
h=ports('Load'); p=[h.LConn h.RConn];
pos=cell2mat(get_param(p(:),'Position'));
% R at top, S bottom left, C bottom right.
[~,R]=min(pos(:,2)); bottom=setdiff(1:3,R);
[~,order]=sort(pos(bottom,1)); S=bottom(order(1)); C=bottom(order(2));
n=ports('Nm'); shaft=ports('DC Motor'); ref=ports('Fixed Case');
add_line(m,n.RConn(1),p(S),'autorouting','on');
add_line(m,shaft.LConn(2),p(R),'autorouting','on');
add_line(m,ref.LConn(1),p(C),'autorouting','on');
set_param(m,'ZoomFactor','FitSystem','SimulationCommand','update');
save_system(m);
end
