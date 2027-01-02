randn('state',0); rand('state',0); %reiniciar ambos os geradores
numberOfSymbols=10; %número de símbolos a serem transmitidos
M = 4; %ordem de modulação (número de símbolos)
noisePower=6; %potência do ruído
oversampling=8; %fator de sobreamostragem L
p = ones(1,oversampling); %pulso formatador
Ep = sum(p.^2); %calcular a energia do pulso
h_mf = fliplr(p); %resposta ao impulso do filtro casado (MF)
constellation=[-3 -1 1 3]; %Constelação 4-PAM, energia=5
symbolIndicesTx=floor(4*rand(1,numberOfSymbols));%índices
transmittedSymbols=constellation(symbolIndicesTx+1);%símb.
s = zeros(1,oversampling*numberOfSymbols); %pré-alocar
s(1:oversampling:end) = transmittedSymbols; %s com upsampling
s = filter(p,1,s); %Sinal PAM
n = sqrt(noisePower)*randn(size(s)); %Ruído gaussiano
r = s + n; %adicionar ruído
rfiltered = filter(h_mf,1,r); %operação de filtragem casada
rfiltered = rfiltered/Ep; %normalizar pela energia do pulso
initialSample = oversampling; %saída após o período de símbolo
receivedSymbols=rfiltered(oversampling:oversampling:end); 
symbolIndicesRx = pamdemod(receivedSymbols, M); %demodul.
SER=sum(symbolIndicesTx~=symbolIndicesRx)/numberOfSymbols
clf; stem(rfiltered); hold; stem(s,'rx') %plotar sinais
stem(r,'g+') %plotar sinal recebido
sampleInstants=[initialSample:oversampling: ...
    length(rfiltered)]; %indicar os instantes de amostragem
stem(sampleInstants,rfiltered(sampleInstants),'kd')

