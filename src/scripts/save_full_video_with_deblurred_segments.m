function save_full_video_with_deblurred_segments(videoPath, allFrameIndices, allDeblurredFrames, outputPath)

    if nargin < 4
        error('Musíš zadat videoPath, allFrameIndices, allDeblurredFrames a outputPath.');
    end

    if numel(allFrameIndices) ~= numel(allDeblurredFrames)
        error('Počet frame indexů a opravených frame se musí shodovat.');
    end

    if ~isfile(videoPath)
        error('Soubor neexistuje: %s', videoPath);
    end

    vid = VideoReader(videoPath);

    writer = VideoWriter(outputPath, 'MPEG-4');
    writer.FrameRate = vid.FrameRate;
    open(writer);

    correctedMap = containers.Map('KeyType', 'double', 'ValueType', 'any');
    for i = 1:numel(allFrameIndices)
        correctedMap(allFrameIndices(i)) = allDeblurredFrames{i};
    end

    frameIdx = 1;

    while hasFrame(vid)
        originalFrame = readFrame(vid);

        if isKey(correctedMap, frameIdx)
            correctedFrame = correctedMap(frameIdx);
            correctedFrame = max(0, min(1, correctedFrame));
            outputFrame = im2uint8(correctedFrame);
        else
            outputFrame = originalFrame;
        end

        writeVideo(writer, outputFrame);
        frameIdx = frameIdx + 1;
    end

    close(writer);
end