%definir constantes globais
global Fs M S b L const showPlots htx hrx hhilbert ...
    wc useQAM delayInSamples shouldWriteEPS useIdealChannel ...
    phaseCorrection

%% Parâmetros gerais
showPlots=0; %use 1 para mostrar gráficos
shouldWriteEPS=1; %gravar arquivos EPS de saída (com print -depsc)
Fs=44100; %frequência de amostragem em Hz
S=1000; %número de símbolos
L=80; %fator de sobreamostragem

%% Parâmetros do canal
useIdealChannel = 0; %definir como 1 se desejar canal ideal

%% Parâmetros do transmissor e do receptor
wc=pi/2; %frequência da portadora: 0.5 pi rad (ou Fs/4 Hz)
M=32; %número de símbolos no alfabeto
useQAM=1; %use QAM ou PAM
if useQAM==1
    const=ak_qamSquareConstellation(M); %Const. QAM
else %PAM
    const=-(M-1):2:M-1;
end
b=log2(M); %núm. de bits por símbolo
Nbits=b*S; %número total de bits a serem transmitidos

%correção de fase se o canal não for ideal (compensa a
%fase do canal). Obtida por inspeção para um dado canal, não automaticamente)
phaseCorrection = pi/23; %em rads

%htx=ak_rcosine(1,L,'fir/normal',0.5,10); %raised cosine
%Em vez disso, use um par de cossenos raiz quadrada em Tx e Rx:
htx=ak_rcosine(1,L,'fir/sqrt',1,10); %raiz de cosseno levantado
hrx=conj(fliplr(htx)); %filtro casado

%o número de amostras que o receptor deve pular. Cada
%bloco de processamento como filtragem deve atualizar isto
%variável
delayInSamples = 0;

%Projetar um filtro (ou transformador) de Hilbert
if 0 %você pode habilitar se estiver usando Matlab
    N = 22;           % Ordem do filtro
    F = [0.05 0.95];  % Vetor de Frequência
    A = [1 1];        % Vetor de amplitude
    W = 1;            % Vetor de pesos
    hhilbert  = firls(N, F, A, W, 'hilbert');
    save -ascii 'hhilbertFilter.txt' hhilbert
else %carregar filtro projetado anteriormente
    %O firls do Octave não suporta a opção 'hilbert' e:
    %hhilbert  = firls(N, F, A, W); %does not design a proper Hilbert
    %Mais tarde, projetaremos adequadamente um Hilbert no Octave, mas por enquanto:
    hhilbert = load('hhilbertFilter.txt'); %carregar filtro
end

%% Procedimentos de inicialização
rand('twister',0); %reiniciar o gerador de números aleatórios uniformes
randn('state',0); %reiniciar o gerador de números aleatórios gaussianos
