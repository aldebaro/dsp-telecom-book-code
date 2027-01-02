%capacidade de um canal BSC
M=10000000; %número de bits por estimação de I(X,Y)
p=0.45; %probabilidade de inversão do bit
N=10; %grade para p1
num_binx=2; %número de bins para histogramas, 2 porque são valores binários
num_biny=2;

%resultado teórico
%A capacidade do BSC é 1 - h(p)
hp = -p*log2(p) - (1-p)*log2(1-p)
if isnan(hp)
    hp=0; %impor 0log0 = 0
end

%distribuição de entrada
p1range = linspace(0,0.5,N); %faixa de valores possíveis de
x=zeros(1,M); %pré-aloca espaço em memória
y=zeros(1,M);
maximumMutualInfo = -Inf; %inicializar
bestp1 = NaN;
for n=1:N
    %gerar a fonte
    p1=p1range(n);
    x=rand(1,M);
    indices1 = x<p1;
    x(indices1)=1;
    x(~indices1)=0;
    %transmitir através do canal (vetorizar para evitar laço)
    y=x;
    %escolha quais bits inverter, com probabilidade p
    temporary = rand(1,M);
    indicesFlip = temporary < p;
    y(indicesFlip) = ~y(indicesFlip); %gerar erros de bit
    [histogram2d,xaxis,yaxis]=ak_hist2d(x,y,num_binx,num_biny);
    meshc(xaxis,yaxis,histogram2d); xlabel('x'); ylabel('y'); %para plotar
    %histogram2d = (column is x and row is y
    %   0/0           1/0
    %   0/1           1/1  
    pXY = histogram2d / sum(histogram2d(:));
    pX = sum(pXY,1); %marginalizar para obter distribuições para X e Y
    pY = sum(pXY,2);
    temporary = pXY.*log2(pXY./(pY*pX)); %pegadinha, não é pX*pY: note que queremos o produto externo de pY e pX
    temporary(isnan(temporary))=0;
    mutualInfo = sum(temporary(:));
    disp(['p1=' num2str(p1) ', p1_generated=' num2str(pX(2)) ', I(X;Y)=' num2str(mutualInfo) ' bits'])
    if mutualInfo > maximumMutualInfo 
        maximumMutualInfo = mutualInfo;
        bestp1 = pX(2); %note que o valor real, e não o desejado, p1 é usado
        bestpXY = pXY;
    end
end

disp(['Final result for p=' num2str(p) ': best p1_generated=' num2str(bestp1) ', C=max_x I(X;Y)=' num2str(maximumMutualInfo) ' bits'])
disp(['Theoretical C = ' num2str(1-hp) ' bits (per channel use)'])