N=1024; n=(0:N-1)'; %número N de amostras e vetor coluna n
A=10; x=A*cos((2*pi/64)*n); %gerar cosseno com período 64
Sms = abs(fft(x)/N).^2; %Espectro MS
BW = 1; %a largura de banda assumida é 1 Hz
S = abs(fft(x)).^2/(BW*N); %Periodograma (|FFT{x}|^2)/(BW * N)
Sms2=BW*S/N; %Exemplo de obtenção do espectro MS a partir do periodograma
Power = sum(Sms) %Obtendo potência a partir do espectro MS 
Power2 = sum(S)*BW/N %Obtendo potência a partir do periodograma