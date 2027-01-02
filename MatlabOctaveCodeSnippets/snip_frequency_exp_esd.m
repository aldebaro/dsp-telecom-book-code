%% Gerar sinal no domínio do tempo
Ts=0.0001; %define a resolução no tempo
t=0:Ts:30; %eixo do tempo
a=0.9; %constante
x=exp(-a*t); %sinal
subplot(211), plot(t,x)
xlabel('t (s)'); ylabel('x(t) amplitude')
%% Gerar ESD
f=linspace(-2,2,1000); %eixo de frequência
Gf= 1 ./ ((2*pi*f).^2 + a^2); %ESD
subplot(212)
plot(f,Gf)
xlabel('f (Hz)'); ylabel('ESD (J/Hz)')
%% Confirma o teorema de Parseval
energy_equation = 1/(2*a); %teórico
energy_time = trapz(t, abs(x).^2); %integração
df=0.0001; %define a resolução em frequência
min_f = -1000; %faixa de interesse
max_f = 1000;
f=min_f:df:max_f; %eixo de frequência
Gf= 1 ./ ((2*pi*f).^2 + a^2); %recalcular a ESD
energy_frequency = trapz(f, Gf); %integração
disp(['Theoretical energy =' num2str(energy_equation) ' Joules'])
disp(['Integration in time =' num2str(energy_time) ' Joules'])
disp(['Integration in frequency =' num2str(energy_frequency) ' J'])
%% Energia na banda de frequência dada
min_f = 0.2; max_f = 1; %faixa de interesse
f=min_f:df:max_f; %novo eixo de frequências
Gf= 1 ./ ((2*pi*f).^2 + a^2); %recalcular a ESD
energy_band = 2*trapz(f, Gf); %integração usando 2 vezes
disp(['Energy in band =' num2str(energy_band) ' Joules'])