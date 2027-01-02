power=8; %Watts
N=10000; %número de amostras
x=sqrt(power)*randn(1,N); %sinal de ruído branco
Fs=40; maxLag=100; %frequência de amostragem e defasagem (lag) máxima
[R,l]=xcorr(x,x,maxLag,'biased'); %autocorrelação polarizada
stem(l,R);xlabel('lag l');ylabel('autocorrelation R[l]');

