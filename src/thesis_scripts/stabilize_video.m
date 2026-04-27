function stabilize_video(inputFile, outputFile)
v = VideoReader(inputFile);
frames = {};
while hasFrame(v)
    frames{end+1} = rgb2gray(readFrame(v));
end
numFrames = numel(frames);
transforms = repmat(affine2d(eye(3)), numFrames, 1);
for i = 2:numFrames
    transforms(i) = estimate_frame_transform(frames{i-1}, frames{i});
end
stabilizedFrames = apply_smoothed_transforms(frames, transforms);
out = VideoWriter(outputFile, 'MPEG-4');
open(out);
for i = 1:numFrames
    writeVideo(out, stabilizedFrames{i});
end
close(out);
end
