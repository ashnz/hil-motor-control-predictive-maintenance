function analyse_pi_tests(dest)
load(fullfile(dest,'cases.mat'),'cases')
rows={};
for j=1:size(cases,1)
    name=cases{j,1};
    d=load(fullfile(dest,[name '.mat']),'out'); o=d.out; data{j}=o;
    t=o.speed_rpm.Time(:); y=o.speed_rpm.Data(:);
    a=o.current_A.Data(:); v=o.voltage_V.Data(:);
    if j<=3
        assert(abs(y(end)-3000)<.05)
        rise=crossTime(t,y,2700)-crossTime(t,y,300);
        rows(end+1,:)={name,rise,settle(t,y,.1,3000),100*(max(y)/3000-1),max(a),max(v),y(end)};
    elseif j==4
        times=[.1 1.5 3 5]; targets=[1500 3000 2000];
        for k=1:3
            ix=t>=times(k) & t<times(k+1);
            z=y(ix); assert(abs(z(end)-targets(k))<.1)
            steps(k,:)=[times(k) targets(k) z(end) settle(t(ix),z,times(k),targets(k))];
        end
    elseif j<=6
        assert(max(v)>11.99 && abs(y(end)-2000)<.1)
        stress(j-4,:)=[max(o.controller_V.Data) max(y) settle(t,y,2,2000) y(end)];
    else
        pre=mean(y(t>1.9 & t<2)); during=mean(y(t>3.4 & t<3.5));
        ix=t>=2 & t<3.5;
        assert(abs(pre-3000)<.1 && min(o.load_Nm.Data)==-.008 && min(y(ix))<2990)
        loads(j-6,:)=[pre min(y(ix)) during settle(t(ix),y(ix),2,3000) max(y(t>=3.5)) y(end) mean(o.current_A.Data(o.current_A.Time>3.4 & o.current_A.Time<3.5))];
    end
end
T=cell2table(rows,'VariableNames',{'caseName','rise_s','settle_s','overshoot_pct','peak_A','peak_V','final_rpm'});
disp(T);writetable(T,fullfile(dest,'tuning.csv'))
report('commands',steps,{'time_s','target_rpm','final_rpm','settle_s'},1:0)
report('windup',stress,{'controller_peak_V','peak_rpm','recovery_s','final_rpm'},5:6)
report('disturbance',loads,{'pre_rpm','minimum_rpm','loaded_rpm','recovery_s','release_peak_rpm','final_rpm','loaded_A'},7:9)
assert(abs(T.rise_s(1)-.137637)<.001 && T.settle_s(2)<T.settle_s(1))
assert(stress(2,3)<stress(1,3) && stress(1,1)>12 && stress(2,1)<=12)
expected=fixedPrediction();
assert(abs(loads(1,3)-expected)<.1 && abs(loads(2,3)-3000)<.1)
assert(max(abs(loads(2,[2 3 5])-loads(3,[2 3 5])))<.5)
assert(max(abs(data{7}.voltage_V.Data-3000*12/3500))<1e-6)
plot_pi_tests(dest,data)
    function report(file,matrix,cols,index)
        tab=array2table(matrix,'VariableNames',cols);
        if ~isempty(index), tab=addvars(tab,cases(index,1),'Before',1,'NewVariableNames','caseName'); end
        disp(tab);writetable(tab,fullfile(dest,[file '.csv']))
    end
end
function expected=fixedPrediction()
xd3420_parameters
expected=3000-(60/(2*pi))*R*.008/(R*B+Kt*Ke);
end
function x=crossTime(t,y,level)
k=find(y>=level,1); x=interp1(y(k-1:k),t(k-1:k),level);
end
function s=settle(t,y,start,target)
k=find(t>=start & abs(y-target)>.02*target,1,'last');
if isempty(k), s=0; elseif k==numel(t), s=NaN;
else, s=t(k+1)-start; end
end
