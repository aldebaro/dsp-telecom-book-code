demodulationMethod='conv' %escolha entre: 'inner', 'xcorr' ou 'conv'
SNRdB = 30; %SNR do AWGN em dB
S=10000; %número de símbolos a serem gerados
D=16; %dimensão do espaço, equivalente ao fator de sobreamostragem
x=[ones(1,D) %definir todos os possíveis sinais de transmissão como vetores linha
    -ones(1,D)
    ones(1,D/2) zeros(1,D/2)
    zeros(1,D/2) ones(1,D/2)];
[M, temp] = size(x); %M é o número de vetores de entrada, obs: temp = D
%M também é a ordem de modulação (cardinalidade do conjunto de símbolos)
[Ah,A]=ak_gram_schmidt(x,1e-12); %as funções de base são as colunas de A
[N, temp] = size(Ah); %N é o número de funções base (temp = D)
constellation=Ah*transpose(x); %encontrar os símbolos da constelação
%% Transmissor
txIndices=floor(M*rand(1,S)); %índices aleatórios de [1, M]
m=constellation(:,txIndices+1); %obter N símbolos aleatórios
s=A*m; %obter o sinal a ser transmitido (uma coluna por símbolo)
s=s(:); %concatenar todas as colunas para criar um sinal unidimensional
%% Canal
noise=sqrt(mean(abs(s).^2)/10^(0.1*SNRdB))*randn(S*D,1); %Ruído AWGN
r=s+noise; %adicionar ruído com a SNR especificada
rxSamples = reshape(r,D,S); %reorganizar as amostras como uma matriz D x S
%% Receptor
rxSymbols = zeros(N,S); %pré-aloca espaço em memória
switch demodulationMethod %escolha a "arquitetura" de demodulação
    case 'inner' % Receptor via produto interno (transformada)
        rxSymbols = Ah*rxSamples; %símbolos que representam o sinal
    case 'xcorr' % Receptor via correlação cruzada
        for n=1:N %laço sobre todas as funções de base
            [R,lags]=xcorr(r,A(:,n)); %n-ésima função de base
            rxSymbols(n,:)=R(find(lags==0,1):D:end); %decimar
        end
    case 'conv' % Receptor via convolução
        for n=1:N %laço sobre todas as funções de base
            innerProductViaConv=conv(r,fliplr(A(:,n)'));%poderia usar Ah
            rxSymbols(n,:)=innerProductViaConv(D:D:end); %decimar
        end
end
[rxIndices,m_hat]=ak_genericDemod(rxSymbols,constellation); %Decisão
SER=sum(rxIndices ~= txIndices)/S %estimar a taxa de erro de símbolo