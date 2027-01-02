function ak_increaseFigureItems(finalFormatting)
% function ak_increaseFigureItems(finalFormatting)
% Aumenta o tamanho dos itens na figura atual, como fontes e
% larguras de linha.
%
% Opções:
%   'font12Only'   : aumenta apenas as fontes
%   'wider'        : aumenta fontes e larguras de linha (padrão)
%   'legendInLatex': opção legada; usa uma fonte maior para legendas em LaTeX
%
% FontSize é definido no próprio objeto Legend. Isso é importante porque
% os rótulos de legenda não são objetos Text comuns, e alterar FontSize
% de objetos retornados por findall(...,'Type','Text') não permite, de forma confiável,
% redimensionar as entradas da legenda, particularmente quando o Interpreter da legenda for latex.

if nargin == 0
    finalFormatting = 'wider';
end

% Obter a figura atual.
h = get(groot, 'CurrentFigure');
if isempty(h) || ~isgraphics(h, 'figure')
    error('ak_increaseFigureItems:NoCurrentFigure', ...
        'There is no current figure.');
end

myFontSize = 12;
latexLegendFontSize = 14;

switch finalFormatting
    case {'wider', 'font12Only', 'legendInLatex'}

        % Redimensiona objetos de texto comuns (títulos, rótulos, anotações, etc.).
        allText = findall(h, 'Type', 'Text');
        set(allText, 'FontSize', myFontSize);

        % Redimensiona os rótulos de marcação e os rótulos dos eixos.
        axesHandle = findall(h, 'Type', 'axes');
        for i = 1:numel(axesHandle)
            set(axesHandle(i), 'FontSize', myFontSize);

            xlHandle = get(axesHandle(i), 'XLabel');
            ylHandle = get(axesHandle(i), 'YLabel');
            zlHandle = get(axesHandle(i), 'ZLabel');
            titleHandle = get(axesHandle(i), 'Title');

            set([xlHandle, ylHandle, zlHandle, titleHandle], ...
                'FontSize', myFontSize);
        end

        % Redimensiona cada legenda explicitamente. Uma Legend é um gráfico separado
        % objeto; seu FontSize deve ser alterado diretamente. Isso também trata
        % legendas cujo Interpreter é 'latex'.
        legendHandles = findall(h, 'Type', 'Legend');
        for i = 1:numel(legendHandles)
            legendFontSize = myFontSize;

            % Preservar o tamanho maior histórico para o explícito
            % opção 'legendInLatex'. Para 'wider' e 'font12Only', use
            % o mesmo tamanho de 12 pontos que o restante do texto da figura.
            if strcmp(finalFormatting, 'legendInLatex')
                legendFontSize = latexLegendFontSize;
            end

            set(legendHandles(i), 'FontSize', legendFontSize);
        end

        % Aumenta as espessuras de linha e os tamanhos dos marcadores apenas para 'wider' e o
        % opção legada 'legendInLatex'.
        if strcmp(finalFormatting, 'wider') || ...
                strcmp(finalFormatting, 'legendInLatex')
            linesHandle = findall(h, 'Type', 'line');
            for i = 1:numel(linesHandle)
                if ~strcmp(get(linesHandle(i), 'Tag'), 'AK_STYLED')
                    set(linesHandle(i), 'LineWidth', 3, ...
                        'MarkerSize', myFontSize - 2);
                end
            end
        end

    otherwise
        error('ak_increaseFigureItems:UnsupportedFormat', ...
            ['Format ''%s'' not supported. Use ''wider'', ' ...
             '''font12Only'', or ''legendInLatex''.'], finalFormatting);
end
end
