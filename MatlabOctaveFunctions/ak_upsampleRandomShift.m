function Y = ak_upsampleRandomShift(X, upsamplingFactor, Nperiod)
% function Y = ak_upsampleRandomShift(X, upsamplingFactor, Nperiod)
%Entradas:    X -> processo aleatório de entrada (as colunas são as realizações)
%           upsamplingFactor -> são inseridos upsampling-1 zeros
%           Nperiod -> período (use 1 para sinais aperiódicos)
%Saídas:   Y -> uma versão sobreamostrada de X com deslocamento aleatório
%
%Entendendo o comportamento da função por meio de exemplos:
%Exemplo, X(:,1)=[a b c ...] é a primeira realização do processo
%para sinais não periódicos, a ideia é sobreamostrar o sinal:
%a 0 0 b 0 0 c ... (para upsamplingFactor=3)
%e então selecionar firstSample de um intervalo [1, upsamplingFactor]
%por exemplo, a realização acima seria deslocada para
%a 0 0 b 0 0 c ...    se firstSample == 1
%0 0 b 0 0 c ...      se firstSample == 2
%0 b 0 0 c ...        se firstSample == 3
%Como as primeiras amostras de X podem ser perdidas, X precisa ter um extra
%amostras.
%
%Para sinais periódicos, firstSample deve variar de
%[1,upsamplingFactor*Nperiod]
%Exemplo: X(:,1)=[a b c a b c a b c ...] tem Nperiod=3
%a 0 0 b 0 0 c 0 0 a 0 0 b 0 0 c 0 0 a ... (para upsamplingFactor=3)
%neste caso precisamos ser capazes de gerar deslocamentos tais como
%a 0 0 b 0 0 c 0 0 a 0 0 b 0 0 c 0 0 a ... se firstSample == 1
%0 0 c 0 0 a 0 0 b 0 0 c 0 0 a ...         se firstSample == 5
%0 a 0 0 b 0 0 c 0 0 a ...                 se firstSample == 9
%Como Nperiod amostras podem ser perdidas, X precisa ter Nperiod amostras extras
%
%Obs: Ao lidar com sinais aperiódicos, Nperiod é considerado como 1.
if nargin < 2 || nargin > 3
    error('Need to specify 2 or 3 parameters!');
end
if nargin==2
    Nperiod=1; %Nperiod é considerado como 1 para sinais aperiódicos
end
if upsamplingFactor==1
    Y=X; %não há nada a ser feito
    return;
end

[lengthX, numRealizations] = size(X);
numSamples = lengthX-Nperiod; %número efetivo de amostras que podem ser usadas
if  numSamples < 0
    error('Input random process X does not have enough samples in each realization');
end

maxShift = Nperiod * upsamplingFactor;
%encontrar um valor aleatório para a primeira amostra: [1, maxShift]
firstSample = 1+floor((maxShift)*rand(1,numRealizations)); 

Y=zeros(upsamplingFactor*numSamples,numRealizations); %pré-alocar 
for i=1:numRealizations
    %Primeiro faça sobreamostragem usando um vetor auxiliar Xup
    Xup = zeros(upsamplingFactor*lengthX,1); %inicializar com zeros
    Xup(1:upsamplingFactor:end)=X(:,i); %superamostrar efetivamente
    %Deslocamento aleatório:
    lastSample = numSamples*upsamplingFactor+firstSample(i)-1;
    Y(:,i) = Xup(firstSample(i):lastSample);
end
