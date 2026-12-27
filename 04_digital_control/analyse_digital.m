function analyse_digital(dest)
load(fullfile(dest,'cases.mat'),'cases')
cases=[{'continuous',NaN,NaN,0,3000};cases];
rows={}; traces=cell(size(cases,1),1);
for j=1:size(cases,1)
    [name,Ts,N,use,r]=cases{j,:};
    d=load(fullfile(dest,[name '.mat']),'out'); o=d.out; traces{j}=o;
    [t,y]=series(o.speed_rpm);
    assert(t(end)==5 && all(o.voltage_V.Data>=0 & o.voltage_V.Data<=12))
    assert(max(o.reference_rpm.Data)==r)
    a=t>=.1 & t<2; b=t>=2 & t<3.5;
    if r~=3000, a=t>=.1; end
    settle=band(t(a),y(a),.1,r);
    dip=NaN; recovery=NaN; loaded=NaN;
    if r==3000
        assert(abs(min(o.load_Nm.Data)+.008)<1e-10)
        dip=min(y(b)); recovery=band(t(b),y(b),2,r);
        loaded=mean(interp1(t,y,3.4:.001:3.499));
    end
    grid=4:.0001:5; steady=interp1(t,y,grid);
    step=NaN; quant=NaN; ripple=NaN;
    if j>1
        [tc,c]=series(o.count); [tm,v]=series(o.measured_rpm);
        assert(numel(tc)==round(5/Ts)+1 && max(abs(diff(tc)-Ts))<1e-9)
        assert(numel(tm)==numel(tc) && max(abs(tc-tm))<1e-9)
        [ta,turns]=series(o.turns); pos=interp1(ta,turns,tc);
        assert(all(c==floor(c)) && max(abs(c-N*pos+.5))<.50001)
        if use, step=60/(N*Ts); end
        if use
            assert(max(abs(v-[0;diff(c)]*step))<1e-6)
            err=diff(c)*step-diff(pos)*60/Ts;
            assert(max(abs(err))<=step+1e-5)
            quant=sqrt(mean(err(tc(2:end)>=4).^2));
        else
            assert(max(abs(v-interp1(t,y,tm)))<.001)
        end
        w=v(tm>=4); ripple=max(w)-min(w);
        % Independently verify the held PI output at every controller tick.
        [tu,u]=series(o.voltage_V);
        assert(numel(tu)==numel(tm) && max(abs(tu-tm))<1e-9)
        e=r*(tm>=.1-1e-10)-v;
        integ=0; expected=zeros(size(e));
        for k=1:numel(e)
            raw=.0038*e(k)+integ;
            expected(k)=min(12,max(0,raw));
            integ=integ+Ts*(.06*e(k)+40*(expected(k)-raw));
        end
        [deviation,k]=max(abs(u-expected));
        fprintf('%s max voltage difference %g at %g s, expected %g observed %g, first positive %g s\n',name,deviation,tm(k),expected(k),u(k),tm(find(u>0,1)))
        assert(deviation<1e-5,'PI recurrence mismatch')
    end
    rows(end+1,:)={name,1000*Ts,N,r,step,settle,100*(max(y(a))/r-1),dip,recovery,loaded,...
        mean(steady),max(steady)-min(steady),ripple,quant,max(o.current_A.Data)};
end
M=cell2table(rows,'VariableNames',{'test','ms','counts_rev','target_rpm','rpm_per_count','settle_s','overshoot_pct','load_min_rpm','recover_s','loaded_rpm','mean_rpm','shaft_pp','feedback_pp','count_rmse_rpm','peak_A'});
disp(M);writetable(M,fullfile(dest,'metrics.csv'))
assert(abs(M.load_min_rpm(1)-2893.79)<.1 && abs(M.load_min_rpm(3)-M.load_min_rpm(end))<5)
assert(max(abs(M.mean_rpm-M.target_rpm))<2)
plot_digital(dest,traces)
end
function [t,y]=series(sig)
[t,k]=unique(sig.Time(:),'last'); y=double(sig.Data(:)); y=y(k);
end
function s=band(t,y,start,r)
k=find(abs(y-r)>.02*r,1,'last');
if isempty(k),s=0;elseif k==numel(t),s=NaN;else,s=t(k+1)-start;end
end
