N=1024; n=(0:N-1)'; %número N de amostras e vetor coluna n
A=10; x=A*cos((2*pi/64)*n); %gerar cosseno com período 64
Fs=500; BW = Fs; %Fs = BW = 500 Hz
[S_uni,f_uni] = periodogram(x,[],N,Fs); %Periodograma unilateral
[S_bil,f_bil] = periodogram(x,[],N,Fs,'twosided'); %Periodograma bilateral.
Power = (BW/N)*sum(S_uni) %Potência para periodograma unilateral
Power2 = (BW/N)*sum(S_bil) %Potência para periodograma bilateral
length(f_uni),f_uni(end),length(f_bil),f_bil(end) %valores para N par