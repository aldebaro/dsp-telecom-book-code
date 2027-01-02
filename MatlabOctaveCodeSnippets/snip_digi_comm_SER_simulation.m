numberOfSymbols=400; %número de símbolos a serem transmitidos
noisePower=0.5; %potência do ruído
constellation=[-3 -1 1 3]; %Constelação 4-PAM, energia=5
symbolIndicesTx=floor(4*rand(1,numberOfSymbols)); %índices
transmittedSymbols=constellation(symbolIndicesTx+1);%símb.
n=sqrt(noisePower)*randn(size(transmittedSymbols)); %ruído
receivedSymbols = transmittedSymbols + n; %adicionar ruído
symbolIndicesRx = pamdemod(receivedSymbols, M);%demodular
SER=sum(symbolIndicesTx~=symbolIndicesRx)/numberOfSymbols

