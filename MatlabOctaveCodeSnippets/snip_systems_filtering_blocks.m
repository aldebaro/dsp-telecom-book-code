x=[1:20,20:-1:1]; %sinal de entrada a ser filtrado, em Volts
[B,A]=butter(8,0.3); %Filtro IIR
N=5; %comprimento do bloco
numBlocks=floor(length(x)/N); %número de blocos
Zi=filtic(B,A,0); %inicializar a memória do filtro com amostras zero
y=zeros(size(x)); %pré-alocar espaço para a saída
for i=0:numBlocks-1
    startSample = i*N + 1; %início do bloco atual 
    endSample = startSample+N -1; %fim do bloco atual
    xb=x(startSample:endSample); %extrair o bloco atual
    [yb,Zi]=filter(B,A,xb,Zi);%filtrar e atualizar a memória
    y(startSample:endSample)=yb; %atualizar o vetor y
end