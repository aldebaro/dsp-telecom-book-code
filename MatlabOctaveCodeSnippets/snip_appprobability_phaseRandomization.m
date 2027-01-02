B=[1 -0.8]; %Gerar processo MA(1) com estes coeficientes FIR
L=3; %fator de upsampling (para fazer upsampling do processo MA(1))
numRealizations = 20000; %número de sequências (realizações)
numSamples = 300; %número de amostras
%a matriz X representa o processo aleatório de entrada, adicionar L amostras extras
Z=randn(numSamples+L,numRealizations); %ruído gaussiano branco
X=filter(B,1,Z); %implementar filtragem por sistema LTI
X(1:2*length(B),:)=[]; %remover o transitório do filtro
Xup_shifted=ak_upsampleRandomShift(X, L); %upsample e deslocamento aleatório
[Rxx,n1,n2] = ak_correlationEnsemble(Xup_shifted,10); %obter Rxx
subplot(121), ak_correlationMatrixAsLags(Rxx); %plotar como n vezes a defasagem (lag)
ylabel('lag'); xlabel('n'); colorbar; title('a) WSS') 
Xup = zeros(L*size(X,1),numRealizations); %inicializar com zeros
Xup(1:L:end,:)=X; %superamostrar efetivamente
subplot(122) %agora a autocorrelação do processo cicloestacionário
ak_correlationMatrixAsLags(ak_correlationEnsemble(Xup,10)); %plotar Rxx
ylabel('lag'); xlabel('n'); title('b) WSC'); colorbar