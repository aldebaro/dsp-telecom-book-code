Pb=1e-6; %probabilidade de erro de bit alvo
b=2:2:8; %faixa de bits por símbolo
M=2.^b; %número de símbolos
qarg = Pb*b./(4*(1-1./sqrt(M))); %argumento de Q^{-1}
gap = 1/3 * ak_qfuncinv(qarg).^2; %gap para a capacidade
EbN0_qam = gap .* (2.^b -1) ./ b; %para QAM
EbN0_psk = (ak_qfuncinv(qarg).^2)./(2*b.*(sin(pi./M)).^2);
EbN0_qam_dB = 10*log10(EbN0_qam); %em dB
EbN0_psk_dB = 10*log10(EbN0_psk); %em dB
EbN0_binary = 10*log10((ak_qfuncinv(Pb)^2)/2); %para BPSK
b=[1 b]; %adicionar ao início o resultado para BPSK (ou PAM binário)
EbN0_psk_dB = [EbN0_binary EbN0_psk_dB];
EbN0_qam_dB = [EbN0_binary EbN0_qam_dB];
EbN0_shannon_dB = 10*log10((2.^b -1) ./ b); %Limite de Shannon
plot(b,EbN0_qam_dB,b,EbN0_psk_dB,b,EbN0_shannon_dB);

