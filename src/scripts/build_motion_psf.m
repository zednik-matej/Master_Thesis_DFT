function [psf, psfLength, motionAngleDeg] = build_motion_psf(motionInfo, psfAlpha)

    if nargin < 1 || isempty(motionInfo)
        error('Musíš zadat motionInfo.');
    end

    if nargin < 2 || isempty(psfAlpha)
        psfAlpha = 0.3;
    end

    requiredFields = {'motionMagnitude', 'motionAngleDeg'};
    for i = 1:numel(requiredFields)
        if ~isfield(motionInfo, requiredFields{i})
            error('motionInfo musí obsahovat pole "%s".', requiredFields{i});
        end
    end

    motionAngleDeg = double(motionInfo.motionAngleDeg);

    psfLength = max(2, round(double(psfAlpha) * double(motionInfo.motionMagnitude)));
    psfLength = double(psfLength);

    psf = fspecial('motion', psfLength, motionAngleDeg);

end