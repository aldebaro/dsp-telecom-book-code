%% Antes de usar o código, é importante definir o PATH de modo que
% O MATLAB/Octave consegue encontrar os arquivos.
% Assumindo que você está na pasta Code que contém as subpastas de
% interesse, então vá para o Matlab / Octave e execute este script
addpath([pwd filesep 'MatlabOctaveFunctions'],'-end')
addpath([pwd filesep 'MatlabOctaveThirdPartyFunctions'],'-end')
addpath([pwd filesep 'MatlabOnlyThirdPartyFunctions'],'-end')
addpath([pwd filesep 'MatlabOctaveCodeSnippets'],'-end')
addpath([pwd filesep 'MatlabOctaveBookExamples'],'-end')
addpath([pwd filesep 'MatlabBookFigures'],'-end')
%É mais elegante escolher o de baixo, mas não faz mal
%para incluir ambos:
addpath([pwd filesep 'MatlabOnly'],'-end')
addpath([pwd filesep 'OctaveOnly'],'-end')
%para salvar o caminho
savepath