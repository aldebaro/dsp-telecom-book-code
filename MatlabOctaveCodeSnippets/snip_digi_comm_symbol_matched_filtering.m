numberOfSymbols=400; %número de símbolos a serem transmitidos
noisePower=4; %potência do ruído
constellation=[-3 -1 1 3]; %Constelação 4-PAM, energia=5
L=8; p=ones(1,L); %definir um pulso 
Ep = sum(p.^2); %energia do pulso
symbolIndicesTx=floor(4*rand(1,numberOfSymbols));%índices
transmittedSymbols=constellation(symbolIndicesTx+1);%símb.
%Ruído gaussiano:
n = sqrt(noisePower/Ep)*randn(size(transmittedSymbols));
receivedSymbols = transmittedSymbols + n; %adicionar ruído
symbolIndicesRx = pamdemod(receivedSymbols, M);%demodular
SER=sum(symbolIndicesTx~=symbolIndicesRx)/numberOfSymbols

