N = 3000; %número total de amostras do sinal
L = 4; %número de amostras não nulas de h[n]
power_x = 600; %potência do ruído em Watts
x=sqrt(power_x) * randn(1,N); %Ruído branco gaussiano
h=ones(1,L); %Resposta ao impulso do filtro FIR de média móvel
y=conv(h,x); %sinal filtrado y[n] = x[n] * h[n]
H=fft(h,4*N); %DTFT (amostrada) da resposta ao impulso
Sy_th=power_x*abs(H).^2; %PSD teórica via amostragem da DTFT
M=256; %defasagem (lag) máxima escolhida como M < N
[Ry,lags]=xcorr(y,M,'biased'); %estimando a autocorrelação
Sy_corr=abs(fft(Ry)); %Estimativa da PSD via autocorrelação
