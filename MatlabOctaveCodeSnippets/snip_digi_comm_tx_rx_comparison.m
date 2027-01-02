M=16; %ordem de modulação
numberOfSymbols = 40000; % número de símbolos
alphabet = [-(M-1):2:M-1]; %Constelação M-PAM
symbolIndicesTx = floor(M*rand (1, numberOfSymbols ));
s = alphabet(symbolIndicesTx +1); %sinal de transmissão
r = s; %sem canal: sinal recebido = sinal transmitido
symbolIndicesRx = ak_pamdemod(r, M);% demodular
numberOfErrors = sum(symbolIndicesTx ~= symbolIndicesRx)

