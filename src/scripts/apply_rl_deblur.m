function [deblurredFrame, sharpnessBefore, sharpnessAfter] = ...
    apply_rl_deblur(videoPath, frameIdx, psf, numIterations)
%APPLY_RL_DEBLUR Richardson-Lucy deconvolution for one frame.
%
% Inputs:
%   videoPath      - path to input video
%   frameIdx       - frame index to process
%   psf            - point spread function
%   numIterations  - number of RL iterations
%
% Outputs:
%   deblurredFrame - restored grayscale frame in double, range <0,1>
%   sharpnessBefore- variance of Laplacian before deblur
%   sharpnessAfter - variance of Laplacian after deblur

    if nargin < 4 || isempty(numIterations)
        numIterations = 10;
    end

    if ~isfile(videoPath)
        error('Soubor videa neexistuje: %s', videoPath);
    end

    vid = VideoReader(videoPath);
    numFrames = floor(vid.FrameRate * vid.Duration);

    if frameIdx < 1 || frameIdx > numFrames
        error('frameIdx=%d je mimo rozsah 1..%d.', frameIdx, numFrames);
    end

    frame = read(vid, frameIdx);

    if size(frame, 3) == 3
        grayFrame = im2double(im2gray(frame));
    else
        grayFrame = im2double(frame);
    end

    if ~isa(psf, 'double')
        psf = im2double(psf);
    end

    psf = psf / (sum(psf(:)) + eps);

    deblurredFrame = deconvlucy(grayFrame, psf, numIterations);
    deblurredFrame = max(0, min(1, deblurredFrame));

    lapKernel = [0 -1 0; -1 4 -1; 0 -1 0];

    lapBefore = imfilter(grayFrame, lapKernel, 'replicate', 'same');
    lapAfter  = imfilter(deblurredFrame, lapKernel, 'replicate', 'same');

    sharpnessBefore = var(lapBefore(:));
    sharpnessAfter  = var(lapAfter(:));
end