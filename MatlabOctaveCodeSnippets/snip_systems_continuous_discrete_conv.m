T0=0.2; %ciclo de trabalho ("duty cycle") do pulso (intervalo com amplitude não nula): 0.2 s
Ts=2e-3; %intervalo de amostragem: 2 ms
N=T0/Ts; %número de amostras para representar o "ciclo de trabalho" (duty cycle) do pulso
A=4; %amplitude do pulso: 4 Volts
pulse=A*[zeros(1,N) ones(1,N) zeros(1,4*N)]; %pulso
triangle=Ts*conv(pulse,pulse); %convolução contínua (aproximada)
disp(['Convolution peak at ' num2str(T0) ' is ' num2str(A^2*T0)])
myaxis=[-0.2 0.6 -1 5]; %mostrar este intervalo
subplot(211);
t=Ts*((0:length(pulse)-1)-N+1); %eixo do tempo, criar tempo "negativo"
plot(t,pulse);
ylabel('p(t)');
axis(myaxis)
title('Pulse')
subplot(212);
t=Ts*((0:length(triangle)-1)-2*N+1);
h=plot(t,triangle);
ylabel('p(t)*p(t)');
datatip(h,0.2, 3.2) %indicar o pico
xlabel('time (s)')
axis(myaxis)
title('Convolution')