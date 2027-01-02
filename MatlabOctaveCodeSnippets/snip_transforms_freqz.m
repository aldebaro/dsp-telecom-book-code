N1=5; %núm. de amostras não nulas no pulso (aperiódico)
x=[ones(1,N1) zeros(1,2)]; %sinal x[n]
halfN=512; N=2*halfN; %metade da dimensão da DFT e N
Xk_fft=fft(x,N); %use DFT de N pontos para obter halfN frequências não negativas.
Xk_fft=Xk_fft(1:halfN); %descartar freqs. negativas.
wk=(0:halfN-1)*(2*pi/N); %grade de freq. não negativa
subplot(211); plot(wk,20*log10(abs(Xk_fft))); %em dB
subplot(212); plot(wk,angle(Xk_fft)*180/pi); %em graus

