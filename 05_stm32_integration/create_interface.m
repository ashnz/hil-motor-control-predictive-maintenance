function create_interface
% Simulation only. Standalone 200 Hz subsystem for timer input and PWM output.
m='F446_Controller';assert(~bdIsLoaded(m) && ~isfile([m '.slx']))
load_system('simulink');new_system(m);guard=onCleanup(@()close_system(m,0));
set_param(m,'Solver','FixedStepDiscrete','FixedStep','0.005','StopTime','5','ReturnWorkspaceOutputs','on')
b=[m '/PI and encoder'];
add_block('simulink/User-Defined Functions/MATLAB Function',b,'Position',[310 95 525 275])
chart=find(sfroot,'-isa','Stateflow.EMChart','Path',b);
chart.Script=sprintf('function [rpm,volts,compare] = control(timer,target,enable)\n[rpm,volts,compare]=speed_tick(timer,target,enable);\nend');
inputs={'TIM4 count','Target rpm','Enable'};types={'uint16','single','boolean'};
outputs={'Measured rpm','Delayed volts','TIM1 compare'};
for k=1:3
    y=65*k+55;
    add_block('simulink/Sources/In1',[m '/' inputs{k}],'Position',[75 y 115 y+20],...
        'OutDataTypeStr',types{k},'SampleTime','0.005','Port',num2str(k))
    add_block('simulink/Sinks/Out1',[m '/' outputs{k}],'Position',[735 y 775 y+20],'Port',num2str(k))
    add_line(m,[inputs{k} '/1'],['PI and encoder/' num2str(k)],'autorouting','on')
    add_line(m,['PI and encoder/' num2str(k)],[outputs{k} '/1'],'autorouting','on')
end
set_param(m,'SaveFormat','Dataset','SaveOutput','on','OutputSaveName','yout')
set_param(m,'SimulationCommand','update')
save_system(m)
print(['-s' m],'-dpng','-r130','interface.png')
for label=["combined","slowCombined","overload"]
    a=readmatrix(fullfile('..','06_sil',label+".csv"));
    ds=Simulink.SimulationData.Dataset;
    channels={uint16(a(:,2)),single(a(:,3)),a(:,3)>0};
    for k=1:3
        sig=timeseries(channels{k},a(:,1)); sig=setinterpmethod(sig,'zoh');
        ds=ds.addElement(sig,inputs{k});
    end
    in=Simulink.SimulationInput(m);in=in.setExternalInput(ds);
    out=sim(in);
    for k=1:3
        vals=double(out.yout.getElement(k).Values.Data(:));
        diffmax=max(abs(vals-a(:,k+5)));
        fprintf('%s %s max difference %g\n',label,outputs{k},diffmax)
        assert(diffmax<1e-5)
    end
end
end
