function metrics = compute_metrics()
%COMPUTE_METRICS Recompute tracking metrics from the curated raw MAT files.
%   The returned table contains raw-data recomputations alongside the
%   rounded values reported in the published paper. PID tracking voltage
%   was not present in the retained source data, so its recomputed ISCI is
%   intentionally NaN rather than inferred.

repoRoot = fileparts(fileparts(mfilename("fullpath")));
dataRoot = fullfile(repoRoot, "data", "experimental");

nladrcDir = fullfile(dataRoot, "square_tracking_nladrc");
pidDir = fullfile(dataRoot, "square_tracking_pid");

nReference = loadFirst(fullfile(nladrcDir, "reference.mat"));
nTheta = loadFirst(fullfile(nladrcDir, "measured_theta.mat"));
nAlpha = loadFirst(fullfile(nladrcDir, "measured_alpha.mat"));
nVoltage = loadFirst(fullfile(nladrcDir, "control_voltage.mat"));
pTheta = loadFirst(fullfile(pidDir, "measured_theta.mat"));
pAlpha = loadFirst(fullfile(pidDir, "measured_alpha.mat"));

t = signalTime(nTheta);
reference = signalValue(nReference);
nTheta = signalValue(nTheta);
nAlpha = signalValue(nAlpha);
nVoltage = signalValue(nVoltage);
pTheta = signalValue(pTheta);
pAlpha = signalValue(pAlpha);

n = commonLength(t, reference, nTheta, nAlpha, nVoltage, pTheta, pAlpha);
t = t(1:n);
reference = reference(1:n);
nTheta = nTheta(1:n);
nAlpha = nAlpha(1:n);
nVoltage = nVoltage(1:n);
pTheta = pTheta(1:n);
pAlpha = pAlpha(1:n);

nStep = threeStepMetrics(t, nTheta, nAlpha);
pStep = threeStepMetrics(t, pTheta, pAlpha);

nThetaMagnitudeIAE = trapz(t, abs(deg2rad(abs(reference) - abs(nTheta))));
pThetaMagnitudeIAE = trapz(t, abs(deg2rad(abs(reference) - abs(pTheta))));
nThetaSignedIAE = trapz(t, abs(deg2rad(reference - nTheta)));
pThetaSignedIAE = trapz(t, abs(deg2rad(reference - pTheta)));
nAlphaIAE = trapz(t, abs(deg2rad(nAlpha)));
pAlphaIAE = trapz(t, abs(deg2rad(pAlpha)));
nISCI = trapz(t, nVoltage.^2);

metric = [ ...
    "settling_time_2pct"; ...
    "overshoot"; ...
    "max_link_deflection"; ...
    "theta_iae_competition"; ...
    "theta_iae_signed"; ...
    "alpha_iae"; ...
    "isci"];
unit = ["s"; "%"; "deg"; "rad*s"; "rad*s"; "rad*s"; "V^2*s"];
recomputedNLADRC = [nStep.settlingTime; nStep.overshoot; ...
    nStep.maxDeflection; nThetaMagnitudeIAE; nThetaSignedIAE; ...
    nAlphaIAE; nISCI];
recomputedPID = [pStep.settlingTime; pStep.overshoot; ...
    pStep.maxDeflection; pThetaMagnitudeIAE; pThetaSignedIAE; ...
    pAlphaIAE; NaN];
paperNLADRC = [0.579; 0.68; 3.43; 0.404; NaN; 0.091; 2.72];
paperPID = [0.561; 2.83; 23.64; 0.246; NaN; 0.234; 10.95];

metrics = table(metric, unit, recomputedNLADRC, recomputedPID, ...
    paperNLADRC, paperPID);
disp(metrics);
end

function result = threeStepMetrics(t, theta, alpha)
sampleRanges = {1:5000, 5001:10000, 10001:15000};
targets = [30, -30, 30];
overshoot = nan(1, 3);
settling = nan(1, 3);
for i = 1:3
    idx = sampleRanges{i};
    idx = idx(idx <= numel(theta));
    target = targets(i);
    if target > 0
        peak = max(theta(idx));
    else
        peak = min(theta(idx));
    end
    overshoot(i) = 100 * (peak - target) / target;

    tolerance = 0.02 * abs(target);
    for j = 1:numel(idx)
        if all(abs(theta(idx(j):idx(end)) - target) <= tolerance)
            settling(i) = t(idx(j)) - t(idx(1));
            break;
        end
    end
end
result.settlingTime = mean(settling, "omitnan");
result.overshoot = mean(overshoot, "omitnan");
result.maxDeflection = max(abs(alpha));
end

function value = loadFirst(path)
assert(isfile(path), "Missing data file: %s", path);
loaded = load(path);
names = fieldnames(loaded);
assert(numel(names) == 1, "Expected one variable in %s", path);
value = loaded.(names{1});
end

function t = signalTime(value)
assert(size(value, 1) >= 2, "Expected a two-row logged signal.");
t = value(1, :).';
end

function y = signalValue(value)
if isvector(value)
    y = value(:);
else
    assert(size(value, 1) >= 2, "Expected a two-row logged signal.");
    y = value(2, :).';
end
end

function n = commonLength(varargin)
n = min(cellfun(@numel, varargin));
end

