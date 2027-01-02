function [sch_startViaSCH, crossCorrelation, lags]=find_sch(r, start)
%function [sch_startViaSCH, crossCorrelation, lags]=find_sch(r,start)
%Encontrar o início da rajada (burst) SCH. Entradas:
% r -> sinal GSM
% start -> amostra estimada para iniciar o SCH
%Lembre-se de que o burst SCH tem
%3 bits de cauda | 39 bits codificados | 64 bits seq. de treinamento | 39 codificados ...
%bits | 3 bits de cauda | 8.25 bits de período de guarda
%Assume que o sinal é sobreamostrado por 4 vezes a taxa de símbolos.
global syncSymbols
if ~exist('syncSymbols','var')
    error(['Globals not defined. Run the script' ...
        ' gsm_setGlobalVariables.m'])
end
OSR = 4; %razão de sobreamostragem
%limitar a faixa de busca a 610 amostras (152.5 símbolos)
if start + 610 > length(r)
    sch_startViaSCH=-1;
    crossCorrelation=-1;
    lags=-1;
    warning('find_sch: not enough samples!')
    return
end
a = r(start:start+610);
numSyncSamples = OSR*length(syncSymbols);
%número de amostras de a que podem ser usadas na correlação:
N = length(a)-numSyncSamples;
crossCorrelation = zeros(1,N); %pré-aloca espaço em memória
for lag = 1:N
    %extrair segmento do vetor a com tamanho igual a
    %o tamanho de syncSymbols e também a mesma taxa de símbolos
    segment = a(lag:OSR:lag+numSyncSamples-OSR);
    %a correlação cruzada na defasagem (lag) é um produto interno
    %(syncSymbols é um vetor linha e segment é uma coluna):
    crossCorrelation(lag)= syncSymbols * conj(segment);
end
%encontrar o pico de correlação cruzada:
[maxCorrelation, location] = max(abs(crossCorrelation));
%Faz uma correção para apontar para o início do SCH
%Lembre-se de que o burst SCH tem
%3 bits de cauda | 39 bits codificados | 64 bits seq. de treinamento | 39 codificados ...
%bits | 3 bits de cauda | 8.25 bits de período de guarda
%portanto, há 42 = 39 + 3 bits antes da sequência de treinamento
%Como OSR=4, 42 símbolos correspondem a 168 amostras
%sch_startViaSCH = start-1 + location - OSR*42;
%AK: este -7 é empírico
sch_startViaSCH = start-1 + location - OSR*42 - 7; 
lags = 1:N; %definir o array lags que faz parte da saída da função