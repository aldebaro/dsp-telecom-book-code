%% Figura do livro [discrete_cosine]: Exemplo de um cosseno em tempo discreto gerado com a Listagem
%  snip_signals_signal_generation.
close all

%gerar exemplo de sinal
snip_signals_signal_generation
xlabel('n');
ylabel('x[n]');
grid
writeEPS('discrete_cosine');

%gerar gráficos de sinc
%% Figura do livro [sinc_plot]: Gráfico de uma função sinc em tempo contínuo centrada em $t=0.5$ s, obtido
%  com a Listagem snip_signals_sinc.
close all
snip_signals_sinc
grid; axis tight; xlabel('t (s)'); ylabel('x(t)')
writeEPS('sinc_plot');

%gerar gráficos de rects
%% Figura do livro [rect_plots]: Gráficos de sinais em tempo contínuo e em tempo discreto obtidos com rect
%  função na Listagem snip_signals_rect.
snip_signals_rect
writeEPS('rect_plots');

%sinal com 3 funções rect
%% Figura do livro [three_rects]: Gráfico do sinal descrito na Eq. three_rects.
snip_signals_three_rects
axis tight
grid
writeEPS('three_rects');

%gerar exemplo de sinal sobreamostrado
%% Figura do livro [oversampled_cosine]: Exemplo de cossenos em tempo discreto gerados com amostragem
%  intervalos de $125$ \mus (acima) e 625 ns (abaixo) para ilustrar a melhor representação
%  alcançado usando um intervalo de amostragem menor $\ts$, o que corresponde a adotar um
%  fator de sobreamostragem.
snip_signals_oversampling
subplot(211)
ylabel('x(t)'), axis tight
subplot(212)
xlabel('t (s)')
ylabel('x_o(t)'), axis tight
writeEPS('oversampled_cosine');

%mostrar reconstrução de um cosseno
%% Figura do livro [cosine_reconstruction_steps]: Amostragem e reconstrução perfeita baseada em sinc de um
%  cosseno conforme implementado na função ak_sinc_reconstruction.m.
close all
snip_signals_cosine_reconstruction
figure(1)
writeEPS('cosine_reconstruction_steps','font12Only');
%% Figura do livro [cosine_reconstruction_parcels]: Todas as parcelas individuais em linhas tracejadas correspondentes
%  para cada sinc e o somatório como sinal reconstruído (linha sólida) da Listagem
%  snip_signals_cosine_reconstruction.
figure(2)
writeEPS('cosine_reconstruction_parcels','font12Only');
%% Figura do livro [sinc_reconstruction_steps]: Amostragem e reconstrução de $x(t) = \sinc(t/0.2) -$
%  3\sinc((t-0.2)/0.2) + 3 \sinc((t-0.4)/0.2)$ usando $\ts = 0.1$ s.
close all

%reconstrução de sincs
close all
snip_signals_reconstruction_sinc
figure(1)
writeEPS('sinc_reconstruction_steps','font12Only');
%% Figura do livro [sinc_reconstruction_parcels]: Parcelas sinc usadas na reconstrução de $x(t)$ de
%  Fig. sinc_reconstruction_steps.
figure(2)
writeEPS('sinc_reconstruction_parcels','font12Only');

%falha na reconstrução do cosseno
%% Figura do livro [failed_cosine_reconstruction]: Exemplo de falha ao reconstruir o sinal $x(t) =$
%  4\cos (2 \pi \times 2.5 t - 0.5 \pi)$ usando $\fs = 2 f_{max} = 5$ Hz.
close all
snip_signals_failed_cosine_reconstruction
figure(1)
subplot(412)
myaxis = axis;
myaxis(3)=-1;
myaxis(4)=1;
axis(myaxis)
subplot(413)
myaxis = axis;
myaxis(3)=-1;
myaxis(4)=1;
axis(myaxis)
writeEPS('failed_cosine_reconstruction','font12Only');

%mostrar reconstrução malsucedida de funções rect
%% Figura do livro [failed_reconstruction_steps]: Reconstrução do sinal dado pela Eq. three_rects
%  falha porque o teorema da amostragem não é obedecido.
close all
snip_signals_reconstruction_failure
figure(1)
writeEPS('failed_reconstruction_steps','font12Only');
%% Figura do livro [failed_reconstruction_parcels]: Parcelas sinc usadas no sinal reconstruído como
%  ilustrado na Fig. failed_reconstruction_steps.
figure(2)
writeEPS('failed_reconstruction_parcels','font12Only');

%mostrar uma única parcela sinc ao reconstruir um cosseno
%% Figura do livro [cosine_reconstruction_single_parcel]: Parcela sinc única da Fig.
%  cosine_reconstruction_parcels correspondente à sinc centrada em $t=-0.8$ s como linha tracejada e
%  o sinal reconstruído como uma linha contínua.
close all
snip_signals_cosine_reconstruction
[x_reconstructed, x_parcels, t_oversampled, ...
    t_oversampled_expanded] = ak_sinc_reconstruction(n,xn,Ts,oversampled_n,oversampled_xn,textra);
plot(t_oversampled_expanded,x_reconstructed,'LineWidth',1.5);
hold on
i = 5; %escolha uma parcela sinc específica
plot(t_oversampled_expanded,x_parcels(i,:),'--','Color','k');
%stem(n*Ts,xn,'Color','k');
plot(n(i)*Ts,xn(i),'x','MarkerSize',20,'Color','k');
y_zeros = t_oversampled_expanded(1):Ts:t_oversampled_expanded(end);
stem(y_zeros,zeros(1,length(y_zeros)),'o','Color','k');
xlabel('t (s)');
ylabel('Reconstructed x(t)')
hold off
axis tight
%ak_changeFigureSize(1.5, 1.5) %expandir figura
writeEPS('cosine_reconstruction_single_parcel','font12Only');
%% Figura do livro [timereversal]: Representação de sinais relacionados por $y[n]=x[-n]$.
close all

%gerar exemplo de y[n]=x[-n]
x=[3 0 4 0 5];
y=fliplr(x);
n1=0:4;
n2=-4:0;
subplot(211); stem(n1,x); title('x[n]'); axis([-5 5 -1 6]); ak_add3dots
subplot(212); stem(n2,y); title('y[n]'); axis([-5 5 -1 6]); ak_add3dots
xlabel('n');
writeEPS('timereversal');

%gerar trem de impulsos
%% Figura do livro [impulsetrain]: Um trem de impulsos com áreas unitárias e $\ts = 125$ \mus.
clf
Ts=125e-6;
N=6;
t=-N*Ts:Ts:N*Ts;
x=ones(1,length(t));
ak_impulseplot(x,t,[]);
axis([-8e-4 8e-4 0 1.5])
ak_add3dots
writeEPS('impulsetrain');

%algum sinal aleatório
%% Figura do livro [analogsignal]: Exemplo de sinal analógico. Note que a abscissa é contínua e a
%  amplitude não é quantizada, assumindo um número infinito de valores possíveis.
clf
randn('state',0);
y=randn(1,50);
b=ones(1,20);
y=filter(b,1,y);
%y=filter(b,1,y); %filter again to smooth more
t=0:Ts:(length(y)-1)*Ts;
ak_timeplot(t,y,'Color','k');
ak_add3dots
grid
writeEPS('analogsignal');

%versão digital do sinal analógico
%% Figura do livro [digitalsignal]: Exemplo de sinal digital obtido pela digitalização do sinal analógico
%  na Fig. analogsignal. Note tanto a abscissa (índices adimensionais) quanto a amplitude do digital
%  sinal são discretas. Neste caso, as amplitudes quantizadas assumem $M=10$ valores possíveis de
%  $\setM=\{-3,-2,\ldots,5,6\}$.
n=0:length(y)-1;
stem(n,round(y)) %use round para quantizar com passo de quantização = 1
grid
xlabel('Sample (n)')
ylabel('Amplitude')
ak_add3dots
writeEPS('digitalsignal','font12Only');

%sinal amostrado
%% Figura do livro [sampledanalog]: Exemplo de um sinal amostrado obtido da Fig. analogsignal. Note
%  que a abscissa é contínua, enquanto as amplitudes dos impulsos vão para o infinito.
%  Convencionalmente, a altura do impulso é usada para indicar a área do impulso e o contorno criado
%  pelas pontas das setas assemelha-se ao sinal analógico original.
clf
ak_impulseplot(y,t,[]);
hold on
ak_timeplot(t,y,'Color','k','LineStyle',':');
ak_add3dots
writeEPS('sampledanalog','font12Only');

%sinal de tempo discreto
%% Figura do livro [discrete_timesignal]: Exemplo de sinal em tempo discreto $x[n]$. Observe que a abscissa é
%  discreto, mas a amplitude (ordenada) não é quantizada.
clf
stem(n,y) %NÃO usar round
grid
xlabel('Sample (n)')
ylabel('Amplitude')
ak_add3dots
writeEPS('discrete_timesignal','font12Only');

%mostrar um sinal subamostrado
%% Figura do livro [undersampled]: Exemplo de um sinal amostrado obtido com uma frequência de amostragem
%  menor que o necessário para representar com precisão o sinal original (mostrado em linhas pontilhadas).
clf
newt=t(1:4:end);
newy=y(1:4:end);
ak_impulseplot(newy,newt,[]);
hold on
ak_timeplot(t,y,'Color','k','LineStyle',':');
xx = 0.004875 + 0.4e-3;
yy = 3.841;
text(xx,yy,'\leftarrow notice','fontsize',18);
ak_add3dots
writeEPS('undersampled');
%

%% Ilustrar ZOH
%% Figura do livro [zoh_reconstruction]: Exemplo de reconstrução ZOH usando os sinais do Exemplo
%  sd_conversion com $\ts=0.2$ s. Neste caso, $x[n] = 0.5\delta[n] -2.8\delta[n-1] +
%  1.3\delta[n-2]+ 3.5\delta[n-3] -1.7\delta[n-4] + 1.1\delta[n-5] + 4\delta[n-6]$.
close all
clf
subplot(131)
xn=[0.5 -2.8   1.3  3.5 -1.7  1.1  4];
N=length(xn);
stem(0:N-1,xn)
xlabel('Discrete-time n')
ylabel('x[n]')
grid
subplot(132)
%xs
%T=0.2; ak_sampledsignalsplot(x,[],T,'color','r')
Ts=0.2; ak_sampledsignalsplot(xn,[],Ts)
ylabel('x_s(t)')
grid
subplot(133)
L=200; xt=ak_zeroOrderHolder(xn, L);
t=linspace(0,N*Ts,length(xt));
plot(t,xt)
xlabel('Time (s)')
ylabel('x(t)')
%myaxis=axis
%subplot(132)
%axis(myaxis)
grid
%Para redimensionar e tornar a figura mais baixa:
x=get(gcf, 'Position'); %obter a posição da figura na tela
x(4)=floor(x(4)*0.5); %ajustar o tamanho tornando-o mais "alto"
set(gcf, 'Position',x);
writeEPS('zoh_reconstruction');


%% Ilustrar reconstrução sinc perfeita
%% Figura do livro [sinc_reconstruction]: Exemplo de D/A do sinal
%  $x_q[n]=\delta[n]-3\delta[n-1]+3\delta[n-2]$ (com amplitudes quantizadas) com DT/S (neste caso
%  o sinal em tempo discreto é digital) usando $\ts=0.2$ s e reconstrução usando funções sinc.
close all
clf
max_n = 4; %n varia de -max_n a max_n
subplot(311)
xn=[1 -3   3];
N=length(xn);
xn_extended=zeros(1,2*max_n+1);
xn_extended(max_n+1:max_n+N)=xn;
stem(-max_n:max_n, xn_extended)
%hold on
%stem(0:N-1,xn)
xlabel('Discrete-time n')
ylabel('x[n]')
grid
subplot(312)
%xs
%T=0.2; ak_sampledsignalsplot(x,[],T,'color','r')
Ts=0.2; ak_sampledsignalsplot(xn,[],Ts,'color','b')
hold on
t=(-max_n:max_n)*Ts;
plot(t,zeros(1,length(t)),'color','b');
ylabel('x_s(t)')
axis tight
grid
subplot(313)
[xt, t, x_parcels] = ak_sinc_interpolation(xn,Ts,0,max_n*Ts);
plot(t,xt); %,'--','LineWidth',1.5);
ylabel('x(t)')
xlabel('Time (s)')
writeEPS('sinc_reconstruction','font12Only');

%% Mostrar as parcelas (cada sinc) na reconstrução por sinc
%% Figura do livro [sum_sinc_reconstruction]: Identificação das funções sinc individuais escalonadas
%  (linhas tracejadas) após DT/S com $\ts=0.2$ s e reconstrução do sinal de
%  $x_q[n]=\delta[n]-3\delta[n-1]+3\delta[n-2]$ na Fig. sinc_reconstruction.
clf
ak_sinc_interpolation(xn,Ts,0,max_n*Ts);
writeEPS('sum_sinc_reconstruction','font12Only');