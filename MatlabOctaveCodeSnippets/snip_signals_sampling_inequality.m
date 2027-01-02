Fs=20; Ts=1/Fs; %frequência de amostragem Fs em Hz e período Ts em s.
f0=Fs/2; %ponto-chave: Fs deve ser maior que 2 f0
t=0:Ts:1; %eixo de tempo discreto, de 0 a 1 segundo
theta1=pi/4 %definir um ângulo arbitrário
A1=1/cos(theta1); %amplitude
x1=A1*cos(2*pi*f0*t+theta1); %não obedecendo ao teorema da amostragem
theta2=0 %definir qualquer valor distinto de theta1
A2=1/cos(theta2); %amplitude
x2=A2*cos(2*pi*f0*t+theta2); %não obedecendo ao teorema da amostragem
plot(t,x1,'rx',t,x2,'o-b'); title('Cannot distinguish 2 signals!')