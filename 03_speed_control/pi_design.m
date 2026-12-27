function design = pi_design
% Unloaded plant, input V and output rpm. No toolbox beyond MATLAB needed.
xd3420_parameters;
design.num = (60/(2*pi))*Kt;
design.den = [L*J R*J+L*B R*B+Kt*Ke];
design.K = design.num/design.den(3);
% For G ~= K/(tau_m*s+1), set the closed-loop pole pair by matching
% tau_m*s^2 + (1+K*Kp)*s + K*Ki to the desired second order polynomial.
design.zeta = 0.8;
design.wn = 14.7; % rad/s, near the mechanical pole, far below electrical pole
design.Kp_calc = (2*design.zeta*design.wn*tau_m-1)/design.K;
design.Ki_calc = tau_m*design.wn^2/design.K;
% Round to the preselected trial pair. No tuning against the observed trace.
design.Kp = round(design.Kp_calc,3);
design.Ki = round(design.Ki_calc,2);
assert(design.Kp==0.002 && design.Ki==0.05,'Review the changed plant before building');
design.poles = roots([design.den 0]+design.num*[0 0 design.Kp design.Ki]);
design.zero = -design.Ki/design.Kp;
design.hold_V = 3000/design.K;
design.hold_A = B*(3000*2*pi/60)/Kt;
assert(all(real(design.poles)<0) && design.hold_V<12);
end
