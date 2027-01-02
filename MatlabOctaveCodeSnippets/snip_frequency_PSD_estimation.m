%% gerar um H(z) - caso 1 - modelo AR (IIR)
p1=0.5; p2=0.3+1j*0.2; p3=0.3-1j*0.2; %definindo os polos...
p4=0.9*exp(1j*2);p5=0.9*exp(-1j*2); %como conjugados complexos
Asystem=poly([p1 p2 p3 p4 p5]); %encontrar o denominador de H(z)
Asystem=real(Asystem); %eliminar erros numéricos
Bsystem=1; %Numerador de H(z) dado que H(z) possui apenas polos
h = impz(Bsystem,Asystem,200); %Resposta ao impulso de H(z)
%% gerar x[n] e y[n]
Fs=8000; %frequência de amostragem
Py_desired = 3; %potência em Watts para o sinal aleatório y[n]
S=100000; %número de amostras para y[n]
Eh=sum(h.^2) %energia da resposta ao impulso do sistema
x=sqrt(Py_desired/Eh)*randn(S,1); %gaussiano branco com potência dada
y=filter(Bsystem,Asystem,x); %por fim, gerar y[n]
Px=mean(x.^2) %obter a potência, para verificar se está próxima de Py_desired/Eh
Py=mean(y.^2) %obter a potência, para verificar se está próxima de Py_desired
%% Análise LPC para estimar a PSD de y[n]
P = 5; %supor que conhecemos a ordem correta de A(z) (condição casada)
%se estiver usando Matlab, é possível adotar lpc em vez de aryule
%[A,Perror]=lpc(y,P); %lpc solves Yule-Walker to estimate H(z)
[A,Perror]=aryule(y,P); %resolve Yule-Walker, tanto no Matlab quanto no Octave
%note que Perror é aproximadamente Py_desired/Eh, a potência de x
N0over2 = Perror/Fs; %valor para a PSD bilateral Sx(w)
N0=2*N0over2; %assume uma PSD unilateral Sy(w)=N0/|A(z)|^2
Nfft=1024; %número de pontos da FFT para todos os espectros
[Hw,f]=freqz(1,A,Nfft,Fs); %resposta em frequência H(w) a partir de 1/A(z)
Sy=N0*(abs(Hw).^2); %PSD unilateral estimada via modelagem AR
[Swelch,f2]=pwelch(y,hamming(Nfft),[],Nfft,Fs); %PSD de Welch
[Hsystem,f3]=freqz(Bsystem,Asystem,Nfft,Fs); %DTFT do sistema assumido
Sy_theoretical=(Px/(Fs/2)).*(abs(Hsystem).^2);%PSD teórica
plot(f2,10*log10(Swelch),f3,10*log10(Sy_theoretical),...
    f,10*log10(Sy));%comparar PSD de Welch, AR e teórica