function figs_digicomm_awgnReceiver %use como função para permitir subfunção

clear all
close all
randn('state',0); rand('state',0); %reiniciar ambos os geradores
numberOfBytes=200;
oversample = 8; %número de amostras por símbolo
M=4; %ordem de modulação (número de símbolos)
N=40; %número na grade de SNR
noisePowers=logspace(-2,4,N); %de 10^-4 a 10^4
BERs = zeros(1,N); SERs = zeros(1,N); SNRdBs = zeros(1,N);
for i=1:N
    [BERs(i), SERs(i), SNRdBs(i)]=ak_waveformSimulationOfPAMInAWGN(numberOfBytes, ...
        oversample, M, noisePowers(i));
end
subplot(121)
plot(SNRdBs,BERs,'x',SNRdBs,SERs,'ro');
xlabel('SNR (dB)'); ylabel('error probability');
legend('BER','SER'); grid
subplot(122)
semilogy(SNRdBs,BERs,'x',SNRdBs,SERs,'ro');
xlabel('SNR (dB)'); ylabel('error probability'); grid
writeEPS('serberWaveformSimulationOfPAMInAWGN');
disp('find SNR in which there are no errors:')
SNRdBs(BERs==0 & SERs==0) %poderia ser SNRdBs(BERs==0)

%%Filtragem casada
clear all
close all
randn('state',0); rand('state',0); %reiniciar ambos os geradores
numberOfBytes=200;
oversample = 8; %número de amostras por símbolo
M=4; %ordem de modulação (número de símbolos)
N=40; %número na grade de SNR
noisePowers=logspace(-2,4,N); %de 10^-4 a 10^4
BERs = zeros(1,N); SERs = zeros(1,N); SNRdBs = zeros(1,N);
for i=1:N
    [BERs(i), SERs(i), SNRdBs(i)]=ak_matchedFilterSimulationOfPAMInAWGN(numberOfBytes, ...
        oversample, M, noisePowers(i));
end
subplot(121)
plot(SNRdBs,BERs,'x',SNRdBs,SERs,'ro');
xlabel('SNR (dB)'); ylabel('error probability');
legend('BER','SER'); grid
subplot(122)
semilogy(SNRdBs,BERs,'x',SNRdBs,SERs,'ro');
xlabel('SNR (dB)'); ylabel('error probability'); grid
writeEPS('serberMatchedFilterSimulationOfPAMInAWGN');
disp('find SNR in which there are no errors:')
SNRdBs(BERs==0 & SERs==0) %poderia ser SNRdBs(BERs==0)


%%Compara a filtragem casada e a recepção de amostra única
%Use: oversample = 8; %número de amostras por símbolo
clear all
close all
randn('state',0); rand('state',0); %reiniciar ambos os geradores
numberOfBytes=200;
oversample = 8; %número de amostras por símbolo
M=4; %ordem de modulação (número de símbolos)
N=40; %número na grade de SNR
noisePowers=logspace(-2,2,N); %de 10^-2 a 10^2
BERs = zeros(1,N); SERs = zeros(1,N); SNRdBs = zeros(1,N);
mfBERs = zeros(1,N); mfSERs = zeros(1,N); mfSNRdBs = zeros(1,N);
for i=1:N
    [BERs(i), SERs(i), SNRdBs(i)]=ak_waveformSimulationOfPAMInAWGN(numberOfBytes, ...
        oversample, M, noisePowers(i));
    [mfBERs(i), mfSERs(i), mfSNRdBs(i)]=ak_matchedFilterSimulationOfPAMInAWGN(numberOfBytes, ...
        oversample, M, noisePowers(i));
end
plot(mfSNRdBs,mfBERs,'x',SNRdBs,BERs,'ro');
xlabel('SNR (dB)'); ylabel('BER');
legend('Matched-filter','Single-sample'); grid
writeEPS('berMFWaveformComparisonOfPAMInAWGN_L8');

%outra comparação, agora com oversample = 20
oversample = 20; %número de amostras por símbolo
M=4; %ordem de modulação (número de símbolos)
N=40; %número na grade de SNR
noisePowers=logspace(-2,2,N); %de 10^-2 a 10^2
BERs = zeros(1,N); SERs = zeros(1,N); SNRdBs = zeros(1,N);
mfBERs = zeros(1,N); mfSERs = zeros(1,N); mfSNRdBs = zeros(1,N);
for i=1:N
    [BERs(i), SERs(i), SNRdBs(i)]=ak_waveformSimulationOfPAMInAWGN(numberOfBytes, ...
        oversample, M, noisePowers(i));
    [mfBERs(i), mfSERs(i), mfSNRdBs(i)]=ak_matchedFilterSimulationOfPAMInAWGN(numberOfBytes, ...
        oversample, M, noisePowers(i));
end
plot(mfSNRdBs,mfBERs,'x',SNRdBs,BERs,'ro');
xlabel('SNR (dB)'); ylabel('BER');
legend('Matched-filter','Single-sample'); grid
writeEPS('berMFWaveformComparisonOfPAMInAWGN_L20');


%%mostrar PDFs condicionais
randn('state',0); rand('state',0); %reiniciar ambos os geradores
numberOfBytes=100;
noisePower=0.5;
[organizedSymbols,numOfExamplesPerSymbol,...
    errorsPerSymbol,confusionMatrix,ber,ser,snr]=...
    ak_getErrorPDFsOfPAMWaveformSimulationInAWGN(numberOfBytes, oversample, M, noisePower)
clf;
marks=['xo+.'];
colors=['bgrk'];
subplot(211); hold on;
for i=1:M
    n=1:numOfExamplesPerSymbol(i);
    plot(n,organizedSymbols(i,n),[marks(i) '-' colors(i)]);
end
xlabel('n-th symbol'); ylabel('r[n]');
axis([1 max(numOfExamplesPerSymbol) -5 5])

subplot(212); hold on;
for i=1:M
    n=1:numOfExamplesPerSymbol(i);
    [occ,bins]=hist(organizedSymbols(i,n),20);
    plot1=plot(bins,occ,[marks(i) '-' colors(i)]);
    %makedatatip(plot1,1);  %muito grande
end
xlabel('r[n]'); ylabel('occurrences');
legend('-3','-1','1','3')
grid
set(gca,'xtick',[-2 0 2]);
writeEPS('awgnReceivedSymbolsHistogram');
%plot(organizedSymbols')
%hist(organizedSymbols',100)

%%mostrar gaussianas
clf
N=1000;
x=linspace(-12,12,N);
subplot(211)
plot(x,octave_normpdf(x,0,sqrt(0.5)))
xlabel('noise N'); ylabel('f_N(N)')
axis([-6 6 0 0.6])
set(gca,'xtick',[-6:2:0, 1, 2:2:6])
grid
subplot(212)
plot(x-3,octave_normpdf(x-3,-3,sqrt(0.5)))
xlabel('received symbol R'); ylabel('f_R(R)')
axis([-6 6 0 0.6])
%set(gca,'xtick',[-6:2:0, 1, 2:2:6])
grid
writeEPS('noiseReceivedGaussians');

clear all
close all
randn('state',0); rand('state',0); %reiniciar ambos os geradores
noisePower=0.0; plotMFWaveform(noisePower,0)
writeEPS('mfWaveformsNoNoise','font12Only')
%Não estou mais usando o gráfico abaixo (é muito redundante)
%noisePower=6; plotMFWaveform(noisePower,0)
%writeEPS('mfWaveformsNoisy','font12Only')

randn('state',0); rand('state',0); %reiniciar ambos os geradores
noisePower=0.0; plotMFWaveform(noisePower,1)
writeEPS('mfWaveformsNoNoiseWithReceivedSignal','font12Only')
noisePower=6; plotMFWaveform(noisePower,1)
writeEPS('mfWaveformsNoisyWithReceivedSignal','font12Only')


%% Mostrar exemplo de filtro casado
clf
N=1000;
p1=linspace(3,2,N);
p2=ones(1,N);
p=[0 p2 p1 2*p2 zeros(1,5*N)];
t=(0:length(p)-1)/1000;
subplot(121), plot(t,p)
xlabel('t (s)')
ylabel('p(t)')
axis tight
%for Tsym=5;
pmatched=[zeros(1,2*N) fliplr([0 p2 p1 2*p2]) zeros(1,3*N)];
subplot(122), plot(t,pmatched)
xlabel('t (s)')
ylabel('p^*(5-t)')
axis tight
%Para redimensionar e tornar a figura mais baixa:
x=get(gcf, 'Position'); %obter a posição da figura na tela
x(4)=floor(x(4)*0.6); %ajustar o tamanho tornando-o mais "alto"
set(gcf, 'Position',x);
writeEPS('matchedFilterExample')

end


function plotMFWaveform(noisePower,shouldPlotReceivedSignal)
%mostrar detalhes da operação do MF
randn('state',0); rand('state',0); %reiniciar ambos os geradores
numberOfSymbols=10; %número de símbolos a serem transmitidos
M = 4; %ordem de modulação (número de símbolos)
%noisePower=0.5; %noise power
oversampling=8; %fator de sobreamostragem
p = ones(1,oversampling); %pulso formatador
Ep = sum(p.^2); %energia do pulso, necessária para normalizar em Rx
h_mf = fliplr(p); %resposta ao impulso do filtro casado (MF)
constellation=[-3 -1 1 3]; %Constelação 4-PAM com energia 5
symbolIndicesTx = floor(4*rand(1,numberOfSymbols)); %índices aleatórios
transmittedSymbols=constellation(symbolIndicesTx+1); %símbolos
s = zeros(1,oversampling*numberOfSymbols); %pré-aloca espaço em memória
s(1:oversampling:end) = transmittedSymbols; %obter s sobreamostrado
s = filter(p,1,s); %Sinal PAM
n = sqrt(noisePower)*randn(size(s)); %Ruído gaussiano
r = s + n; %adicionar ruído
rfiltered = filter(h_mf,1,r); %operação de filtragem casada
rfiltered = rfiltered/Ep; %normalizar (os símbolos são multiplicados por p[n] duas vezes)
initialSample = oversampling; %obter a saída da convolução após um período de símbolo
receivedSymbols=rfiltered(oversampling:oversampling:end); %amostrar a saída do MF
symbolIndicesRx = pamdemod(receivedSymbols, M); %demodular símbolos ruidosos
SER=sum(symbolIndicesTx ~= symbolIndicesRx)/numberOfSymbols %Pe
clf; stem(rfiltered); hold; 
plot(s,'rx')
if shouldPlotReceivedSignal==1
    stem(r,'g+') %plotar sinal recebido
end
sampleInstants=[initialSample:oversampling:length(rfiltered)]; %indicar os instantes de amostragem
stem(sampleInstants,rfiltered(sampleInstants),'kd','markersize',14)
xlabel('n'); ylabel('amplitudes');
if shouldPlotReceivedSignal==1
    legend('MF output','Tx signal','Rx signal','MF sampling'); 
else
    legend('MF output','Tx signal','MF sampling'); 
end
grid
%stem(n,'g')
SNRdB=10*log10(mean(s.^2)/mean(n.^2));
disp(['SNR at the input of the matched filter: ' num2str(SNRdB) ' dB'])
hold off
end