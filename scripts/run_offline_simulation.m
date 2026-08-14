function results = run_offline_simulation(stopTime)
%RUN_OFFLINE_SIMULATION Run the hardware-independent NLADRC Simulink model.
%   RESULTS = RUN_OFFLINE_SIMULATION() runs 15 seconds of simulation.
%   RESULTS = RUN_OFFLINE_SIMULATION(STOPTIME) sets a different duration.

arguments
    stopTime (1,1) double {mustBePositive} = 15
end

repoRoot = fileparts(fileparts(mfilename("fullpath")));
modelPath = fullfile(repoRoot, "models", "simulation", ...
    "nladrc_flexible_link.slx");
assert(isfile(modelPath), "Offline Simulink model not found: %s", modelPath);

p = nladrc_parameters();
info = Simulink.MDLInfo(modelPath);
modelName = string(info.BlockDiagramName);
load_system(modelPath);
cleanup = onCleanup(@() closeLoadedModel(modelName));

simIn = Simulink.SimulationInput(modelName);
names = fieldnames(p.modelVariables);
for k = 1:numel(names)
    simIn = simIn.setVariable(names{k}, p.modelVariables.(names{k}));
end
simIn = simIn.setModelParameter( ...
    "StopTime", num2str(stopTime), ...
    "SimulationMode", "normal");

simOut = sim(simIn);
results = struct();
results.time = asColumn(readOutput(simOut, ["t", "tout"]));
results.reference = asColumn(readOutput(simOut, "ref"));
results.servo_angle = asColumn(readOutput(simOut, ...
    ["theta_simulink_sin", "theta"]));
results.deflection_angle = asColumn(readOutput(simOut, ...
    ["alpha_simulink_sin", "alpha"]));
results.parameters = p;

n = min([numel(results.time), numel(results.reference), ...
    numel(results.servo_angle), numel(results.deflection_angle)]);
assert(n > 1, "Simulation did not return the expected logged signals.");
results.time = results.time(1:n);
results.reference = results.reference(1:n);
results.servo_angle = results.servo_angle(1:n);
results.deflection_angle = results.deflection_angle(1:n);
end

function value = readOutput(simOut, candidates)
available = string(simOut.who);
for candidate = string(candidates)
    if any(available == candidate)
        value = simOut.get(candidate);
        return;
    end
end
error("Missing logged output. Expected one of: %s", ...
    strjoin(string(candidates), ", "));
end

function value = asColumn(value)
if isa(value, "timeseries")
    value = value.Data;
elseif isstruct(value) && isfield(value, "signals")
    value = value.signals.values;
end
value = squeeze(value);
if ismatrix(value) && size(value, 1) == 2 && size(value, 2) > 2
    value = value(2, :);
end
value = value(:);
end

function closeLoadedModel(modelName)
if bdIsLoaded(modelName)
    close_system(modelName, 0);
end
end
