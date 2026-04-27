function cfg = config()

cfg.videoPath = "./videos/input/fb_test.mp4";
cfg.debugDir = "debug";
cfg.outDir = "out";
cfg.outputVideoPath = "./videos/output/fb_test_out.mp4";

cfg.percentileThreshold = 20;
cfg.directionalityThreshold = 1.35;

cfg.psfAlpha = 0.6;
cfg.wienerK = 0.02;

cfg.previewFrameCount = 8;
cfg.minSegmentLength = 3;

end