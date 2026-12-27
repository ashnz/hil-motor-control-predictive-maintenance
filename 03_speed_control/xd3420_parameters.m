% XD-3420 provisional case. Model Workspace source for XD3420_OpenLoop.
% Edit the inputs here, then reload the model workspace. SI unless stated.
% The supporting sources and their limitations are in parameter_notes.md.
Va = 12;                 % V, ideal terminal voltage
n0 = 3500;               % rpm, published no-load calibration speed
I0 = 0.31;               % A, published no-load calibration current
Istall_table = 3.1;      % A, disputed table value, never a driver rating
L = 1.339e-3;            % H, borrowed from another XD-3420 study
rotor_mass = 0.15;       % kg, illustrative rotating mass
rotor_radius = 0.015;    % m, illustrative effective radius
assert(all(isfinite([Va n0 I0 Istall_table L rotor_mass rotor_radius])) && ...
    all([Va n0 I0 L rotor_mass rotor_radius]>0) && Istall_table>I0);

omega0 = n0*2*pi/60;            % rad/s
R = Va/Istall_table;            % ohm, estimated effective resistance
Ke = (Va-R*I0)/omega0;          % V*s/rad, derived
Ke_rpm = Ke*2*pi/60;            % V/rpm, Simscape back-EMF input
Kt = Ke;                        % N*m/A, ideal SI coupling
J = 0.5*rotor_mass*rotor_radius^2; % kg*m^2, solid-cylinder scenario
B = Kt*I0/omega0;               % N*m*s/rad, fitted equivalent damping

% Analytical checks only. No independent validation or time simulation.
omega_ss = Kt*Va/(R*B+Kt*Ke);
rpm_ss = omega_ss*60/(2*pi);
current_ss = B*omega_ss/Kt;
tau_e = L/R;                    % s, armature with speed fixed
tau_m = J/(B+Kt*Ke/R);          % s, voltage-driven approximation ignoring L
pole_rates = roots([L*J R*J+L*B R*B+Kt*Ke]); % coupled system poles, 1/s
current_2400 = (Va-Ke_rpm*2400)/R; % A, compare with disputed 2.42 A
assert(all(real(pole_rates)<0) && abs(rpm_ss-n0)<1e-7);
assert(abs(current_ss-I0)<1e-9 && abs(Va-R*I0-Ke*omega0)<1e-9);
assert(abs(Va*I0-R*I0^2-B*omega0^2)<1e-8);
