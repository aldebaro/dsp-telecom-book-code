function [ber, ser, SNRdB]=ex_simulatePAMInAWGN(numberOfBytes, oversample, M, noisePower)
b=log2(M);
bytesTx = floor(256*rand(1,numberOfBytes)); %gerar bytes aleatórios
symbolIndicesTx = ak_sliceBytes(bytesTx, b);
%é o modulador que definirá os bauds (taxa de sinalização)
constellation = pammod(0:M-1, M);
symbols = pammod(symbolIndicesTx,M); % Modular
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
%power = mean(receivedSymbols.^2);
%receivedSymbols = receivedSymbols * sqrt(constellationEnergy/power);
symbolIndicesRx = pamdemod(receivedSymbols, M);
if 0
    figure
    plot(receivedSymbols,zeros(size(receivedSymbols)),'x');
    hold on
    plot(constellation,zeros(size(constellation)),'or');
    title('received symbols');
    figure
    N=length(r);
    plot(1:N,r,[initialSample:oversample:N],r([initialSample:oversample:N]),'kx');
    title('received waveform and sampling instants');
end
bytesRx = ak_unsliceBytes(symbolIndicesRx, b);
ser = ak_calculateSymbolErrorRate(symbolIndicesTx, symbolIndicesRx);
ber = ak_estimateBERFromBytes(bytesTx, bytesRx);
%disp(['SER (symbol error rate) = ' num2str(100*ser) ' %']);
%disp(['BER (bit error rate) = ' num2str(100*ber) ' %']);
end