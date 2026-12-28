function [rpm,volts,pwm] = speed_tick(timer,target,enable)
%#codegen
% One 5 ms tick. Call disabled at boot and before re-arming.
persistent prev older integral pending
if isempty(prev)
    prev=uint16(0);older=uint16(0);integral=single(0);pending=single(0);
end
if ~enable || ~(target>0 && target<=4000)
    prev=timer;older=timer;integral=single(0);pending=single(0);
    rpm=single(0);volts=single(0);pwm=uint16(0);return
end
delta=int32(timer)-int32(older);
if delta>=32768
    delta=delta-65536;
elseif delta< -32768
    delta=delta+65536;
end
older=prev;prev=timer;
rpm=single(delta)*single(5.859375);
e=target-rpm;
raw=single(.0038)*e+integral;
limited=min(single(12),max(single(0),raw));
integral=integral+single(.005)*(single(.06)*e+single(40)*(limited-raw));
volts=pending;pending=limited;
pwm=uint16(volts*single(350));
end
