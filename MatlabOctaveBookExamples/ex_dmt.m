N=8 %número de pontos da FFT
h=[2 1 0 3]; %resposta ao impulso do canal
%o carregamento de bits (bitloading) é [1, 2, 3, 3, 2] bits por símbolo
%1) Projetar constelações
M = 2; pamconstM2 = -(M-1):2:M-1; %2-PAM
M = 4; pamconstM4 = -(M-1):2:M-1; %4-PAM
M = 4; qamconstM4 = ak_qamSquareConstellation(M); %4-QAM
M = 8; qamconstM8 = ak_qamSquareConstellation(M); %8-QAM
%O fluxo de bits (bitstream) é B={0 11 101 100 10}
X0 = pamconstM2(bin2dec('0')+1); %encontrar o símbolo
X1 = qamconstM4(bin2dec('11')+1);
X2 = qamconstM8(bin2dec('101')+1);
X3 = qamconstM8(bin2dec('100')+1);
X4 = pamconstM4(bin2dec('10')+1);
X5 = conj(X3);  %impor a simetria hermitiana
X6 = conj(X2);
X7 = conj(X1);
%Compõe o símbolo DMT a ser modulado e transmitido:
Xk=[X0 X1 X2 X3 X4 X5 X6 X7]
L = 3; %comprimento do prefixo cíclico = dispersão do canal
xn=ifft(Xk)*sqrt(N)  %adotar FFT ortonormal
xp=[xn(N-L+1:N) xn]  %adicionar prefixo cíclico (CP)
r=conv(xp,h) %transmitir: convoluir com a resposta do canal h
yn=r(L+1:L+N) %remover o CP e manter N amostras de informação
Yk=fft(yn)/sqrt(N)  %uma FFT ortonormal foi adotada
Hk=fft(h,N);%resposta em frequência do canal com FFT de N pontos
Gk = 1 ./ Hk %equalizador em frequência FEQ
Zk = Yk .* Gk  %símbolos decodificados
%descartar frequências negativas e demodular
b0 = dec2bin(ak_pamdemod(real(Zk(1)),2))
b1 = dec2bin(ak_qamdemod(Zk(2),4))
b2 = dec2bin(ak_qamdemod(Zk(3),8))
b3 = dec2bin(ak_qamdemod(Zk(4),8))
b4 = dec2bin(ak_pamdemod(real(Zk(5)),4))
receivedBitstream=[b0 ' ' b1 ' ' b2 ' ' b3 ' ' b4]
disp('Transmitted bitstream was B={0 11 101 100 10}')