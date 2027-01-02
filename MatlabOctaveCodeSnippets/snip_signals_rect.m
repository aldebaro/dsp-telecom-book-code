%% Simulando um sinal em tempo contínuo usando plot
Ts = 0.001; %intervalo de amostragem em segundos
t = -0.8:Ts:0.8; %tempo discreto em segundos
pulse_width = 0.2; %suporte deste retângulo (rect) em segundos
tc = 0.4; %centro (em segundos) deste rect
A = 2.5; %amplitude (em Volts) deste rect
x = A*rectpuls(t-tc,pulse_width);
subplot(211), plot(t,x) %plotar como um sinal em tempo contínuo
xlabel('t'), ylabel('x(t)')
%% Tornando explícito que o sinal é de tempo discreto usando stem
n = -10:10; %índice de tempo discreto (amostras)
pulse_width = 5; %suporte deste retângulo (rect) em amostras
nc = -3; %centro (em amostras) deste rect
A = 7; %amplitude (em Volts) deste rect
x = A*rectpuls(n-nc,pulse_width);
subplot(212), stem(n,x) %plotar como um sinal em tempo discreto
xlabel('n'), ylabel('x[n]')