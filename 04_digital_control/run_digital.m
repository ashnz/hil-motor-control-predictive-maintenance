function dest=run_digital
% Run the continuous baseline first, then the saved sampled model.
dest=fullfile('results',char(datetime('now','Format','yyyyMMdd_HHmmss')));
assert(~isfolder(dest)); mkdir(dest);disp(dest)
base='XD3420_PI_Tests'; m='XD3420_Digital';
assert(~bdIsLoaded(base) && ~bdIsLoaded(m))
load_system(fullfile('..','03_speed_control',[base '.slx']))
guard=onCleanup(@()close_system(base,0));
out=sim(base,'StopTime','5','SimulationMode','normal');
save(fullfile(dest,'continuous.mat'),'out')
clear guard
load_system(m); guard=onCleanup(@()close_system(m,0));
print(['-s' m],'-dpng','-r100',fullfile(dest,'diagram.png'))
% label, sample seconds, decoded counts/revolution, use encoder, target rpm
cases={'ideal5',.005,1024,0,3000
       'encoder5',.005,1024,1,3000
       'encoder1',.001,1024,1,3000
       'encoder10',.010,1024,1,3000
       'coarse5',.005,100,1,3000
       'low5',.005,1024,1,137
       'lowCoarse5',.005,100,1,137
       'refined5',.005,1024,1,3000};
save(fullfile(dest,'cases.mat'),'cases')
for j=1:size(cases,1)
    [name,Ts,N,use,target]=cases{j,:};disp(name)
    in=Simulink.SimulationInput(m);
    in=in.setModelParameter('StopTime','5','SimulationMode','normal');
    for n={'Reference ZOH','Sample angle','Previous count','Sample speed','Speed PI'}
        in=in.setBlockParameter([m '/' n{1}],'SampleTime',num2str(Ts));
    end
    in=in.setBlockParameter([m '/Use encoder'],'Value',num2str(use));
    in=in.setBlockParameter([m '/Counts per rev'],'Gain',num2str(N));
    in=in.setBlockParameter([m '/Encoder rpm'],'Gain',sprintf('60/(%d*%g)',N,Ts));
    if target~=3000
        in=in.setBlockParameter([m '/Target rpm'],'VariableName',sprintf('[0 0;0.1 %d;5 %d]',target,target));
        in=in.setBlockParameter([m '/Torque Nm'],'VariableName','[0 0;5 0]');
    end
    if strcmp(name,'refined5')
        in=in.setModelParameter('MaxStep','0.0002','RelTol','1e-8','AbsTol','1e-10');
    end
    out=sim(in);
    save(fullfile(dest,[name '.mat']),'out')
    fprintf('Final %.3f rpm, peak %.3f A, measured samples %d\n',out.speed_rpm.Data(end),max(out.current_A.Data),numel(out.measured_rpm.Time))
end
analyse_digital(dest)
end
