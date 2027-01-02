close all
clear *

%Nota:
%x=-3:3; y=-1:1; A=rand(3,7); A(1,5)=20; mesh(x,y,A);
%xlabel('x'), ylabel('y')
%Quando mesh(x,y,A) plota uma matriz A, o vetor x informa os 
%valores sobre as colunas de A, enquanto y indica os valores sobre 
%as linhas. O elemento A(1,1) corresponde a x(1) e y(1). Logo,
%mesh exibirá uma "imagem":
%  A(x(1),y(2))  A(x(2),y(2)) A(x(3),y(2)) ...
%  A(x(1),y(1))  A(x(2),y(1)) A(x(3),y(1)) ...
%Para exibir a imagem como a matriz, pode ser necessário mesh(x,y,flipud(A))

%Portanto Cxx deve ser organizada de tal forma que ...

snip_appprobability_modulatednoise %gerar sinal
%maxTime=3*P; %P is the sinusoid period
maxTime=62; %P é o período da senoide
[Rxx,n1,n2]=ak_correlationEnsemble(X, maxTime);
[newRxx,n,lags]=ak_correlationMatrixAsLags(Rxx,n1,n2);
%newRxx[n,lags] tem as linhas n=n1
%e as colunas de newRxx são as defasagens lags=n2-n1. Por exemplo,
%newRxx(1,1) é o instante de tempo mais antigo n=n1(1) com o menor
%valor de defasagem (lag).
%newRxx=ones(5,8)

% zeroLagIndex=find(lags==0);
% if isempty(zeroLagIndex)
%     error('I was expecting to have a lag = 0');
% end

[numSamplesOverTime,numLags]=size(newRxx);
Cxx=(1/numSamplesOverTime)*fft(newRxx,numSamplesOverTime);
%Cxx é [alpha, lag]
%a primeira linha de Cxx contém os valores DC de cada FFT calculada
%para cada coluna. Assumindo sinal real, elimina ciclos negativos:
if rem(numSamplesOverTime,2)==0
    Cxx2=Cxx(1:(numSamplesOverTime/2)+1,:);
else
    Cxx2=Cxx(1:(numSamplesOverTime+1)/2,:);
end
%desenrolar a fase (unwrap) (não funciona)
%Cphase=unwrap(angle(Cxx2));
%Cphase=transpose(unwrap(transpose(angle(Cxx2))));
Cphase=angle(Cxx2);

%agora descartar valores para alpha=0
Cxx2(1,:)=0; %zero

%não há necessidade do espectro cíclico
%[alphalength,lagslength]=size(Cxx);
%Sxx = (1/lagslength)*fft(Cxx,lagslength,2);
%xlabel('cycle \alpha');ylabel('lag l');

deltaAlphaInRad=2*pi/numSamplesOverTime;
deltaAlphaInNormalizedFreq=2/numSamplesOverTime;
%não incluindo pi
%alphas=pi*(0:deltaAlphaInNormalizedFreq:1-deltaAlphaInNormalizedFreq);
%incluindo pi
alphas=pi*(0:deltaAlphaInNormalizedFreq:1);

%não usando a 2ª FFT
%deltaFInRad=2*pi/lagslength;
%deltaFInNormalizedFreq=2/lagslength;
%f=pi*(-1:deltaFInNormalizedFreq:1-deltaFInNormalizedFreq);

%SfirstQuadrant=Cxx(1:lagslength/2,:);
Cmag=abs(Cxx2);
if 1 %queremos limpar a fase
    smallMagIndices = find(Cmag<max(Cmag(:))/1e2);
    Cphase(smallMagIndices)=0;
end

%[row,col]=find(Smag==max(max(Smag(:,2:end))),1); %,'first');
[row,col]=find(Cmag==max(max(Cmag)),1); %,'first');

%imagesc(alpha,f,abs(S(1:nfft/2,:))),axis xy
mesh(lags,alphas,Cmag);
%mesh(lags,alphas,Cphase);
xlabel('lag l'); ylabel('cycle \alpha'); zlabel('|Cx|')

%imagesc(alphas,f,Cmag); axis xy, hold on
%ak_makedatatip(h,[alpha(rol),f(col)]);
hold on
plot(lags(col),alphas(row),'or','MarkerSize',30);
hold off

WEstimated=alphas(row)/2;
phaseEstimated = Cphase(row,col)/2;
phaseOffset=wrapToPi(Phc) - wrapToPi(phaseEstimated);

disp(['Peak = ' num2str(Cmag(row,col)) ' exp(' ...
    num2str(Cphase(row,col)) 'j)'])
disp(['Correct frequency = ' num2str(Wc) ' rad'])
disp(['Estimated frequency = ' num2str(WEstimated) ' rad'])
disp(['Frequency offset = ' num2str(Wc-WEstimated) ' rad'])
disp(['Correct Phase = ' num2str(Phc) ' rad'])
disp(['Estimated phase = ' num2str(phaseEstimated) ' rad'])
disp(['Phase offset = ' num2str(phaseOffset) ' rad'])
if abs(phaseOffset)>0.1 %o erro é tipicamente múltiplo de pi
    disp(['Phase offset dividided by pi = ' num2str(phaseOffset/pi)])
end
