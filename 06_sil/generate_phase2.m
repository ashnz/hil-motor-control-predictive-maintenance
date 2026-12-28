function generate_phase2
addpath(fullfile(pwd,'..','05_stm32_integration'))
cfg=coder.config('lib');cfg.GenCodeOnly=true;cfg.GenerateReport=false;
cfg.SupportNonFinite=false;
codegen('-config',cfg,'speed_tick','-args',{uint16(0),single(0),false},'-d','generated')
base=fullfile('..','04_digital_control','results','20261227_211229');
for label=["combined","slowCombined","overload"]
    d=load(fullfile(base,label+".mat"),'out');o=d.out;
    t=o.timer_count.Time(:);counts=o.timer_count.Data(:);
    target=3000*(t>=.1);
    if label=="slowCombined",target=137*(t>=.1);end
    if label=="overload",target=4000*(t>=.1)-2000*(t>=2);end
    assert(numel(t)==1001)
    clear speed_tick
    y=zeros(numel(t),3);
    for k=1:numel(t)
        [a,b,c]=speed_tick(uint16(counts(k)),single(target(k)),target(k)>0);
        y(k,:)=[double(a),double(b),double(c)];
    end
    orig=[o.measured_rpm.Data(:),o.voltage_V.Data(:)];
    disp(label);disp(max(abs(y(:,1:2)-orig)))
    writematrix([t,counts,target,orig,y],label+".csv")
end
end
