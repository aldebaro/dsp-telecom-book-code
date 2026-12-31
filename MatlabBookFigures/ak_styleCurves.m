function ak_styleCurves(handles, varargin)
% function ak_styleCurves(handles, varargin)
% Apply dual color + B&W-safe styles (via ak_plotStyle) to an array of
% line or stem handles.
%
% Optional Name-Value pairs:
%   'Mode'       : 'auto' (default), 'bw', or 'color'
%   'Markers'    : 'auto' (default), 'on', or 'off'
%                  In 'auto' mode:
%                    - curves with <= 35 points get markers at every sample
%                    - dense curves (> 35 points) get staggered sparse
%                      MarkerIndices (~9 markers per curve) on MATLAB R2016b+
%   'NumMarkers' : target sparse marker count for dense curves (default 9)
%   'StartIndex' : starting ak_plotStyle index (default 1)
%
% Example:
%   h = plot(w, allSpectra);
%   ak_styleCurves(h);

mode = 'auto';
markersOpt = 'auto';
numMarkers = 9;
startIdx = 1;

for i = 1:2:length(varargin)
    key = lower(varargin{i});
    val = varargin{i+1};
    switch key
        case 'mode'
            mode = val;
        case 'markers'
            markersOpt = lower(val);
        case 'nummarkers'
            numMarkers = val;
        case 'startindex'
            startIdx = val;
    end
end

handles = handles(:);
nCurves = length(handles);
for k = 1:nCurves
    h = handles(k);
    if ~ishandle(h)
        continue;
    end
    st = ak_plotStyle(startIdx + k - 1, mode);
    hType = get(h, 'Type');

    set(h, 'Color', st.color, 'LineWidth', st.lineWidth, 'Tag', 'AK_STYLED');

    if strcmpi(hType, 'stem')
        if ~strcmp(st.marker, 'none')
            set(h, 'Marker', st.marker, 'MarkerSize', st.markerSize, ...
                'MarkerFaceColor', st.markerFaceColor);
        else
            set(h, 'Marker', 'o', 'MarkerSize', st.markerSize, ...
                'MarkerFaceColor', st.color);
        end
        continue;
    end

    % Preserve 'none' line style for pure scatter/constellation plots
    curLS = get(h, 'LineStyle');
    if ~strcmp(curLS, 'none')
        set(h, 'LineStyle', st.lineStyle);
    end

    if strcmp(markersOpt, 'off')
        continue;
    end

    useMk = st.marker;
    if strcmp(markersOpt, 'on') && strcmp(useMk, 'none')
        useMk = 'o';
    end
    if strcmp(useMk, 'none')
        continue;
    end

    xdata = get(h, 'XData');
    nPts = numel(xdata);
    if nPts == 0
        continue;
    end

    if nPts <= 35 || strcmp(markersOpt, 'on')
        set(h, 'Marker', useMk, 'MarkerSize', st.markerSize, ...
            'MarkerFaceColor', st.markerFaceColor);
    elseif isprop(h, 'MarkerIndices')
        % Stagger sparse markers across curves so overlapping curves stay clear
        mCount = min(numMarkers, nPts);
        span = max(1, floor(nPts / (mCount + 1)));
        phase = mod((k - 1) * max(1, floor(span / max(2, nCurves))), span);
        idx = round(linspace(1 + phase, nPts - max(0, span - phase), mCount));
        idx = unique(max(1, min(nPts, idx)));
        set(h, 'Marker', useMk, 'MarkerSize', st.markerSize, ...
            'MarkerFaceColor', st.markerFaceColor, 'MarkerIndices', idx);
    end
end
end
