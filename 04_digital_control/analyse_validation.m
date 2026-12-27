function analyse_validation(dest)
load(fullfile(dest,'cases.mat'),'cases')
rows={}; traces=cell(size(cases,1),1); Ts=.005;
for j=1:size(cases,1)
    [name,r,w,d]=cases{j,:};
    file=load(fullfile(dest,[name '.mat']),'out'); o=file.out;traces{j}=o;
    [t,y]=series(o.speed_rpm);assert(t(end)==5)
    tick=(0:1000)'*Ts;
    c=sample(o.count,tick); timer=sample(o.timer_count,tick);
    v=sample(o.measured_rpm,tick); u=sample(o.voltage_V,tick);
    ctrl=sample(o.controller_V,tick);
    assert(isequal(timer,mod(c,65536)))
    wraps=nnz(abs(diff(timer))>32768);
    if r>=3000, assert(wraps>=3); end
    % Compare against true unwrapped travel across the entire window.
    delta=c-[zeros(w,1);c(1:end-w)];
    assert(max(abs(delta))<32768)
    assert(max(abs(v-delta*60/(1024*w*Ts)))<1e-8)
    ref=r*(tick>=.1); final=r;
    if r==4000, ref(tick>=2)=2000; final=2000; end
    I=0; cmd=zeros(size(tick));
    for k=1:length(tick)
        err=ref(k)-v(k); raw=.0038*err+I;
        cmd(k)=min(12,max(0,raw));
        I=I+Ts*(.06*err+40*(cmd(k)-raw));
    end
    assert(max(abs(ctrl-cmd))<1e-6)
    assert(max(abs(u-[zeros(d,1);cmd(1:end-d)]))<1e-6 && all(u>=0 & u<=12))
    ix=t>=.1 & t<2; settle=band(t(ix),y(ix),.1,r);
    over=100*max(0,max(y(ix))/r-1);
    dip=NaN; recover=NaN; release=NaN; loaded=NaN;
    if r==3000
        assert(min(o.load_Nm.Data)==-.008)
        ix=t>=2 & t<3.5;
        dip=min(y(ix));recover=band(t(ix),y(ix),2,r);
        release=max(y(t>=3.5));loaded=mean(interp1(t,y,3.4:.001:3.499));
        assert(isfinite(recover) && abs(loaded-r)<1)
    elseif r==4000
        ix=t>=2;recover=band(t(ix),y(ix),2,final);
        assert(isfinite(recover) && max(u)==12)
        settle=NaN;over=NaN;
    end
    s=interp1(t,y,4:.0001:5); m=v(tick>=4);
    assert(abs(mean(s)-final)<.5)
    rows(end+1,:)={name,r,w*5,d*5,wraps,settle,over,dip,recover,loaded,release,mean(s),...
        max(s)-min(s),max(m)-min(m),max(o.current_A.Data)};
end
M=cell2table(rows,'VariableNames',{'test','command_rpm','window_ms','delay_ms','wraps','settle_s',...
    'overshoot_pct','minimum_rpm','recovery_s','loaded_rpm','release_rpm','mean_rpm','shaft_pp','feedback_pp','peak_A'});
writetable(M,fullfile(dest,'validation.csv'));disp(M)
assert(abs(M.minimum_rpm(1)-2887.37)<.2)
assert(abs(M.minimum_rpm(4)-M.minimum_rpm(11))<1)
assert(M.feedback_pp(9)<M.feedback_pp(7))
plot_validation(dest,traces)
end
function [t,y]=series(sig)
[t,k]=unique(sig.Time(:),'last');y=double(sig.Data(:));y=y(k);
end
function y=sample(sig,tick)
[t,y]=series(sig);assert(numel(t)==numel(tick) && max(abs(t-tick))<1e-9)
end
function result=band(t,y,start,r)
k=find(abs(y-r)>.02*r,1,'last');result=NaN;
if isempty(k),result=0;elseif t(end)-t(k)>.05,result=t(k+1)-start;end
end
