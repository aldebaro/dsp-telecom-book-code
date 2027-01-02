N=1024; x = 10*cos(2*3/64*(0:N-1)); %gerar um cosseno
Xk = (abs(fft(x,N))/N).^2; %Espectro MS: |DTFS|^2
Fs = 1; window = flattopwin(N); %especifica Fs e a janela
H = pwelch(x,window,[],N,Fs,'twosided'); %Estimativa de Welch
H = H * sum(window.^2)/sum(window)^2; %escalar para MS
plot(Xk,'x-'), hold on, plot(H,'or-') %comparar

