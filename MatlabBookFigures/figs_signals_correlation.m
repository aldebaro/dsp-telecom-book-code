%%%%%%%%%%%%%%%%%%%%%%%
%Autocorrelação do cosseno
%%%%%%%%%%%%%%%%%%%%%%%
%% Figura do livro [cosineAutocorrelation]: Uma senoide de período N=8 amostras e sua autocorrelação,
%  que também é periódico a cada 8 defasagens (lags). O cosseno correspondente a $R_x[\ell]$ tem amplitude
%  $A^2/2=4^2/2=8$.
close all; clear all
numSamples = 48; %número de amostras
n=0:numSamples-1; %índices
N = 8; %período da senoide
x=4*sin(2*pi/N*n); %senoide (tente variar a fase!)
[R,l]=xcorr(x,'unbiased'); %calcular a autocorrelação
subplot(211); stem(n,x); xlabel('n'); ylabel('x[n]');
subplot(212); stem(l,R); xlabel('Lag l'); ylabel('Autocorrelation R_x[l]');
writeEPS('cosineAutocorrelation','font12Only');

%Ilustrar efeitos de duração finita
%% Figura do livro [autocorrelationFiniteDurationEffects]: A a) não enviesada e b) bruta (não escalonada)
%  autocorrelações para a senoide da Fig. cosineAutocorrelation com um novo período de N=15
%  amostras.
clf
numSamples = 48; %número de amostras
n=0:numSamples-1; %índices
N = 15; %período da senoide
x=4*sin(2*pi/N*n); %senoide (tente variar a fase!)
[R1,l]=xcorr(x,'unbiased'); %calcular a autocorrelação
[R2,l]=xcorr(x,'none'); %calcular a autocorrelação
subplot(211); stem(l,R1); ylabel('Unbiased R_x[l]');
subplot(212); stem(l,R2); xlabel('Lag l'); ylabel('Raw R_x[l]');
writeEPS('autocorrelationFiniteDurationEffects','font12Only');

%Ruído mais senoide
A=4; %amplitude da senoide
noisePower=25; %potência do ruído
f=2; %frequência em Hz
n=0:3999; %"tempo", usando muitas amostras para obter uma boa estimativa
Fs=20; %frequência de amostragem em Hz
x=A*sin(2*pi*f/Fs*n); %gerar seno em tempo discreto
randn('state', 0); %Definir randn para seu estado inicial padrão
noise=sqrt(noisePower)*randn(size(x)); %gerar ruído
%% Figura do livro [noisePlusSine]: Senoide de amplitude 4 V imersa em AWGN de potência 25 W. A parte inferior
%  o gráfico é um zoom mostrando as primeiras 100 amostras.
clf, subplot(211), plot(x+noise) %plotar ruído
maxSample=100; %determinar a faixa de zoom
subplot(212),stem(x(1:maxSample)+noise(1:maxSample)) %zoom
writeEPS('noisePlusSine','font12Only');
%% Figura do livro [xcorrNoisePlusSine]: Gráfico inferior: autocorrelação da senoide mais ruído na Fig.
%  noisePlusSine, topo: autocorrelação da senoide e meio: autocorrelação do ruído.
maxLags = 20; %defasagem (lag) máxima para cálculo de xcorr
[Rx,lags]=xcorr(x,maxLags,'unbiased'); %somente sinal
[Rz,lags]=xcorr(noise,maxLags,'unbiased'); %apenas ruído
[Ry,lags]=xcorr(x+noise,maxLags,'unbiased');%sinal ruidoso
subplot(311), stem(lags,Rx); ylabel('R_x[l]');
subplot(312),stem(lags,Rz);ylabel('R_z[l]'); subplot(313)
stem(lags,Ry);xlabel('Lag l');ylabel('R_y[l]');
%[R,lags]=xcorr(x,'unbiased');
temp = find(lags==0)
Rx(temp)
Rz(temp)
Ry(temp)
writeEPS('xcorrNoisePlusSine','font12Only');

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%figura de manchas solares (sunspot)
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%% Figura do livro [sunspotautocorrelation]: Autocorrelação dos dados de manchas solares.
clf
load sunspot.dat; %o arquivo de dados
year=sunspot(:,1); %primeira coluna
wolfer=sunspot(:,2); %segunda coluna
%plot(year,wolfer); title('Sunspot Data') %plot raw data
x=wolfer-mean(wolfer); %remover a média
[R,lag]=xcorr(x); %calcular a autocorrelação não normalizada
s1 = ak_plotStyle(1);
s3 = ak_plotStyle(3);
plot(lag,R, s1.args{:}); hold on; %encontrar o 2º pico:
indexForLag0 = find(lag==0)% ou indexForRmax = find(R==max(R))
maxR = R(indexForLag0); %propriedade conhecida de R(tau)
previousR = maxR; %inicializar previousR
for i=indexForLag0+1:length(R) %encontrar quando R para de diminuir
    if R(i) > previousR
        break;
    end
    previousR = R(i); %atualizar para a próxima iteração
end
endOfFirstPeak = i;
maxWithoutFirstPeak = max(R(endOfFirstPeak:end))
candidates2ndPeak = find(R==maxWithoutFirstPeak)
if length(candidates2ndPeak) ~= 2
    warning('Due to numerical errors, R(tau) \ne R(-tau)')
end
if length(candidates2ndPeak)==2
    index=candidates2ndPeak(2); %o primeiro elemento é para defasagem (lag) negativa
else
    index=candidates2ndPeak; %há apenas 1 máximo. Assuma que é lag=11
end
plot(lag(index),R(index),'o','Color',s3.color,'MarkerFaceColor',s3.color,'MarkerSize',10,'Tag','AK_STYLED');
text(lag(index)+10,R(index),['2nd peak at lag=11']);
xlabel('lag (year)'); ylabel('Autocorrelation')
axis([-100 100 -2e5 5e5])
grid
writeEPS('sunspotautocorrelation');

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%Estimação de F0
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%% Figura do livro [sinusoidautocorrelation]: Autocorrelação de um cosseno de 300 Hz. A autocorrelação
%  também é periódico. O período em termos de defasagens (lags) é 1/300 s.
clf
Fs=44100; %frequência de amostragem
Ts=1/Fs; %intervalo de amostragem
minF0Frequency=80; %frequência F0 mínima em Hz
maxF0Frequency=300; %frequência F0 mínima em Hz
minF0Period = 1/minF0Frequency; %F0 correspondente (s)
maxF0Period = 1/maxF0Frequency; %F0 correspondente (s)
Nbegin=round(maxF0Period/Ts); %número de defasagens (lags) para a freq. máxima
Nend=round(minF0Period/Ts); %número de defasagens (lags) para a freq. mínima
if 0 %gravar som ou testar com cosseno de 300 Hz
    r = audiorecorder(Fs, 16, 1);%criar um objeto audiorecorder
    disp('Started recording. Say a vowel: a, e, i, o or u')
    recordblocking(r,2);%gravar 2 segundos e armazenar no objeto r
    disp('finished recording');
    y = double(getaudiodata(r, 'int16')); %obter o sinal gravado
else
    N=floor(8*(1/300)/Ts); %~ 8 períodos de 300 Hz
    y = cos(2*pi*300*[0:N-1]*Ts); %cosseno, para teste
end
subplot(211); plot(Ts*[0:length(y)-1],y);
xlabel('time (s)'); ylabel('Signal y(t)')
[R,lags]=xcorr(y,Nend,'biased'); %calcular ACF com defasagem (lag) máxima Nend
subplot(212); %autocorrelação com abscissa normalizada
plot(lags*Ts,R); xlabel('lag (s)'); ylabel('Autocorrelation of y(t)')
firstIndex = find(lags==Nbegin); %encontrar o índice da defasagem (lag) de interesse
Rpartial = R(firstIndex:end); %apenas observar a região de interesse
[Rmax, relative_index_max]=max(Rpartial);
%Rpartial era apenas parte de R, portanto é necessário recalcular o índice:
index_max = firstIndex - 1 + relative_index_max;
lag_max = lags(index_max); %obter a defasagem (lag) correspondente ao índice
hold on; %mostrar o ponto:
plot(lag_max*Ts,Rmax,'xr','markersize',20);
F0 = 1/(lag_max*Ts); %frequência F0 estimada (Hz)
fprintf('Rmax=%g lag_max=%g T=%g (sec) Frequency=%g Hz\n',...
    Rmax,lag_max,lag_max*Ts,F0);
t=0:Ts:2; soundsc(cos(2*pi*3*F0*t),Fs); %reproduzir frequência 3*F0

axis([-0.015 0.015 -.5 .5]);
%adicionado para plotar a figura:
subplot(211);
axis([0 2*0.015 -1 1]);

writeEPS('sinusoidautocorrelation');

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%estimação de atraso via correlação cruzada
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%% Figura do livro [delayestimation]: O primeiro gráfico mostra os sinais $x(t)$ e $y(t) = x(t-0.25) + \nu(t)$
%  (contaminado por AWGN a uma SNR de 10 dB). O sinal $y(t)$ pode ser identificado por uma menor
%  amplitude no início, onde suas amostras são devidas apenas ao ruído. O segundo gráfico mostra suas
%  correlação cruzada $R_{XY}(\\tau)$ indicando o atraso de $-0.25$ s.
clf
Fs=8000; %frequência de amostragem
Ts=1/Fs; %intervalo de amostragem
N=1.5*Fs; %1.5 segundos
t=[0:N-1]*Ts;
if 1
    x = rand(1,N)-0.5; %média zero uniformemente distribuído
else
    x = cos(2*pi*100*t); %cosseno
end
delayInSamples=2000;
timeDelay = delayInSamples*Ts %atraso em segundos
y=[zeros(1,delayInSamples) x(1:end-delayInSamples)];
SNRdb=10; %SNR especificada
signalPower=mean(x.^2);
noisePower=signalPower/(10^(SNRdb/10));
noise=sqrt(noisePower)*randn(size(y));
y=y+noise;
subplot(211); h = plot(t,x,t,y);
ak_styleCurves(h, 'Markers', 'off');
[c,lags]=xcorr(x,y); %encontrar a correlação cruzada
subplot(212); handlerPlot = plot(lags*Ts,c);
%encontrar a defasagem (lag) para a máxima correlação cruzada absoluta:
maxIndex = find(abs(c)==max(abs(c)));
L = lags(maxIndex); 
estimatedTimeDelay = L*Ts
makedatatip(handlerPlot, maxIndex);

%adicionado para a figura:
subplot(211)
xlabel('t (s)'); ylabel('x(t) and y(t)');
axis([0 0.5 -1 1])
%legend('x', 'y');
subplot(212)
xlabel('lag (s)'); ylabel('R(lag)');
writeEPS('delayestimation','font12Only');