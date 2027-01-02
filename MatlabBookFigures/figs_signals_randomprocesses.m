clear all
%% Figura do livro [zeromean_randomsignal]: Representação em forma de onda de um sinal aleatório com 100 amostras
%  extraídos de uma distribuição gaussiana $\calN(0,1)$.
clf
%use o método state para geração de números e defina a semente como 1
randn('state',1);
N=100; %número de amostras aleatórias
x=randn(1,N); %gerar amostras de acordo com a distribuição gaussiana

plot(0:N-1, x);
xlabel('n'); ylabel('x[n]');
writeEPS('zeromean_randomsignal');

%% Figura do livro [simple_histogram]: Histograma do sinal na Fig. zeromean_randomsignal com 10
%  bins.
hist(x) %plotar histograma com valores padrão (por exemplo, 10 bins)
xlabel('x'); ylabel('# occurrences');
writeEPS('simple_histogram');

%usar função que normaliza o histograma
%% Figura do livro [normalized_simple_histogram]: Estimativa de PDF a partir do histograma na Fig.
%  simple_histogram. Os valores do histograma foram divididos pelo produto do número total de amostras
%  e largura do bin. Uma PDF Gaussiana padrão é sobreposta para fins de comparação.
B=10; %número de bins
[n2,x2] = ak_normalize_histogram(x,B);
%use intervalo de [-3std, 3std] em torno da média:
a=-3:0.1:3;
h = plot(x2,n2, a,octave_normpdf(a));
ak_styleCurves(h);
xlabel('x'); ylabel('likelihood');
legend('normalized histogram','Gaussian')
grid on
writeEPS('normalized_simple_histogram');

%com mais amostras, maior número de bins, nova média e variância
%% Figura do livro [normalized_histogram]: Comparação entre o histograma normalizado e a gaussiana correta
%  $\calN(4,0.09)$ ao usar 10.000 amostras e 100 bins. Note que a densidade de probabilidade pode ser
%  maior que um porque é uma densidade, não uma probabilidade.
newMean=4;
newVariance=0.09;
N=10000; %número de amostras aleatórias
x=sqrt(newVariance)*randn(1,N)+newMean;
B=100; %número de bins
[n2,x2] = ak_normalize_histogram(x,B);
a=newMean+(-3:0.1:3)*sqrt(newVariance);
h = plot(x2,n2, a,octave_normpdf(a,newMean,sqrt(newVariance)));
ak_styleCurves(h);
xlabel('x'); ylabel('likelihood');
legend('normalized histogram','Gaussian')
grid on
writeEPS('normalized_histogram');

