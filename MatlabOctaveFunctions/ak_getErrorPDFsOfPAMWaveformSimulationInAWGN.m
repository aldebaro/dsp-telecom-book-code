function [organizedSymbols,numOfExamplesPerSymbol,errorsPerSymbol,...
    confusionMatrix,ber,ser,SNRdB]= ...
    ak_getErrorPDFsOfPAMWaveformSimulationInAWGN(numberOfBytes,...
    oversample, M, noisePower)
%Entradas: 
%numberOfBytes -> número de bytes a serem transmitidos
%oversample -> fator de sobreamostragem
%M -> ordem de modulação (número de símbolos)
%noisePower -> potência do ruído
%Saídas:
%organizedSymbols -> matriz com símbolos Rx organizados com base no
%       respectivo símbolo de Tx. Cada linha corresponde ao recebido 
%       símbolos de um dado símbolo Tx
%numOfExamplesPerSymbol -> número de ocorrências de cada símbolo de Tx
%errorsPerSymbol -> número de erros correspondentes a cada símbolo Tx
%confusionMatrix -> matriz na qual a linha indica o Tx e a
%       coluna do símbolo Rx
%ber -> taxa de erro de bit
%ser -> taxa de erro de símbolo
%SNRdB -> relação sinal-ruído em dB
b=log2(M);
bytesTx = floor(256*rand(1,numberOfBytes)); %gerar bytes aleatórios
symbolIndicesTx = ak_sliceBytes(bytesTx, b);
%contar quantos exemplos de cada símbolo foram gerados
numOfExamplesPerSymbol = zeros(1,M);
for i=1:M
    numOfExamplesPerSymbol(i) = sum(symbolIndicesTx==i-1);
end
%pré-alocar espaço considerando o número máximo
organizedSymbols= zeros(M,max(numOfExamplesPerSymbol));
%constellation = pammod(0:M-1, M); %if want to see constelllation
symbols = pammod(symbolIndicesTx,M); % modular
%converter símbolos em uma forma de onda
%definir um pulso formatador simples
p = ones(1,oversample);
%garantir que o pulso tenha potência unitária
p = p / (mean(p.^2));
numSymbols = length(symbols); %número de símbolos
waveform = zeros(1,numSymbols*oversample); %pré-aloca espaço em memória
waveform(1:oversample:end) = symbols;
waveform = filter(p,1,waveform); % Filtragem de formatação de pulso
%enviar forma de onda pelo canal
n = sqrt(noisePower)*randn(size(waveform));
r = waveform + n;
SNRdB=10*log10(mean(waveform.^2)/mean(n.^2));

%implementar receptor
%encontrar a amostra inicial adequada para iniciar a amostragem
initialSample = oversample/2; %tomar a amostra no meio do símbolo
receivedSymbols = r(initialSample:oversample:end); %amostra
symbolIndicesRx = pamdemod(receivedSymbols, M);
bytesRx = ak_unsliceBytes(symbolIndicesRx, b);

countPerSymbol=zeros(1,M);
confusionMatrix=zeros(M,M);
for i=1:length(receivedSymbols)
    currentTxSymbol = symbolIndicesTx(i)+1; %soma 1 porque os símbolos estão em [0,M-1]
    countPerSymbol(currentTxSymbol)=countPerSymbol(currentTxSymbol)+1;
    organizedSymbols(currentTxSymbol,countPerSymbol(currentTxSymbol))=receivedSymbols(i);
    confusionMatrix(symbolIndicesTx(i)+1,symbolIndicesRx(i)+1)=confusionMatrix(symbolIndicesTx(i)+1,symbolIndicesRx(i)+1)+1;
end

%contar o número de erros por símbolo. Subtrair o número de correspondências
%que corresponde à diagonal principal de confusionMatrix
errorsPerSymbol=sum(confusionMatrix')-diag(confusionMatrix)';

%ser = ak_calculateSymbolErrorRate(symbolIndicesTx, symbolIndicesRx);
ser = sum(errorsPerSymbol)/length(receivedSymbols)
ber = ak_estimateBERFromBytes(bytesTx, bytesRx);

