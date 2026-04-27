clc;
clear;

videoPath = fullfile('./videos/input/', 'vm_vstup.mp4');
outputDir = fullfile('./videos/output/', 'frames');

frameStep = 10;

if ~exist(videoPath, 'file')
    error('Video nebylo nalezeno: %s', videoPath);
end

if ~exist(outputDir, 'dir')
    mkdir(outputDir);
end

vid = VideoReader(videoPath);

fps = vid.FrameRate;
width = vid.Width;
height = vid.Height;
duration = vid.Duration;

totalFrames = floor(fps * duration);

fprintf('--- VIDEO INFO ---\n');
fprintf('Cesta: %s\n', videoPath);
fprintf('Rozlišení: %dx%d\n', width, height);
fprintf('FPS: %.2f\n', fps);
fprintf('Délka: %.2f s\n', duration);
fprintf('Počet snímků (odhad): %d\n', totalFrames);
fprintf('------------------\n\n');

frameIdx = 0;
savedCount = 0;

while hasFrame(vid)
    frame = readFrame(vid);
    frameIdx = frameIdx + 1;

    if mod(frameIdx, frameStep) == 1
        filename = sprintf('frame_%04d.png', frameIdx);
        filepath = fullfile(outputDir, filename);

        imwrite(frame, filepath);
        savedCount = savedCount + 1;

        fprintf('Uložen snímek: %s\n', filepath);
    end
end

fprintf('\nHotovo.\n');
fprintf('Celkem zpracováno snímků: %d\n', frameIdx);
fprintf('Celkem uloženo snímků: %d\n', savedCount);