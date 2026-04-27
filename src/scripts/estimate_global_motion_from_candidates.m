function motionInfo = estimate_global_motion_from_candidates(videoPath, candidateFrames)

    if nargin < 2 || isempty(candidateFrames)
        error('Musíš zadat candidateFrames.');
    end

    dx_all = [];
    dy_all = [];

    for i = 1:numel(candidateFrames)

        frameIdx = candidateFrames(i);

        try
            [dx, dy, ~, ~, ~] = ...
                estimate_global_motion_orb(videoPath, frameIdx);

            dx_all(end+1) = dx;
            dy_all(end+1) = dy;

        catch
            continue;
        end
    end

    if isempty(dx_all)
        error('Nepodařilo se odhadnout pohyb z žádného frame.');
    end

    dx = median(dx_all);
    dy = median(dy_all);

    motionMagnitude = hypot(dx, dy);
    motionAngleDeg = atan2d(dy, dx);

    motionInfo.dx = dx;
    motionInfo.dy = dy;
    motionInfo.motionMagnitude = motionMagnitude;
    motionInfo.motionAngleDeg = motionAngleDeg;

    motionInfo.dx_all = dx_all;
    motionInfo.dy_all = dy_all;

end