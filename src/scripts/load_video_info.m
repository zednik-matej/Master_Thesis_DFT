function videoInfo = load_video_info(videoPath)

    if ~isfile(videoPath)
        error('Soubor neexistuje: %s', videoPath);
    end

    vid = VideoReader(videoPath);

    videoInfo.fps = vid.FrameRate;
    videoInfo.duration = vid.Duration;
    videoInfo.width = vid.Width;
    videoInfo.height = vid.Height;
    videoInfo.numFrames = floor(videoInfo.fps * videoInfo.duration);

    fprintf("FPS: %.2f\n", videoInfo.fps);
    fprintf("Délka: %.2f s\n", videoInfo.duration);
    fprintf("Rozlišení: %dx%d\n", videoInfo.width, videoInfo.height);
    fprintf("Počet snímků: %d\n", videoInfo.numFrames);

end