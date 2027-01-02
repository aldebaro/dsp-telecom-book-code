N=4096; %Tamanho da FFT
K=2004; %# tons que podem ser usados
Fs = 211.968e6; %frequência de amostragem
BW = Fs/2; %largura de banda
sk_dB = -76 %PSD (dBm/Hz)
sk = 10^(0.1*sk_dB)*1e-3 %PSD (W/Hz)
deltaF = 51.75e3; %espaçamento entre tons
Pk = sk * deltaF; %potência no tom k
Pd1=BW * sk *1000 %estimativa de potência de Tx de primeira ordem (mW)
Pd2=K*sum(Pk)*1000 %estimativa mais realista da potência de Tx (mW)
%% apenas para testar a geração de sinais
X=sqrt(Pd2)*randn(1,N); %gerar sinal aleatório com potência dada
x=sqrt(N)*ifft(X); %ir para o domínio do tempo
mean(abs(X).^2) %comparar as normas ao quadrado
mean(abs(x).^2)
