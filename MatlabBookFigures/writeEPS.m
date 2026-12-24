function writeEPS(outputFileName, finalFormatting, outputFolder)
% function writeEPS(outputFileName, finalFormatting, outputFolder)
% Write current figure as EPS file in folder Figures. Calls function
% ak_increaseFigureItems unless finalFormatting == 'none'.
% Default value of finalFormatting is 'wider'
% See ak_increaseFigureItems.
%TODO because I am using symbolic links for the latex, the definition
%of the output folder got more tricky. I should use an environment
%variable.
if nargin == 1
    finalFormatting='wider'; %default is to make plots wider
end
if nargin < 3
    %User did not specify an outputFolder.
    %Resolve the latex root reliably relative to writeEPS.m itself so this
    %works from any working directory (including run() from Applications/).
    scriptDir = fileparts(mfilename('fullpath'));
    latexRoot = fullfile(scriptDir, '..', '..', 'latex');
    appDir = [latexRoot '/ak_appendices/Figures/'];
    telecomDir = [latexRoot '/ak_telecombook/Figures/'];
    dspDir = [latexRoot '/ak_dspbook/Figures/'];

    %1) If this figure already belongs to one of the three book/appendix
    %   Figures folders, update it in place so duplicates are never created.
    outputFolder = '';
    existingDirs = {appDir, telecomDir, dspDir};
    for k = 1:length(existingDirs)
        if exist([existingDirs{k} outputFileName '.eps'], 'file')
            outputFolder = existingDirs{k};
            break;
        end
    end

    %2) For brand-new figures, honor AK_BOOK_FIGURES_FOLDER (set by
    %   generate_ak_dsp_book_figures / generate_ak_telecom_book_figures;
    %   environment variables survive 'clear all' inside individual scripts).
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

    %3) Final fallback to relative paths or dspDir.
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

%drawnow %make sure figure is completed
%% Make figure items larger, if requested
if ~strcmp(finalFormatting, 'none')
    ak_increaseFigureItems(finalFormatting);
end

%% Print the EPS file
%this is equivalent to
%print -depsc ../../Figures/outputFileName.eps

fullPathFileName = [outputFolder outputFileName '.eps'];

% delete png and pdf versions in this folder
png_fullPathFileName = [outputFolder outputFileName '.png'];
pdf_fullPathFileName = [outputFolder outputFileName '.pdf'];

disp(['Printing ' fullPathFileName]);
if 1
    %old style
    %from URL:
    %http://www.mathworks.com/access/helpdesk/help/techdoc/index.html?/access/helpdesk/help/techdoc/creating_plots/f3-124745.html
    %This example shows how to print or export your figure the same size it is
    %displayed on your screen.
    %Set the PaperPositionMode property to auto before printing the figure.
    %If later you want to print the figure at its original size, set
    %PaperPositionMode back to 'manual'.
    set(gcf, 'PaperPositionMode', 'auto'); %this is done in export_fig
    if 0
        print(gcf,'-depsc',fullPathFileName);
    else
        %to use CMYK, seee:
        %http://www.mathworks.com/help/matlab/creating_plots/changing-a-figures-settings.html#f3-99776
        %and
        %http://www.mathworks.com/support/solutions/en/data/1-7XCA91/index.html?product=ML&solution=1-7XCA91
        print(gcf,'-depsc','-cmyk',fullPathFileName);
    end
else
    %using the export_fig package:
    %http://sites.google.com/site/oliverwoodford/software/export_fig
    %Need to install: http://www.foolabs.com/xpdf/download.html
    set(gcf, 'Color', 'w');
    if 1 %for CMYK color space:
        eval(['export_fig ' fullPathFileName ' -painters -q100 -RGB -r600 -CMYK']);
    else %for gray color space (black and white figures)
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

% Regenerate PDF alongside EPS so pdflatex in sibling book folders
% (e.g., ../ak_appendices/Figures/) does not fail under restricted epstopdf.
% Run from outputFolder with a bare filename because miktex-epstopdf
% rejects parent ('..') and absolute paths in restricted mode.
epsFileOnly = [outputFileName '.eps'];
oldDir = pwd;
try
    cd(outputFolder);
    [epstopdfStatus, ~] = system(['miktex-epstopdf "' epsFileOnly '"']);
    if epstopdfStatus ~= 0
        system(['epstopdf "' epsFileOnly '"']);
    end
    cd(oldDir);
catch
    cd(oldDir);
end
