%gerar figura com funções base da DCT
N=32;

Ah=ak_dctmtx(N);
A=Ah'; %a inversa é a Hermitiana
%% Figura do livro [dctbasis]: As três primeiras ($k=0,1,2$) e a última ($k=31$) funções de base para uma
%  DCT de 32 pontos. Note que a frequência aumenta com $k$.
clf
h = plot(0:N-1,A(:,[1 2 3 N]));
ak_styleCurves(h);
grid on;
xlabel('n');

% Criar legenda
mylegend = legend('k=0','k=1','k=2','k=31');
set(mylegend,'Position',[0.7354 0.1583 0.1554 0.1889]);

writeEPS('dctbasis');