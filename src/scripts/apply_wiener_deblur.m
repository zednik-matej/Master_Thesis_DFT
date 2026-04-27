function [deblurredFrame, sharpnessBefore, sharpnessAfter] = ...
    apply_wiener_deblur(videoPath, frameIndex, psf, K)

    if nargin < 3
        error('Musíš zadat videoPath, frameIndex a psf.');
    end

    if nargin < 4 || isempty(K)
        K = 0.01;
    end

    if ~isfile(videoPath)
        error('Soubor neexistuje: %s', videoPath);
    end

    if isempty(psf)
        error('PSF je prázdná.');
    end

    vid = VideoReader(videoPath);
    numFrames = floor(vid.FrameRate * vid.Duration);

    if frameIndex < 1 || frameIndex > numFrames
        error('frameIndex=%d je mimo rozsah 1..%d', frameIndex, numFrames);
    end

    frame = read(vid, frameIndex);
    frameDouble = im2double(frame);

    % grayscale jen pro metriku ostrosti
    grayBefore = im2double(im2gray(frame));

    if size(frameDouble, 3) == 3
        deblurredFrame = zeros(size(frameDouble));
        for c = 1:3
            channel = frameDouble(:,:,c);
            restored = deconvwnr(channel, psf, K);
            restored = max(0, min(1, restored));
            deblurredFrame(:,:,c) = restored;
        end
    else
        restored = deconvwnr(frameDouble, psf, K);
        deblurredFrame = max(0, min(1, restored));
    end

    grayAfter = im2double(im2gray(deblurredFrame));

    lapKernel = [0 -1 0; -1 4 -1; 0 -1 0];

    lapBefore = imfilter(grayBefore, lapKernel, 'replicate', 'same');
    lapAfter  = imfilter(grayAfter,  lapKernel, 'replicate', 'same');

    sharpnessBefore = var(lapBefore(:));
    sharpnessAfter  = var(lapAfter(:));
end