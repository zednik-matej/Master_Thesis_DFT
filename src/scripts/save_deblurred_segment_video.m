function save_deblurred_segment_video(videoPath, frameIndices, deblurredFrames, outputPath)

    if numel(frameIndices) ~= numel(deblurredFrames)
        error('Počet frameIndices a deblurredFrames se musí shodovat.');
    end

    vid = VideoReader(videoPath);

    writer = VideoWriter(outputPath, 'MPEG-4');
    writer.FrameRate = vid.FrameRate;
    open(writer);

    for i = 1:numel(frameIndices)
        frameGray = deblurredFrames{i};
        frameGray = max(0, min(1, frameGray));
        frameUint8 = im2uint8(frameGray);

        % převedeme na RGB kvůli kompatibilitě videowriteru
        frameRGB = repmat(frameUint8, [1 1 3]);
        writeVideo(writer, frameRGB);
    end

    close(writer);
end