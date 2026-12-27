function create_stage3
% Create two independent copies. Only the new copies are rewired.
m = 'XD3420_SourceCheck';
piModel = 'XD3420_PI';
for n = {m,piModel}
    assert(~bdIsLoaded(n{1}) && ~isfile([n{1} '.slx']),'Existing model protected');
end
g = pi_design;
copyfile(fullfile('..','02_motor_modelling','XD3420_OpenLoop.slx'),[m '.slx']);
load_system(m);
guard = onCleanup(@()close_system('XD3420_SourceCheck',0));
load_system('simulink'); load_system('fl_lib'); load_system('nesl_utility');
% Clear all top-level nets on the copy so partial branches cannot survive.
lines=find_system(m,'FindAll','on','SearchDepth',1,'Type','line');
while ~isempty(lines)
    delete_line(lines(1));
    lines=find_system(m,'FindAll','on','SearchDepth',1,'Type','line');
end
delete_block([m '/DC Supply']);
notes = find_system(m,'FindAll','on','SearchDepth',1,'Type','annotation');
for k=1:numel(notes), delete(get_param(notes(k),'Object')); end
% Shift the intact plant right to leave room for the controller.
blocks = find_system(m,'SearchDepth',1,'Type','block');
for k=1:numel(blocks)
    pos = get_param(blocks{k},'Position');
    set_param(blocks{k},'Position',pos+[600 0 600 0]);
end
add_block(['fl_lib/Electrical/Electrical Sources/Controlled Voltage' newline 'Source'],...
    [m '/Voltage Source'],'Position',[705 235 755 295]);
add_block(['nesl_utility/Simulink-PS' newline 'Converter'],[m '/Volts'],...
    'Position',[600 250 635 280],'Unit','V');
wire('Voltage Source','LConn',1,'Current Sensor','LConn',1);
wire('Voltage Source','RConn',2,'DC Motor','RConn',1);
wire('Voltage Source','RConn',2,'Electrical Reference','LConn',1);
wire('Voltage Source','RConn',2,'Solver Configuration','RConn',1);
wire('Current Sensor','RConn',2,'DC Motor','LConn',1);
wire('DC Motor','LConn',2,'Shaft Sensor','LConn',1);
wire('DC Motor','RConn',2,'Fixed Case','LConn',1);
wire('Shaft Sensor','RConn',1,'Fixed Case','LConn',1);
wire('Current Sensor','RConn',1,'Amperes','LConn',1);
wire('Shaft Sensor','RConn',2,'RPM','LConn',1);
link('Amperes','Armature current/1'); link('Amperes','Log current_A/1');
link('RPM','Motor speed/1'); link('RPM','Log speed_rpm/1');
wire('Volts','RConn',1,'Voltage Source','RConn',1);
add_block('simulink/Sources/Constant',[m '/Fixed request'],'Value','12',...
    'Position',[420 245 465 285]);
link('Fixed request','Volts/1');
logSignal('Fixed request','voltage_V',[455 120 585 150]);
set_param(m,'Location',[40 60 1460 730],'ZoomFactor','FitSystem');
set_param(m,'SimulationCommand','update');
save_system(m);
clear guard
copyfile([m '.slx'],[piModel '.slx']);
m = piModel; load_system(m);
guard = onCleanup(@()close_system(piModel,0));
ph=get_param([m '/Fixed request'],'PortHandles');
delete_line(get_param(ph.Outport(1),'Line'));
delete_block([m '/Fixed request']);
add_block('simulink/Sources/Step',[m '/Target rpm'],'Time','0.1','InitialValue','0',...
    'FinalValue','3000','SampleTime','0','Position',[45 245 85 285]);
add_block('simulink/Math Operations/Sum',[m '/Speed error'],'Inputs','|+-',...
    'Position',[180 250 210 280]);
add_block('simulink/Continuous/PID Controller',[m '/Speed PI'],'Controller','PI',...
    'Form','Parallel','TimeDomain','Continuous-time','P',num2str(g.Kp),...
    'I',num2str(g.Ki),'InitialConditionForIntegrator','0','LimitOutput','off',...
    'Position',[280 240 350 290]);
add_block('simulink/Discontinuities/Saturation',[m '/0 to 12 V'],...
    'LowerLimit','0','UpperLimit','12','Position',[445 245 495 285]);
set_param([m '/Motor speed'],'NumInputPorts','2','Position',[1620 140 1670 200]);
delete_line(m,'RPM/1','Motor speed/1');
link('Target rpm','Speed error/1'); link('RPM','Speed error/2');
link('Speed error','Speed PI/1'); link('Speed PI','0 to 12 V/1');
link('0 to 12 V','Volts/1'); link('0 to 12 V','voltage_V/1');
link('Target rpm','Motor speed/1'); link('RPM','Motor speed/2');
logSignal('Target rpm','reference_rpm',[130 80 270 110]);
logSignal('Speed PI','raw_voltage_V',[300 160 435 190]);
set_param(m,'ZoomFactor','FitSystem');
set_param(m,'SimulationCommand','update');
save_system(m);
    function wire(a,sideA,i,b,sideB,j)
        pa=get_param([m '/' a],'PortHandles'); pb=get_param([m '/' b],'PortHandles');
        add_line(m,pa.(sideA)(i),pb.(sideB)(j),'autorouting','on');
    end
    function link(src,dst)
        add_line(m,[src '/1'],dst,'autorouting','on');
    end
    function logSignal(src,name,pos)
        add_block('simulink/Sinks/To Workspace',[m '/' name],'VariableName',name,...
            'SaveFormat','Timeseries','MaxDataPoints','inf','Decimation','1',...
            'SampleTime','-1','ShowName','off','Position',pos);
        link(src,[name '/1']);
    end
end
