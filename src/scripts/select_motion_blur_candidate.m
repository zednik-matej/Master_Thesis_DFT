function [selectedFrame, selectedTime, selectedDirectionality, motionBlurCandidates] = ...
    select_motion_blur_candidate(directionalityTable, directionalityThreshold)

    if nargin < 1
        error('Musíš zadat directionalityTable.');
    end

    if nargin < 2 || isempty(directionalityThreshold)
        directionalityThreshold = 1.35;
    end

    if isempty(directionalityTable)
        error('directionalityTable je prázdná.');
    end

    requiredVars = {'frame', 'time_sec', 'directionality'};
    for i = 1:numel(requiredVars)
        if ~ismember(requiredVars{i}, directionalityTable.Properties.VariableNames)
            error('directionalityTable musí obsahovat "%s".', requiredVars{i});
        end
    end

    % filtrace kandidátů
    motionBlurMask = directionalityTable.directionality >= directionalityThreshold;
    motionBlurCandidates = directionalityTable(motionBlurMask, :);

    if isempty(motionBlurCandidates)
        warning(['Žádný frame nesplnil threshold → beru nejlepší ze všech']);

        [~, bestIdx] = max(directionalityTable.directionality);

        selectedFrame = directionalityTable.frame(bestIdx);
        selectedTime = directionalityTable.time_sec(bestIdx);
        selectedDirectionality = directionalityTable.directionality(bestIdx);
    else
        [~, bestIdx] = max(motionBlurCandidates.directionality);

        selectedFrame = motionBlurCandidates.frame(bestIdx);
        selectedTime = motionBlurCandidates.time_sec(bestIdx);
        selectedDirectionality = motionBlurCandidates.directionality(bestIdx);
    end

end