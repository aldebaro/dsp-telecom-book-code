randn('state',0); rand('state',0);%reiniciar os geradores aleatórios
M=16; %ordem de modulação
numSymbols = 40000; % número de símbolos
alphabet = [-(M-1):2:M-1]; %Constelação M-PAM
symbolIndicesTx = floor(M*rand (1, numSymbols));
s = alphabet(symbolIndicesTx + 1); %sinal transmitido
Pn = 2 %potência do ruído (assumida em Watts)
n = sqrt(Pn)*randn(size(s)); %ruído gaussiano branco
r = s+n; %canal com ruído gaussiano branco aditivo
symbolIndicesRx = ak_pamdemod (r, M);% demodular
SER = sum(symbolIndicesTx~=symbolIndicesRx)/numSymbols
Ps = mean(alphabet.^2) %potência do sinal transmitido (Watts)
Pr = mean(r.^2) %potência do sinal recebido (Watts)
SNR = Ps/Pn %SNR em escala linear
N0_s = 10*log10(Ps/pi) %nível da PSD unilateral de Tx (dB/rad)
N0_r = 10*log10(Pr/pi) %nível da PSD unilateral de Rx (dB/rad)
N0_n = 10*log10(Pn/pi)%nível de ruído da PSD unilateral (dB/rad)
clf
subplot(311)
pwelch(s), hold on
h=plot([0 0.5 1],N0_s*[1 1 1],'r'), makedatatip(h,2)
title('PSD of transmitted signal s'), xlabel(''), ylabel('')
set(gca,'XtickLabel',[])
subplot(312)
pwelch(n), hold on
h=plot([0 0.5 1],N0_n*[1 1 1],'r'), makedatatip(h,2)
title('PSD of additive white noise n'), xlabel('')
set(gca,'XtickLabel',[])
subplot(313)
pwelch(r), hold on
h=plot([0 0.5 1],N0_r*[1 1 1],'r'), makedatatip(h,2)
title('PSD of received signal r'), ylabel('')
writeEPS('flat_psd_pam_awgn','font12Only');
%plot(real(r),imag(r),'x') %received constellation

clf
M=16; %ordem de modulação
snrsdB=-3:30; %faixa de SNR especificada (em dB)
snrs=10.^(0.1*(snrsdB)); %conversão de dB para linear
numberOfSymbols = 40000; %número de símbolos
alphabet = [-(M-1):2:M-1]; %símbolos de um M-PAM
symbolIndicesTx = floor(M*rand(1, numberOfSymbols));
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
%Compara os valores empíricos e teóricos da SER
SER_theoretical=2*(1-1/M)*qfunc(sqrt(3*snrs/(M^2-1)));
semilogy(snrsdB,SER_theoretical,snrsdB,SER_empirical,'x');
xlabel('SNR (dB)')
ylabel('SER');
legend('Theoretical','Empirical');
grid
writeEPS('16pam_ser_empirical_theo');

clf
ex_pam_ber
writeEPS('binaryPAM_ber');

ex_pam_ber_ebn0
writeEPS('binaryPAM_ber_ebn0');

%Compara um 4-PAM com 200 bps com um 64-QAM com 1200 bps
%Parte I - usando SNR
%1) PAM
M=16;
snr_dB = linspace(15,25,100); %SNR em dB
snr = 10 .^ (0.1*snr_dB); %SNR linear
PAM_theoreticalSER  = 2*(1-1/M)*ak_qfunc(sqrt(3*snr/(M^2-1)));
%2) QAM
M=64;
qvalues = ak_qfunc(sqrt(3*snr/(M-1)));
temp = (1-1/sqrt(M))*qvalues;
QAM_theoreticalSER = 4*(temp  - temp.^2);
clf, semilogy(snr_dB,PAM_theoreticalSER,snr_dB,QAM_theoreticalSER,'--');
xlabel('SNR (dB)'); ylabel('SER'); grid;
legend('PAM','QAM');

%Parte II - usando Eb/N0
%1) PAM
M=16;
snr_dB = linspace(15,25,100); %SNR em dB
snr = 10 .^ (0.1*snr_dB); %SNR linear
ebN0 = snr / (2 * log2(M)); %Eb/N0 linear
PAM_ebN0_dB = 10*log10(ebN0); %Eb/N0 em dB
PAM_theoreticalSER  = 2*(1-1/M)*ak_qfunc(sqrt(3*snr/(M^2-1)));
%2) QAM
M=64;
qvalues = ak_qfunc(sqrt(3*snr/(M-1)));
temp = (1-1/sqrt(M))*qvalues;
QAM_theoreticalSER = 4*(temp  - temp.^2);
ebN0 = snr / (2 * log2(M)); %Eb/N0 linear
QAM_ebN0_dB = 10*log10(ebN0); %Eb/N0 em dB
clf, semilogy(PAM_ebN0_dB,PAM_theoreticalSER,...
    QAM_ebN0_dB,QAM_theoreticalSER,'--');
xlabel('E_b/N_0 (dB)'); ylabel('SER'); grid;
legend('PAM','QAM');
