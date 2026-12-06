function p = first_order_pid_params()
%FIRST_ORDER_PID_PARAMS  Parameters of the synthetic first-order PID example.
%   Every value below is invented for this example. None of them describes a
%   real plant. Replace them with sourced values (or ASSUMPTION-nn entries)
%   before using the scripts for real work.
%
%   Plant:        G(s) = K / (tau*s + 1)
%   Controller:   C(s) = Kp + Ki/s + Kd*s/(Tf*s + 1)
%   Reference:    unit step applied at t = 0

    % Plant
    p.K   = 2.0;     % DC gain               [output unit / input unit]
    p.tau = 0.5;     % time constant         [s]

    % Design targets for the PI case (pole placement, see header of the analysis)
    p.wn   = 8.0;    % closed-loop natural frequency   [rad/s]
    p.zeta = 0.8;    % closed-loop damping ratio       [-]

    % Controller gains. With Kd = 0 the characteristic polynomial of the loop is
    %   tau*s^2 + (1 + K*Kp)*s + K*Ki  =  tau*(s^2 + 2*zeta*wn*s + wn^2)
    p.Kp = (2*p.zeta*p.wn*p.tau - 1) / p.K;   % proportional gain      [input unit / output unit]
    p.Ki = p.tau * p.wn^2 / p.K;              % integral gain         [input unit / (output unit * s)]
    p.Kd = 0.0;                               % derivative gain       [input unit * s / output unit]
    p.Tf = 0.01;                              % derivative filter time constant [s], used only if Kd > 0

    % Simulation
    p.tEnd = 2.0;    % horizon                [s]
    p.nGrid = 2001;  % samples on the comparison grid [-]
end
