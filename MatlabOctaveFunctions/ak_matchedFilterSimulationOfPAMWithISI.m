function [ber,ser,SNRdB,snrOutMF]=ak_matchedFilterSimulationOfPAMWithISI(numberOfBytes,...
    oversample, M, noisePower)
%Entradas:
%numberOfBytes -> número de bytes a serem transmitidos
%oversample -> fator de sobreamostragem
%M -> ordem de modulação (número de símbolos)
%noisePower -> potência do ruído
%Saídas:
%ber -> taxa de erro de bit
%ser -> taxa de erro de símbolo
%SNRdB -> relação sinal-ruído em dB antes da filtragem casada
%snrOutMF -> relação sinal-ruído em dB após filtragem casada
b=log2(M);
bytesTx = floor(256*rand(1,numberOfBytes)); %gerar bytes aleatórios
symbolIndicesTx = ak_sliceBytes(bytesTx, b);
%constellation = pammod(0:M-1, M); %if want to see constelllation
symbols = pammod(symbolIndicesTx,M); % modular
%converter símbolos em uma forma de onda
%definir um pulso formatador simples
p = ones(1,oversample);
%garantir que o pulso tenha potência unitária
%p = p / (mean(p.^2));
numSymbols = length(symbols); %número de símbolos
waveform = zeros(1,numSymbols*oversample); %pré-aloca espaço em memória
waveform(1:oversample:end) = symbols;
waveform = filter(p,1,waveform); % Filtragem de formatação de pulso
%enviar forma de onda pelo canal
n = sqrt(noisePower)*randn(size(waveform));
r = waveform + n;
SNRdB=10*log10(mean(waveform.^2)/mean(n.^2));
disp(['SNR at the input of the matched filter: ' num2str(SNRdB) ' dB'])
%implementar receptor
rf = filter(p,1,r);
%normalizar
mean(waveform.^2)
mean(n.^2)
Ep = sum(p.^2) %energia do pulso formador
rf = rf / Ep;

%encontrar a amostra inicial adequada para iniciar a amostragem
initialSample = oversample;
receivedSymbols = rf(initialSample:oversample:end); %amostra

%separa o processamento do ruído e do sinal para fins de estudo
nf = filter(p,1,n);
waveformf = filter(p,1,waveform);
%amostrar cada um
noiseInSymbols = nf(initialSample:oversample:end); 
signalInSymbols = waveformf(initialSample:oversample:end); 
snrOutMF=10*log10(mean(signalInSymbols.^2)/mean(noiseInSymbols.^2));
disp(['SNR at the output of the matched filter: ' num2str(snrOutMF) ' dB'])
mean(signalInSymbols.^2)
mean(noiseInSymbols.^2)

symbolIndicesRx = pamdemod(receivedSymbols, M);
bytesRx = ak_unsliceBytes(symbolIndicesRx, b);
ser = ak_calculateSymbolErrorRate(symbolIndicesTx, symbolIndicesRx);
ber = ak_estimateBERFromBytes(bytesTx, bytesRx);