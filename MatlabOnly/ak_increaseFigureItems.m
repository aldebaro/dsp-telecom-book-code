function ak_increaseFigureItems(finalFormatting)
% function ak_increaseFigureItems(finalFormatting)
% Increase the size of items in the current figure, such as fonts and
% line widths.
%
% Options:
%   'font12Only'   : increase fonts only
%   'wider'        : increase fonts and line widths (default)
%   'legendInLatex': legacy option; use a larger font for LaTeX legends
%
% FontSize is set on the Legend object itself. This is important because
% legend labels are not ordinary Text objects, and changing the FontSize
% of objects returned by findall(...,'Type','Text') does not reliably
% resize legend entries, particularly when the legend Interpreter is latex.

if nargin == 0
    finalFormatting = 'wider';
end

% Get the current figure.
h = get(groot, 'CurrentFigure');
if isempty(h) || ~isgraphics(h, 'figure')
    error('ak_increaseFigureItems:NoCurrentFigure', ...
        'There is no current figure.');
end

myFontSize = 12;
latexLegendFontSize = 14;

switch finalFormatting
    case {'wider', 'font12Only', 'legendInLatex'}

        % Resize ordinary text objects (titles, labels, annotations, etc.).
        allText = findall(h, 'Type', 'Text');
        set(allText, 'FontSize', myFontSize);

        % Resize axes tick labels and axis labels.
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

        % Resize every legend explicitly. A Legend is a separate graphics
        % object; its FontSize must be changed directly. This also handles
        % legends whose Interpreter is 'latex'.
        legendHandles = findall(h, 'Type', 'Legend');
        for i = 1:numel(legendHandles)
            legendFontSize = myFontSize;

            % Preserve the historical larger size for the explicit
            % 'legendInLatex' option. For 'wider' and 'font12Only', use
            % the same 12-point size as the other figure text.
            if strcmp(finalFormatting, 'legendInLatex')
                legendFontSize = latexLegendFontSize;
            end

            set(legendHandles(i), 'FontSize', legendFontSize);
        end

        % Increase line widths and marker sizes only for 'wider' and the
        % legacy 'legendInLatex' option.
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
