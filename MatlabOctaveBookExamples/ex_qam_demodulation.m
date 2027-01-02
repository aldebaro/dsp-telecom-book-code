%% Modulação e demodulação QAM usando apenas sinais reais
%% Transmissor: gera sinal QAM centrado em Fs/4 Hz (pi/2 rad)
M=16; %número de símbolos, ordem da modulação
constellation=ak_qamSquareConstellation(M); %Constelação QAM
S=1000; %número total de símbolos a serem simulados
symbolIndicesTx=floor(M*rand(1,S)); %índices no transmissor
symbolsTx=constellation(symbolIndicesTx+1); %sequência de símbolos aleatórios
sym_i=real(symbolsTx); sym_q=imag(symbolsTx); %extrair real/imag
L=8; %fator de sobreamostragem
xi=zeros(1,S*L); xq=zeros(1,S*L); %pré-aloca espaço em memória
xi(1:L:end)=sym_i; xq(1:L:end)=sym_q; %completar operação de upsampling
p=ones(1,L); %Pulso formatador de onda quadrada NRZ (existem pulsos melhores)
xi=conv(p,xi); xq=conv(p,xq); %convolver o sinal sobreamostrado com o pulso formatador
%conversão ascendente em frequência por portadora em pi/2 rad que corresponde a Fs/4
n=0:length(xi)-1; %índice de "tempo"
s = xi.*(2*cos(pi/2*n)) + xq.*(2*sin(pi/2*n)); %gerar sinal QAM
%% Canal:
r = s;  %canal ideal: sem ruído, banda ilimitada
%% Receptor (executa a demodulação):
ri = r .* cos(pi/2*n); %inicia a recuperação da componente em fase
rq = r .* sin(pi/2*n); %inicia a recuperação da componente em quadratura
b=fir1(length(p)-1,0.5); %FIR com a mesma ordem do filtro formador
                         %e usar uma frequência de corte de pi/2 rad
ri = conv(b,ri); %filtrar as duas componentes para eliminar...
rq = conv(b,rq); %os termos no dobro da frequência da portadora
%pular o transitório devido aos filtros, caso contrário ele ...
%mostra símbolo espúrio em (0,0) devido aos transitórios do filtro
firstSample=floor(length(p)/2)+floor(length(b)/2)+1; %primeira amostra
lastSample=firstSample+L*S-1; %última amostra para obter S símbolos
yi=ri(firstSample:L:lastSample); %extrair S símbolos na taxa de baud
yq=rq(firstSample:L:lastSample); %extrair S símbolos na taxa de baud
symbolsRx=yi + 1j*yq; %recompor símbolos de valor complexo (em banda base)
plot(real(symbolsRx),imag(symbolsRx),'x'); %plotar constelação em Rx
symbolIndicesRx=ak_qamdemod(symbolsRx,M); %Decodificação QAM
SER=ak_calculateSymbolErrorRate(symbolIndicesRx,symbolIndicesTx)
