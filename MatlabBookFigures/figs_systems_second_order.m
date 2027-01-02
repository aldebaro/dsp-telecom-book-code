wn = 100; %frequência natural em rad/s
zeta = [0.5 0.707 1 2]; %fatores de amortecimento
N=500; %número de pontos para o gráfico
w=wn*linspace(0.1,10,N); %frequência angular em rad/s
s=1j*w; %Laplace: s=jw
Hs1=zeros(length(zeta),N); %pré-aloca espaço em memória
Hs2=zeros(length(zeta),N);
for i=1:length(zeta)
    Hs1(i,:) = wn^2./(s.^2+2*zeta(i)*wn*s+wn^2); %2ª ordem
    Hs2(i,:) = (2*zeta(i)*wn*s+wn^2)./(s.^2+2*zeta(i)*wn*s+wn^2); %outro de 2ª ordem
end
%% Gráficos
%% Figura do livro [secondOrderSys]: Magnitude da resposta em frequência para o SOS expresso pela Eq.
%  secondOrder1 e Eq. secondOrder4.
clf
subplot(121)
h = semilogx(w/wn,20*log10(abs(Hs1)));
ak_styleCurves(h); grid on;
xlabel('\omega / \omega_n'); ylabel('|H(w)| (dB)')
legend('\zeta=0.5','\zeta=0.707','\zeta=1','\zeta=2','Location',...
    'SouthWest')
title('a) Zeros at infinite')
subplot(122)
h = semilogx(w/wn,20*log10(abs(Hs2)));
ak_styleCurves(h); grid on;
xlabel('\omega / \omega_n'); ylabel('|H(w)| (dB)')
legend('\zeta=0.5','\zeta=0.707','\zeta=1','\zeta=2','Location',...
    'SouthWest')
title('b) Finite zeros')
writeEPS('secondOrderSys')

wn = 20; %frequência natural em rad/s
zeta = [0.5 0.707 1 2]; %fatores de amortecimento
clf
t=0:6e-4:0.6;
y=zeros(length(zeta),length(t));
for i=1:length(zeta)
    sys = tf([2*zeta(i)*wn wn^2],[1 2*zeta(i)*wn wn^2]);
    y(i,:)=step(sys,t);
    S = stepinfo(sys,'RiseTimeLimits',[0.05,0.95])
end
h = plot(t,y); ak_styleCurves(h); grid on;
xlabel('time (s)'), ylabel('\phi_o(t) (rad)')
title('Step response')
axis([0 0.6 0 1.4])
legend('\zeta=0.5','\zeta=0.707','\zeta=1','\zeta=2','Location',...
    'SouthEast')
writeEPS('pllStepResponse')

t=0:6e-4:0.5;
zeta = [0.5 2]; %fatores de amortecimento
ramp=t         % Seu sinal de entrada
y=zeros(length(zeta),length(t));
for i=1:length(zeta)
    sys = tf([2*zeta(i)*wn wn^2],[1 2*zeta(i)*wn wn^2]);
    y(i,:)=lsim(sys,ramp,t)
end
h = plot(t,y); ak_styleCurves(h); grid on;
xlabel('time (s)'), ylabel('\phi_o(t) (rad)')
title('Ramp response')
%axis([0 0. 0 1.4])
legend('\zeta=0.5','\zeta=2','Location',...
    'SouthEast')
writeEPS('pllRampResponse')

%% 
clear all
wn = 20; %frequência natural em rad/s
t=0:6e-4:1.5;
zeta = [0.5 0.707 2]; %fatores de amortecimento
%step=ones(size(t));         % Your input signal
ramp=t;         % Seu sinal de entrada
y=zeros(length(zeta),length(t));
for i=1:length(zeta)
    sys = tf([1 0 0],[1 2*zeta(i)*wn wn^2]);
    y(i,:)=lsim(sys,ramp,t)
end
h = plot(t,y); ak_styleCurves(h); grid on;
xlabel('time (s)'), ylabel('\epsilon(t) (rad)')
legend('\zeta=0.5','\zeta=0.707','\zeta=2','Location',...
    'NorthEast')
writeEPS('pllErrorResponse')