%função simples para fornecer um exemplo de construção de uma curva taxa-distorção
function [h,signalPower]=ak_testBlockCodingRateDistortionCurve(M)
%M= is the transform dimension
%construir uma transformada linear. Nota: as colunas de A são a base
%funções. Escolherei funções que são suaves e outras "nervosas"
if 1 %escolha entre duas opções interessantes
    Ainverse=octave_dctmtx(M); %dctmtx gera matrizes para a transformada direta
    A=inv(Ainverse); %Matriz DCT
else %use uma matriz não singular arbitrária
    M=4;
    A =[1 0  1  0;  %note que, como A não é unitária neste exemplo
        1 1  0  1;  %a primeira base [1 1 1 1] não representa o
        1 2 -1  0   %Nível DC (médio) do sinal.
        1 3  0  1];
    Ainverse = inv(A);
end

myPath='./ecg_data'; %diretório de interesse (onde os arquivos estão)
samplesToRead = inf; %número de amostras a ler. Use inf para todas
shouldPlot = 0; %se 0 não mostra o gráfico, mas se 1 mostra
%Conjunto de teste (usado para fins de avaliação):
fileNames=['11950_03'; '12713_01'; '11442_01'; '12247_03'];
x=[]; %inicializar o sinal de entrada
for i=1:4
    fileName = fileNames(i,:);
    [twoChannelSignals, time] = ak_rddata(myPath, fileName, ...
        samplesToRead, shouldPlot);
    %concatenar dois canais ao x anterior:
    x=[x;twoChannelSignals(:,1);twoChannelSignals(:,2)]; 
end

%calcular a potência do sinal em Watts assumindo que o sinal está em mV
signalPower = sum(x.^2) * (10^-6);

%alocar espaço e inicializar com zeros
rts = zeros(1,M);
mses = zeros(1,M);
for K=1:M-1   %K é o número de coeficientes que devem ser mantidos (os
    %outros são descartados). Não calcule K=M porque isso leva a zero
    %erro
    X=ak_1dBlockCoding(x,A,K); %codificação
    x2=ak_1dBlockDecoding(X,Ainverse,K); %decodificação
    error = x-x2; %calcular o erro
    mse = mean(error.^2)*1e-6; %calcular o erro quadrático médio (MSE) em W
    mses(K) = mse; %armazena novo valor de MSE
    rt = 100*K/M; %calcular a razão entre os vetores de entrada e saída
    rts(K) = rt; %armazena novo valor de RT
    disp(['MSE = ' num2str(mse) ' (Watts) and percentage ' ...
        'of kept coefficients = ' num2str(rt)]);
end

h=plot(rts,10*log10(mses));
xlabel('percentage of kept coefficients (%)');
ylabel('10 log_{10}(MSE)  (in dBW)'); grid
end