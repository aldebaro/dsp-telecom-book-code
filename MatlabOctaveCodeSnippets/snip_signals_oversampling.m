Fs=8000; %frequência de amostragem (Hz)
Ts=1/Fs; %intervalo de amostragem (segundos)
f0=2400; %frequência do cosseno (Hz)
N=40; %número de amostras desejadas
n=0:N-1; %gera a abscissa em tempo discreto
t=n*Ts; %eixo de tempo contínuo discretizado (s)
x=6*cos(2*pi*f0*t); %amplitude = 6 V e frequência = f0 Hz
subplot(211), plot(t,x); %plota o sinal em tempo discreto
%% Criar uma versão sobreamostrada do sinal x
oversampling_factor = 200;
oversampled_Ts = Ts/oversampling_factor;
oversampled_n = n(1)*oversampling_factor:n(end)*oversampling_factor;
oversampled_t=oversampled_n*oversampled_Ts;%tempo discreto sobreamostrado 
xo=6*cos(2*pi*f0*oversampled_t); %sinal em tempo discreto sobreamostrado
subplot(212), plot(oversampled_t,xo);