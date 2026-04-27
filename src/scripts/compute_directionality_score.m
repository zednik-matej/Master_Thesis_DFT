function directionalityTable = compute_directionality_score(videoPath, blurTable)

    if nargin < 2
        error('Musíš zadat videoPath a blurTable.');
    end

    if ~isfile(videoPath)
        error('Soubor neexistuje: %s', videoPath);
    end

    if isempty(blurTable)
        directionalityTable = table();
        return;
    end

    requiredVars = {'frame', 'time_sec'};
    for i = 1:numel(requiredVars)
        if ~ismember(requiredVars{i}, blurTable.Properties.VariableNames)
            error('blurTable musí obsahovat sloupec "%s".', requiredVars{i});
        end
    end

    vid = VideoReader(videoPath);

    numCandidates = height(blurTable);
    directionalityScores = zeros(numCandidates, 1);
    dominantAngles = zeros(numCandidates, 1);

    numAngleBins = 18;
    angleEdges = linspace(0, 180, numAngleBins + 1);

    for k = 1:numCandidates
        frameIdx = blurTable.frame(k);
        frame = read(vid, frameIdx);
        gray = im2double(im2gray(frame));

        [Gx, Gy] = imgradientxy(gray, 'sobel');
        [Gmag, Gdir] = imgradient(Gx, Gy);

        Gdir = mod(Gdir, 180);

        magThreshold = prctile(Gmag(:), 75);
        validMask = Gmag > magThreshold;

        validAngles = Gdir(validMask);
        validWeights = Gmag(validMask);

        if isempty(validAngles)
            directionalityScores(k) = 0;
            dominantAngles(k) = NaN;
            continue;
        end

        histVals = zeros(1, numAngleBins);
        for b = 1:numAngleBins
            binMask = validAngles >= angleEdges(b) & validAngles < angleEdges(b+1);
            histVals(b) = sum(validWeights(binMask));
        end

        histValsSmooth = movmean(histVals, 3);

        directionalityScores(k) = max(histValsSmooth) / (mean(histValsSmooth) + eps);

        [~, maxIdx] = max(histValsSmooth);
        dominantAngles(k) = (angleEdges(maxIdx) + angleEdges(maxIdx+1)) / 2;
    end

    directionalityTable = blurTable;
    directionalityTable.directionality = directionalityScores;
    directionalityTable.dominant_angle_deg = dominantAngles;

end