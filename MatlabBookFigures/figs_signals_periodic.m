%sinais periódicos
%% Figura do livro [periodicsinusoid]: Gráfico do sinal $x[n]=\sin( (3 \pi/17) n)$. O sinal tem
%  período $\Nperiod=34$ amostras como indicado pelas marcas combinadas `x' e `o'. Este valor de
%  $\Nperiod$ corresponde a $m=3$ ciclos de uma envoltória senoidal correspondente a $2 \pi / \dw =34/3
%  \approx 11.3$.
clf
M=100, w=3*pi/17; %núm. de amostras e freq. angular (rad)
n=0:M-1; %gerar abscissa
xn=sin(w*n); stem(n,xn); %gerar e plotar uma senoide
temp=[0 12 23 34];
n2=[temp 34+temp 68 80 91]
n3=0:34:M;
hold on
plot(n2,sin(w*n2),'xr','MarkerSize',16);
plot(n3,sin(w*n3),'or','MarkerSize',16);
xlabel('n'); ylabel('x[n]');
writeEPS('periodicsinusoid','font12Only');

%% Figura do livro [nonperiodicsinusoid]: Gráfico do sinal $x[n]=\sin(0.2n)$. Observe atentamente que
%  este sinal não é periódico. A primeira amostra não negativa do ciclo senoidal nunca irá exatamente
%  repetir seu valor, conforme indicado pelas marcas `x'.
clf
M=100, w=0.2; %%núm. de amostras e freq. angular (rad)
n=0:M-1; %gerar abscissa
xn=sin(w*n); stem(n,xn); %gerar e plotar uma senoide
n2=[0,32,63,95];
hold on
plot(n2,sin(w*n2),'xr','MarkerSize',16);
xlabel('n'); ylabel('x[n]');
writeEPS('nonperiodicsinusoid','font12Only');
