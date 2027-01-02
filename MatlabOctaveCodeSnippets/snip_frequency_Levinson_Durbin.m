%% Compara o algoritmo de Levinson-Durbin personalizado com a função levinson() do MATLAB
N = 1000;      % Número de amostras
P = 3;          % Ordem do modelo AR
%% Gerar A(z) que leva a um filtro de síntese ESTÁVEL 1/A(z)
theta = 2*pi*rand(1,floor(P/2)); %ângulos
poles_half = 0.999*rand(1,floor(P/2)) .* exp(1j*theta); %polos
poles = [poles_half, conj(poles_half)]; %conjugados complexos
if mod(P,2)==1 %adicionar polo real extra se a ordem for um número ímpar
    poles = [poles 0.8 * (2*rand-1)]; % polo real
end
A_true = poly(poles); % compor 1/A(z) garantidamente real e estável
%% Gerar processo AR x[n] filtrando ruído branco
sigma2 = 1;                          % variância do ruído excitador
w = sqrt(sigma2) * randn(1,N);       % ruído gaussiano branco
x = filter(1, A_true, w);            % Processo AR (filtro de síntese)
%% Estimar a autocorrelação (o Matlab assume que tem valor real)
r = xcorr(x, P, 'biased');           % estimativa de autocorrelação
r = r(P+1:end);                      % manter defasagens (lags) 0, 1, ..., P
%% Estimar filtro linear via MATLAB e implementação personalizada
[A1, E1, K1] = levinson(r, P);       % Referência MATLAB
[A2, E2, K2] = ak_levinson_durbin(r, P);% nossa implementação
%% Compara os resultados (o resultado deve ser 0 ou um número pequeno, por exemplo, 1e-15
disp('Estimation errors: ||A1 - A2|| ='); disp(norm(A1 - A2))
disp('||K1 - K2|| ='); disp(norm(K1 - K2))
disp('|E1 - E2| =');  disp(abs(E1 - E2))
%% Mostrar filtros
disp('True and estimated A(z):'); disp(A_true); disp(A1) %A1 = A2