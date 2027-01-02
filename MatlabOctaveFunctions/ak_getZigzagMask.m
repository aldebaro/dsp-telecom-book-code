function mask=ak_getZigzagMask(numCoeffToKeep, blockSize)
%numCoeffToKeep => number of coefficients to keep
%blockSize => the block is blockSize x blockSize
%por exemplo, ak_getZigzagMask(1, 8)
%retorna uma matriz 8x8 com todos os elementos iguais a zero, exceto
%aquele correspondente a DC em (1,1)

%Implementar uma ordenação em zigue-zague como em Z
%Z=1 3  6  10    => indices are  1,1 1,2 1,3 1,4       
%2 5  9  13                      2,1 2,2 2,3 2,4
%4 8  12 15                      3,1 3,2 3,3 3,4
%7 11 14 16                      4,1 4,2 4,3 4,4
if numCoeffToKeep<1
    warning('Num. of coefficients smaller than 1')
    mask=zeros(blockSize,blockSize);
    return
end
if numCoeffToKeep>blockSize*blockSize
    warning('Num. of coefficients larger than block size')
    mask=ones(blockSize,blockSize);
    return
end

mask= zeros(blockSize,blockSize); %pré-aloca espaço em memória
num=0; %número atual de coeficientes
%1º processar o triângulo superior esquerdo e a diagonal
for i=1:blockSize
    for j=1:i
        mask(i-j+1,j)=1; %marcá-lo como usado
        num=num+1; %atualizar número de coeficientes
        if num>=numCoeffToKeep
            return
        end
    end
end
%2º processar o triângulo inferior direito
for i=1:blockSize-1 %número de diagonais na matriz inferior
    for j=1:blockSize-i;
        mask(blockSize-j+1,i+j)=1; %marcá-lo como usado
        num=num+1; %atualizar número de coeficientes
        if num>=numCoeffToKeep
            return
        end
    end
end
