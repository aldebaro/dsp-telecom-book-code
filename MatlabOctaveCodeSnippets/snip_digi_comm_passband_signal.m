N=10000; %número de amostras
Fs=20e6; %frequência de amostragem em Hz
Ts=1/Fs; %período de amostragem em segundos
t=0:Ts:(N-1)*Ts; %eixo de tempo discreto
x1=randn(1,N); %3 ruídos gaussianos brancos distintos
x2=randn(1,N); %com uma banda que varia de 0 a 2*pi rad
x3=randn(1,N);
b=fir1(150,100e3/(Fs/2)); %frequência de corte de 100 kHz
%Note que fir1 define a frequência de corte como a frequência de -6 dB
y1=filter(b,1,x1); %gerar sinais limitados em banda
y2=filter(b,1,x2);
y3=filter(b,1,x3);
c1=2*cos(2*pi*3e6*t); %portadoras em 3, 5 e 8 MHz. 
c2=2*cos(2*pi*5e6*t); %Multiplica por 2 para compensar que...
c3=2*cos(2*pi*8e6*t); %os impulsos têm área 1/2
zz=y1.*c1 + y2.*c2 + y3.*c3; %Sinal FDM
Pzz=pwelch(zz,[],[],[],Fs,'twosided'); %calcula a PSD
deltaF=Fs/length(Pzz); %intervalo em Hz
f=-Fs/2:deltaF:Fs/2-deltaF; %eixo de frequência discretizado
plot(f,fftshift(10*log10(Pzz))); %frequências negativas e positivas
