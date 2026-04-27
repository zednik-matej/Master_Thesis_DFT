function [dx, dy] = estimate_motion_flow_pair(videoPath, frameAIdx, frameBIdx)

    vid = VideoReader(videoPath);

    frameA = read(vid, frameAIdx);
    frameB = read(vid, frameBIdx);

    grayA = im2single(im2gray(frameA));
    grayB = im2single(im2gray(frameB));

    opticFlow = opticalFlowFarneback;

    estimateFlow(opticFlow, grayA);
    flow = estimateFlow(opticFlow, grayB);

    vx = flow.Vx;
    vy = flow.Vy;

    mag = hypot(vx, vy);

    % odstranění téměř nulových hodnot a extrémních odlehlých hodnot
    validMask = isfinite(vx) & isfinite(vy) & mag > 0.05;

    if nnz(validMask) < 100
        error('Nedostatek validních flow vektorů.');
    end

    vxValid = vx(validMask);
    vyValid = vy(validMask);
    magValid = mag(validMask);

    % vezmeme hlavně dominantní pohyb, ale zahodíme extrémy
    lowP = prctile(magValid, 20);
    highP = prctile(magValid, 90);

    robustMask = magValid >= lowP & magValid <= highP;

    vxRobust = vxValid(robustMask);
    vyRobust = vyValid(robustMask);

    if numel(vxRobust) < 100
        error('Po filtrování zůstalo málo flow vektorů.');
    end

    dx = median(vxRobust);
    dy = median(vyRobust);
end