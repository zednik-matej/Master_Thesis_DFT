function motionInfo = estimate_global_motion_from_candidates_flow(videoPath, candidateFrames)

    if nargin < 2 || isempty(candidateFrames)
        error('Musíš zadat candidateFrames.');
    end

    if ~isfile(videoPath)
        error('Soubor neexistuje: %s', videoPath);
    end

    vidInfo = VideoReader(videoPath);
    numFrames = floor(vidInfo.FrameRate * vidInfo.Duration);

    dx_all = [];
    dy_all = [];

    for i = 1:numel(candidateFrames)

        frameIdx = candidateFrames(i);
        nextFrame = frameIdx + 1;

        if frameIdx < 1 || nextFrame > numFrames
            continue;
        end

        try
            [dx, dy] = estimate_motion_flow_pair(videoPath, frameIdx, nextFrame);

            dx_all(end+1) = dx;
            dy_all(end+1) = dy;

        catch ME
            fprintf('Frame %d přeskočen: %s\n', frameIdx, ME.message);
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
    motionInfo.method = "opticalFlowFarneback";
end