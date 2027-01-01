function ak_applyBWFigureStyle(fig)
% function ak_applyBWFigureStyle(fig)
% Convert a MATLAB/Octave figure into high-contrast, publication-quality
% black-and-white / grayscale styling suitable for monochrome book printing.
%
% Invoked automatically by writeEPS.m whenever getenv('AK_BW_FIGURES') == '1'.
% Safe to run on both already-styled figures (Tag == 'AK_STYLED') and legacy
% scripts that rely on default RGB colors or jet/parula colormaps.

if nargin < 1 || isempty(fig)
    fig = gcf;
end

set(fig, 'Color', 'w');

%% 1. Colormaps for images, spectrograms, and 3D surfaces
allAxes = findall(fig, 'Type', 'axes');
hasImage = ~isempty(findall(fig, 'Type', 'image'));
hasSurface = ~isempty(findall(fig, 'Type', 'surface'));

if hasImage || hasSurface
    % Check per-axes colormaps FIRST (MATLAB R2014b+):
    % Calling colormap(fig, ...) overwrites child axes colormaps even when an
    % axes already had an explicit grayscale colormap (e.g. lenna_eye via
    % colormap(map) while fig.Colormap remained parula!).
    hasPerAxesCmap = false;
    for a = 1:length(allAxes)
        ax = allAxes(a);
        if isprop(ax, 'Colormap')
            hasPerAxesCmap = true;
            axHasSurf = ~isempty(findall(ax, 'Type', 'surface'));
            axHasImg  = ~isempty(findall(ax, 'Type', 'image'));
            if ~(axHasImg || axHasSurf)
                continue;
            end
            axCmap = get(ax, 'Colormap');
            if ~isAlreadyGrayscale(axCmap)
                if axHasSurf && ~axHasImg
                    % Mid-to-light grayscale ramp so overlaid black 3D curves pop
                    ramp = linspace(0.86, 0.28, 256)';
                    set(ax, 'Colormap', [ramp, ramp, ramp]);
                else
                    % Inverted grayscale: white background (low) -> black peaks (high)
                    % Saves print ink and maximizes contrast for spectrograms/heatmaps
                    set(ax, 'Colormap', flipud(gray(256)));
                end
            end
        end
    end
    % Fallback for Octave / older MATLAB without per-axes Colormap property
    if ~hasPerAxesCmap
        figCmap = get(fig, 'Colormap');
        if ~isAlreadyGrayscale(figCmap)
            if hasSurface && ~hasImage
                ramp = linspace(0.86, 0.28, 256)';
                colormap(fig, [ramp, ramp, ramp]);
            else
                colormap(fig, flipud(gray(256)));
            end
        end
    end
end

%% 2. Process each axes (lines, stems, bars, patches, text, grid)
for a = 1:length(allAxes)
    ax = allAxes(a);
    axTag = get(ax, 'Tag');
    if strcmpi(axTag, 'legend') || strcmpi(axTag, 'Colorbar')
        continue;
    end

    % Subtle light-gray grid so gridlines never compete with curves in B&W
    if isprop(ax, 'GridColor')
        set(ax, 'GridColor', [0.72 0.72 0.72], 'GridAlpha', 0.6);
    end
    if isprop(ax, 'MinorGridColor')
        set(ax, 'MinorGridColor', [0.85 0.85 0.85]);
    end

    % ---- Lines ----
    axChildren = get(ax, 'Children');
    lineHandles = [];
    for c = length(axChildren):-1:1 % plotting order (oldest first)
        ch = axChildren(c);
        if strcmpi(get(ch, 'Type'), 'line') && strcmpi(get(ch, 'Visible'), 'on')
            lineHandles(end+1) = ch; %#ok<AGROW>
        end
    end

    nLines = length(lineHandles);
    if nLines > 0
        % Count distinct colors among unstyled solid lines
        unstyledSolid = [];
        for i = 1:nLines
            h = lineHandles(i);
            if strcmp(get(h, 'Tag'), 'AK_STYLED')
                % Ensure color is grayscale
                set(h, 'Color', rgbToPrintGray(get(h, 'Color'), 0.68));
                continue;
            end
            ls = get(h, 'LineStyle');
            mk = get(h, 'Marker');
            if strcmp(ls, '-') && strcmp(mk, 'none')
                unstyledSolid(end+1) = h; %#ok<AGROW>
            else
                % Preserve existing dashes/markers, remap color to crisp grayscale
                col = rgbToPrintGray(get(h, 'Color'), 0.62);
                set(h, 'Color', col);
                if isprop(h, 'MarkerEdgeColor')
                    mec = get(h, 'MarkerEdgeColor');
                    if isnumeric(mec)
                        set(h, 'MarkerEdgeColor', rgbToPrintGray(mec, 0.55));
                    end
                end
                if isprop(h, 'MarkerFaceColor')
                    mfc = get(h, 'MarkerFaceColor');
                    if isnumeric(mfc) && mean(mfc) < 0.92
                        set(h, 'MarkerFaceColor', rgbToPrintGray(mfc, 0.72));
                    end
                end
            end
        end

        nUS = length(unstyledSolid);
        if nUS == 1
            % Single solid curve -> pure crisp black
            set(unstyledSolid(1), 'Color', [0 0 0]);
        elseif nUS >= 2 && nUS <= 8
            % Check if all curves share the exact same color (e.g., grid/envelope/eye)
            cols = zeros(nUS, 3);
            for i = 1:nUS
                cols(i, :) = get(unstyledSolid(i), 'Color');
            end
            uniqueCols = unique(round(cols * 100), 'rows');
            hasLegend = false;
            if isprop(ax, 'Legend') && ~isempty(get(ax, 'Legend'))
                hasLegend = true;
            end
            if size(uniqueCols, 1) >= 2 || hasLegend
                % Distinct curves: assign full B&W-safe line styles + markers
                ak_styleCurves(unstyledSolid, 'Mode', 'bw', 'Markers', 'auto');
            else
                % Uniform collection of traces (e.g. multiple realizations)
                for i = 1:nUS
                    set(unstyledSolid(i), 'Color', [0.15 0.15 0.15]);
                end
            end
        elseif nUS > 8
            % High-count trace plots (e.g. eye diagrams): map each color cleanly
            for i = 1:nUS
                set(unstyledSolid(i), 'Color', rgbToPrintGray(get(unstyledSolid(i), 'Color'), 0.55));
            end
        end
    end

    % ---- Stems ----
    stemHandles = [];
    for c = length(axChildren):-1:1
        ch = axChildren(c);
        if strcmpi(get(ch, 'Type'), 'stem') && strcmpi(get(ch, 'Visible'), 'on')
            stemHandles(end+1) = ch; %#ok<AGROW>
        end
    end
    if length(stemHandles) == 1
        if ~strcmp(get(stemHandles(1), 'Tag'), 'AK_STYLED')
            set(stemHandles(1), 'Color', [0 0 0]);
        else
            set(stemHandles(1), 'Color', rgbToPrintGray(get(stemHandles(1), 'Color'), 0.65));
        end
    elseif length(stemHandles) >= 2
        for i = 1:length(stemHandles)
            h = stemHandles(i);
            if ~strcmp(get(h, 'Tag'), 'AK_STYLED')
                ak_styleCurves(h, 'Mode', 'bw', 'StartIndex', i);
            else
                set(h, 'Color', rgbToPrintGray(get(h, 'Color'), 0.65));
            end
        end
    end

    % ---- Bars / Histograms / Patches / Areas ----
    patchTypes = {'bar', 'histogram', 'patch', 'area', 'stair'};
    for p = 1:length(patchTypes)
        objs = findall(ax, 'Type', patchTypes{p});
        for i = 1:length(objs)
            obj = objs(i);
            if isprop(obj, 'FaceColor')
                fc = get(obj, 'FaceColor');
                if isnumeric(fc) && numel(fc) == 3
                    g = min(0.84, max(0.35, 0.299*fc(1) + 0.587*fc(2) + 0.114*fc(3)));
                    set(obj, 'FaceColor', [g g g]);
                end
            end
            if isprop(obj, 'EdgeColor')
                ec = get(obj, 'EdgeColor');
                if isnumeric(ec) && numel(ec) == 3
                    set(obj, 'EdgeColor', rgbToPrintGray(ec, 0.45));
                end
            end
            if isprop(obj, 'Color')
                col = get(obj, 'Color');
                if isnumeric(col) && numel(col) == 3
                    set(obj, 'Color', rgbToPrintGray(col, 0.60));
                end
            end
        end
    end

    % ---- Scatter objects (MATLAB R2014b+) ----
    scatters = findall(ax, 'Type', 'scatter');
    for i = 1:length(scatters)
        sc = scatters(i);
        if isprop(sc, 'MarkerEdgeColor')
            mec = get(sc, 'MarkerEdgeColor');
            if isnumeric(mec) && numel(mec) == 3
                set(sc, 'MarkerEdgeColor', rgbToPrintGray(mec, 0.50));
            end
        end
        if isprop(sc, 'MarkerFaceColor')
            mfc = get(sc, 'MarkerFaceColor');
            if isnumeric(mfc) && numel(mfc) == 3 && mean(mfc) < 0.92
                set(sc, 'MarkerFaceColor', rgbToPrintGray(mfc, 0.72));
            end
        end
    end

    % ---- Text inside axes ----
    axTexts = findall(ax, 'Type', 'text');
    axHasImage = ~isempty(findall(ax, 'Type', 'image'));
    % Only auto-add white pill halo when there are sparse interior annotations
    % (<= 15 text items) so dense overlays do not turn into overlapping ribbons.
    allowHalo = axHasImage && (length(axTexts) <= 18);
    for i = 1:length(axTexts)
        tx = axTexts(i);
        tc = get(tx, 'Color');
        if isnumeric(tc) && numel(tc) == 3
            lum = 0.299*tc(1) + 0.587*tc(2) + 0.114*tc(3);
            if lum < 0.92 % keep explicit white labels on dark regions
                set(tx, 'Color', [0 0 0]);
                if allowHalo && isprop(tx, 'BackgroundColor') && ...
                        ischar(get(tx, 'BackgroundColor')) && ...
                        strcmpi(get(tx, 'BackgroundColor'), 'none')
                    if tx ~= get(ax, 'XLabel') && tx ~= get(ax, 'YLabel') && tx ~= get(ax, 'Title')
                        set(tx, 'BackgroundColor', 'w', 'Margin', 0.5);
                    end
                end
            end
        end
    end
end

%% 3. Figure-level annotations (arrows, textarrows, textboxes, lines)
annotTypes = {'arrow', 'textarrow', 'doublearrow', 'textboxshape', 'arrowshape', ...
              'textarrowshape', 'doubleendarrowshape', 'lineshape'};
for t = 1:length(annotTypes)
    annots = findall(fig, 'Type', annotTypes{t});
    for i = 1:length(annots)
        obj = annots(i);
        if isprop(obj, 'Color')
            c = get(obj, 'Color');
            if isnumeric(c) && numel(c) == 3 && mean(c) < 0.92
                set(obj, 'Color', [0 0 0]);
            end
        end
        if isprop(obj, 'TextColor')
            c = get(obj, 'TextColor');
            if isnumeric(c) && numel(c) == 3 && mean(c) < 0.92
                set(obj, 'TextColor', [0 0 0]);
            end
        end
    end
end
end

function tf = isAlreadyGrayscale(cmap)
if isempty(cmap) || size(cmap, 2) ~= 3
    tf = false;
    return;
end
tf = max(abs(cmap(:,1) - cmap(:,2))) < 1e-3 && ...
     max(abs(cmap(:,2) - cmap(:,3))) < 1e-3;
end

function gRGB = rgbToPrintGray(rgb, maxGray)
if nargin < 2
    maxGray = 0.65;
end
if ~isnumeric(rgb) || numel(rgb) ~= 3
    gRGB = [0 0 0];
    return;
end
% Map pure bright primaries (yellow/cyan/green/red/blue) to crisp print gray
lum = 0.299*rgb(1) + 0.587*rgb(2) + 0.114*rgb(3);
% Preserve near-white (e.g. intentional white stroke); clamp everything else
if lum > 0.95
    g = 1.0;
else
    g = min(maxGray, max(0.0, lum));
end
gRGB = [g g g];
end
