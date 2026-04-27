function [deblurredFrames, sharpnessBeforeAll, sharpnessAfterAll] = ...
    apply_wiener_deblur_to_segment(videoPath, frameIndices, psf, K)

    if nargin < 3
        error('Musíš zadat videoPath, frameIndices a psf.');
    end

    if nargin < 4 || isempty(K)
        K = 0.01;
    end

    frameIndices = frameIndices(:);
    n = numel(frameIndices);

    deblurredFrames = cell(n,1);
    sharpnessBeforeAll = zeros(n,1);
    sharpnessAfterAll = zeros(n,1);

    for i = 1:n
        [deblurredFrame, sharpnessBefore, sharpnessAfter] = ...
            apply_wiener_deblur(videoPath, frameIndices(i), psf, K);

        deblurredFrames{i} = deblurredFrame;
        sharpnessBeforeAll(i) = sharpnessBefore;
        sharpnessAfterAll(i) = sharpnessAfter;
    end
end