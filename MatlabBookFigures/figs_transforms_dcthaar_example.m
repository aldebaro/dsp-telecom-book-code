%gerar figura ilustrando como a transformada de Haar fornece informações sobre
%localização temporal variando a posição de um impulso
N=32;

mydir = pwd;
cd('../MatlabOctaveThirdPartyFunctions/');
Ah_haar=haarmtx(N);
A_haar = Ah_haar'; %unitária: a inversa é a hermitiana
cd(mydir);
Ah_dct=octave_dctmtx(N);
A_dct = Ah_dct'; %unitária: a inversa é a hermitiana

x = zeros(N,1); x(12)=1; %definir vetor de entrada e localização do impulso
X_dct=Ah_dct * x; %calcular a transformada DCT
X_haar=Ah_haar * x; %calcular a transformada de Haar
%plotar resultados
subplot(321); stem(0:N-1,x); ylabel('x[n]');
subplot(324); stem(0:N-1,X_dct); ylabel('X[k] (DCT)');
subplot(326); stem(0:N-1,X_haar); xlabel('k'); ylabel('X[k] (Haar)');
%plotar as funções de base da DCT para o maior coeficiente
ndxMaxDCT = find(max(abs(X_dct))==abs(X_dct));
ndxMaxDCT = ndxMaxDCT(1) %eliminar máximos extras se existirem, manter o primeiro
subplot(323); plot(0:N-1,A_dct(:,ndxMaxDCT),'-x'); ylabel('Best DCT basis');
%plotar as funções de base de Haar para o maior coeficiente
ndxMax = find(max(abs(X_haar))==abs(X_haar));
ndxMax = ndxMax(1)
subplot(325); plot(0:N-1,A_haar(:,ndxMax),'-x'); xlabel('n'); ylabel('Best Haar basis');

%% Figura do livro [dct_haar_impulse]: Sinal $x[n]=\delta[n-11]$ analisado por DCT de 32 pontos e Haar
%  transformadas. A coluna da direita mostra os coeficientes da transformada (a abscissa é $k$). A coluna da esquerda
%  mostra gráficos no domínio do tempo. Abaixo do próprio sinal, pode-se visualizar o ``melhor'' (aquele
%  correspondente ao coeficiente com maior valor absoluto) funções base para cada transformada.
writeEPS('dct_haar_impulse','font12Only');