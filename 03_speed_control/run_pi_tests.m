function dest=run_pi_tests
m='XD3420_PI_Tests'; assert(~bdIsLoaded(m)); load_system(m)
guard=onCleanup(@()close_system(m,0));
dest=fullfile('results',char(datetime('now','Format','yyyyMMdd_HHmmss')));
assert(~isfolder(dest)); mkdir(dest); disp(dest)
print(['-s' m],'-dpng','-r100',fullfile(dest,'diagram.png'))
step='[0 0;0.1 3000;5 3000]';
profile='[0 0;0.1 1500;1.5 3000;3 2000;5 2000]';
stress='[0 0;0.1 4000;2 2000;5 2000]';
idle='[0 0;5 0]'; loadCase='[0 0;2 -0.008;3.5 0;5 0]';
% Name, Kp, Ki, back-calculation, command, shaft torque, integral initial voltage
cases={
'initial',.002,.05,false,step,idle,0
'balanced',.0038,.06,true,step,idle,0
'fast',.0038,.08,true,step,idle,0
'changes',.0038,.06,true,profile,idle,0
'unprotected',.0038,.06,false,stress,idle,0
'protected',.0038,.06,true,stress,idle,0
'fixed',0,0,false,step,loadCase,3000*12/3500
'feedback',.0038,.06,true,step,loadCase,0
'refined',.0038,.06,true,step,loadCase,0};
save(fullfile(dest,'cases.mat'),'cases');
for j=1:size(cases,1)
    [name,kp,ki,aw,r,q,ic]=cases{j,:}; disp(name)
    in=Simulink.SimulationInput(m);
    in=in.setModelParameter('SimulationMode','normal','StopTime','5');
    if strcmp(name,'refined')
        in=in.setModelParameter('MaxStep','0.0002','RelTol','1e-8','AbsTol','1e-10');
    end
    b=[m '/Speed PI'];
    in=in.setBlockParameter(b,'P',num2str(kp));
    in=in.setBlockParameter(b,'I',num2str(ki));
    in=in.setBlockParameter(b,'InitialConditionForIntegrator',num2str(ic,17));
    if ~aw
        in=in.setBlockParameter(b,'AntiWindupMode','none');
        in=in.setBlockParameter(b,'LimitOutput','off');
    end
    in=in.setBlockParameter([m '/Target rpm'],'VariableName',r);
    in=in.setBlockParameter([m '/Torque Nm'],'VariableName',q);
    out=sim(in);
    save(fullfile(dest,[name '.mat']),'out');
    assert(out.speed_rpm.Time(end)==5 && all(out.voltage_V.Data>=0 & out.voltage_V.Data<=12))
    fprintf('Peak %.3f rpm, final %.3f rpm, peak %.4f A\n',max(out.speed_rpm.Data),out.speed_rpm.Data(end),max(out.current_A.Data))
end
analyse_pi_tests(dest)
end
