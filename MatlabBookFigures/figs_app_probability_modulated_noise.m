snip_appprobability_modulatednoise %gerar sinal

subplot(211);
plot(0:N-1,X(:,1));
%xlabel('time n');
ylabel('x[n]');

%% Figura do livro [modulatedNoiseStats]: Realização única $x[n]$ da Eq. modulatedWGN (superior) e a
%  variância de conjunto (ensemble) ao longo do tempo (gráfico inferior), que tem período de $P/2=15$ amostras.
subplot(212);
varianceOverTime = var(X,0,2);
plot(0:N-1,varianceOverTime);
xlabel('time n'); ylabel('Variance of x[n]');
writeEPS('modulatedNoiseStats','font12Only')

%% Figura do livro [modulatedNoise1]: Análise cicloestacionária do ruído gaussiano branco modulado.
clf
maxTime=3*P; %P é o período da senoide
[Rxx,n1,n2]=ak_correlationEnsemble(X, maxTime);

akmap=flipud(copper); %preto é o maior valor
%akmap(1,:)=[1 1 1]; %include white color (did not work well!)
colormap(akmap);

%Rxx(abs(Rxx)<1e-1)=0; %não ficou bonito
%find (Rxx==max(abs(transpose(Rxx))))

%% Mostrar em par de tempos absolutos
mesh(n1,n2,transpose(Rxx)); %use a transposta de Rxx tal que n1,n2
xlabel('time n1');ylabel('time n2');zlabel('R_X[n1,n2]'); %são linha e coluna
colormap(akmap);
view([42.5 50]);
writeEPS('modulatedNoise1')

%% Mostrar como tempos absolutos e relativos
%% Figura do livro [modulatedNoise2]: Análise cicloestacionária do ruído gaussiano branco modulado.
[newRxx,n,lags]=ak_correlationMatrixAsLags(Rxx,n1,n2);
mesh(n,lags,transpose(newRxx)); %use a transposta de Rxx tal que n1,n2
xlabel('time n');ylabel('lag l');zlabel('R_X[n,l]'); %são linha e coluna
%colorbar
view([24.5 34]);
writeEPS('modulatedNoise2')

%% Correlação cíclica
%% Figura do livro [modulatedNoise3]: Análise cicloestacionária do ruído gaussiano branco modulado.
maxLag=maxTime-1;
[Cxx,alphas,lags]=ak_cyclicCorrelationEnsemble(X,maxTime,maxLag);
mesh(alphas,lags,transpose(abs(Cxx)));
xlabel('cycle \alpha (rad)');ylabel('lag l');zlabel('|C_X[\alpha_k,l]|');
writeEPS('modulatedNoise3')

%% Espectro cíclico
%% Figura do livro [modulatedNoise4]: Análise cicloestacionária do ruído gaussiano branco modulado.
[Sxx,alphas,omegas]=ak_cyclicSpectrum(X,maxLag,maxTime);
mesh(alphas,omegas,transpose(abs(Sxx)));
xlabel('cycle \alpha (rad)');ylabel('frequency \omega (rad)');zlabel('|S_X(\alpha_k,\omega)|');
writeEPS('modulatedNoise4')
