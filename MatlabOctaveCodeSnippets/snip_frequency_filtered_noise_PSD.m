N = 3000; %número total de amostras do sinal
L = 4; %número de amostras não nulas de h[n]
power_x = 600; %potência do ruído em Watts
x=sqrt(power_x) * randn(1,N); %Ruído branco gaussiano
h=ones(1,L); %pulso formatador com forma de onda quadrada
y=conv(h,x); %filtrar o sinal x com o filtro
Nfft = 256; %comprimento do segmento M e também dimensão da FFT
Fs = 2*pi; %frequência de amostragem para PSD em tempo discreto
[Sy_pwelch,w]=pwelch(y,hamming(Nfft),[],Nfft,Fs,'twosided');
H=fft(h,4*N); %DTFT (amostrada) da resposta ao impulso
Sy_th=power_x*abs(H).^2; %Expressão teórica da PSD
plot(w,2*pi*Sy_pwelch); hold on %escalar por 2*pi para obter PSD em tempo discreto
plot(linspace(0,2*pi,length(H)),power_x*abs(H).^2,'r')