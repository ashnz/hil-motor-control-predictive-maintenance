function analyse_stage3(dest)
load(fullfile(dest,'pi.mat'),'out','g');
s=out.speed_rpm; a=out.current_A; v=out.voltage_V;
r=out.reference_rpm; u=out.raw_voltage_V;
t=s.Time(:); y=s.Data(:); t0=.1; ref=3000;
assert(t(end)==5 && max(abs(y(t<t0)))<1e-5 && r.Data(end)==ref)
assert(all(v.Data>=0 & v.Data<=12))
k=find(u.Data>1,1); first_V=u.Data(k);
assert(abs(u.Time(k)-t0)<1e-5 && abs(first_V-6)<.01)
final_rpm=average(s); error_rpm=ref-final_rpm;
final_A=average(a); final_V=average(v);
assert(abs(error_rpm)<.1 && abs(final_V-g.hold_V)<.001 && abs(final_A-g.hold_A)<.001)
rise_s=crossing(.9*ref)-crossing(.1*ref);
k=find(abs(y-ref)>.02*ref,1,'last');
settle_s=NaN;
if k<numel(y), settle_s=between(k,ref+sign(y(k)-ref)*.02*ref)-t0; end
[peak_rpm,k]=max(y); speed_peak_s=t(k)-t0;
overshoot_pct=100*max(0,peak_rpm/ref-1);
[peak_A,k]=max(a.Data); current_peak_s=a.Time(k)-t0;
requested_V=max(u.Data); peak_V=max(v.Data);
dt=diff(max(v.Time(:),t0)); w=v.Data(:);
dt(dt<1e-12)=0; % ignore roundoff at the step timestamp
upper_s=sum(dt(w(1:end-1)>=12-1e-9)); lower_s=sum(dt(w(1:end-1)<=1e-9));
metrics=table(final_rpm,error_rpm,rise_s,settle_s,peak_rpm,speed_peak_s,overshoot_pct,first_V,requested_V,peak_V,final_V,upper_s,lower_s,peak_A,current_peak_s,final_A);
disp(metrics); writetable(metrics,fullfile(dest,'metrics.csv'))
f=figure('Visible','off','Position',[50 50 1150 800]); theme(f,'light')
guard=onCleanup(@()close(f));
layout=tiledlayout(3,2,'TileSpacing','compact');
title(layout,'XD-3420   |   First PI simulation   /   No external torque')
for col=1:2
    stop=[.8 5]; limits=[0 stop(col)];
    nexttile(col); plot(t,y,'LineWidth',1.8); hold on
    stairs(r.Time,r.Data,'--','LineWidth',1.3); yline([2940 3060],':');
    ylabel('Speed (rpm)'); legend('Shaft','Command','Location','southeast')
    grid on; xlim(limits); ylim([0 3500])
    nexttile(col+2); plot(v.Time,v.Data,'LineWidth',2); hold on
    plot(u.Time,u.Data,'--','LineWidth',1); yline(12,':','12 V limit');
    ylabel('Voltage (V)'); ylim([0 13]); grid on; xlim(limits)
    legend('Applied','PI request','Location','southeast')
    nexttile(col+4); plot(a.Time,a.Data,'LineWidth',1.6,'Color',[.02 .45 .33])
    ylabel('Current (A)'); xlabel('Simulation time (s)'); grid on; xlim(limits)
end
exportgraphics(f,fullfile(dest,'response.png'),'Resolution',130)
    function value=average(sig)
        idx=sig.Time>=4.5; times=sig.Time(idx);
        value=trapz(times,sig.Data(idx))/(times(end)-times(1));
    end
    function time=crossing(level)
        j=find(y>=level,1);
        if isempty(j), time=NaN; else, time=between(j-1,level); end
    end
    function time=between(j,level)
        time=t(j)+(level-y(j))*diff(t(j:j+1))/diff(y(j:j+1));
    end
end
