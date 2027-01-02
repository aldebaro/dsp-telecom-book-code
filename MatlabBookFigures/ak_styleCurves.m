function ak_styleCurves(handles, varargin)
% function ak_styleCurves(handles, varargin)
% Aplicar estilos duplos coloridos + seguros para P&B (via ak_plotStyle) a um array de
% handles de linha ou stem.
%
% Pares Nome-Valor opcionais:
%   'Mode'       : 'auto' (padrão), 'bw', ou 'color'
%   'Markers'    : 'auto' (padrão), 'on', ou 'off'
%                  No modo 'auto':
%                    - curvas com <= 35 pontos recebem marcadores em cada amostra
%                    - curvas densas (> 35 pontos) recebem distribuição esparsa alternada
%                      MarkerIndices (~9 marcadores por curva) no MATLAB R2016b+
%   'NumMarkers' : contagem alvo de marcadores esparsos para curvas densas (padrão 9)
%   'StartIndex' : índice inicial do ak_plotStyle (padrão 1)
%
% Exemplo:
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

    % Preservar o estilo de linha 'none' para gráficos puros de dispersão/constelação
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
        % Alternar marcadores esparsos entre as curvas para que curvas sobrepostas permaneçam nítidas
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
