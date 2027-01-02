N=1000; x=randn(1,N); %WGN com média zero e variância unitária
Px=mean(abs(x).^2) %potência do sinal de entrada
B=4; %numerador do filtro
A=[1 0.5 0.98]; %denominador do filtro
Fs=1; %frequência de amostragem Fs = BW = 1 DHz
y=filter(B,A,x); %realização de um processo AR(2)
Py=mean(abs(y).^2) %potência de saída
for P=1:4 %varie a ordem do filtro
    [Sy,f]=pwelch(y,rectwin(N),[],N,Fs,'twosided'); 
    [Hthe,w]=freqz(B, A,'twosided');
    [Ahat,Perror]=aryule(y,P) %estimar filtro de ordem P
    [Hhat,w]=freqz(sqrt(Perror), Ahat,'twosided');
    clf, plot(2*pi*f,10*log10(Sy),'r'); hold on
    plot(w,10*log10(Px*abs(Hthe).^2),'k--');
    plot(w,10*log10(abs(Hhat).^2),'b');
    legend('Welch','Theoretical','AR')
    pause
end

