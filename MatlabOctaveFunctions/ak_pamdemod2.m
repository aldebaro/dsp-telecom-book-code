function [symbolIndex, x_hat]=ak_pamdemod2(x,constel)
% function [symbolIndex, x_hat]=ak_pamdemod(x,constel)
%Entradas: x tem os valores PAM, constel a constelação
%Saídas: symbolIndex contém os índices de 0 a M-1, onde
%         M é o número de símbolos em constel
%         x_hat contém o(s) símbolo(s) mais próximo(s)
symbolIndex=zeros(size(x)); %pré-aloca espaço em memória
x_hat=zeros(size(x));
myOnes=ones(size(constel)); %vetor de M uns
N=length(x); %número de valores PAM em x
for i=1:N %laço sobre todos os N valores de entrada em x
    temp=x(i)*myOnes; %replica o valor de x(i)
    distances=(temp-constel).^2; %quadrado da distância euclidiana
    index = find(distances==min(distances)); %dist. mínima
    %se houver dois mínimos, use o último índice para obter...
    symbolIndex(i)=index(end)-1; %o mesmo resultado que round
    x_hat(i)=constel(index(end)); %símbolo correspondente
end
