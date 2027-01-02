function [ber,ser,SNRdB] = ...
    ak_waveformSimulationOfPAMInAWGN(numberOfBytes,...
    oversample, M, noisePower)
%[ber,ser,SNRdB] = ...
%    ak_waveformSimulationOfPAMInAWGN(numberOfBytes,...
%    oversample, M, noisePower)
%Entradas: 
%numberOfBytes -> número de bytes a serem transmitidos
%oversample -> fator de sobreamostragem
%M -> ordem de modulação (número de símbolos da constelação)
%noisePower -> potência do ruído
%Saídas:
%ber -> taxa de erro de bit
%ser -> taxa de erro de símbolo
%SNRdB -> relação sinal-ruído em dB
b=log2(M); %número de bits por símbolo
bytesTx = floor(256*rand(1,numberOfBytes)); %bytes aleatórios
symbolIndicesTx = ak_sliceBytes(bytesTx, b);
%constellation = pammod(0:M-1, M); %see the constelllation
symbols = pammod(symbolIndicesTx,M); % modular
%% 1) Converter símbolos em uma forma de onda:
p = ones(1,oversample); %definir um pulso formatador simples
p = p / (mean(p.^2)); %garantir que o pulso tenha potência unitária
numSymbols = length(symbols); %número de símbolos
waveform = zeros(1,numSymbols*oversample); %pré-alocar 
waveform(1:oversample:end) = symbols;
waveform = filter(p,1,waveform); % Filtragem de formatação de pulso
%% 2) Enviar a forma de onda pelo canal AWGN
n = sqrt(noisePower)*randn(size(waveform));%gerar ruído
r = waveform + n; %somar o sinal transmitido e o ruído
SNRdB=10*log10(mean(waveform.^2)/mean(n.^2));%estimar SNR
%% 3) Implementar receptor simples:
initialSample = oversample/2; %amostrar no meio do símbolo
receivedSymbols = r(initialSample:oversample:end); %amostra
symbolIndicesRx = pamdemod(receivedSymbols, M);
bytesRx = ak_unsliceBytes(symbolIndicesRx, b);
ser = ak_calculateSymbolErrorRate(symbolIndicesTx, ...
    symbolIndicesRx); %estimar SER
ber = ak_estimateBERFromBytes(bytesTx, bytesRx); % BER