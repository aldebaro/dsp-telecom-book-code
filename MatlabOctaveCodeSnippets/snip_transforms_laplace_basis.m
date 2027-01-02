sigma = -0.3; w = 2*pi*5; %frequência de 5 Hz
z=-sigma+1j*w; %definir uma variável complexa z
t=linspace(0,3,1000); %intervalo de [0, 3] seg.
x=exp(z*t); %a função de base de Laplace
envelope = exp(-sigma*t); %a envoltória do sinal
subplot(121);plot(t,real(x));hold on,plot(t,envelope,':r')


