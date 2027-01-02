function s = ak_plotStyle(k, mode)
% function s = ak_plotStyle(k, mode)
% Retorna propriedades de estilo de plotagem compatíveis com cor e P&B para o índice de curva k.
%
% Usa uma paleta Okabe-Ito segura para daltônicos ordenada por luminância combinada com
% estilos de linha, marcadores e espessuras de linha distintos para que cada curva permaneça
% claramente distinguível tanto em PDF/HTML colorido quanto em impressão em P&B/escala de cinza.
%
% Resolução de modo:
%   - mode omitido ou 'auto': verifica getenv('AK_BW_FIGURES') == '1'
%   - mode == 'bw'          : força tons de cinza puros calibrados
%   - mode == 'color'       : força tons Okabe-Ito seguros para daltônicos
%
% Campos da struct retornada:
%   s.color           - vetor RGB 1x3
%   s.lineStyle       - '-', '--', '-.', ou ':'
%   s.marker          - 'none', 'o', 's', '^', 'd', 'x', 'v', '+'
%   s.lineWidth       - largura de linha escalar
%   s.markerSize      - tamanho de marcador escalar
%   s.markerFaceColor - 'w' (vazado) ou 'none'
%   s.isBW            - logical true no modo P&B puro
%   s.args            - array de células {'LineStyle',...,'Color',...,'LineWidth',...,'Tag','AK_STYLED'}
%   s.markerArgs      - array de células adicionando Marker, MarkerSize, MarkerFaceColor
%
% Exemplo:
%   s1 = ak_plotStyle(1);
%   s2 = ak_plotStyle(2);
%   plot(n, y1, s1.args{:}); hold on;
%   plot(n, y2, s2.markerArgs{:});

if nargin < 1 || isempty(k)
    k = 1;
end
if nargin < 2 || isempty(mode)
    mode = 'auto';
end

if strcmpi(mode, 'bw')
    isBW = true;
elseif strcmpi(mode, 'color')
    isBW = false;
else
    isBW = strcmp(getenv('AK_BW_FIGURES'), '1');
end

% Paleta Okabe-Ito separada por luminância e segura para daltônicos
colorPalette = [ ...
    0.00, 0.00, 0.00; ... % 1: Black            (Y = 0.00)
    0.00, 0.45, 0.70; ... % 2: Okabe-Ito Blue   (Y = 0.34)
    0.84, 0.37, 0.00; ... % 3: Vermilion        (Y = 0.47)
    0.00, 0.62, 0.45; ... % 4: Bluish Green     (Y = 0.47)
    0.80, 0.47, 0.65; ... % 5: Reddish Purple   (Y = 0.58)
    0.35, 0.70, 0.90; ... % 6: Sky Blue         (Y = 0.63)
    0.90, 0.62, 0.00; ... % 7: Orange           (Y = 0.66)
    0.40, 0.40, 0.40  ... % 8: Medium Gray      (Y = 0.40)
];

% Paleta calibrada em tons de cinza de alto contraste (nunca desaparece no papel branco)
bwPalette = [ ...
    0.00, 0.00, 0.00; ... % 1: Black
    0.32, 0.32, 0.32; ... % 2: Dark gray
    0.54, 0.54, 0.54; ... % 3: Mid gray
    0.18, 0.18, 0.18; ... % 4: Charcoal
    0.44, 0.44, 0.44; ... % 5: Medium-dark gray
    0.64, 0.64, 0.64; ... % 6: Light-mid gray
    0.26, 0.26, 0.26; ... % 7: Deep gray
    0.50, 0.50, 0.50  ... % 8: Neutral gray
];

lineStyles  = {'-', '--', '-.', ':', '-', '--', '-.', ':'};
markers     = {'none', 'o', 's', '^', 'd', 'x', 'v', '+'};
lineWidths  = [2.2, 1.7, 1.7, 1.9, 1.6, 1.6, 1.6, 1.6];
markerSizes = [6, 6, 6, 6, 6, 7, 6, 7];

idx = mod(k - 1, size(colorPalette, 1)) + 1;

if isBW
    col = bwPalette(idx, :);
else
    col = colorPalette(idx, :);
end

ls = lineStyles{idx};
mk = markers{idx};
lw = lineWidths(idx);
ms = markerSizes(idx);
if strcmp(mk, 'x') || strcmp(mk, '+') || strcmp(mk, 'none')
    mfc = 'none';
else
    mfc = 'w';
end

s.color = col;
s.lineStyle = ls;
s.marker = mk;
s.lineWidth = lw;
s.markerSize = ms;
s.markerFaceColor = mfc;
s.isBW = isBW;

s.args = {'LineStyle', ls, 'Color', col, 'LineWidth', lw, 'Tag', 'AK_STYLED'};
if strcmp(mk, 'none')
    s.markerArgs = s.args;
else
    s.markerArgs = {'LineStyle', ls, 'Color', col, 'LineWidth', lw, ...
        'Marker', mk, 'MarkerSize', ms, 'MarkerFaceColor', mfc, 'Tag', 'AK_STYLED'};
end
end
