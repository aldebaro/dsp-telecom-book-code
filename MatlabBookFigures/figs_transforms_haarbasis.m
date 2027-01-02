%gerar figura com funções base de Haar
N=32;

mydir = pwd;
cd('../MatlabOctaveThirdPartyFunctions/');
Ah=haarmtx(N);
cd(mydir);
A=Ah'; %a inversa é a Hermitiana

%%%%%%%% primeira base %%%%%%
%% Figura do livro [firsthaarbasis]: As quatro primeiras ($k=0,1,2,3$) e a última ($k=31$) funções de base
%  para uma Haar de 32 pontos. Note que a frequência aumenta com $k$.
clf
h = plot(0:N-1,A(:,[1 2 3 4 N]));
ak_styleCurves(h);
grid on;
xlabel('n');

% Criar legenda
mylegend = legend('k=0','k=1','k=2','k=3','k=31');
set(mylegend,'Position',[0.354 0.1583 0.1554 0.1889]);

writeEPS('firsthaarbasis','font12Only');

%%%%%%%% última base %%%%%%
%% Figura do livro [lasthaarbasis]: Funções de base $k=0,16$ (rotuladas como $k=17$ na indexação baseada em 1 no
%  legenda) e os últimos quatro ($k=28,29,30,31$) para uma Haar de 32 pontos. O suporte (faixa de valores não nulos
%  amostras) das últimas 16 funções ($k \ge 16$) é de apenas duas amostras.
clf
h = plot(0:N-1,A(:,[1 17 N-3 N-2 N-1 N]));
ak_styleCurves(h);
grid on;
xlabel('n');

% Criar legenda
mylegend = legend('k=0','k=17','k=28','k=29','k=30','k=31');
set(mylegend,'Position',[0.354 0.183 0.1554 0.1889]);

writeEPS('lasthaarbasis','font12Only');