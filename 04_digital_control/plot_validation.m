function plot_validation(dest,traces)
f=figure('Visible','off','Position',[20 20 1240 940]);theme(f,'light')
guard=onCleanup(@()close(f));
layout=tiledlayout(3,2,'TileSpacing','compact','Padding','compact');
title(layout,'XD-3420   |   Digital controller validation   /   5 ms update interval')
labels={'5 ms window','10 ms window','20 ms window'};
panel([7 9 10],'measured_rpm',[4 4.13],'Estimated speed at 137 rpm',labels)
panel([7 9 10],'speed_rpm',[4 4.13],'Actual simulated shaft at 137 rpm',labels)
panel([1 3 4],'speed_rpm',[.16 .45],'Effect of a one-tick command delay',{'5 ms window, no delay','10 ms window, no delay','10 ms window, delayed'})
panel([2 4 5],'speed_rpm',[1.99 2.29],'Opposing torque with command delay',labels)
o=traces{4};timer=o.timer_count; ix=find(diff(timer.Data)<-32768,1)+1;
limits=timer.Time(ix)+[-.03 .03];
nexttile;stairs(timer.Time,timer.Data,'LineWidth',1.7); grid on;xlim(limits)
xlabel('Time (s)');ylabel('Counter value');title('First 16-bit rollover')
panel(4,'measured_rpm',limits,'Speed across the same rollover',{'10 ms window, delayed'})
ylim([2950 3050])
exportgraphics(f,fullfile(dest,'validation.png'),'Resolution',120)
    function panel(idx,field,limits,label,names)
        nexttile;hold on
        for j=idx
            sig=traces{j}.(field);
            if strcmp(field,'speed_rpm')
                plot(sig.Time,sig.Data,'LineWidth',1.6)
            else
                stairs(sig.Time,sig.Data,'LineWidth',1.5)
            end
        end
        grid on; xlim(limits);xlabel('Time (s)');ylabel('Speed (rpm)')
        title(label);legend(names,'Location','best')
    end
end
