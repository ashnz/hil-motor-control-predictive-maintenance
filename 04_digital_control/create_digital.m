function create_digital
% Start in 04_digital_control. Only the Stage 4 copy is modified.
base='XD3420_PI_Tests'; m='XD3420_Digital';
assert(~bdIsLoaded(base) && ~bdIsLoaded(m) && ~isfile([m '.slx']))
load_system(fullfile('..','03_speed_control',[base '.slx']));
save_system(base,fullfile(pwd,[m '.slx']));
guard=onCleanup(@()close_system(m,0));
load_system('simulink'); load_system('nesl_utility')
set_param([m '/Speed PI'],'TimeDomain','Discrete-time');
set_param([m '/Speed PI'],'SampleTime','0.005','IntegratorMethod','Forward Euler')
delete_line(m,'RPM/1','Speed error/2')
delete_line(m,'Target rpm/1','Speed error/1')
put('Discrete/Zero-Order Hold','Reference ZOH',[140 245 170 285],'SampleTime','0.005','NamePlacement','alternate')
set_param([m '/Speed error'],'NamePlacement','alternate','Position',[202 250 232 280])
set_param([m '/Reference ZOH'],'NamePlacement','normal')
link('Target rpm','Reference ZOH/1');link('Reference ZOH','Speed error/1')
% Use measured angular position rather than a rounded instantaneous speed.
add_block(['nesl_utility/PS-Simulink' newline 'Converter'],[m '/Revolutions'],...
    'Unit','rev','Position',[1460 310 1500 340])
h=get_param([m '/Shaft Sensor'],'PortHandles'); c=get_param([m '/Revolutions'],'PortHandles');
add_line(m,h.RConn(3),c.LConn(1),'autorouting','on')
put('Discrete/Zero-Order Hold','Sample angle',[1440 735 1500 775],'SampleTime','0.005')
put('Math Operations/Gain','Counts per rev',[1280 735 1350 775],'Gain','1024')
put('Math Operations/Rounding Function','Edge counter',[1130 735 1200 775],'Operator','floor')
put('Discrete/Unit Delay','Previous count',[970 835 1040 875],'SampleTime','0.005','InitialCondition','0')
put('Math Operations/Sum','Delta counts',[890 740 920 770],'Inputs','|+-','NamePlacement','alternate')
put('Math Operations/Gain','Encoder rpm',[675 730 800 780],'Gain','60/(1024*0.005)')
put('Discrete/Zero-Order Hold','Sample speed',[670 920 740 960],'SampleTime','0.005')
put('Sources/Constant','Use encoder',[625 830 665 860],'Value','1')
put('Signal Routing/Switch','Feedback',[465 795 515 895],'Criteria','u2 >= Threshold','Threshold','0.5')
for n={'Sample angle','Counts per rev','Edge counter','Previous count','Delta counts','Encoder rpm','Sample speed','Use encoder','Feedback'}
    set_param([m '/' n{1}],'Orientation','left')
end
link('Revolutions','Sample angle/1');link('Sample angle','Counts per rev/1')
link('Counts per rev','Edge counter/1'); link('Edge counter','Previous count/1')
link('Edge counter','Delta counts/1');link('Previous count','Delta counts/2')
link('Delta counts','Encoder rpm/1');link('Encoder rpm','Feedback/1')
link('Use encoder','Feedback/2');link('RPM','Sample speed/1');link('Sample speed','Feedback/3')
link('Feedback','Speed error/2')
record('Edge counter','count',[1160 635 1290 665])
record('Feedback','measured_rpm',[245 910 400 940])
record('Revolutions','turns',[1580 340 1700 370])
set_param(m,'ZoomFactor','FitSystem','SimulationCommand','update')
save_system(m)
    function put(path,name,pos,varargin)
        add_block(['simulink/' path],[m '/' name],'Position',pos,varargin{:})
    end
    function link(src,dst)
        add_line(m,[src '/1'],dst,'autorouting','on')
    end
    function record(src,name,pos)
        put('Sinks/To Workspace',name,pos,'VariableName',name,'SaveFormat','Timeseries',...
            'MaxDataPoints','inf','ShowName','off','SampleTime','-1')
        link(src,[name '/1'])
    end
end
