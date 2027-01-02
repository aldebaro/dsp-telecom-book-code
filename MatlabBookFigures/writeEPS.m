function writeEPS(outputFileName, finalFormatting, outputFolder)
% function writeEPS(outputFileName, finalFormatting, outputFolder)
% Grava a figura atual como arquivo EPS na pasta Figures. Chama a função
% ak_increaseFigureItems a menos que finalFormatting == 'none'.
% O valor padrão de finalFormatting é 'wider'
% Ver ak_increaseFigureItems.
%TODO porque estou usando links simbólicos para o LaTeX, a definição
%da pasta de saída ficou mais complicada. Eu deveria usar um ambiente
%variável.
if nargin == 1
    finalFormatting='wider'; %o padrão é tornar os gráficos mais largos
end
if nargin < 3
    %O usuário não especificou um outputFolder.
    %Resolve a raiz do LaTeX de forma confiável em relação ao próprio writeEPS.m para que isso
    %funciona a partir de qualquer diretório de trabalho (incluindo run() de Applications/).
    scriptDir = fileparts(mfilename('fullpath'));
    latexRoot = fullfile(scriptDir, '..', '..', 'latex');
    appDir = [latexRoot '/ak_appendices/Figures/'];
    telecomDir = [latexRoot '/ak_telecombook/Figures/'];
    dspDir = [latexRoot '/ak_dspbook/Figures/'];

    %1) Se esta figura já pertence a um dos três livro/apêndice
    %   Pastas de figuras; atualize no local para que duplicatas nunca sejam criadas.
    outputFolder = '';
    existingDirs = {appDir, telecomDir, dspDir};
    for k = 1:length(existingDirs)
        if exist([existingDirs{k} outputFileName '.eps'], 'file')
            outputFolder = existingDirs{k};
            break;
        end
    end

    %2) Para figuras novas, respeitar AK_BOOK_FIGURES_FOLDER (definida por
    %   generate_ak_dsp_book_figures / generate_ak_telecom_book_figures;
    %   variáveis de ambiente sobrevivem a 'clear all' dentro de scripts individuais).
    if isempty(outputFolder)
        envFolder = getenv('AK_BOOK_FIGURES_FOLDER');
        if ~isempty(envFolder)
            if exist(envFolder, 'dir')
                outputFolder = envFolder;
            elseif exist(fullfile(latexRoot, envFolder), 'dir')
                outputFolder = fullfile(latexRoot, envFolder);
            end
            if ~isempty(outputFolder) && outputFolder(end) ~= '/' && outputFolder(end) ~= '\'
                outputFolder = [outputFolder '/'];
            end
        end
    end

    %3) Fallback final para caminhos relativos ou dspDir.
    if isempty(outputFolder)
        candidates = { ...
            '../../Figures/', ...
            '../../../Figures/', ...
            '../../latex/ak_dspbook/Figures/', ...
            '../../../latex/ak_dspbook/Figures/', ...
            dspDir ...
        };
        outputFolder = candidates{end};
        for k = 1:length(candidates)
            if exist(candidates{k}, 'dir')
                outputFolder = candidates{k};
                break;
            end
        end
    end
end

isBW = strcmp(getenv('AK_BW_FIGURES'), '1');
figLang = lower(strtrim(getenv('AK_FIG_LANG')));
if strcmp(figLang, 'bp') || strcmp(figLang, 'pt-br') || strcmp(figLang, 'pt_br')
    figLang = 'pt';
end

% Direciona figuras para diretórios dedicados em P&B ou localizados quando AK_BW_FIGURES=1
% ou AK_FIG_LANG não é inglês, deixando Figures/ em cores canônico em EN intacto:
%   - AK_BW_FIGURES=1, AK_FIG_LANG=''/'en' -> ak_dspbook_bw/Figures/
%   - AK_BW_FIGURES=1, AK_FIG_LANG='pt'    -> ak_dspbook_pt_bw/Figures/
%   - AK_BW_FIGURES=0, AK_FIG_LANG='pt'    -> ak_dspbook_pt/Figures/
%   - AK_BW_FIGURES_FOLDER explícito sobrescreve a pasta de destino (relativa a latex/ ou abs)
%   - AK_BW_INPLACE=1 opcional força a sobrescrita da pasta de cores resolvida no próprio local.
if (isBW || (~isempty(figLang) && ~strcmp(figLang, 'en'))) && ~strcmp(getenv('AK_BW_INPLACE'), '1')
    scriptDirBW = fileparts(mfilename('fullpath'));
    latexRootBW = fullfile(scriptDirBW, '..', '..', 'latex');
    bwEnvFolder = getenv('AK_BW_FIGURES_FOLDER');
    if ~isempty(bwEnvFolder)
        if exist(bwEnvFolder, 'dir') || ~isempty(regexp(bwEnvFolder, '^[A-Za-z]:[/\\]|^/', 'once'))
            outputFolder = bwEnvFolder;
        else
            outputFolder = fullfile(latexRootBW, bwEnvFolder);
        end
    else
        bwLang = lower(strtrim(getenv('AK_BW_LANG')));
        if isempty(bwLang)
            bwLang = figLang;
        end
        if isBW
            if strcmp(bwLang, 'pt') || strcmp(bwLang, 'bp') || strcmp(bwLang, 'pt-br')
                outputFolder = fullfile(latexRootBW, 'ak_dspbook_pt_bw', 'Figures');
            elseif strcmp(bwLang, 'telecom')
                outputFolder = fullfile(latexRootBW, 'ak_telecombook_bw', 'Figures');
            else
                outputFolder = fullfile(latexRootBW, 'ak_dspbook_bw', 'Figures');
            end
        elseif strcmp(figLang, 'pt')
            outputFolder = fullfile(latexRootBW, 'ak_dspbook_pt', 'Figures');
        elseif ~isempty(figLang) && ~strcmp(figLang, 'en')
            outputFolder = fullfile(latexRootBW, ['ak_dspbook_' figLang], 'Figures');
        end
    end
    outputFolder = strrep(outputFolder, '\', '/');
    if outputFolder(end) ~= '/'
        outputFolder = [outputFolder '/'];
    end
    if ~exist(outputFolder, 'dir')
        mkdir(outputFolder);
    end
end

%drawnow % garantir que a figura seja concluída
%% Torna os itens da figura maiores, se solicitado
if ~strcmp(finalFormatting, 'none')
    ak_increaseFigureItems(finalFormatting);
end

%% Aplicar estilo global de impressão em P&B quando AK_BW_FIGURES=1
if isBW
    ak_applyBWFigureStyle(gcf);
end

%% Traduz o texto da figura quando AK_FIG_LANG está definido (ex.: 'pt')
if ~isempty(figLang) && ~strcmp(figLang, 'en')
    ak_translateFigure(gcf, figLang);
end

%% Imprimir o arquivo EPS
%isto é equivalente a
%print -depsc ../../Figures/outputFileName.eps

fullPathFileName = [outputFolder outputFileName '.eps'];

% excluir versões png e pdf nesta pasta
png_fullPathFileName = [outputFolder outputFileName '.png'];
pdf_fullPathFileName = [outputFolder outputFileName '.pdf'];

disp(['Printing ' fullPathFileName]);
if 1
    %estilo antigo
    %da URL:
    %http://www.mathworks.com/access/helpdesk/help/techdoc/index.html?/access/helpdesk/help/techdoc/creating_plots/f3-124745.html
    %Este exemplo mostra como imprimir ou exportar sua figura no mesmo tamanho em que ela está
    %exibido na sua tela.
    %Definir a propriedade PaperPositionMode como auto antes de imprimir a figura.
    %Se depois você quiser imprimir a figura no tamanho original, defina
    %PaperPositionMode de volta para 'manual'.
    set(gcf, 'PaperPositionMode', 'auto'); %isto é feito em export_fig
    if isBW
        % EPS em escala de cinza real de 256 níveis para edições impressas em P&B:
        % ak_applyBWFigureStyle já mapeou todas as cores/mapas de cores para cinza neutro
        % (R=G=B). Use -depsc (NÃO -deps, que força todos os traços/malhas vetoriais a
        % 1 bit preto sólido 0 setgray!). A conversão para PDF abaixo força DeviceGray.
        print(gcf,'-depsc',fullPathFileName);
    elseif 0
        print(gcf,'-depsc',fullPathFileName);
    else
        %para usar CMYK, veja:
        %http://www.mathworks.com/help/matlab/creating_plots/changing-a-figures-settings.html#f3-99776
        %e
        %http://www.mathworks.com/support/solutions/en/data/1-7XCA91/index.html?product=ML&solution=1-7XCA91
        print(gcf,'-depsc','-cmyk',fullPathFileName);
    end
else
    %usando o pacote export_fig:
    %http://sites.google.com/site/oliverwoodford/software/export_fig
    %É necessário instalar: http://www.foolabs.com/xpdf/download.html
    set(gcf, 'Color', 'w');
    if 1 %para o espaço de cores CMYK:
        eval(['export_fig ' fullPathFileName ' -painters -q100 -RGB -r600 -CMYK']);
    else %para o espaço de cores cinza (figuras em preto e branco)
        eval(['export_fig ' fullPathFileName ' -painters -q100 -RGB -r600 -gray']);
    end
end

if exist(png_fullPathFileName,'file')
    delete(png_fullPathFileName)
    disp(['Deleting ' png_fullPathFileName]);
end

if exist(pdf_fullPathFileName,'file')
    delete(pdf_fullPathFileName)
    disp(['Deleting ' pdf_fullPathFileName]);
end

% Regenera PDF junto com EPS para que o pdflatex nas pastas irmãs do livro
% (por exemplo, ../ak_appendices/Figures/) não falhe sob o epstopdf restrito.
% Executa a partir de outputFolder com um nome de arquivo simples porque miktex-epstopdf
% rejeita caminhos pai ('..') e absolutos no modo restrito.
% Para edições em P&B (isBW), imponha o espaço de cores DeviceGray estrito (256 tons de cinza
% níveis, 0% de tinta colorida) via Ghostscript para pré-verificação POD (KDP / Clube de Autores).
epsFileOnly = [outputFileName '.eps'];
pdfFileOnly = [outputFileName '.pdf'];
oldDir = pwd;
try
    cd(outputFolder);
    if isBW
        gsFlags = ['-q -dNOPAUSE -dBATCH -dSAFER -dEPSCrop ' ...
                   '-sDEVICE=pdfwrite -sProcessColorModel=DeviceGray ' ...
                   '-sColorConversionStrategy=Gray -sOutputFile="' pdfFileOnly '" "' epsFileOnly '"'];
        [gsStatus, ~] = system(['mgs ' gsFlags]);
        if gsStatus ~= 0
            [gsStatus, ~] = system(['gs ' gsFlags]);
        end
        if gsStatus ~= 0
            [epstopdfStatus, ~] = system(['miktex-epstopdf "' epsFileOnly '"']);
            if epstopdfStatus ~= 0
                system(['epstopdf "' epsFileOnly '"']);
            end
        end
    else
        [epstopdfStatus, ~] = system(['miktex-epstopdf "' epsFileOnly '"']);
        if epstopdfStatus ~= 0
            system(['epstopdf "' epsFileOnly '"']);
        end
    end
    cd(oldDir);
catch
    cd(oldDir);
end
