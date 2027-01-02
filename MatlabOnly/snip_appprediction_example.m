randn('seed',1); %reiniciar o gerador de números. Poderia usar rng('default')
useARProcess = 0;       % 1 para AR ou 0 para ARMA
N       = 100000;  % Número de amostras
inn = randn(1, N); % inovação: WGN com média zero e variância unitária
if useARProcess == 1 % Processo AR
    fprintf('AR process example\n')
    Bz = 4; % H(z) = Bz/Az is an all-poles filter
    Az = poly([0.98*exp(1j*pi/4) 0.98*exp(-1j*pi/4)]);
    x = filter(Bz, Az, inn); % realização de um processo AR (2)
    P = 2; % adotar a ordem correta de H(z)
else %Processo ARMA
    fprintf('ARMA process example\n')
    Bz = 6*poly([0.7*exp(1j*pi/3) 0.7*exp(-1j*pi/3)]);
    Az = poly([0.9*exp(1j*pi/4) 0.9*exp(-1j*pi/4)]);
    x = filter(Bz, Az, inn); % realização do processo de inovação
    P = 10; % não é AR, portanto escolha um valor relativamente alto
end
[A, Pinn] = aryule(x, P); %predição, P: ordem e Pinn: variância do erro
% Dado o filtro M(z) = 1/A(z), o inverso M^{-1}(z) = A(z)
% estima a sequência de inovação com X como entrada:
estimatedInnovation = filter(A, 1, x); % prever
Hw = freqz(Bz, Az); % resposta em frequência
Spsd = abs(Hw).^2 + eps; % converter para PSD escalonada e evitar zeros
Sgeo = geo_mean(Spsd); % média geométrica: potência da inovação
Sarit = mean(Spsd); % média aritmética: potência do sinal de entrada
predictionGain = 10*log10(Sarit/Sgeo); %ganho de predição em dB
fprintf('prediction gain = %g dB \n', predictionGain)
fprintf('Signal power (time-domain) =  %g \n', mean(x.^2) )
fprintf('Signal power (via PSD arithmetic mean) = %g \n', Sarit)
fprintf('Innovation power (via PSD geometric mean) = %g \n', Sgeo)
fprintf('Innovation power (via AR modeling) = %g \n', Pinn)
fprintf('Innovation power (time-domain) = %g \n', ...
    mean(estimatedInnovation.^2))
% freqz(Bz,Az) %resposta em frequência, se útil
