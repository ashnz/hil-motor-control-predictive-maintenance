function create_validated
% Build from Part 1 without modifying it. Default is 2 ticks, 1 tick latency.
m='XD3420_Validated'; base='XD3420_Digital';
assert(~bdIsLoaded(base) && ~bdIsLoaded(m) && ~isfile([m '.slx']))
load_system(base); save_system(base,[m '.slx']);
guard=onCleanup(@()close_system(m,0)); load_system('simulink')
delete_line(m,'Edge counter/1','Previous count/1')
delete_line(m,'Edge counter/1','Delta counts/1')
delete_line(m,'Previous count/1','Delta counts/2')
delete_block([m '/Previous count'])
delete_line(m,'Delta counts/1','Encoder rpm/1')
delete_line(m,'Speed PI/1','0 to 12 V/1')
% Double precision on both sides of the subtraction. Wrap only at casts.
castBlock('Timer16','uint16',[1040 738 1100 772])
castBlock('Read timer','double',[945 738 1005 772])
set_param([m '/Delta counts'],'Position',[730 740 760 770])
add_block('simulink/Discrete/Delay',[m '/Window'],'DelayLength','2',...
    'InitialCondition','0','Position',[805 825 865 865],'Orientation','left')
castBlock('Signed delta','int16',[635 738 695 772])
castBlock('To double','double',[540 738 600 772])
set_param([m '/Encoder rpm'],'Gain','60/(1024*0.005*2)','Position',[340 725 475 785])
set_param([m '/Feedback'],'Position',[235 805 285 905])
set_param([m '/measured_rpm'],'Position',[50 935 195 965])
add_block('simulink/Discrete/Delay',[m '/Latency'],'DelayLength','1',...
    'InitialCondition','0','Position',[375 248 415 282],'NamePlacement','alternate')
add_block('simulink/Sinks/To Workspace',[m '/timer_count'],'VariableName','timer_count',...
    'SaveFormat','Timeseries','MaxDataPoints','inf','ShowName','off','Position',[837 645 955 675])
wire('Speed PI','Latency/1');wire('Latency','0 to 12 V/1')
wire('Edge counter','Timer16/1');wire('Timer16','Read timer/1')
wire('Read timer','timer_count/1');wire('Read timer','Window/1')
wire('Read timer','Delta counts/1');wire('Window','Delta counts/2')
wire('Delta counts','Signed delta/1');wire('Signed delta','To double/1')
wire('To double','Encoder rpm/1')
set_param(m,'ZoomFactor','FitSystem','SimulationCommand','update')
save_system(m)
    function castBlock(name,type,pos)
        add_block('simulink/Signal Attributes/Data Type Conversion',[m '/' name],...
            'OutDataTypeStr',type,'SaturateOnIntegerOverflow','off','Position',pos,'Orientation','left')
    end
    function wire(src,dst)
        add_line(m,[src '/1'],dst,'autorouting','on')
    end
end
