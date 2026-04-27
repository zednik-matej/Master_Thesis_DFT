clear; clc; close all;

cfg = config();

videoInfo = load_video_info(cfg.videoPath);
previewInfo = extract_preview_frames(cfg.videoPath, cfg.previewFrameCount, cfg.debugDir, true);

[sharpnessScores, timeAxis, sharpnessSmooth] = compute_sharpness_laplacian(cfg.videoPath);

[blurTable, segmentTable, thresholdValue] = detect_blur_candidates( ...
    sharpnessScores, timeAxis, sharpnessSmooth, cfg.percentileThreshold);

directionalityTable = compute_directionality_score(cfg.videoPath, blurTable);

[selectedFrame, selectedTime, selectedDirectionality, motionBlurCandidates] = ...
    select_motion_blur_candidate(directionalityTable, cfg.directionalityThreshold);

writetable(blurTable, fullfile(cfg.outDir, 'blur_candidates.csv'));
writetable(segmentTable, fullfile(cfg.outDir, 'blur_segments.csv'));
writetable(directionalityTable, fullfile(cfg.outDir, 'blur_directionality.csv'));
writetable(motionBlurCandidates, fullfile(cfg.outDir, 'motion_blur_candidates.csv'));

motionBlurCandidates = sortrows(motionBlurCandidates, 'directionality', 'descend');

topN = min(5, height(motionBlurCandidates));
candidateFrames = motionBlurCandidates.frame(1:topN);

motionInfo = estimate_global_motion_from_candidates(cfg.videoPath, candidateFrames);

fprintf('dx = %.3f px\n', motionInfo.dx);
fprintf('dy = %.3f px\n', motionInfo.dy);
fprintf('Velikost pohybu = %.3f px\n', motionInfo.motionMagnitude);
fprintf('Směr = %.3f°\n', motionInfo.motionAngleDeg);

[psf, psfLength, motionAngleDeg] = build_motion_psf(motionInfo, cfg.psfAlpha);

fprintf('Použitá délka PSF = %d px\n', psfLength);
fprintf('Úhel PSF = %.3f°\n', motionAngleDeg);

psfSpectrum = log(1 + abs(fftshift(fft2(psf))));

figure('Color','w','Position',[100 100 1000 400]);

subplot(1,2,1);
imagesc(psf);
axis image;
colormap gray;
colorbar;
title(sprintf('PSF (len=%d, angle=%.1f°)', psfLength, motionAngleDeg));

subplot(1,2,2);
imagesc(psfSpectrum);
axis image;
colormap gray;
colorbar;
title('Spektrum PSF ve frekvenční oblasti');

saveas(gcf, fullfile(cfg.outDir, 'psf_and_spectrum.png'));

[deblurredFrame, sharpnessBefore, sharpnessAfter] = ...
    apply_wiener_deblur(cfg.videoPath, selectedFrame, psf, cfg.wienerK);

fprintf('Sharpness před deblurem: %.6f\n', sharpnessBefore);
fprintf('Sharpness po debluru:   %.6f\n', sharpnessAfter);

allDeblurredFrames = {};
allFrameIndices = [];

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

    [psf, ~, ~] = build_motion_psf(motionInfo, cfg.psfAlpha);

    [deblurredFrames, ~, ~] = ...
        apply_wiener_deblur_to_segment(cfg.videoPath, segmentFrames, psf, cfg.wienerK);

    allDeblurredFrames = [allDeblurredFrames; deblurredFrames];
    allFrameIndices = [allFrameIndices; segmentFrames];

end

save_full_video_with_deblurred_segments( ...
    cfg.videoPath, ...
    allFrameIndices, ...
    allDeblurredFrames, ...
    cfg.outputVideoPath);


disp('Hotovo.');