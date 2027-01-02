N=100000; x=randn(1,N); %WGN com média zero e variância unitária
y=filter(4,[1 0.5 0.98],x); %realização de um processo AR(2)
[A,Perror]=aryule(y,2) %estimar filtro AR via LPC
noverlap=50; Nfft=2048; Fs=1; %valores de entrada de pwelch
[Sp,f]=pwelch(y,[],noverlap,Nfft,Fs,'twosided');%PSD
%Sp = 2*pi*Sp; %convert estimation into discrete-time PSD
[H,w]=freqz(1,A,2048,'whole'); %obter a resposta em frequência de H(z)
Shat=Perror*(abs(H).^2); %obter a PSD estimada via modelo autorregressivo
plot(2*pi*f,10*log10(Sp),w,10*log10(Shat)) %comparar em dB
xlabel('\Omega (rad)'); ylabel('S(e^{j\Omega})  dBW/Dhz'), axis tight