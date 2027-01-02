N=1024; x = transpose(10*cos(2*3/64*(0:N-1))); %gerar um cosseno
Xk = (abs(fft(x,N))/N).^2; %Espectro MS: |DTFS|^2
Fs = 2*pi; myWindow = hamming(N); %especifica Fs e uma janela de Hamming
H = Fs*pwelch(x,myWindow,[],N,Fs,'twosided');%Estimativa de Welch. Terceiro
%o parâmetro é [] porque no Matlab é núm. de amostras enquanto no Octave é %
H = H * sum(myWindow.^2)/sum(myWindow)^2; %escalar para MS
plot(Xk,'x-'), hold on, plot(H,'or-') %comparar
