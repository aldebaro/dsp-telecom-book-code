Rb=6; %símbolos (bits neste caso) por segundo
Tsym=1/Rb; %período de símbolo
N=100000; %número de símbolos
x=rand(1,N)>=0.5; %converter para amplitudes 0 ou 1
x=2*(x-0.5); %converter para amplitudes -1 ou 1
oversampling=8; %fator de sobreamostragem
p=ones(oversampling,1); %simula um pulso NRZ
s=zeros(N*oversampling,1); %pré-aloca
s(1:oversampling:end)=x; %s é o upsampling de x
s=filter(p,1,s); %implementa a convolução: s é o código de linha
window=512; %comprimento da janela
noverlap=[]; %sobreposição, [] para compatibilidade com Octave e Matlab 
fftsize=window; fs=oversampling*Rb;
%se você usar abaixo, o resultado fica deslocado em 3 dB:
%[P,f]=pwelch(s,window,noverlap,fftsize,fs,'onesided');
[P,f]=pwelch(s,window,noverlap,fftsize,fs,'twosided');
f=f(1:window/2); %f vai de 0 a fs...
P=P(1:window/2); %manter apenas de 0 a fs/2
plot(f,10*log10(P),'r'); %plotar a PSD estimada
polar=Tsym*sinc(f*Tsym).^2; % expressão teórica (A=1, B=1)
polardB = 10*log10(polar); hold on, plot(f,polardB,'b-x')

