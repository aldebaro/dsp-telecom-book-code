N=128; n=(0:N-1)'; %número de amostras e vetor coluna
Fs=2000; %largura de banda em Hertz, equivalente à frequência de amostragem
dW=(2*pi)/N; %Largura do bin da FFT em radianos, para definir cossenos
k1=N/4; k2=N/8; W1=k1*dW; W2=k2*dW;%definir frequências em radianos
x=10*cos(W1*n) + 1*cos(W2*n); %criar soma de cossenos centrados nos bins
Sdef = (abs(fft(x)).^2)/(N*Fs); %periodograma por sua definição
Sdef = [Sdef(1); 2*Sdef(2:N/2); Sdef(N/2+1)]; %converter para unilateral
[S,f] = periodogram(x,rectwin(N),N,Fs); %usando a função periodogram
Power_freq=(Fs/N)*sum(S) %estimar potência (watts) no domínio da frequência
Power_time=mean(x.^2) %estimar potência (watts) no domínio do tempo
h=plot(f,10*log10(Sdef),'-x'); hold on
h2=plot(f,10*log10(S),'-ro'); %Periodograma (escala em dB)
legend('via definition','via Matlab')
xlabel('f (Hz)'), ylabel('S(f) (dBW/Hz)')
%use w=W Fs para converter para f em Hz e mostrar datatips (f=W*Fs/(2*pi))
f1=W1*Fs/(2*pi); f2=W2*Fs/(2*pi); %frequências em Hz
datatip(h,f1,10*log10(Sdef(k1+1))); datatip(h,f2,10*log10(Sdef(k2+1)));
