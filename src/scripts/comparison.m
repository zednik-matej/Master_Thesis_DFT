clear; clc; close all;

cfg = config();

if ~exist(cfg.outDir, 'dir')
    mkdir(cfg.outDir);
end

comparisonDir = fullfile(cfg.outDir, 'full_video_comparison');
if ~exist(comparisonDir, 'dir')
    mkdir(comparisonDir);
end

videoInfo = load_video_info(cfg.videoPath);
previewInfo = extract_preview_frames(cfg.videoPath, cfg.previewFrameCount, cfg.debugDir, true);

[sharpnessScores, timeAxis, sharpnessSmooth] = ...
    compute_sharpness_laplacian(cfg.videoPath);

[blurTable, segmentTable, thresholdValue] = detect_blur_candidates( ...
    sharpnessScores, timeAxis, sharpnessSmooth, cfg.percentileThreshold);

directionalityTable = compute_directionality_score(cfg.videoPath, blurTable);

[selectedFrame, selectedTime, selectedDirectionality, motionBlurCandidates] = ...
    select_motion_blur_candidate(directionalityTable, cfg.directionalityThreshold);

writetable(blurTable, fullfile(comparisonDir, 'blur_candidates.csv'));
writetable(segmentTable, fullfile(comparisonDir, 'blur_segments.csv'));
writetable(directionalityTable, fullfile(comparisonDir, 'blur_directionality.csv'));
writetable(motionBlurCandidates, fullfile(comparisonDir, 'motion_blur_candidates.csv'));

motionBlurCandidates = sortrows(motionBlurCandidates, 'directionality', 'descend');

fprintf('Vybraný frame: %d (t = %.2f s)\n', selectedFrame, selectedTime);
fprintf('Directionality: %.4f\n', selectedDirectionality);
fprintf('Počet segmentů: %d\n', height(segmentTable));

% --------------------------------------------------
% 1) PSF pro selectedFrame + export obrázku
% --------------------------------------------------
topNSelected = min(5, height(motionBlurCandidates));
candidateFramesSelected = motionBlurCandidates.frame(1:topNSelected);

motionInfoSelected = estimate_global_motion_from_candidates(cfg.videoPath, candidateFramesSelected);
[psfSelected, psfLengthSelected, motionAngleDegSelected] = ...
    build_motion_psf(motionInfoSelected, cfg.psfAlpha);

psfSpectrumSelected = log(1 + abs(fftshift(fft2(psfSelected))));

figure('Color','w','Position',[100 100 1000 400]);

% ===== PSF =====
subplot(1,2,1);
imagesc(psfSelected);
axis image;

colormap gray;
cb1 = colorbar;
cb1.Color = 'k';

title(sprintf('PSF (len = %d px, angle = %.1f°)', ...
    psfLengthSelected, motionAngleDegSelected), 'Color', 'k');

xlabel('x [px]', 'Color', 'k');
ylabel('y [px]', 'Color', 'k');

ax = gca;
ax.XColor = 'k';
ax.YColor = 'k';
ax.FontSize = 12;
ax.LineWidth = 1;


% ===== SPEKTRUM =====
subplot(1,2,2);
imagesc(psfSpectrumSelected);
axis image;

colormap gray;
cb2 = colorbar;
cb2.Color = 'k';

title('Spektrum PSF (log měřítko)', 'Color', 'k');

xlabel('f_x', 'Color', 'k');
ylabel('f_y', 'Color', 'k');

ax = gca;
ax.XColor = 'k';
ax.YColor = 'k';
ax.FontSize = 12;
ax.LineWidth = 1;


saveas(gcf, fullfile(comparisonDir, 'selected_frame_psf_and_spectrum.png'));

% --------------------------------------------------
% 2) Single-frame comparison obrázky
% --------------------------------------------------
vid = VideoReader(cfg.videoPath);
frameSelected = read(vid, selectedFrame);

if size(frameSelected,3) == 3
    graySelected = im2double(im2gray(frameSelected));
else
    graySelected = im2double(frameSelected);
end

% Wiener on selected frame
[wienerSelected, sharpBeforeWsel, sharpAfterWsel] = ...
    apply_wiener_deblur(cfg.videoPath, selectedFrame, psfSelected, cfg.wienerK);

% RL on selected frame
rlIterations = 10;
[rlSelected, sharpBeforeRLsel, sharpAfterRLsel] = ...
    apply_rl_deblur(cfg.videoPath, selectedFrame, psfSelected, rlIterations);

% Overview comparison
figure('Color','w','Position',[100 100 1200 420]);

subplot(1,3,1);
imshow(graySelected, []);
title(sprintf('Původní frame %d', selectedFrame));

subplot(1,3,2);
imshow(wienerSelected, []);
title(sprintf('Wiener (K = %.4f)', cfg.wienerK));

subplot(1,3,3);
imshow(rlSelected, []);
title(sprintf('Richardson-Lucy (%d iter.)', rlIterations));

saveas(gcf, fullfile(comparisonDir, 'selected_frame_method_comparison.png'));

% Detail crop
[h, w] = size(graySelected);
cropSize = 250;
cx = round(w/2);
cy = round(h/2);

x1 = max(1, cx - round(cropSize/2));
x2 = min(w, cx + round(cropSize/2));
y1 = max(1, cy - round(cropSize/2));
y2 = min(h, cy + round(cropSize/2));

cropOriginal = graySelected(y1:y2, x1:x2);
cropWiener   = wienerSelected(y1:y2, x1:x2);
cropRL       = rlSelected(y1:y2, x1:x2);

figure('Color','w','Position',[100 100 1200 420]);

subplot(1,3,1);
imshow(cropOriginal, []);
title('Detail - původní');

subplot(1,3,2);
imshow(cropWiener, []);
title('Detail - Wiener');

subplot(1,3,3);
imshow(cropRL, []);
title('Detail - Richardson-Lucy');

saveas(gcf, fullfile(comparisonDir, 'selected_frame_crop_comparison.png'));

% Bar chart pro selectedFrame
methodNamesSingle = {'Wiener'; 'Richardson-Lucy'};
sharpBeforeSingle = [sharpBeforeWsel; sharpBeforeRLsel];
sharpAfterSingle  = [sharpAfterWsel; sharpAfterRLsel];

figure('Color','w','Position',[100 100 900 420]);

b = bar(categorical(methodNamesSingle), [sharpBeforeSingle sharpAfterSingle], 'grouped');

ylabel('Sharpness', 'Color', 'k');
title(sprintf('Sharpness před a po debluru (frame %d)', selectedFrame), 'Color', 'k');

lgd = legend('Před', 'Po', 'Location', 'best');

lgd.TextColor = 'k';
lgd.Color = 'w';
lgd.EdgeColor = 'k';
lgd.FontSize = 11;
lgd.Box = 'on';

grid on;

ax = gca;
ax.XColor = 'k';      % osa X
ax.YColor = 'k';      % osa Y
ax.FontSize = 12;     % větší text
ax.LineWidth = 1;     % silnější osy

saveas(gcf, fullfile(comparisonDir, 'selected_frame_sharpness_barplot.png'));

% CSV pro selectedFrame
singleFrameResults = table( ...
    methodNamesSingle, ...
    repmat(selectedFrame, 2, 1), ...
    repmat(selectedTime, 2, 1), ...
    sharpBeforeSingle, ...
    sharpAfterSingle, ...
    sharpAfterSingle - sharpBeforeSingle, ...
    'VariableNames', ...
    {'method','frame','time_sec','sharpness_before','sharpness_after','improvement'});

writetable(singleFrameResults, fullfile(comparisonDir, 'selected_frame_metrics.csv'));

% --------------------------------------------------
% 3) Segmentové zpracování - Wiener a RL
% --------------------------------------------------
allDeblurredFramesW = {};
allFrameIndicesW = [];
segmentMetricsW = [];

allDeblurredFramesRL = {};
allFrameIndicesRL = [];
segmentMetricsRL = [];

for s = 1:height(segmentTable)

    fprintf('\n=== Segment %d/%d ===\n', s, height(segmentTable));

    startF = segmentTable.startFrame(s);
    endF   = segmentTable.endFrame(s);
    segmentFrames = (startF:endF)';

    segmentCandidates = motionBlurCandidates( ...
        motionBlurCandidates.frame >= startF & ...
        motionBlurCandidates.frame <= endF, :);

    if height(segmentCandidates) < 2
        fprintf('Segment přeskočen (málo kandidátů)\n');
        continue;
    end

    segmentCandidates = sortrows(segmentCandidates, 'directionality', 'descend');
    topN = min(3, height(segmentCandidates));
    candidateFrames = segmentCandidates.frame(1:topN);

    motionInfo = estimate_global_motion_from_candidates(cfg.videoPath, candidateFrames);
    [psf, psfLength, motionAngleDeg] = build_motion_psf(motionInfo, cfg.psfAlpha);

    fprintf('  PSF length = %d px, angle = %.2f°\n', psfLength, motionAngleDeg);

    tic;
    [deblurredFramesW, sharpBeforeW, sharpAfterW] = ...
        apply_wiener_deblur_to_segment(cfg.videoPath, segmentFrames, psf, cfg.wienerK);
    runtimeW = toc;

    allDeblurredFramesW = [allDeblurredFramesW; deblurredFramesW];
    allFrameIndicesW = [allFrameIndicesW; segmentFrames];

    segmentMetricsW = [segmentMetricsW; struct( ...
        'segment', s, ...
        'startFrame', startF, ...
        'endFrame', endF, ...
        'numFrames', numel(segmentFrames), ...
        'psfLength', psfLength, ...
        'psfAngleDeg', motionAngleDeg, ...
        'sharpnessBeforeMean', mean(sharpBeforeW), ...
        'sharpnessAfterMean', mean(sharpAfterW), ...
        'improvement', mean(sharpAfterW) - mean(sharpBeforeW), ...
        'runtime_s', runtimeW)];

    tic;
    [deblurredFramesRL, sharpBeforeRL, sharpAfterRL] = ...
        apply_rl_deblur_to_segment(cfg.videoPath, segmentFrames, psf, rlIterations);
    runtimeRL = toc;

    allDeblurredFramesRL = [allDeblurredFramesRL; deblurredFramesRL];
    allFrameIndicesRL = [allFrameIndicesRL; segmentFrames];

    segmentMetricsRL = [segmentMetricsRL; struct( ...
        'segment', s, ...
        'startFrame', startF, ...
        'endFrame', endF, ...
        'numFrames', numel(segmentFrames), ...
        'psfLength', psfLength, ...
        'psfAngleDeg', motionAngleDeg, ...
        'sharpnessBeforeMean', mean(sharpBeforeRL), ...
        'sharpnessAfterMean', mean(sharpAfterRL), ...
        'improvement', mean(sharpAfterRL) - mean(sharpBeforeRL), ...
        'runtime_s', runtimeRL)];
end

if ~isempty(segmentMetricsW)
    segmentResultsW = struct2table(segmentMetricsW);
    writetable(segmentResultsW, fullfile(comparisonDir, 'segment_metrics_wiener.csv'));
    disp(segmentResultsW);
else
    warning('Nebyla uložena žádná segmentová metrika pro Wiener.');
end

if ~isempty(segmentMetricsRL)
    segmentResultsRL = struct2table(segmentMetricsRL);
    writetable(segmentResultsRL, fullfile(comparisonDir, 'segment_metrics_rl.csv'));
    disp(segmentResultsRL);
else
    warning('Nebyla uložena žádná segmentová metrika pro RL.');
end

save_full_video_with_deblurred_segments( ...
    cfg.videoPath, ...
    allFrameIndicesW, ...
    allDeblurredFramesW, ...
    fullfile(comparisonDir, 'deblurred_full_video_wiener.mp4'));

save_full_video_with_deblurred_segments( ...
    cfg.videoPath, ...
    allFrameIndicesRL, ...
    allDeblurredFramesRL, ...
    fullfile(comparisonDir, 'deblurred_full_video_rl.mp4'));

if exist('segmentResultsW', 'var') && exist('segmentResultsRL', 'var') ...
        && ~isempty(segmentResultsW) && ~isempty(segmentResultsRL)

    commonCount = min(height(segmentResultsW), height(segmentResultsRL));
    segIds = segmentResultsW.segment(1:commonCount);

    figure('Color','w','Position',[100 100 1100 450]);
    bar(segIds, [segmentResultsW.improvement(1:commonCount), segmentResultsRL.improvement(1:commonCount)], 'grouped');
    xlabel('Segment');
    ylabel('Zlepšení sharpness');
    title('Porovnání zlepšení ostrosti po segmentech');
    legend('Wiener', 'Richardson-Lucy', 'Location', 'best');
    grid on;

    saveas(gcf, fullfile(comparisonDir, 'segment_improvement_comparison.png'));

    figure('Color','w','Position',[100 100 1100 450]);
    
    b = bar(segIds, ...
        [segmentResultsW.runtime_s(1:commonCount), ...
         segmentResultsRL.runtime_s(1:commonCount)], ...
        'grouped');
    
    xlabel('Segment', 'Color', 'k');
    ylabel('Čas zpracování [s]', 'Color', 'k');
    title('Porovnání výpočetní náročnosti po segmentech', 'Color', 'k');
    
    lgd = legend('Wiener', 'Richardson-Lucy', 'Location', 'best');
    
    lgd.TextColor = 'k';
    lgd.Color = 'w'; 
    lgd.EdgeColor = 'k'; 
    lgd.FontSize = 11; 
    lgd.Box = 'on'; 
    
    grid on;
    
    ax = gca;
    ax.XColor = 'k';
    ax.YColor = 'k';
    ax.FontSize = 12;
    ax.LineWidth = 1;
    
    % lepší barvy (volitelné, ale doporučuju)
    b(1).FaceColor = [0.2 0.6 0.9];   % Wiener
    b(2).FaceColor = [0.9 0.4 0.2];   % RL
    
    saveas(gcf, fullfile(comparisonDir, 'segment_runtime_comparison.png'));
end

disp('Hotovo. Byla vytvořena videa Wiener a Richardson-Lucy.');