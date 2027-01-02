N=80; %número total de amostras usadas na simulação
Np=8, Ns=50; %período da portadora e do sinal de informação, respectivamente
Ts=0.25; %período de amostragem em segundos
n=0:N-1; t=n*Ts; %abscissas em n e t, respectivamente
m=sin(2*pi/Ns*n); %sinal de informação 
A=1.8; %Nível DC
x=(m+A).*cos(2*pi/Np*n); %Sinal AM
subplot(311)
plot(t,x), hold on, xlabel('time (s)'); ylabel('s(t)')
plot(t,m+A,'r','LineWidth',2), plot(t,-(m+A),'r','LineWidth',2)
subplot(312)
x_rectified=x; x_rectified(x<0)=0; %simular um retificador baseado em diodo
plot(t,x_rectified), hold on, plot(t,m+A,'r','LineWidth',2)
xlabel('time (s)'); ylabel('s(t) rectified')
subplot(313) %agora em tempo discreto:
stem(n,abs(x)), hold on, plot(n,m+A,'r','LineWidth',2)
xlabel('sample (n)'); ylabel('s[n]')