M=16; %ordem de modulação
snrsdB=-3:30; %faixa de SNR especificada (em dB)
snrs=10.^(0.1*(snrsdB)); %conversão de dB para linear
numberOfSymbols = 40000; %número de símbolos
alphabet = [-(M-1):2:M-1]; %símbolos de um M-PAM
symbolIndicesTx = floor(M*rand(1, numberOfSymbols)); %aleatoriamente
s = alphabet( symbolIndicesTx +1); %sinal transmitido
signalPower = mean(alphabet.^2); %potência do sinal (Watts)
for i=1:length(snrs) %laço sobre todas as SNRs de interesse
    noisePower = signalPower/snrs(i); %potência do ruído (Watts)
    n = sqrt(noisePower)*randn(size(s));%ruído gauss. branco
    r = s + n; %adicionar ruído ao sinal transmitido
    symbolIndicesRx = ak_pamdemod ( r, M); %decisão
    SER_empirical(i) = sum(symbolIndicesTx ~= ...
        symbolIndicesRx)/numberOfSymbols%Taxa de erro de símbolo
end
%Compara os valores empíricos e teóricos da SER:
SER_theoretical=2*(1-1/M)*qfunc(sqrt(3*snrs/(M^2-1)));
semilogy(snrsdB,SER_theoretical,snrsdB,SER_empirical,'x');

