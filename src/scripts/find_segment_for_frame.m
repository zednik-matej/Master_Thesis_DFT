function segmentFrameIndices = find_segment_for_frame(segmentTable, selectedFrame)

    if isempty(segmentTable)
        error('segmentTable je prázdná.');
    end

    idx = find( ...
        segmentTable.startFrame <= selectedFrame & ...
        segmentTable.endFrame >= selectedFrame, ...
        1);

    if isempty(idx)
        error('Frame %d neleží v žádném segmentu.', selectedFrame);
    end

    segmentFrameIndices = (segmentTable.startFrame(idx):segmentTable.endFrame(idx))';
end