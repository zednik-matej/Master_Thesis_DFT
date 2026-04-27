function [dx, dy, motionMagnitude, motionAngleDeg, tform] = ...
    estimate_global_motion_orb(videoPath, startFrame, nextFrame)

    if nargin < 2
        error('Musíš zadat videoPath a startFrame.');
    end

    if nargin < 3 || isempty(nextFrame)
        nextFrame = startFrame + 1;
    end

    if ~isfile(videoPath)
        error('Soubor neexistuje: %s', videoPath);
    end

    vid = VideoReader(videoPath);
    numFrames = floor(vid.FrameRate * vid.Duration);

    if startFrame < 1 || startFrame > numFrames
        error('startFrame=%d je mimo rozsah 1..%d', startFrame, numFrames);
    end

    if nextFrame < 1 || nextFrame > numFrames
        error('nextFrame=%d je mimo rozsah 1..%d', nextFrame, numFrames);
    end

    frameA = read(vid, startFrame);
    frameB = read(vid, nextFrame);

    grayA = im2gray(frameA);
    grayB = im2gray(frameB);

    pointsA = detectORBFeatures(grayA);
    pointsB = detectORBFeatures(grayB);

    if pointsA.Count < 10 || pointsB.Count < 10
        error('Nedostatek ORB bodů pro odhad pohybu.');
    end

    [featuresA, validA] = extractFeatures(grayA, pointsA);
    [featuresB, validB] = extractFeatures(grayB, pointsB);

    indexPairs = matchFeatures(featuresA, featuresB, 'Unique', true);

    if size(indexPairs, 1) < 3
        error('Nedostatek spárovaných bodů pro odhad transformace.');
    end

    matchedA = validA(indexPairs(:,1));
    matchedB = validB(indexPairs(:,2));

    [tform, inlierIdx] = estimateGeometricTransform2D( ...
        matchedA, matchedB, 'affine', 'MaxDistance', 4);

    if nnz(inlierIdx) < 3
        error('Nedostatek inlierů pro spolehlivý odhad pohybu.');
    end

    dx = tform.T(3,1);
    dy = tform.T(3,2);

    motionMagnitude = hypot(dx, dy);
    motionAngleDeg = atan2d(dy, dx);

end