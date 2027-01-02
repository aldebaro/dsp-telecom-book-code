N=1000; x = 10*cos(2*pi/64*(0:N-1)); %gerar um cosseno
Xk = (abs(fft(x,N))/N).^2; %Espectro MS |Xk|^2
Fs = 2*pi; window = hamming(128); %especifica Fs e a janela
H=2*pi*pwelch(x,window,[],128,Fs,'twosided'); %Estimativa de Welch
H = H * sum(window.^2)/sum(window)^2; %escalar para MS
disp(['Peak from pwelch = ' num2str(max(H)) ' Watts'])
disp(['Peak when using one FFT = ' num2str(max(Xk)) ' W'])

