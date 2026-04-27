function stabilizedFrames = apply_smoothed_transforms(frames, transforms)
numFrames = numel(frames);
motion = zeros(numFrames,3);
for i = 2:numFrames
    dx = transforms(i).T(3,1);
    dy = transforms(i).T(3,2);
    da = atan2(transforms(i).T(2,1), transforms(i).T(1,1));
    motion(i,:) = motion(i-1,:) + [dx, dy, da];
end
smoothed = movmean(motion, 5, 1);
stabilizedFrames = cell(numFrames,1);
for i = 1:numFrames
    diff_t = smoothed(i,:) - motion(i,:);
    dx = diff_t(1); dy = diff_t(2); da = diff_t(3);
    T = [cos(da) -sin(da) 0; sin(da) cos(da) 0; dx dy 1];
    stabilizedFrames{i} = imwarp(frames{i}, affine2d(T), 'OutputView', imref2d(size(frames{i})));
end
end
