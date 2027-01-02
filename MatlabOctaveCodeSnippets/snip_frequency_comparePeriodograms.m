N=1024; n=(0:N-1)'; %número N de amostras e vetor coluna n
A=10; x=A*cos((2*pi/64)*n); %gerar cosseno com período 64
BW = 2*pi; %supor Fs=2*pi padrão (largura de banda) no periodograma
S = abs(fft(x)).^2/(BW*N); %Periodograma (|FFT{x}|^2)/(BW * N)
Nfft = N; %força o tamanho da FFT no periodograma abaixo:
[Suni,w]=periodogram(x,[],Nfft); %Periodograma unilateral
Power = sum(Suni)*BW/N %Potência a partir do periodograma unilateral 
Power2 = sum(S)*BW/N %Potência a partir do periodograma bilateral
Sunilateral2 = [S(1); 2*S(2:N/2); S(N/2+1)]; %de bilateral para unilateral
plot(w,Suni,'-o',w,Sunilateral2 ,'-x') %Compara periodogramas