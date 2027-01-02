x=transpose(1:1000); %sinal de entrada (eventualmente longo), como vetor coluna
h=ones(3,1); %amostras não nulas da resposta ao impulso de comprimento finito
Nh=length(h); %número de amostras não nulas da resposta ao impulso
Nb=5; %comprimento do bloco (segmento)
Nbout = Nb+Nh-1; %número de amostras na saída de cada bloco
Nx = length(x); %número de amostras de entrada
hmatrix = convmtx(h,Nb); %resp. ao impulso em notação matricial
beginNdx = 1; %inicializar o índice para a primeira amostra do bloco atual
y = zeros(Nh+Nx-1,1); %pré-alocar espaço para a saída da convolução
for beginNdx=1:Nb:Nx %laço sobre todos os blocos
    endIndex = beginNdx+Nb-1; %índice final do bloco atual
    xblock=x(beginNdx:endIndex); %amostras do bloco, como vetor coluna
    yblock = hmatrix * xblock; %realiza a convolução para este bloco    
    y(beginNdx:beginNdx+Nbout-1) = y(beginNdx:beginNdx+Nbout-1) + ...
        yblock; %adicionar resultado parcial
end
plot(y-conv(x,h)) %comparar o erro com o resultado de conv