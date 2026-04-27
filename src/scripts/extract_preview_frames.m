function previewInfo = extract_preview_frames(videoPath, numPreviewFrames, debugDir, saveFrames)

    if nargin < 2 || isempty(numPreviewFrames)
        numPreviewFrames = 8;
    end

    if nargin < 3 || isempty(debugDir)
        debugDir = "debug";
    end

    if nargin < 4 || isempty(saveFrames)
        saveFrames = true;
    end

    if ~isfile(videoPath)
        error('Soubor neexistuje: %s', videoPath);
    end

    vid = VideoReader(videoPath);

    numFrames = floor(vid.FrameRate * vid.Duration)- 3*vid.FrameRate;
    frameIndices = round(linspace(1, numFrames, numPreviewFrames));

    frameIndices = unique(frameIndices, 'stable');

    if saveFrames
        previewDir = fullfile(debugDir, 'preview_frames');
        if ~exist(previewDir, 'dir')
            mkdir(previewDir);
        end
    else
        previewDir = "";
    end

    figure('Color', 'w', 'Position', [100 100 1200 700]);

    n = numel(frameIndices);
    nRows = ceil(sqrt(n));
    nCols = ceil(n / nRows);

    previewTimes = zeros(n,1);

    for k = 1:n-1
        frameIdx = frameIndices(k);
        frame = read(vid, frameIdx);

        previewTimes(k) = (frameIdx - 1) / vid.FrameRate;

        subplot(nRows, nCols, k);
        imshow(frame);
        title(sprintf('Frame %d (t = %.2f s)', frameIdx, previewTimes(k)));

        if saveFrames
            fileName = sprintf('frame_%04d.png', frameIdx);
            imwrite(frame, fullfile(previewDir, fileName));
        end
    end

    sgtitle('Náhled vybraných snímků videa');

    previewInfo.frameIndices = frameIndices(:);
    previewInfo.times = previewTimes;
    previewInfo.previewDir = previewDir;

end