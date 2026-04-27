function tform = estimate_frame_transform(prevFrame, currFrame)
pointsA = detectSURFFeatures(prevFrame);
pointsB = detectSURFFeatures(currFrame);
[featuresA, validA] = extractFeatures(prevFrame, pointsA);
[featuresB, validB] = extractFeatures(currFrame, pointsB);
indexPairs = matchFeatures(featuresA, featuresB);
matchedA = validA(indexPairs(:,1));
matchedB = validB(indexPairs(:,2));
tform = estimateGeometricTransform2D(matchedB, matchedA, 'similarity', 'MaxDistance', 4);
end
