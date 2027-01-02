Fs=8000; %frequência de amostragem
Ts=1/Fs; %intervalo de amostragem
N=1.5*Fs; %1.5 segundos
t=[0:N-1]*Ts;
if 1
    x = rand(1,N)-0.5; %média zero uniformemente distribuído
else
    x = cos(2*pi*100*t); %cosseno
end
delayInSamples=2000;
timeDelay = delayInSamples*Ts %atraso em segundos
y=[zeros(1,delayInSamples) x(1:end-delayInSamples)];
SNRdb=10; %SNR especificada
signalPower=mean(x.^2);
noisePower=signalPower/(10^(SNRdb/10));
noise=sqrt(noisePower)*randn(size(y));
y=y+noise;
subplot(211); plot(t,x,t,y);
[c,lags]=xcorr(x,y); %encontrar a correlação cruzada
subplot(212); plot(lags*Ts,c);
%encontrar a defasagem (lag) para a máxima correlação cruzada absoluta:
L = lags(find(abs(c)==max(abs(c)))); 
estimatedTimeDelay = L*Ts

