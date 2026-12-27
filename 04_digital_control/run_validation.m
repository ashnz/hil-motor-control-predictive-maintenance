function dest=run_validation
% All cases use the saved digital speed loop, with temporary overrides.
m='XD3420_Validated';assert(~bdIsLoaded(m));load_system(m)
guard=onCleanup(@()close_system(m,0));
dest=fullfile('results',char(datetime('now','Format','yyyyMMdd_HHmmss')));
assert(~isfolder(dest));mkdir(dest);disp(dest)
print(['-s' m],'-dpng','-r100',fullfile(dest,'diagram.png'))
% name, speed, window length in ticks, command delay in ticks
cases={'base',3000,1,0
       'delay',3000,1,1
       'filter',3000,2,0
       'combined',3000,2,1
       'long',3000,4,1
       'slowBase',137,1,0
       'slowDelay',137,1,1
       'slowFilter',137,2,0
       'slowCombined',137,2,1
       'slowLong',137,4,1
       'refined',3000,2,1
       'overload',4000,2,1};
save(fullfile(dest,'cases.mat'),'cases')
for j=1:size(cases,1)
    [name,r,w,d]=cases{j,:};disp(name)
    in=Simulink.SimulationInput(m);
    in=in.setModelParameter('SimulationMode','normal','StopTime','5');
    if ~strcmp(name,'combined')
        in=in.setBlockParameter([m '/Window'],'DelayLength',num2str(w));
        in=in.setBlockParameter([m '/Latency'],'DelayLength',num2str(d));
        in=in.setBlockParameter([m '/Encoder rpm'],'Gain',sprintf('60/(1024*.005*%d)',w));
    end
    if r~=3000
        command='[0 0;0.1 137;5 137]';
        if r==4000, command='[0 0;0.1 4000;2 2000;5 2000]'; end
        in=in.setBlockParameter([m '/Target rpm'],'VariableName',command);
        in=in.setBlockParameter([m '/Torque Nm'],'VariableName','[0 0;5 0]');
    end
    if strcmp(name,'refined')
        in=in.setModelParameter('MaxStep','0.0002','RelTol','1e-8','AbsTol','1e-10');
    end
    out=sim(in);
    save(fullfile(dest,[name '.mat']),'out')
    fprintf('Final %.3f rpm, %d wraps\n',out.speed_rpm.Data(end),nnz(diff(out.timer_count.Data)<-32768))
end
analyse_validation(dest)
end
