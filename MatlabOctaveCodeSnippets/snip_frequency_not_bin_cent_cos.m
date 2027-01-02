N=1024; n=(0:N-1)'; %número de amostras e vetor coluna
dw=2*pi/N; %Largura do bin da FFT
k1=115.3; k2=500.8; w1=k1*dw; w2=k2*dw;%definir frequências
x=10*cos(w1*n) + 1*cos(w2*n); %gerar soma de dois cossenos
Sms = abs(fft(x)/N).^2; %Espectro MS |DTFS{x}|^2
[S,w] = periodogram(x); %Periodograma, frequência w=0 a pi
Power = sum(Sms) %estimar a potência em Watts = A^2/2
k=0:N-1; %índice de frequência
subplot(211), h=plot(k,10*log10(Sms)); %Espectro MS (dB)
subplot(212), h2=plot(w,10*log10(S)); %Periodograma (dB)