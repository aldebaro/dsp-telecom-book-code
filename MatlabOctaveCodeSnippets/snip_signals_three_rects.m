%% Simulando um sinal em tempo contínuo usando plot
Ts = 0.001; %intervalo de amostragem em segundos
t = -1.6:Ts:1.6; %tempo discreto em segundos
pulse_width = 0.2; %suporte deste retângulo (rect) em segundos
x = rectpuls(t,pulse_width) - 3*rectpuls(t-0.2,pulse_width) + ...
    3*rectpuls(t-0.4,pulse_width); %definir o sinal
plot(t,x) %plotar como um sinal em tempo contínuo
xlabel('t'), ylabel('x(t)')
