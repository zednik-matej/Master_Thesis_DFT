function [deblurredFrames, sharpnessBeforeAll, sharpnessAfterAll] = ...
    apply_rl_deblur_to_segment(videoPath, frameIndices, psf, numIterations)

    if nargin < 3
        error('Musíš zadat videoPath, frameIndices a psf.');
    end

    if nargin < 4 || isempty(numIterations)
        numIterations = 10;
    end

    frameIndices = frameIndices(:);
    n = numel(frameIndices);

    deblurredFrames = cell(n,1);
    sharpnessBeforeAll = zeros(n,1);
    sharpnessAfterAll = zeros(n,1);

    vid = VideoReader(videoPath);

    lapKernel = [0 -1 0; -1 4 -1; 0 -1 0];
    psf = psf / (sum(psf(:)) + eps);

    for i = 1:n
        frame = read(vid, frameIndices(i));

        if size(frame,3) == 3
            gray = im2double(im2gray(frame));
        else
            gray = im2double(frame);
        end

        deblurred = deconvlucy(gray, psf, numIterations);
        deblurred = max(0, min(1, deblurred));

        lapOrig = imfilter(gray, lapKernel, 'replicate', 'same');
        lapDebl = imfilter(deblurred, lapKernel, 'replicate', 'same');

        sharpnessBeforeAll(i) = var(lapOrig(:));
        sharpnessAfterAll(i)  = var(lapDebl(:));

        deblurredFrames{i} = deblurred;
    end
end