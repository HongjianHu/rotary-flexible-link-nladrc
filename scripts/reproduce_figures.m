function reproduce_figures()
%REPRODUCE_FIGURES Regenerate README figures from retained experiment data.

repoRoot = fileparts(fileparts(mfilename("fullpath")));
dataRoot = fullfile(repoRoot, "data", "experimental");
outputDir = fullfile(repoRoot, "assets", "results");
if ~isfolder(outputDir)
    mkdir(outputDir);
end

squareN = loadScenario(fullfile(dataRoot, "square_tracking_nladrc"), true);
sineN = loadScenario(fullfile(dataRoot, "sine_tracking_nladrc"), true);
squareP = loadScenario(fullfile(dataRoot, "square_tracking_pid"), false);
stepN = loadScenario(fullfile(dataRoot, "step_disturbance_nladrc"), false);
stepP = loadScenario(fullfile(dataRoot, "step_disturbance_pid"), false);
sineD = loadScenario(fullfile(dataRoot, "sine_disturbance_nladrc"), false);

makeTrackingFigure(squareN, fullfile(outputDir, "square_tracking.png"), ...
    "Square-wave tracking");
makeTrackingFigure(sineN, fullfile(outputDir, "sine_tracking.png"), ...
    "Sinusoidal tracking");
makeComparisonFigure(squareN, squareP, ...
    fullfile(outputDir, "pid_comparison.png"));
makeDisturbanceFigure(stepN, stepP, sineD, ...
    fullfile(outputDir, "disturbance_rejection.png"));

fprintf("Generated result figures in %s\n", outputDir);
end

function scenario = loadScenario(path, includeTheory)
scenario.reference = loadSignal(fullfile(path, "reference.mat"));
scenario.theta = loadSignal(fullfile(path, "measured_theta.mat"));
scenario.alpha = loadSignal(fullfile(path, "measured_alpha.mat"));
voltagePath = fullfile(path, "control_voltage.mat");
if isfile(voltagePath)
    scenario.voltage = loadSignal(voltagePath);
else
    scenario.voltage = [];
end
if includeTheory
    scenario.theoryTheta = loadSignal(fullfile(path, "theory_theta.mat"));
    scenario.theoryAlpha = loadSignal(fullfile(path, "theory_alpha.mat"));
else
    scenario.theoryTheta = [];
    scenario.theoryAlpha = [];
end
end

function signal = loadSignal(path)
loaded = load(path);
names = fieldnames(loaded);
raw = loaded.(names{1});
if isvector(raw)
    signal.time = [];
    signal.value = raw(:);
else
    signal.time = raw(1, :).';
    signal.value = raw(2, :).';
end
end

function makeTrackingFigure(s, path, figureTitle)
t = s.theta.time;
reference = aligned(s.reference.value, t);
theta = aligned(s.theta.value, t);
alpha = aligned(s.alpha.value, t);
theoryTheta = aligned(s.theoryTheta.value, t);
theoryAlpha = aligned(s.theoryAlpha.value, t);

fig = figure("Visible", "off", "Color", "white", ...
    "Position", [100, 100, 1100, 700]);
layout = tiledlayout(fig, 2, 1, "TileSpacing", "compact", ...
    "Padding", "compact");
title(layout, figureTitle, "FontWeight", "bold");

nexttile;
plot(t, reference, "r--", "LineWidth", 1.4); hold on;
plot(t, theta, "b", "LineWidth", 1.3);
plot(t, theoryTheta, "Color", [0.15, 0.60, 0.25], "LineWidth", 1.0);
ylabel("Servo angle (deg)");
legend("Reference", "Experiment", "Simulation", "Location", "best");
grid on; box on;

nexttile;
plot(t, alpha, "b", "LineWidth", 1.3); hold on;
plot(t, theoryAlpha, "Color", [0.15, 0.60, 0.25], "LineWidth", 1.0);
xlabel("Time (s)"); ylabel("Link deflection (deg)");
legend("Experiment", "Simulation", "Location", "best");
grid on; box on;

exportgraphics(fig, path, "Resolution", 180);
close(fig);
end

function makeComparisonFigure(nladrc, pid, path)
t = nladrc.theta.time;
reference = aligned(nladrc.reference.value, t);
nTheta = aligned(nladrc.theta.value, t);
nAlpha = aligned(nladrc.alpha.value, t);
pTheta = aligned(pid.theta.value, t);
pAlpha = aligned(pid.alpha.value, t);

fig = figure("Visible", "off", "Color", "white", ...
    "Position", [100, 100, 1100, 700]);
layout = tiledlayout(fig, 2, 1, "TileSpacing", "compact", ...
    "Padding", "compact");
title(layout, "NLADRC and PID comparison", "FontWeight", "bold");

nexttile;
plot(t, reference, "r--", "LineWidth", 1.4); hold on;
plot(t, nTheta, "b", "LineWidth", 1.3);
plot(t, pTheta, "Color", [0.15, 0.60, 0.25], "LineWidth", 1.0);
ylabel("Servo angle (deg)");
legend("Reference", "NLADRC", "PID", "Location", "best");
grid on; box on;

nexttile;
plot(t, nAlpha, "b", "LineWidth", 1.3); hold on;
plot(t, pAlpha, "Color", [0.15, 0.60, 0.25], "LineWidth", 1.0);
xlabel("Time (s)"); ylabel("Link deflection (deg)");
legend("NLADRC", "PID", "Location", "best");
grid on; box on;

exportgraphics(fig, path, "Resolution", 180);
close(fig);
end

function makeDisturbanceFigure(nladrc, pid, sinusoidal, path)
t = nladrc.alpha.time;
nAlpha = aligned(nladrc.alpha.value, t);
pAlpha = aligned(pid.alpha.value, t);
sinTime = sinusoidal.alpha.time;
sinAlpha = sinusoidal.alpha.value;

fig = figure("Visible", "off", "Color", "white", ...
    "Position", [100, 100, 1100, 700]);
layout = tiledlayout(fig, 2, 1, "TileSpacing", "compact", ...
    "Padding", "compact");
title(layout, "Disturbance-rejection experiments", "FontWeight", "bold");

nexttile;
plot(t, nAlpha, "b", "LineWidth", 1.3); hold on;
plot(t, pAlpha, "Color", [0.15, 0.60, 0.25], "LineWidth", 1.0);
xline(5, "k--", "+1 V"); xline(10, "k--", "-1 V");
ylabel("Link deflection (deg)");
legend("NLADRC", "PID", "Location", "best");
grid on; box on;

nexttile;
plot(sinTime, sinAlpha, "b", "LineWidth", 1.3);
xline(5, "k--", "2 V, 0.5 Hz starts");
xlabel("Time (s)"); ylabel("Link deflection (deg)");
legend("NLADRC", "Location", "best");
grid on; box on;

exportgraphics(fig, path, "Resolution", 180);
close(fig);
end

function value = aligned(value, time)
n = min(numel(value), numel(time));
value = value(1:n);
end

