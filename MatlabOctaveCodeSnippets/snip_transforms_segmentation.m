N=10000; %número total de amostras
x=rand(1,N); %criar um vetor bem longo
L=50; %número de amostras por quadro (ou bloco)
M=floor(N/L); %número de blocos; floor pode descartar as amostras do último bloco
powerPerBlock=zeros(M,1); %pré-aloca espaço em memória
for k=0:M-1 %seguindo a convenção do livro
    beginIndex = k*L+1; %índice do início do k-ésimo bloco
    endIndex = beginIndex+L-1; %índice final do k-ésimo bloco
    xk=x(beginIndex:endIndex); %as amostras do k-ésimo bloco
    powerPerBlock(k+1)=mean(abs(xk).^2); %estimar potência do bloco xk
end
clf; subplot(211); plot(x); subplot(212); plot(powerPerBlock) %plotar
