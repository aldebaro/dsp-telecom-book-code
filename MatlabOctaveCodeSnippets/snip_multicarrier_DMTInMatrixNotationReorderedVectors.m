%% Este código demonstra DMT usando a convenção de [Ginis,2006]:
%As amostras contidas nesses vetores são ordenadas do mais
%mais recente para a menos recente x[0], x[1], x[2] torna-se [x[2];x[1];x[0]]
%O código snip_multicarrier_DMTInMatrixNotation.m usa outra ordem.
debugMe=1; %habilitar para depuração
useSimplifiedConvolution=1; %se habilitado, a convolução é calculada
%apenas para amostras válidas. Caso contrário, a matriz de conv completa é usada
%Por simplicidade, todos os tons transmitem a mesma constelação QAM.
M=32; %ordem de modulação, número de símbolos no alfabeto
Nfft=16; %deve ser par
numDMTSymbols=50; %número de símbolos DMT a serem transmitidos
h=[8.4 -2 -2.8 2 -2.8 2 -2.8 -2]; %exemplo mais longo
%h=[1 0.9 0.8]; %impulse response using typical h=[h[0] h[1] h[2]]
if debugMe==1
    M=4; %ordem de modulação, número de símbolos no alfabeto
    Nfft=6; %deve ser par; 6 levará a apenas 2 tons carregando informação.
    numDMTSymbols=5; %número de símbolos DMT a serem transmitidos
    h=[1 0.9 0.8]; %resposta ao impulso usando o típico h=[h[0] h[1] h[2]]
end
%% Pré-processamento / inicialização
constellation=ak_qamSquareConstellation(M); %Constelação QAM
numOfTones=(Nfft-2)/2; %optou-se por não usar tons em DC e Nyquist
D=length(h)-1; %dispersão do canal
CP=D; %prefixo cíclico
if Nfft <= CP
    error('Nfft must be increased');
end
hmatrix = convmtx(transpose(fliplr(h)),Nfft+CP); %mais recente primeiro
symbolIndicesTx=1+floor(M*rand(numOfTones,numDMTSymbols)); %aleatorizar
if debugMe==1 %criar índices 1,2,3...M,1,2,3...,M até o fim
    tempInteger = floor(numOfTones*numDMTSymbols/M);
    tempRemainder = numOfTones*numDMTSymbols-tempInteger*M;
    symbolIndicesTx = [repmat(1:M,1,tempInteger) 1:tempRemainder];
    %symbolIndicesTx=reshape(tempSequence,numOfTones,numDMTSymbols);
end
symbolsTx=constellation(symbolIndicesTx); %símbolos QAM aleatórios
X=reshape(symbolsTx,numOfTones,numDMTSymbols); %Símbolos QAM como matriz
Xk=[zeros(1,numDMTSymbols) %Assume-se nível DC igual a zero
    X
    zeros(1,numDMTSymbols) %O nível de Nyquist é assumido como zero
    conj(flipud(X))]; %Xk possui simetria hermitiana
x=ifft(Xk)*sqrt(Nfft); %adotar FFT ortonormal
P=[eye(Nfft,Nfft) %matriz de permutação
    eye(CP,CP) zeros(CP,Nfft-CP)];
xp=P*x; %adicionar prefixo cíclico usando matriz de permutação
if useSimplifiedConvolution==1
    hmatrixValid = hmatrix;
    hmatrixValid(end-CP+1:end,:)=[]; %remover o CP
    hmatrixValid=hmatrixValid(end-Nfft+1:end,:); %remover a cauda da conv.
    yvalid=hmatrixValid*xp; %convolver com o canal
else
    y=hmatrix*xp; %convolver com o canal
    yvalid=y; %preparar para extrair apenas amostras válidas
    yvalid(end-CP+1:end,:)=[]; %remover o CP
    yvalid=yvalid(end-Nfft+1:end,:); %remover a cauda da convolução
end
if debugMe==1
    A=flipud(xp);
    xp2=A(:);
    y2=conv(xp2,h);
    y2=y2(1:(Nfft+CP)*numDMTSymbols);
    y2valid=reshape(y2,Nfft+CP,numDMTSymbols);
    y2valid(1:CP,:)=[]; %remover o CP
    discrepancy=yvalid - flipud(y2valid);
    plot(discrepancy(:));
end
%% Receptor
H = fft(h,Nfft); %resposta em frequência do canal
H = H(2:Nfft/2); %apenas frequências positivas, sem DC nem Nyquist
H=conj(H(:)); %como o tempo foi invertido, use o conjugado complexo
G = 1./H; %projetar o equalizador em frequência (FEQ)
Y=fft(yvalid)/sqrt(Nfft); %uma FFT ortonormal foi adotada
Y=Y(2:Nfft/2,:); %apenas frequências positivas, sem DC e Nyquist
Yeq = repmat(G,1,numDMTSymbols).*Y; %realiza a equalização
[symbolIndicesRx, symbolsRx]=ak_qamdemod(Yeq,M); %demodular
symbolIndicesRx=symbolIndicesRx+1; %fazer o primeiro índice ser 1, não 0
if debugMe==1 %plotar constelações
    clf, plot(real(symbolsTx),imag(symbolsTx),'xb'); hold on
    plot(real(Yeq),imag(Yeq),'or');
end
disp(['SER=' num2str(mean(symbolIndicesTx(:)~=symbolIndicesRx(:)))])