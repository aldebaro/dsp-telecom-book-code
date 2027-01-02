%mostra alguns resultados ao sobreamostrar um sinal e calcular
%autocorrelação. Teste com sinais aleatórios e um cosseno

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%testar com um sinal cosseno
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
clear all
%% Figura do livro [realizationsUpShiftedSine]: Três realizações do processo aleatório correspondente
%  ao upsampling por 2 e ao deslocamento aleatório de uma senoide de período $N=4$ e amplitude $A=4$. Note o
%  a senoide original já tinha valores zero e poder-se-ia pensar que o fator de upsampling era 4. O
%  o deslocamento aleatório $\rvk$ é tal que qualquer amostra da senoide original pode ocorrer em $n=1$, para
%  exemplo.
clf
figure(1)
rand('seed',0);
%mostrar autocorrelação cicloestacionária
S=2; %fator de sobreamostragem (upsampling neste contexto)
numRealizations = 10000; %número de sequências (realizações)
numSamples = 8; %número de amostras
N = 4; %período
extraSamples = N;
%a matriz X representa o processo aleatório, adicionar amostras extras
x=4*sin(2*pi/N*(0:numSamples-1+extraSamples))';

X=repmat(x,1,numRealizations);
Xup_shifted=ak_upsampleRandomShift(X, S, N); %adicionar fase aleatória

clf
Z=16;
subplot(311); stem(0:Z-1, Xup_shifted(1:Z,6))
subplot(312); stem(0:Z-1, Xup_shifted(1:Z,22)); ylabel('Amplitude')
subplot(313); stem(0:Z-1, Xup_shifted(1:Z,31))
xlabel('n'); 
writeEPS('realizationsUpShiftedSine');

%% Figura do livro [correlationUpShiftedSine]: Correlação do processo WSS correspondente à Fig.
%  realizationsUpShiftedSine: uma senoide sobreamostrada com fase aleatória. Pode-se observar
%  características de um processo WSS.
clf;
%[Rxx,n1,n2] = ak_correlationEnsemble(Xu,200);
[Rxx,n1,n2] = ak_correlationEnsemble(Xup_shifted);
mesh1=mesh(n1,n2,Rxx);
ylabel('n1'); xlabel('n2'); zlabel('Rx');
%view([-9.5 20]);
makedatatip(mesh1,1); %não foi possível fazer makedatatip funcionar corretamente neste caso
writeEPS('correlationUpShiftedSine');

[Rxx_tau, lags] = ak_convertToWSSCorrelation(Rxx);
%figure(2);

%stem(Rxx_tau)
stem(fftshift(abs(fft(Rxx_tau))))

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%testar com um sinal aleatório binário
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
clear all
%% Figura do livro [sampledSignalACFUnipolar]: Autocorrelação do sinal unipolar cicloestacionário $m_u[n]$
%  sinal obtido com sobreamostragem por $L=4$.
clf
rand('seed',0);
%mostrar autocorrelação cicloestacionária
S=4; %fator de sobreamostragem (upsampling neste contexto)
numRealizations = 5000; %número de sequências (realizações)
numSamples = 200; %número de amostras
%a matriz X representa o processo aleatório, adicionar S amostras extras
if 0 %polar
    X=2*[floor(2*rand(numSamples+S,numRealizations))-0.5];
else %unipolar%mostra alguns resultados com upsampling de um sinal e cálculo
    X=floor(2*rand(numSamples+S,numRealizations));
end
%upsampling:
Xu=zeros(S*numSamples,numRealizations); %pré-aloca espaço em memória
%obter as primeiras numSamples amostras
Xu(1:S:end,:)=X(1:numSamples,:); %gerar realizações sobreamostradas
[Rxx,n1,n2] = ak_correlationEnsemble(Xu,15);  %autocorrelação
mesh1=mesh(n1,n2,Rxx);
ylabel('n1'); xlabel('n2'); zlabel('Rx');
view([-9.5 20]);
makedatatip(mesh1,[1 1; 15 15]); %não foi possível usar makedatatip corretamente neste caso
writeEPS('sampledSignalACFUnipolar');



clear all
%% Figura do livro [sampledSignalACFPolar]: Autocorrelação do sinal polar cicloestacionário $m_u[n]$
%  com upsampling por $L=4$.
clf
rand('seed',0);
%mostrar autocorrelação cicloestacionária
S=4; %fator de sobreamostragem (upsampling neste contexto)
numRealizations = 5000; %número de sequências (realizações)
numSamples = 200; %número de amostras
%a matriz X representa o processo aleatório, adicionar S amostras extras
if 1 %polar
    X=2*[floor(2*rand(numSamples+S,numRealizations))-0.5];
else %unipolar%mostra alguns resultados com upsampling de um sinal e cálculo
    X=floor(2*rand(numSamples+S,numRealizations));
end
%upsampling:
Xu=zeros(S*numSamples,numRealizations); %pré-aloca espaço em memória
%obter as primeiras numSamples amostras
Xu(1:S:end,:)=X(1:numSamples,:); %gerar realizações sobreamostradas
[Rxx,n1,n2] = ak_correlationEnsemble(Xu,15);  %autocorrelação
mesh1=mesh(n1,n2,Rxx);
ylabel('n1'); xlabel('n2'); zlabel('Rx');
view([-9.5 20]);
makedatatip(mesh1,[1 1; 15 15]); %não foi possível usar makedatatip corretamente neste caso
writeEPS('sampledSignalACFPolar');


%use deslocamento aleatório
%% Figura do livro [sampledSignalACFAfterUnifPhase]: ACF para o mesmo processo polar que gerou o
%  realizações na Fig. cyclostationaryRealizations. Pode-se observar que ela possui as características
%  da ACF de um processo WSS.
clf
Xup_shifted=ak_upsampleRandomShift(X, S);
[Rxx,n1,n2] = ak_correlationEnsemble(Xup_shifted,15); 
mesh1=mesh(n1,n2,Rxx);
ylabel('n1'); xlabel('n2'); zlabel('Rx');
%view([-9.5 20]);
makedatatip(mesh1,1); %não foi possível usar makedatatip corretamente neste caso
writeEPS('sampledSignalACFAfterUnifPhase');

%% Figura do livro [cyclostationaryRealizations]: Realizações de um sinal polar sobreamostrado ($L=4$) com
%  amostra inicial aleatória.
clf
Z=30;
subplot(311); stem(0:Z-1, Xup_shifted(1:Z,10))
subplot(312); stem(0:Z-1, Xup_shifted(1:Z,20)); ylabel('Amplitude')
subplot(313); stem(0:Z-1, Xup_shifted(1:Z,30))
xlabel('n'); 
writeEPS('cyclostationaryRealizations');


%% Agora gere algumas realizações sem o deslocamento aleatório
%% Figura do livro [polarWithoutRandomPhase]: Realizações do sinal polar $m_u[n]$ após upsampling por
%  $L=4$ amostras.
Z=30;
subplot(311); stem(0:Z-1, Xu(1:Z,10))
subplot(312); stem(0:Z-1, Xu(1:Z,20)); ylabel('Amplitude')
subplot(313); stem(0:Z-1, Xu(1:Z,30))
xlabel('n'); 
writeEPS('polarWithoutRandomPhase');