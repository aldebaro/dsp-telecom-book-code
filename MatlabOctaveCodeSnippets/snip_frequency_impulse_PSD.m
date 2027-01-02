N=5; %número de pontos da FFT
M=2; %número máximo de defasagens (lags) de autocorrelação
BW=1; %largura de banda
x=[6 0 0 0 0]; %sinal impulso truncado em N amostras
Sms=abs(fft(x)/N).^2 %Espectro MS: todos os valores são 1.44 Watts
Sk=periodogram(x,[],length(x),1,'twosided') %periodograma
[R,lags]=xcorr(x,M,'biased'); %estimando a autocorrelação
Sxcorr=abs(fft(R)); %PSD via autocorrelação
Power=sum(Sms) %potência (7.2 W) obtida do espectro MS
Power2=(BW/N)*sum(Sk) %potência (7.2 W) a partir do periodograma
Power3=(BW/N)*sum(Sxcorr) %potência (7.2 W) a partir do periodograma via xcorr

