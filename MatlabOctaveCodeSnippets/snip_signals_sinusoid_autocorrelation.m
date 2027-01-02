numSamples = 48; %número de amostras
n=0:numSamples-1; %índices
N = 8; %período da senoide
x=4*sin(2*pi/N*n); %senoide (tente variar a fase!)
[R,l]=xcorr(x,'unbiased'); %calcular a autocorrelação
subplot(211); stem(n,x); xlabel('n');ylabel('x[n]');
subplot(212); stem(l,R); xlabel('Lag l');ylabel('R_x[l]');

