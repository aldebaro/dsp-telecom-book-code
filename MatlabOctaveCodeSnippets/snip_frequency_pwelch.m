N = 3000; %número total de amostras do sinal
Nfft = 32; %comprimento do segmento M e também comprimento da FFT
Fs = 1; %largura de banda assumida para sinal em tempo discreto
power_x = 600; %potência do ruído em Watts
x=sqrt(power_x) * randn(1,N); %Ruído branco gaussiano
[Sk,F]=pwelch(x,hamming(Nfft),[],Nfft,Fs,'twosided'); %Parâmetro []
%é porque no Matlab é o núm. de amostras enquanto no Octave é porcentagem (%)
disp(['Periodogram standard deviation=' num2str(std(Sk))])
plot(2*pi*F,Sk) %periodograma com Fs=1 é a PSD em tempo discreto
hold on, plot(2*pi*F,power_x*ones(1,length(F)),'r') %Valor teórico da PSD
