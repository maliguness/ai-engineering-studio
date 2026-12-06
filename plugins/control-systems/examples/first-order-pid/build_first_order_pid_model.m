function modelFile = build_first_order_pid_model(outDir, modelName)
%BUILD_FIRST_ORDER_PID_MODEL  Build, save, reopen and simulate the example loop as a Simulink model.
%   Requires MATLAB and Simulink (base blocks only). The script writes one .slx file into
%   outDir. The .slx file is a generated artefact: keep it in your own work folder, not in
%   a public repository.
%
%   modelFile = build_first_order_pid_model(outDir, modelName)
%     outDir    folder for the model (default: current folder)
%     modelName valid MATLAB identifier (default: "first_order_pid_r01")
%
%   Implements the PI case of first_order_pid_params (Kd = 0):
%       Ref -> Err(+-) -> Kp ----------> Add(++) -> Plant -> Ylog
%                 ^   \--> Ki -> Int ---> Add          |
%                 \--------------------------------- feedback
%   The simulated output is compared with the state-space step response of
%   first_order_pid_analysis. The script refuses to overwrite an existing file; use a new
%   revision suffix (_r02, ...) for changes.

    arguments
        outDir (1,1) string = string(pwd)
        modelName (1,1) string = "first_order_pid_r01"
    end

    p = first_order_pid_params();
    assert(p.Kd == 0, "build_first_order_pid_model implements the PI case only (Kd must be 0).");

    mdl = char(modelName);
    if ~isvarname(mdl)
        error("build_first_order_pid_model:name", "Model name must be a valid MATLAB identifier.");
    end
    if bdIsLoaded(mdl)
        error("build_first_order_pid_model:loaded", "A model named %s is already loaded; close it first.", mdl);
    end
    if ~isfolder(outDir)
        mkdir(outDir);
    end
    modelFile = fullfile(char(outDir), [mdl '.slx']);
    if isfile(modelFile)
        error("build_first_order_pid_model:exists", "Refusing to overwrite %s. Use a new revision name.", modelFile);
    end

    % ---- build ------------------------------------------------------------------------------
    new_system(mdl);
    guard = onCleanup(@() closeIfLoaded(mdl));

    add_block('simulink/Sources/Step', [mdl '/Ref'], ...
        'Time', '0', 'Before', '0', 'After', '1', 'Position', [30 90 60 120]);
    add_block('simulink/Math Operations/Sum', [mdl '/Err'], ...
        'Inputs', '+-', 'Position', [110 90 130 130]);
    add_block('simulink/Math Operations/Gain', [mdl '/Kp'], ...
        'Gain', num2str(p.Kp, '%.15g'), 'Position', [180 60 220 90]);
    add_block('simulink/Math Operations/Gain', [mdl '/Ki'], ...
        'Gain', num2str(p.Ki, '%.15g'), 'Position', [180 130 220 160]);
    add_block('simulink/Continuous/Integrator', [mdl '/Int'], ...
        'Position', [250 130 280 160]);
    add_block('simulink/Math Operations/Sum', [mdl '/Add'], ...
        'Inputs', '++', 'Position', [320 90 340 130]);
    add_block('simulink/Continuous/Transfer Fcn', [mdl '/Plant'], ...
        'Numerator', sprintf('[%.15g]', p.K), 'Denominator', sprintf('[%.15g 1]', p.tau), ...
        'Position', [380 85 450 135]);
    add_block('simulink/Sinks/To Workspace', [mdl '/Ylog'], ...
        'VariableName', 'y_sl', 'SaveFormat', 'Array', 'MaxDataPoints', 'inf', ...
        'Position', [500 90 570 120]);

    add_line(mdl, 'Ref/1',   'Err/1');
    add_line(mdl, 'Err/1',   'Kp/1');
    add_line(mdl, 'Err/1',   'Ki/1');
    add_line(mdl, 'Ki/1',    'Int/1');
    add_line(mdl, 'Kp/1',    'Add/1');
    add_line(mdl, 'Int/1',   'Add/2');
    add_line(mdl, 'Add/1',   'Plant/1');
    add_line(mdl, 'Plant/1', 'Ylog/1');
    add_line(mdl, 'Plant/1', 'Err/2');          % feedback branch

    set_param(mdl, 'Solver', 'ode45', 'RelTol', '1e-9', 'AbsTol', '1e-12', ...
        'MaxStep', '1e-3', 'StopTime', num2str(p.tEnd, '%.15g'));

    save_system(mdl, modelFile);
    close_system(mdl, 0);

    % ---- reopen from disk and simulate the reopened file ---------------------------------------
    load_system(modelFile);
    out = sim(mdl);
    yModel = out.get('y_sl');
    tModel = out.get('tout');

    % ---- compare with the analytic/state-space result --------------------------------------------
    ref = first_order_pid_analysis();
    yRef = interp1(ref.t, ref.yExpm, tModel, 'linear');
    gap = max(abs(yModel - yRef));
    tol = 1e-3;
    if gap <= tol
        state = 'OK';
    else
        state = 'MISMATCH';
    end
    fprintf('Simulink vs state-space step response, max gap %.3e (tol %.1e): %s\n', gap, tol, state);
    fprintf('Model saved as %s\n', modelFile);
end

function closeIfLoaded(mdl)
    if bdIsLoaded(mdl)
        close_system(mdl, 0);
    end
end
