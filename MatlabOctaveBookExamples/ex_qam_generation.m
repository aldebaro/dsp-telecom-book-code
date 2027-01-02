%gerar sinal QAM com 200 kHz de BW centrado em 2 MHz
N=10000; %número de amostras
Fs=20e6; %frequência de amostragem em Hz
Ts=1/Fs; %período de amostragem em segundos
t=0:Ts:(N-1)*Ts; %eixo de tempo discreto
x1=randn(1,N); %ruído gaussiano branco
x2=randn(1,N); %ruído gaussiano branco
b=fir1(50,100e3/(Fs/2)); %frequência de corte de 100 kHz
%(fir1 define o corte como a frequência de -6 dB)
y1=filter(b,1,x1); %filtrar ambos os sinais de modo que...
y2=filter(b,1,x2); %eles têm BW=100 kHz
%1) gerar QAM da forma direta
carrier_i=cos(2*pi*2e6*t); %criar duas portadoras em 2 MHz
carrier_q=sin(2*pi*2e6*t); %portadora em quadratura
z=y1.*carrier_i + y2.*carrier_q; %sinal QAM modulado
%2) versão da geração de QAM usando sinais complexos
yce=y1-j*y2; %envoltória complexa em banda base: note o sinal de menos
carrier=exp(j*2*pi*2e6*t); %portadora complexa: cos + j * sin
z2=real(yce.*carrier); %você pode comparar z2 com z