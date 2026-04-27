function [blurTable, segmentTable, thresholdValue] = detect_blur_candidates( ...
    sharpnessScores, timeAxis, sharpnessSmooth, percentileThreshold)

    if nargin < 2
        error('Musíš zadat sharpnessScores a timeAxis.');
    end

    if nargin < 3 || isempty(sharpnessSmooth)
        sharpnessSmooth = sharpnessScores;
    end

    if nargin < 4 || isempty(percentileThreshold)
        percentileThreshold = 20;
    end

    sharpnessScores = sharpnessScores(:);
    timeAxis = timeAxis(:);
    sharpnessSmooth = sharpnessSmooth(:);

    if numel(sharpnessScores) ~= numel(timeAxis) || numel(sharpnessScores) ~= numel(sharpnessSmooth)
        error('sharpnessScores, timeAxis a sharpnessSmooth musí mít stejnou délku.');
    end

    thresholdValue = prctile(sharpnessSmooth, percentileThreshold);

    blurMask = sharpnessSmooth <= thresholdValue;
    blurFrameIndices = find(blurMask);
    blurTimes = timeAxis(blurMask);

    blurTable = table( ...
        blurFrameIndices, ...
        blurTimes, ...
        sharpnessScores(blurFrameIndices), ...
        sharpnessSmooth(blurFrameIndices), ...
        'VariableNames', {'frame', 'time_sec', 'sharpness_raw', 'sharpness_smooth'});

    if isempty(blurFrameIndices)
        segmentTable = table();
        return;
    end

    d = diff(blurFrameIndices);
    segmentStartIdx = [1; find(d > 1) + 1];
    segmentEndIdx   = [find(d > 1); numel(blurFrameIndices)];

    segmentStarts = blurFrameIndices(segmentStartIdx);
    segmentEnds   = blurFrameIndices(segmentEndIdx);

    startTimes = timeAxis(segmentStarts);
    endTimes   = timeAxis(segmentEnds);
    segmentLengths = segmentEnds - segmentStarts + 1;

    segmentTable = table( ...
        segmentStarts, ...
        segmentEnds, ...
        startTimes, ...
        endTimes, ...
        segmentLengths, ...
        'VariableNames', {'startFrame', 'endFrame', 'startTime_s', 'endTime_s', 'length_frames'});

end