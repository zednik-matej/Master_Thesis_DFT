function [sharpnessScores, timeAxis, sharpnessSmooth] = compute_sharpness_laplacian(videoPath)

    if nargin < 1 || isempty(videoPath)
        error('Musíš zadat cestu k videu.');
    end

    if ~isfile(videoPath)
        error('Soubor neexistuje: %s', videoPath);
    end

    vid = VideoReader(videoPath);

    numFrames = floor(vid.FrameRate * vid.Duration);

    sharpnessScores = zeros(numFrames,1);
    timeAxis = zeros(numFrames,1);

    % Laplace kernel
    lapKernel = [0 -1 0; -1 4 -1; 0 -1 0];

    frameIdx = 1;

    fprintf('Počítám ostrost (Variance of Laplacian)... ');

    while hasFrame(vid) && frameIdx <= numFrames

        frame = readFrame(vid);

        % grayscale
        if size(frame,3) == 3
            gray = rgb2gray(frame);
        else
            gray = frame;
        end

        gray = im2double(gray);

        % Laplace
        lap = imfilter(gray, lapKernel, 'replicate', 'same');

        % sharpness
        sharpnessScores(frameIdx) = var(lap(:));
        timeAxis(frameIdx) = (frameIdx-1) / vid.FrameRate;

        frameIdx = frameIdx + 1;
    end

    sharpnessScores = sharpnessScores(1:frameIdx-1);
    timeAxis = timeAxis(1:frameIdx-1);

    % smoothing
    sharpnessSmooth = movmean(sharpnessScores, 5);

    fprintf('Hotovo.\n');

end