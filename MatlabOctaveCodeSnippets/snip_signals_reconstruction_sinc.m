%% Definir variáveis
Ts=0.1; %intervalo de amostragem (em segundos)
Fs=1/Ts; %frequência de amostragem (5 Hz)
oversampling_factor = 200; %fator de sobreamostragem
textra = 0.5; %uma vez extra (2 segundos) para visualizar sincs
sinc_support = 0.2; %suporte da sinc em segundos
n=-8:12; %segmento de amostras de interesse
%% Gerar sinal xn amostrado a Fs
t=n*Ts; %eixo de tempo discreto em segundos
xn = sinc(t/sinc_support) - 3*sinc((t-0.2)/sinc_support) + ...
    3*sinc((t-0.4)/sinc_support); %definir o sinal amostrado
%% Gerar versão sobreamostrada de xn
oversampled_Ts = Ts/oversampling_factor; %novo valor de Ts
oversampled_n = n(1)*oversampling_factor:n(end)*oversampling_factor;
oversampled_t = oversampled_n*oversampled_Ts; %tempo em segundos
oversampled_xn = sinc(oversampled_t/sinc_support) - ...
    3*sinc((oversampled_t-0.2)/sinc_support) + ...
    3*sinc((oversampled_t-0.4)/sinc_support); %sinal sobreamostrado
%% Reconstrói o sinal a partir das amostras armazenadas em xn e compara com 
%% o "ground truth" oversampled_xn
ak_sinc_reconstruction(n,xn,Ts,oversampled_n,oversampled_xn,textra);