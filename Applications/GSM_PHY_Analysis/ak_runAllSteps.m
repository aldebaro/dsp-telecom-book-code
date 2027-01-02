%% Executa scripts para análise de sinal GSM
%clear * %limpa todas as variáveis, exceto breakpoints
if ~exist('GSMtop','var')
    error('You need to execute GSMsim_config while in GSM config folder')
end
gsm_set %definir algumas variáveis globais (do pacote GSMsim)
global debugWithArtificialFile showPlots
showPlots=0; %use 1 para mostrar gráficos
% Selecione o arquivo para analisar (o arquivo 8 é o usado no livro)
fileNumber=9; %há 9 arquivos. Escolha um número entre 1 e 9
%Obs: o arquivo 1 não tem um FCCH. Use 8 para testes e 6 para longo
%sinal de duração. O arquivo 4 altera o BCC e o PLM em algumas rajadas (bursts). Arquivo
%9 (chamado beacon.cfile) deve ser primeiro gerado artificialmente com 
%script ak_CreateC0T0BeaconSignal. O arquivo 7 tem vários checksums corretos.
%Pode ser necessário descompactar o arquivo 6. Verifique na sua pasta.

% Obtém os dados de um arquivo:
%Selecione uma pasta e termine com barra (/ ou \). Por exemplo:
%folder='C:/gits/Latex/ak_dspbook/Code/Applications/GSM_PHY_Analysis/';
folder='./GSMSignalFiles/'; %pasta padrão usando caminho relativo
if fileNumber==9
    debugWithArtificialFile = 1;
else 
    debugWithArtificialFile = 0;
    %error('Wrong configuration of fileNumber and debugWithArtificialFile');
end

ak_step1a %escolha o arquivo, leia seu sinal correspondente e filtre-o
ak_step1b %encontrar o início das rajadas de correção de frequência
ak_step1c %estimar o desvio de frequência e corrigi-lo
ak_step2a %a partir dos FCCHs, encontre o início de seus SCHs correspondentes
ak_step2b %decodificar todos os bursts SCH para obter o número do quadro, etc.
ak_step3  %decodificar o BCCH e o CCCH que seguem cada SCH