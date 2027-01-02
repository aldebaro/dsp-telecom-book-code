%definir constantes globais
global showPlots syncBits syncSymbols Lh

if ~exist('GSMtop','var')
    error('You need to execute GSMsim_config while in GSM config folder')
end

showPlots=1; %use 1 para mostrar gráficos

Lh = 4; %a dispersão de canal assumida. Ela determinará
%o comprimento da resposta ao impulso estimada por ak_mafi, etc.
%valores possíveis: [2, 4]

%bits de sincronismo usados no burst de sincronização (SB)
syncBits = [1, 0, 1, 1, 1, 0, 0, 1, 0, 1, 1, 0, 0, 0, ...
    1, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 1, 1, 1, ...
    1, 0, 0, 1, 0, 1, 1, 0, 1, 0, 1, 0, 0, 0, 1, 0, 1, ...
    0, 1, 1, 1, 0, 1, 1, 0, 0, 0, 0, 1, 1, 0, 1, 1];
%mapear bits de sincronismo para símbolos GMSK
syncSymbols = T_SEQ_gen(syncBits); %em SB

%inicializar geradores de números aleatórios
rng('default')
rng(0)
%rand('twister',0); %obsoleto
%randn('state',0);

%ativar avisos ao usar o Matlab (às vezes está desativado)
%w = warning ('on','all');

global debugWithArtificialFile 
% Selecione o arquivo para analisar
fileNumber=8; %há 9 arquivos. Escolha um número entre 1 e 9
%Obs: o arquivo 1 não tem um FCCH. Use 8 para testes e 6 para longo
%sinal de duração. O arquivo 4 altera o BCC e o PLM em algumas rajadas (bursts). Arquivo
%9 (chamado beacon.cfile) deve ser primeiro gerado artificialmente com 
%script ak_CreateC0T0BeaconSignal. O arquivo 7 tem vários checksums corretos.

% Obtém os dados de um arquivo:
%Selecione uma pasta e termine com barra (/ ou \). Por exemplo:
%folder='C:/gits/Latex/ak_dspbook/Code/Applications/GSM_PHY_Analysis/';
%folder='C:/ak/Classes/Pos_PDSemFPGAeDSP/Projetos1aSemana/GSM_analysis/RawFiles/';
folder='./GSMSignalFiles/'; %pasta padrão usando caminho relativo
if fileNumber==9
    debugWithArtificialFile = 1;
else 
    debugWithArtificialFile = 0;
    %error('Wrong configuration of fileNumber and debugWithArtificialFile');
end
