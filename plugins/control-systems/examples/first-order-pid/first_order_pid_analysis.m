function res = first_order_pid_analysis()
%FIRST_ORDER_PID_ANALYSIS  Closed-loop analysis of a PID loop around a first-order plant.
%   Uses base MATLAB only (no toolbox functions).
%
%   Loop (reference r, error e = r - y, plant output y):
%       u  = Kp*e + Ki*xi + Kd/Tf*(e - xf)     xi' = e,   xf' = (e - xf)/Tf
%       y' = (-y + K*u) / tau
%   State vector x = [y; xi; xf].
%
%   Evidence kept apart:
%     (a) analytic   : closed-loop polynomial from transfer-function algebra,
%                      and, for Kd = 0, the pole-placement targets wn and zeta
%     (b) method 1   : state-space step response through expm
%     (c) method 2   : direct integration of the loop equations with ode45
%   The comparison of (b) and (c) and of eig(A) with roots(polynomial) are the cross-checks.
%
%   Output: struct with poles, response samples, metrics and check results.
%   Status words printed: OK / MISMATCH. These are self-checks of this script,
%   not an independent review.

    p = first_order_pid_params();

    % ---- (a) analytic: characteristic polynomial from transfer functions -------------------
    % C = Nc/Dc with Dc = s*(Tf*s + 1), G = K/(tau*s + 1); T = K*Nc / (Dc*(tau*s+1) + K*Nc)
    Nc = [p.Kp*p.Tf + p.Kd,  p.Kp + p.Ki*p.Tf,  p.Ki];
    Dc = [p.Tf, 1, 0];
    charPoly = conv(Dc, [p.tau, 1]) + [0, p.K*Nc];
    polesPoly = roots(charPoly);

    % ---- state-space matrices of the same loop ---------------------------------------------
    Cs = p.Kp + p.Kd/p.Tf;                       % effective proportional gain acting on e
    A = [ -(1 + p.K*Cs)/p.tau,   p.K*p.Ki/p.tau,   -p.K*p.Kd/(p.tau*p.Tf);
          -1,                    0,                 0;
          -1/p.Tf,               0,                -1/p.Tf ];
    B = [ p.K*Cs/p.tau; 1; 1/p.Tf ];
    polesA = eig(A);

    poleGap = max(arrayfun(@(z) min(abs(z - polesPoly)), polesA));
    isStable = all(real(polesA) < 0);

    % ---- (b) step response by matrix exponential -------------------------------------------
    if rcond(A) < 1e-12
        error("first_order_pid_analysis:singular", "State matrix is singular; the closed-form step response is not available.");
    end
    t = linspace(0, p.tEnd, p.nGrid).';
    yExpm = zeros(size(t));
    for k = 1:numel(t)
        xk = A \ ((expm(A*t(k)) - eye(3)) * B);   % x(t) for r = 1, x(0) = 0
        yExpm(k) = xk(1);
    end

    % ---- (c) step response by direct integration of the loop equations ---------------------
    opts = odeset('RelTol', 1e-9, 'AbsTol', 1e-12);
    [~, xOde] = ode45(@(~, x) loopRhs(x, 1, p), t, zeros(3, 1), opts);
    yOde = xOde(:, 1);
    methodGap = max(abs(yExpm - yOde));

    % ---- metrics from method 1 --------------------------------------------------------------
    yFinalTarget = 1;                              % closed-loop DC gain is 1 when Ki ~= 0
    steadyStateError = abs(yExpm(end) - yFinalTarget);
    overshootPercent = max(0, (max(yExpm) - yFinalTarget) / yFinalTarget * 100);
    i10 = find(yExpm >= 0.1*yFinalTarget, 1, 'first');
    i90 = find(yExpm >= 0.9*yFinalTarget, 1, 'first');
    if isempty(i10) || isempty(i90)
        riseTime = NaN;                            % response never reaches 90 % inside the horizon
    else
        riseTime = t(i90) - t(i10);
    end
    iOut = find(abs(yExpm - yFinalTarget) > 0.02*yFinalTarget, 1, 'last');
    if isempty(iOut)
        settlingTime = 0;
    elseif iOut == numel(t)
        settlingTime = NaN;                        % not settled inside the horizon
    else
        settlingTime = t(iOut + 1);
    end

    % ---- design check for the PI case (Kd = 0): poles must match the targets ---------------
    designGap = NaN;
    if p.Kd == 0
        piPoles = roots([p.tau, 1 + p.K*p.Kp, p.K*p.Ki]);
        targetPoles = roots([1, 2*p.zeta*p.wn, p.wn^2]);
        designGap = max(arrayfun(@(z) min(abs(z - targetPoles)), piPoles));
    end

    % ---- tolerances and verdicts ------------------------------------------------------------
    tolPole   = 1e-8 * max(1, max(abs(polesA)));
    tolMethod = 1e-6;
    tolSteady = 1e-3;
    checks = struct( ...
        'stable',        isStable, ...
        'polesAgree',    poleGap <= tolPole, ...
        'methodsAgree',  methodGap <= tolMethod, ...
        'steadyStateOk', steadyStateError <= tolSteady, ...
        'designOk',      isnan(designGap) || designGap <= 1e-9);

    res = struct('params', p, 'charPoly', charPoly, 'polesPoly', polesPoly, 'polesA', polesA, ...
                 'poleGap', poleGap, 't', t, 'yExpm', yExpm, 'yOde', yOde, 'methodGap', methodGap, ...
                 'steadyStateError', steadyStateError, 'overshootPercent', overshootPercent, ...
                 'riseTime', riseTime, 'settlingTime', settlingTime, 'designGap', designGap, ...
                 'checks', checks);

    % ---- report -----------------------------------------------------------------------------
    fprintf('Closed-loop poles (eig of A):\n');
    for k = 1:numel(polesA)
        fprintf('  % .6f %+.6fi\n', real(polesA(k)), imag(polesA(k)));
    end
    fprintf('Stable: %s\n', verdict(isStable));
    fprintf('Poles from polynomial vs eig(A), max gap %.3e (tol %.1e): %s\n', poleGap, tolPole, verdict(checks.polesAgree));
    fprintf('expm vs ode45 step response, max gap %.3e (tol %.1e): %s\n', methodGap, tolMethod, verdict(checks.methodsAgree));
    fprintf('Steady-state error at t = %.3g s: %.3e (tol %.1e): %s\n', p.tEnd, steadyStateError, tolSteady, verdict(checks.steadyStateOk));
    fprintf('Overshoot %.2f %%, 10-90 %% rise time %.4f s, 2 %% settling time %.4f s\n', overshootPercent, riseTime, settlingTime);
    if ~isnan(designGap)
        fprintf('PI pole-placement targets, max gap %.3e: %s\n', designGap, verdict(checks.designOk));
    end
end

function dx = loopRhs(x, r, p)
%LOOPRHS  Right-hand side of the loop equations, written directly (not through A and B).
    y = x(1);  xi = x(2);  xf = x(3);
    e = r - y;
    u = p.Kp*e + p.Ki*xi + (p.Kd/p.Tf)*(e - xf);
    dx = [ (-y + p.K*u) / p.tau;
           e;
           (e - xf) / p.Tf ];
end

function s = verdict(tf)
    if tf
        s = 'OK';
    else
        s = 'MISMATCH';
    end
end
