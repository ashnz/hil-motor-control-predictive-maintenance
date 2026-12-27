function plot_pi_tests(dest,data)
f=figure('Visible','off','Position',[10 10 1250 970]); theme(f,'light')
guard=onCleanup(@()close(f));
layout=tiledlayout(3,2,'TileSpacing','compact','Padding','compact');
title(layout,'XD-3420   |   PI tuning and disturbance tests   /   Simulation')
panel('3000 rpm start',1:3,'speed_rpm','Speed (rpm)',[.08 .6],{'Initial','Balanced','Higher integral gain'})
yline(3000,':','HandleVisibility','off')
nexttile; hold on
draw(4,'reference_rpm'); draw(4,'speed_rpm');
finish('Command tracking','Speed (rpm)',[0 5],{'Target','Measured'})
panel('Recovery after unreachable 4000 rpm request',5:6,'speed_rpm','Speed (rpm)',[1.8 3.3],{'No protection','Back-calculation'})
yline(2000,':','HandleVisibility','off')
panel('Applied voltage during recovery',5:6,'voltage_V','Voltage (V)',[1.8 3.3],{'No protection','Back-calculation'})
panel('Opposing load from 2 to 3.5 s',7:8,'speed_rpm','Speed (rpm)',[1.8 4.3],{'Fixed voltage','Balanced PI'})
panel('Armature current under load',7:8,'current_A','Current (A)',[1.8 4.3],{'Fixed voltage','Balanced PI'})
exportgraphics(f,fullfile(dest,'comparison.png'),'Resolution',125);
    function panel(label,idx,field,unit,limits,names)
        nexttile; hold on
        for k=idx, draw(k,field); end
        finish(label,unit,limits,names)
    end
    function draw(k,field)
        sig=data{k}.(field);
        if strcmp(field,'reference_rpm')
            stairs(sig.Time,sig.Data,'--','LineWidth',1.7)
        else
            plot(sig.Time,sig.Data,'LineWidth',1.8)
        end
    end
    function finish(label,unit,limits,names)
        xlim(limits); title(label); grid on; ylabel(unit); xlabel('Time (s)')
        legend(names,'Location','best')
    end
end
