Script ak_svd_partitioning.m
%exemplo de particionamento via SVD. Projete as matrizes e 
%enviar dois símbolos SVD para testar o efeito da memória do canal
clear all, close all
showPlots = 1;

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Informações específicas do problema
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
if 1
    N=6 %número de subcanais
    h=10^(-6)*[1 1 0 0 1]; %canal
    L=4 %intervalo de guarda    
    %N=4
    %h=[1 2]
    %L=1
else
    %exemplo 4.5.1 em Cioffi, página 338
    h=[0.9 1] %canal
    L=1 %intervalo de guarda
    N=8 %número de subcanais
end

gap_dB = 6;
gap = 10^(gap_dB/10) %converter de dB para linear

noisePSD_dBm = -110;
N0d2 = 1e-3 * 10^(noisePSD_dBm/10) %converter de dBm para Watts

totalPower_dBm = 20.4;
totalPower = 1e-3 * 10^(totalPower_dBm/10) %converter de dBm para Watts

bauds = 4000;

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Projetar o sistema baseado em SVD: encontrar as matrizes do modulador e do demodulador
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

%Eq. (4.181), página 336, de Cioffi:
%a matriz de canal tem dimensão N x (N+L) e tem a resposta ao impulso
%preenchida com N-1 zeros em suas linhas
numZeros = N-1
h_withzeros = [h zeros(1,numZeros)]
P = transp(circulant(h_withzeros));  %cria uma matriz (N+L) x (N+L)
P = P(1:N,:)  %queremos manter apenas as primeiras N linhas

%    [U,S,V] = SVD(X) produces a diagonal matrix S, of the same 
%    dimensão de X e com elementos diagonais não negativos em
%    ordem decrescente, e matrizes unitárias U e V tais que X = U*S*V'.
% nota: http://mathworld.wolfram.com/UnitaryMatrix.html
[F,S,Mhermitian] = svd(P);
lambdas = diag(S);
M=Mhermitian';

%verificar a decomposição SVD quanto a erros numéricos
P2 = F*S*M;
error = max(abs(P(:)-P2(:)))

%verificar se as matrizes conseguem "particionar" o canal
%porque as matrizes são unitárias F*F'=I e M*M'=I
% P=F*S*M => F'*P*M' = S
S2 = F'*P*M';
error = max(abs(S(:)-S2(:)))

%obter a magnitude (ganhos) de cada subcanal
g = lambdas.^2;

%agora fazer waterfilling: todos os subcanais são submetidos ao mesmo ruído
[txPower,waterlevel,SNR]= ...
    simplewaterfill(g,N0d2,gap,totalPower);

SNRdB = 10*log10(SNR)

bitsPerDimension=0.5*log2(1 + SNR/gap)

rate = bauds*sum(bitsPerDimension)


%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Transmite dois símbolos SVD através do canal
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

%inicializar a memória do filtro com zeros. O comprimento é a ordem do
%filtro, isto é, seu número de coeficientes menos 1
ch_memory = zeros(1, length(h)-1);

%Primeiro símbolo:
%digamos que queremos transmitir um vetor com N símbolos reais
X = [1:N zeros(1,L)] %preencher com L zeros para criar a Eq (4.184) de Cioffi
X = transp(X); %torná-lo um vetor coluna

%modular 1º símbolo SVD
x = M'*X  %x tem tamanho N+L. Já inclui o intervalo de guarda
%para economizar computação, dado que X tem L zeros, isto é equivalente a:
Mtemp = M';
x2 = Mtemp(:,1:N) * X(1:N); %use apenas as N primeiras colunas de M'

%passa pelo canal, o que é equivalente a r=P*x, porque:
% r = P*x = (F*S*M)*x = (F*S*M)*(M'*X) = F*S*X
%mas estamos usando a função filter, para levar em conta a memória do canal
%considerar explicitamente
x_orderedInTime = flipud(x);  %note a ordem no tempo dos elementos em (4.181) de Cioffi
%convolver e atualizar a memória do canal:
[r, ch_memory]=filter(h,1,x_orderedInTime,ch_memory) 

%verificar via multiplicação de matrizes se r é igual a r2 ou não
r2 = P*x;

%descartar as amostras no intervalo de guarda e organizar vetor coluna tal
%que as amostras na parte inferior são as primeiras no tempo
y = flipud(r(L+1:L+N))

%demodular
% Y = F' * y = F'* F*S*X = S*X
Y = F' * y;

%normalizar pelos valores da SVD, é o equivalente a um FEQ em DMT
Xp = Y ./ lambdas

disp('Check the error between input and output of first symbol')
sum(abs(X(1:N)-Xp))

%transmitir o segundo símbolo
X = [-(1:N) zeros(1,L)] %preencher com L zeros para criar a Eq (4.184) de Cioffi
X = transp(X); %torná-lo um vetor coluna

%modular 1º símbolo SVD
x = M'*X  %x tem tamanho N+L. Já inclui o intervalo de guarda

%passa pelo canal, o que é equivalente a y=P*x, porque:
% r = P*x = (F*S*M)*x = (F*S*M)*(M'*X) = F*S*X
%mas estamos usando a função filter, para levar em conta a memória do canal
%considerar explicitamente
x_orderedInTime = flipud(x);
%convolver e atualizar a memória do canal:
[r, ch_memory]=filter(h,1,x_orderedInTime,ch_memory);

%verificar via multiplicação de matrizes
r2 = P*x;

%descartar as amostras no intervalo de guarda e organizar vetor coluna tal
%que as amostras na parte inferior são as primeiras no tempo
y = flipud(r(L+1:L+N))

%demodular
% Y = F' * y = F'* F*S*X = S*X
Y = F' * y;

%normalizar pelos valores da SVD, é o equivalente a um FEQ em DMT
Xp = Y ./ lambdas

disp('Check the error between input and output of second symbol')
sum(abs(X(1:N)-Xp))
