N=100000; x=randn(1,N); %WGN com média zero e variância unitária
Fs=600; %frequência de amostragem assumida em Hz
y=filter(4,[1 0.5 0.98],x); %realização de um processo AR(2)
[A,Perror]=aryule(y,2) %estimar filtro via LPC
noverlap=50; Nfft=2048; %valores de entrada de pwelch
pwelch(y,[],noverlap,Nfft,Fs);% PSD em tempo contínuo
[H,w]=freqz(1,A,Nfft); %obter a resposta em frequência de H(z)
N0div2=Perror/Fs; %o nível da PSD do ruído branco é potência / largura de banda
Shat=N0div2*(abs(H).^2); %obter a PSD estimada via modelo AR
Shat=[Shat(1); 2*Shat(2:end)]; %converter para unilateral (w < pi)
hold on, plot(w*Fs/(2*pi),10*log10(Shat),'k') %comparar em dB