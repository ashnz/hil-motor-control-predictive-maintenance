function plot_digital(dest,traces)
f=figure('Visible','off','Position',[10 10 1250 900]);theme(f,'light')
guard=onCleanup(@()close(f));
layout=tiledlayout(3,2,'TileSpacing','compact','Padding','compact');
title(layout,'XD-3420   |   Sampled control and encoder feedback   /   Simulation')
panel(1:3,[.09 .45],'Startup',{'Continuous','Sampled ideal','Encoder 5 ms'})
panel([1 4 3 5],[1.99 2.32],'Load applied at 2 s',{'Continuous','1 ms','5 ms','10 ms'})
for k=7:8
    nexttile;hold on
    o=traces{k}; m=o.measured_rpm; s=o.speed_rpm;
    stairs(m.Time,m.Data,'LineWidth',1.25);plot(s.Time,s.Data,'LineWidth',1.6)
    xlim([4 4.12]); grid on; xlabel('Time (s)');ylabel('Speed (rpm)')
    legend('Count estimate','Shaft','Location','best')
    titles={'137 rpm   /   1024 counts per turn','137 rpm   /   100 counts per turn'};
    title(titles{k-6})
end
% Reconstruct illustrative A/B levels from unwrapped shaft angle. The
% controller uses exact cumulative counts, never this display time grid.
o=traces{7}; [t,k]=unique(o.turns.Time,'last'); p=o.turns.Data(k);
time=(4:.00001:4.005)'; q=floor(interp1(t,p,time)*1024);
A=ismember(mod(q,4),[1 2]); B=ismember(mod(q,4),[2 3]);
assert(all(abs(diff(q))<=1) && sum(abs(diff(double(A)))+abs(diff(double(B))))==q(end)-q(1))
writetable(table(time,q,A,B),fullfile(dest,'pulse_example.csv'))
nexttile; stairs(1000*(time-4),double(A)+2,'LineWidth',1.5);hold on
stairs(1000*(time-4),double(B),'LineWidth',1.5);ylim([-.3 3.3])
yticks([0 1 2 3]);yticklabels({'B 0','B 1','A 0','A 1'});grid on
xlabel('Elapsed time from 4 s (ms)');title('Example quadrature pulses from interpolated angle')
nexttile; c=o.count; stairs(c.Time(2:end),diff(c.Data),'LineWidth',1.4)
xlim([4 4.12]);grid on;ylabel('Edges per 5 ms'); xlabel('Window end (s)')
title('1024 counts per turn at 137 rpm')
exportgraphics(f,fullfile(dest,'digital.png'),'Resolution',120)
    function panel(index,limits,label,names)
        nexttile;hold on
        for j=index
            sig=traces{j}.speed_rpm;plot(sig.Time,sig.Data,'LineWidth',1.5)
        end
        grid on; xlim(limits);title(label);xlabel('Time (s)');ylabel('Shaft speed (rpm)')
        legend(names,'Location','best')
    end
end
