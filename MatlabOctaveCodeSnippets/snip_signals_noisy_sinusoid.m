%Exemplo de senoide mais ruído
A=4; %amplitude da senoide
noisePower=25; %potência do ruído
f=2; %frequência em Hz
n=0:3999; %"tempo", usando muitas amostras para obter uma boa estimativa
Fs=20; %frequência de amostragem em Hz
x=A*sin(2*pi*f/Fs*n); %gerar seno em tempo discreto
randn('state', 0); %Definir randn para seu estado inicial padrão
z=sqrt(noisePower)*randn(size(x)); %gerar ruído
clf, subplot(211), plot(x+z); %plotar ruído
maxSample=100; %determinar a faixa de zoom
subplot(212),stem(x(1:maxSample)+z(1:maxSample)),pause; %zoom
maxLags = 20; %defasagem (lag) máxima para cálculo de xcorr
[Rx,lags]=xcorr(x,maxLags,'unbiased'); %somente sinal
[Rz,lags]=xcorr(z,maxLags,'unbiased'); %apenas ruído
[Ry,lags]=xcorr(x+z,maxLags,'unbiased');%sinal ruidoso
subplot(311), stem(lags,Rx); ylabel('R_x[l]');
subplot(312),stem(lags,Rz);ylabel('R_z[l]'); 
subplot(313),stem(lags,Ry);xlabel('Lag l');ylabel('R_y[l]');