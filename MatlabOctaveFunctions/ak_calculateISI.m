function [isi, parcelsMatrix] = ak_calculateISI(symbols, p, oversample, start)
numSymbols = length(symbols); %número de símbolos
waveform = zeros(1,numSymbols*oversample); %pré-aloca espaço em memória
waveform(1:oversample:end) = symbols;
r = conv(p,waveform);
%r = filter(p,1,waveform);
outSymbols = r(start:oversample:end);
isi = symbols - outSymbols(1:length(symbols));

parcelsMatrix = zeros(numSymbols, length(r));
Np = length(p);
for i=1:numSymbols
    firstSample = 1+(i-1)*oversample;
    lastSample = firstSample + Np - 1;
    parcelsMatrix(i,firstSample:lastSample) = symbols(i) * p;
end

%se você verificar, os comandos abaixo mostram que r=r2
%r2 = sum(parcelsMatrix)
%plot(r - r2)