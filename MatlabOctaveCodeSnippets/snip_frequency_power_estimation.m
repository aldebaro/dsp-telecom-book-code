N=1024; n=(0:N-1)'; %número de amostras e vetor coluna
dw=2*pi/N; %Largura do bin da FFT
A=10; x=A*cos((2*pi/64)*n); %gerar cossenos com período 64
Sms = abs(fft(x)/N).^2; %Espectro MS |DTFS{x}|^2
S = abs(fft(x)).^2/N; %Periodograma (|FFT{x}|^2)/N
%% 1) Obter Sms a partir do periodograma
Sms2=S/N; %Exemplo de obtenção do espectro MS a partir do periodograma
%% 2) Alternativas para calcular a potência (potência em Watts = A^2/2)
Power = sum(Sms) %a) a partir do espectro MS 
Power2 = 1/(2*pi)*(sum(S)*dw) %b) assumindo PSD em tempo discreto
Fs = 1; %c) assumindo PSD em tempo contínuo (Fs é 1 Hz)
df = Fs/N; %Neste caso c), a largura do bin é df = 1/N Hz
Power3 = df * sum(S) %Power = Power2 = Power3 = 50 Watts 