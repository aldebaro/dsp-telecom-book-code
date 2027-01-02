%Ilustra o método de invariância ao degrau para converter um H(s) de polo único
Ts=0.5; %período de amostragem
a=10; %polo
Bs=a; As=[1 a]; % Definir H(s)=Bs/As
%Note abaixo o atraso z^{-1} em Bz para alinhar u[n] com u(t).
%Tente usar Bz=[1-exp(-a*Ts)] em vez disso.
Bz=[0 1-exp(-a*Ts)]; %obter B(z) teórico. 
Az=[1 -exp(-a*Ts)]; %obter A(z) teórico
t=0:Ts:10; qt=1-exp(-a*t); %q(t) é a resposta do sistema a u(t)
un=ones(1,2*length(t));
hn=impz(Bz,Az,length(t)); %h[n] em tempo discreto a partir de H(z)=Bz/Az
qn=conv(un,hn);
q_Error=qt - qn(1:length(qt)); %erro a partir de vetores coluna
disp(['mean square error (MSE) = ' num2str(mean(q_Error.^2))]);
plot(t,qt); hold on; plot(t,qn(1:length(t)),'rx'); %comparar curvas
legend('q(t)','q[n]')
xlabel('time (s)')
ak_increaseFigureItems