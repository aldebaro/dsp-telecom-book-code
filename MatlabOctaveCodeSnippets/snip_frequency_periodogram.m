N=16; alpha=2; A=10; n=0:N-1;
x=A*cos((2*pi*alpha/N)*n); %gerar cosseno
x=x(:); %Octave requer vetor coluna
BW=1; %é um sinal em tempo discreto, então assumir BW=1 Hz
Sk = (1/(N*BW))*abs(fft(x)).^2; %Periodograma conforme definido no livro-texto
Power = (BW/N)*sum(Sk) %Obter potência a partir do periodograma
Smatlab=periodogram(x,[],N,BW,'twosided'); %frequência angular em rad
M=length(Smatlab); %periodograma usou preenchimento com zeros (zero-padding) e PSD unilateral
Power2= (BW/N)*sum(Smatlab) %Potência a partir da função periodograma
%W= (2*pi/N)*(-N/2:(N/2-1)); %discrete frequency axis in radians
W= (2*pi/N)*(0:N-1); %eixo de frequência discreta em radianos
clf; subplot(211); h=stem(W,Smatlab);
hold on; stem(W,Sk,'xr')
Npad=512; %use preenchimento com zeros (zero-padding) para aumentar o número de pontos para 253
[Smatlab,W]=periodogram(x,[],Npad,BW,'twosided'); %freq. angular em rad
subplot(212); stem(2*pi*W,Smatlab)
xlabel('\Omega (rad)'); ylabel('S(e^{\Omega})  (W/dHz)');
datatip(h,2*pi/N,((A^2/2)/2)/(BW/N))
%segunda figura
subplot(212);
[Smatlab,f]=periodogram(x,[],[],BW,'twosided'); %preenchimento com zeros (zero-padding)
h=stem(2*pi*f,Smatlab,'xr');
xlabel('\Omega (rad)'); ylabel('S(e^{\Omega})  (W/dHz)');
datatip(h,2*pi/8,((A^2/2)/2)/(BW/N))
axis tight
