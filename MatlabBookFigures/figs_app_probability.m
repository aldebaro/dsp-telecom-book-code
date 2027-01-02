clf
%use o método twister para geração de números e defina a semente como 2
rand('twister',2);
M = 7; %meses
Y = 5; %anos

%limitar o número de vitórias em 4 (uma por semana). A temporada tem 7 meses
r=floor(5*rand(M,Y));

trend = repmat([0 0 0 1 1 1 2]',1,Y); %criar tendência
victories = r + trend;
victories(find(victories>4))=4;

if 0 %caso o gerador de números aleatórios mude em versões futuras
    victories = [
        2     3     0     0     1
        0     1     3     2     1
        2     1     4     0     2
        3     4     3     1     2
        3     3     4     3     4
        2     1     1     2     3
        3     4     4     2     4];
end

mean(victories(:,1))
std(victories(:,1))

%% Figura do livro [randomsignal]: Exemplo de um sinal aleatório de duração finita.
stem(1:M,victories(:,1)); xlabel('n (month)'); ylabel('# victories'); grid
    writeEPS('randomsignal');


%% Figura do livro [realizations]: Exemplo de cinco realizações de um processo aleatório em tempo discreto.
close all
figure1=figure %deveria haver uma maneira melhor de fazer isso

h = plot(victories);
ak_styleCurves(h); grid on;
xlabel('n (month)'); ylabel('# victories');
    writeEPS('realizations');

% Criar linha
%% Figura do livro [marked_realizations]: Exemplo de avaliação de um processo aleatório nos instantes de tempo $n=4$
%  e $n=6$, que correspondem aos valores de duas variáveis aleatórias $\calX[4]$ e $\calX[6]$.
%  Existem apenas cinco pares e cada um ocorre uma vez, portanto uma probabilidade estimada de 0.2 para todos os pontos.
annotation(figure1,'line',[0.5179 0.5196],[0.1061 0.9167],'LineStyle','--',...
    'LineWidth',4);
% Criar linha
annotation(figure1,'line',[0.7754 0.7771],[0.11 0.9205],'LineStyle','--',...
    'LineWidth',4);
    writeEPS('marked_realizations');

%estimar a pdf (função densidade de probabilidade) conjunta por meio de histogramas
%% Figura do livro [joint_pdf]: PMF conjunta estimada das variáveis aleatórias discretas $\calX[4]$ e
%  $\calX[6]$.
clf
[n,bin]=hist(victories(4,:));
bar(bin,n)
[n,bin]=hist(victories(6,:));
bar(bin,n/sum(n))
%fdp conjunta
[histogram,xaxis,yaxis]=ak_hist2d(victories(4,:),victories(6,:),7,7);
mesh(xaxis,yaxis,histogram/sum(histogram(:))); %normalizar para estimar a pmf
xlabel('X(4)'); ylabel('X(6)')
    writeEPS('joint_pdf');


%estimar função de correlação
%% Figura do livro [correlationNonStationary]: Correlação para os dados na matriz victories.
[Rxx,n1,n2] = ak_correlationEnsemble(victories);
mesh1 = mesh(n1,n2,Rxx);
ylabel('n1'); xlabel('n2'); zlabel('Rx');
%makedatatip(mesh1,[1]); %não foi possível usar makedatatip corretamente neste caso
    writeEPS('correlationNonStationary');


%% Figura do livro [nonStationaryCorrAsImage]: Versão da Fig. correlationNonStationary usando uma imagem.
h=imagesc(n1,n2,transpose(Rxx));
xlabel('n1'), ylabel('n2')
axis equal, axis tight, axis xy
colorbar
ak_makedatatip(h,[1 2])
ak_makedatatip(h,[3 5])
    writeEPS('nonStationaryCorrAsImage');


%Compara colocando em subplot
%estimar função de correlação
%% Figura do livro [twoAbsVersusLag]: Comparação entre a representação 3-d da autocorrelação
%  matriz na Fig. correlationNonStationary e aquela usando defasagens (lags) como na Eq. discreteTimeCorrelation.
clf
[Rxx,n1,n2] = ak_correlationEnsemble(victories);
subplot(121)
h1=mesh(n1,n2,transpose(Rxx)); %use a transposta de Rxx tal que n1,n2
xlabel('n1');ylabel('n2');zlabel('Rxx[n1,n2]'); %são linha e coluna
%makedatatip(h1,7)
subplot(122)
[newRxx,n,lags]=ak_correlationMatrixAsLags(Rxx,n1,n2)
h2=mesh(n,lags,transpose(newRxx)); %use a transposta de newRxx tal ...
xlabel('absolute time n');ylabel('lag l'); %que n e l ...
zlabel('Rxx[n,l]'); %são linha e coluna
    writeEPS('twoAbsVersusLag','none');


%Compara colocando em subplot como imagens
%% Figura do livro [twoAbsVersusLagAsImage]: Comparação entre representações de autocorrelação usando
%  imagens em vez de gráficos 3D como na Fig. twoAbsVersusLag.
clf
subplot(121)
RxxForPlot=zeros(size(Rxx,1)+2,size(Rxx,2)+2);
RxxForPlot(2:end-1,2:end-1)=Rxx;
h1=imagesc(n1(1)-1:n1(end)+1,...
    n2(1)-1:n2(end)+1,transpose(RxxForPlot))
xlabel('n1'), ylabel('n2')
h2=get(h1,'Parent')
axis equal, axis tight, axis xy
%truesize
set(h2,'Xtick',n1)
set(h2,'Ytick',n2)
%colorbar
position=[5 7];
ak_makedatatip(h1,position)
subplot(122)
h3=imagesc(n,lags,transpose(newRxx))
%axis equal, axis tight
xlabel('absolute time n'), ylabel('lag l')
h4=get(h3,'Parent')
%set(h4,'Xtick',n)
%set(h4,'Ytick',lags)
axis equal, axis tight, axis xy
set(h4, ...
    'Ydir','normal', ...
    'YTick', lags(:), ...
    'YTickLabel', ...
    arrayfun(@num2str, lags(:), 'UniformOutput', false));
position=[5 2];
ak_makedatatip(h3,position)
%AK - não tenho certeza por que esta imagem não está aparecendo quando salva como EPS:
%writeEPS('twoAbsVersusLagAsImage','none');
if strcmp(getenv('AK_BW_FIGURES'), '1')
    ak_applyBWFigureStyle(gcf);
end
drawnow
nonScriptFolder='../../FiguresNonScript/';
if ~exist(nonScriptFolder,'dir')
    nonScriptFolder='../../../FiguresNonScript/';
    if ~exist(nonScriptFolder,'dir')
        nonScriptFolder='../../latex/ak_dspbook/FiguresNonScript/';
    end
end
print([nonScriptFolder 'twoAbsVersusLagAsImage.png'],'-dpng')
  

%Com uma matriz de Toeplitz
%% Figura do livro [rxxOfToeplitz]: Representação de uma matriz de autocorrelação WSS que depende apenas de
%  a defasagem (lag) $l$.
clf
Rxx=toeplitz(14:-1:4);
ak_correlationMatrixAsLags(Rxx);
colorbar
    writeEPS('rxxOfToeplitz','none');


%gerar sinal aleatório
clear all
%caso unipolar
numRealizations = 1000;
numSamples = 5000;
%a matriz X representa o processo aleatório
X=floor(2*rand(numSamples,numRealizations)); %valores aleatórios 0 ou 1
[Rxx,n1,n2] = ak_correlationEnsemble(X,10);
subplot(121); mesh2 = mesh(n1,n2,Rxx);
ylabel('n1'); xlabel('n2'); zlabel('Rx');
%makedatatip(mesh2,[10 10]); %não foi possível usar makedatatip corretamente neste caso
axis([1 10 1 10 0 1])
title('(a) random values 0 and 1');

%converter Rxx em Rxx_tau, assumindo que o processo é WSS
[Rxx_tau, lags] = ak_convertToWSSCorrelation(Rxx);
Rxx_tau_unipolar = Rxx_tau; %guardar para uso posterior

%caso polar
%% Figura do livro [correlationStationary]: Correlação para sequências aleatórias com dois equiprováveis
%  valores: a) os valores são 0 e 1 (unipolar), b) os valores são $-1$ e 1 (polar).
X=2*[floor(2*rand(numSamples,numRealizations))-0.5]; %valores aleatórios -1 ou 1
[Rxx,n1,n2] = ak_correlationEnsemble(X,10);
subplot(122); mesh3 = mesh(n1,n2,Rxx);
ylabel('n1'); xlabel('n2'); zlabel('Rx');
%makedatatip(mesh3,10); %não foi possível usar makedatatip corretamente neste caso
axis([1 10 1 10 0 1])
title('(b) random values -1 and 1');
writeEPS('correlationStationary');

%representação como imagem para o caso polar
%% Figura do livro [correlationPolarAsImage]: Representação alternativa dos valores de correlação para
%  o caso polar da Fig. correlationStationary.
clf
ak_correlationMatrixAsLags(Rxx);
colorbar
writeEPS('correlationPolarAsImage','none')

[Rxx_tau, lags] = ak_convertToWSSCorrelation(Rxx);
Rxx_tau_polar = Rxx_tau; %guardar para uso posterior

%% Figura do livro [correlationStationaryOneDim]: ACF unidimensional $R_X[l]$ para os dados
%  correspondente à Fig. correlationStationary (códigos unipolares e polares).
clf
%este resultado é obtido convertendo o Rxx 2-D geral em um
%Rxx unidimensional:
subplot(121); stem(lags, Rxx_tau_unipolar);
xlabel('lag l'); ylabel('Rx[l]'); title('Unipolar');
axis([-10 10 -0.2 1.2])
subplot(122); stem(lags, Rxx_tau_polar);
xlabel('lag l'); title('Polar');
axis([-10 10 -0.2 1.2])
writeEPS('correlationStationaryOneDim');

%assumindo ergodicidade é mais simples obter Rxx (uma realização)
%% Figura do livro [correlationErgodic]: ACF estimada usando ergodicidade e formas de onda com 1.000 amostras
%  para cada processo. Os valores teóricos são 0.25 e 0.5 (em $l=0$) para unipolar, enquanto para
%  polar esses valores são 0 e 1.
numSamples=1000;
Xunipolar=floor(2*rand(1,numSamples)); %valores aleatórios 0 ou 1
[Rxx,lags]=xcorr(Xunipolar,9,'unbiased');
subplot(121); stem(lags,Rxx)
xlabel('lag l'); ylabel('Rx[l]'); title('Unipolar');
axis([-10 10 -0.2 1.2])
Xpolar=2*[floor(2*rand(1,numSamples))-0.5]; %valores aleatórios -1 ou 1
[Rxx,lags]=xcorr(Xpolar,9,'unbiased');
subplot(122); stem(lags,Rxx)
xlabel('lag l'); title('Polar');
axis([-10 10 -0.2 1.2])
writeEPS('correlationErgodic');
hold off

%% Compara o resultado da randomização de fase para obter um processo WSS
%% Figura do livro [phaseRandomization]: Matrizes de autocorrelação para o processo a) WSS obtido por
%  aleatorização de fase do processo WSCS b).
snip_appprobability_phaseRandomization
writeEPS('phaseRandomization');