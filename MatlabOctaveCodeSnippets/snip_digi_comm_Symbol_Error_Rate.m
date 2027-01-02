randn('state',0); rand('state',0);%reiniciar os geradores aleatórios
M=16; %ordem de modulação
numSymbols = 40000; % número de símbolos
alphabet = [-(M-1):2:M-1]; %Constelação M-PAM
symbolIndicesTx = floor(M*rand(1, numSymbols)); %índices aleatórios 0:M-1
s = alphabet(symbolIndicesTx + 1); %transmitir símbolos (índices 1 a M)
Pn = 2 %potência do ruído (assumida em Watts)
n = sqrt(Pn)*randn(size(s)); %ruído gaussiano branco
r = s+n; %canal com ruído gaussiano branco aditivo
symbolIndicesRx = ak_pamdemod (r, M);% demodular
SER = sum(symbolIndicesTx~=symbolIndicesRx)/numSymbols %erros de símbolo
Ps = mean(alphabet.^2) %potência do sinal de transmissão (Watts)
Pr = mean(r.^2) %potência do sinal recebido (Watts)
SNR = Ps/Pn %SNR em escala linear
N0_s = 10*log10(Ps/pi) %nível da PSD unilateral de Tx em escala logarítmica
N0_r = 10*log10(Pr/pi) %nível da PSD unilateral de Rx em escala logarítmica
N0_n = 10*log10(Pn/pi)%nível de ruído da PSD unilateral em escala logarítmica

