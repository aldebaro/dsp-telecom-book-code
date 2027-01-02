%% Exemplo de demodulação QAM usando sinais de valor complexo e
%% filtro passa-baixas.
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
r = z;  %canal ideal: sem ruído (z já definido). Executar demod. QAM:
n=0:length(r)-1; %índices inteiros que representam a evolução temporal
wc=pi/2; %frequência da portadora em radianos
carrier=2*exp(-1j*wc*n); %gerar portadora complexa. Observe factor = 2
rbb=r.*carrier; %deslocar uma réplica QAM para a banda base
b=fir1(length(p)-1,0.5); %FIR com a mesma ordem do filtro formador
ybb=conv(b,rbb); %filtrar a réplica em duas vezes a frequência da portadora
ybb(1:floor(length(p)/2)+floor(length(b)/2))=[];%descartar atrasos de grupo
ys=ybb(1:L:L*S); %amostrar S símbolos, à taxa de bauds
symbolIndicesRx=ak_qamdemod(ys,M); %Demodulação QAM
SER=ak_calculateSymbolErrorRate(symbolIndicesRx,ind)