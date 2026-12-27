function run_stage3
g=pi_design; disp(g)
dest=fullfile('results',char(datetime('now','Format','yyyyMMdd_HHmmss')));
assert(~isfolder(dest)); mkdir(dest); disp(dest)
m='XD3420_SourceCheck';
assert(~bdIsLoaded(m)); load_system(m)
guard=onCleanup(@()close_system('XD3420_SourceCheck',0));
fixed=sim(m,'SimulationMode','normal','StopTime','5');
save(fullfile(dest,'source.mat'),'fixed');
assert(all(fixed.voltage_V.Data==12));
base=fullfile('..','02_motor_modelling','results','20261227_203401','baseline.mat');
if isfile(base)
    b=load(base,'speed_rpm','current_A');
    assert(abs(max(fixed.current_A.Data)-max(b.current_A.Data))<1e-4);
    assert(abs(fixed.speed_rpm.Data(end)-b.speed_rpm.Data(end))<0.01);
end
fprintf('Source %.8f rpm %.8f A peak %.8f A\n',fixed.speed_rpm.Data(end),fixed.current_A.Data(end),max(fixed.current_A.Data));
assert(abs(fixed.speed_rpm.Data(end)-3500)<0.01 && abs(fixed.current_A.Data(end)-.31)<1e-5 && abs(max(fixed.current_A.Data)-3.037393)<.001)
clear guard
m='XD3420_PI';
assert(~bdIsLoaded(m)); load_system(m)
guard=onCleanup(@()close_system('XD3420_PI',0));
assert(strcmp(get_param([m '/Speed error'],'Inputs'),'|+-'))
check('Target rpm','Speed error',1); check('RPM','Speed error',2)
check('Speed error','Speed PI',1); check('Speed PI','0 to 12 V',1)
check('0 to 12 V','Volts',1); check('Target rpm','Motor speed',1); check('RPM','Motor speed',2)
assert(strcmp(get_param([m '/Volts'],'Unit'),'V') && strcmp(get_param([m '/RPM'],'Unit'),'rpm'))
assert(strcmp(get_param([m '/Speed PI'],'Controller'),'PI'))
assert(str2double(get_param([m '/Speed PI'],'P'))==g.Kp && str2double(get_param([m '/Speed PI'],'I'))==g.Ki)
out=sim(m,'SimulationMode','normal','StopTime','5');
save(fullfile(dest,'pi.mat'),'out','g');
print(['-s' m],'-dpng','-r100',fullfile(dest,'diagram.png'))
analyse_stage3(dest);
    function check(src,dst,k)
        p=get_param([m '/' dst],'PortHandles');
        line=get_param(p.Inport(k),'Line');
        assert(get_param(line,'SrcBlockHandle')==get_param([m '/' src],'Handle'))
    end
end
