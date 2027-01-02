%pmf para lançamento de dados
%% Figura do livro [app_diceexample]: PMF para o resultado de um dado.
close all
x=1:6;
y=1/6*ones(1,6);
stem(x,y);
axis([0 7 0 0.2])
xlabel('r.v. value')
ylabel('probability')
writeEPS('app_diceexample');

%gaussiano
x=-3:0.1:7;
y=octave_normpdf(x,2,1);
plot(x,y)
xlabel('r.v. value')
ylabel('probability density')
writeEPS('app_awgnexample');

%intervalo
%% Figura do livro [app_awgnshaded]: Obter a probabilidade a partir de uma pdf (função densidade) requer
%  integrando sobre um intervalo. O exemplo mostra que a probabilidade de esta variável gaussiana estar dentro de
%  [2, 3] é aproximadamente 0.34.
data = octave_normrnd(2,1,10000,1);
p = capaplot(data,[2 3])
axis([0 4 0 0.5])
xlabel('r.v. value')
ylabel('probability density')
%title('')
writeEPS('app_awgnshaded');

%impulso
%% Figura do livro [app_dicepdf]: PDF para o resultado do lançamento de um dado quando a variável aleatória é assumida como
%  contínuo.
x=1:6;
y=1/6*ones(1,6);
ak_impulseplot(y,x,[]);
axis([0 7 0 0.2])
xlabel('r.v. value')
ylabel('probability density')
writeEPS('app_dicepdf');
