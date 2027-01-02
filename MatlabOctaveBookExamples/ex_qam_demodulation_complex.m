%% Exemplo de demodulação QAM usando sinais de valor complexo
%% e a função hilbert.m
%gerar sinal QAM centrado em Fs/4
M=16; %número de símbolos
constellat=ak_qamSquareConstellation(M); %Const. QAM
S=1000; %número de símbolos
ind=floor(M*rand(1,S)); %índices
qamSymbols=constellat(ind+1); %sequência de símbolos aleatórios
L=8; %fator de sobreamostragem
x=zeros(1,S*L); %pré-aloca espaço em memória
x(1:L:end)=qamSymbols; %completar operação de upsampling
p=ak_rcosine(1,L,'fir/normal',0.5,10); %cosseno elevado r=0.5
yce=conv(p,x); %env. complexa: convolução pelo pulso formatador
%modular por portadora em pi/2 rad que corresponde a Fs/4
n=0:length(yce)-1; %eixo do "tempo"
z=real(yce .* exp(j*pi/2*n)); %sinal transmitido
r = z;  %canal ideal: sem ruído, banda ilimitada (z foi definido)
%executar a demodulação usando sinais complexos
ya = hilbert(r); %obter o sinal analítico
ybb = ya .* exp(-j*pi/2*n); %conversão descendente (downconversion)
ybb(1:floor(length(p)/2))=[]; %remover o transitório
firstSample = 1; %primeira amostra para começar a obter os símbolos
ys=ybb(firstSample:L:L*S); %amostrar S símbolos, taxa de bauds
symbolIndicesRx=ak_qamdemod(ys,M); %Demodulação QAM
SER=ak_calculateSymbolErrorRate(symbolIndicesRx,ind)
