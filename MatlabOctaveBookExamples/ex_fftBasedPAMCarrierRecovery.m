%Este script cria todo o processo de conversão ascendente (upconversion) de um sinal
%e então convertendo para baixo (downconverting) com uma portadora que possui uma frequência e
%deslocamentos de fase em relação à portadora do transmissor. Isso requer
%um fator de sobreamostragem (L) relativamente grande. Usa PAM.
clear *; close all %limpa tudo exceto breakpoints, fecha todas as figuras
%% 0) Definir parâmetros da simulação e também verificar algumas escolhas
fc=1e9; %frequência nominal da portadora (do transmissor) em Hz (1 GHz)
freqOffset=-500/1e6*fc; %desvio de frequência (-500 ppm)
worstFreqOffset=(fc/1e6)*800; %pior precisão é de 800 ppm
desiredResolutionHz=1/1e6*fc; %erro máximo desejado/resolução da FFT, 1 ppm
%força freqOffset a coincidir com um bin da FFT via Rsym => Fs
Rsym=desiredResolutionHz*1e4; %taxa de símbolos em bauds (10 Mbauds)
rollOff=0.5; %fator de roll-off para o filtro cosseno levantado
BWpam=(Rsym/2)*(1+rollOff); %Largura de banda do sinal PAM (~7.5 MHz se cosseno elevado)
fIF = 130e6; %frequência intermediária escolhida em Hz
P=2; %potência à qual o sinal será elevado: x^P(t)
phaseOffset=-0.3; %deslocamento de fase (a ser imposto ao sinal) em rad
%escolha uma frequência de amostragem alta o suficiente para representar x^2(t):
maxSquaredSignalFreq = 4*fc+fIF+worstFreqOffset+2*BWpam;
L=ceil(3*maxSquaredSignalFreq/Rsym); % fator de sobreamostragem
Fs=L*Rsym; %frequência de amostragem em Hz
M=4; % ordem de modulação (cardinalidade do conjunto de símbolos)
N=5000; % número de símbolos a serem gerados
fIFmin = worstFreqOffset + BWpam; %frequência intermediária mínima
fIFmax = 0.5*(fc-BWpam)-worstFreqOffset; %frequência intermediária máx.
if fIF > fIFmax || fIF < fIFmin
    error('fIF is out of suggested range!')
end
if freqOffset > worstFreqOffset %baseado na precisão do oscilador
    error('freqOffset > worstFreqOffset')
end
%% 1) Processamento no transmissor
%Geração PAM:
indicesTx = floor(M*rand(1,N))+1; % índices aleatórios de [1, M]
constellation = -(M-1):2:M-1; % símbolos ..., -3, -1, 1, 3, 5, 7,...
m=constellation(indicesTx); % obter N símbolos aleatórios
m_upsampled = zeros(1,N*L); %pré-alocar espaço com zeros
m_upsampled(1:L:end)=m; % símbolos com L -1 zeros intercalados
Dsym=3; % atraso de grupo, na taxa Rsym (taxa de símbolos de entrada)
p=ak_rcosine(1,L,'fir/sqrt',rollOff,Dsym); %cosseno levantado raiz quadrada
%p=ak_rcosine(1,L,'fir/normal',rollOff,Dsym); %normal raised cosine
gdelayRC=(length(p)-1)/2; %atraso de grupo deste filtro RC de ordem par
sbb=conv(m_upsampled,p);%banda base: convoluir símbolos e pulso formatador
n=0:length(sbb)-1; %índice de tempo discreto
wc=(2*pi*fc)/Fs; %converter fc de Hz para radianos
carrierTx=cos(wc*n); %portadora do transmissor (assumir fase igual a 0)
s=sbb.*carrierTx; %fazer conversão ascendente (upconvert) para a frequência da portadora
%% 2) Primeira parte do processamento do receptor
wOffset=(2*pi*freqOffset)/Fs; %converter freqOffset de Hz para radianos
wIF=(2*pi*fIF)/Fs; %converter fIF de Hz para radianos
carrierRx=cos((wc+wIF+wOffset)*n+phaseOffset);%Portadora de Rx com deslocamentos (offsets)
r=2*s.*carrierRx; %fazer conversão descendente aproximadamente para banda base
%% 3) Estimar e corrigir deslocamentos (offsets):
r_carrierRecovery = r.^P; %elevar à potência P
%Usará pelo menos a resolução desejada:
Nfft = max(ceil(Fs/desiredResolutionHz),length(r_carrierRecovery));
if Nfft > 2^24 %evitar tamanho de FFT muito grande. 2^24 é um número arbitrário 
    Nfft = 2^24; %Modifique de acordo com a RAM do seu computador
end
if rem(Nfft,2) == 1 %força Nfft a ser um número par
    Nfft=Nfft+1;
end
minFreqOffset=P*(fIF-worstFreqOffset); %intervalo para busca usando ...
maxFreqOffset=P*(fIF+worstFreqOffset); %a FFT (em Hz)
resolutionHz = Fs/Nfft; %Resolução de análise da FFT
minIndexOfInterestInFFT = floor(minFreqOffset/resolutionHz);%índ. mín.
maxIndexOfInterestInFFT = ceil(maxFreqOffset/resolutionHz);%índ. máx.
R=fft(r_carrierRecovery,Nfft); %calcular a FFT do sinal ao quadrado
R(1:minIndexOfInterestInFFT-1)=0; %eliminar valores à esquerda (DC)
%pico mais forte dentro da faixa de interesse (começa do índice 1):
[maxPeak,indexMaxPeak]=max(abs(R(1:maxIndexOfInterestInFFT)));
estPhaseOffset=angle(R(indexMaxPeak))/P; %obter a fase em rad
%R=[]; %maybe useful, to discard R (invite for freeing memory)
estDigitalFreqOffset=(2*pi/Nfft*(indexMaxPeak-1))/P; %frequência em rad
estDigitalFreqOffset=estDigitalFreqOffset-wIF; %subtrair IF
estFrequencyOffset = estDigitalFreqOffset*Fs/(2*pi); %de rad para Hz
%% 4) Demodular e estimar a taxa de erro de símbolo (SER)
%corrigir desvios de portadora (levando em conta o wIF imposto):
carOffSet=exp(-1j*((estDigitalFreqOffset+wIF)*n+estPhaseOffset));
rc=r.*carOffSet; %gera sinal complexo com os deslocamentos (offsets) subtraídos
rc2=2*real(rc); %converter para sinal real, considerando o fator 2
rf=conv(p,rc2); %usa filtro casado (note que p é simétrico e real)
startSample=2*gdelayRC+1; %levar em conta os processos de filtragem
symbolsRx = rf(startSample:L:startSample+L*(N-1)); %extrair símbolos
gain=sqrt(mean(abs(constellation).^2)/mean(abs(symbolsRx).^2));
symbolsRx = gain*symbolsRx; %normalizar a energia média dos símbolos de Rx
indicesRx=1+ak_pamdemod(symbolsRx,M); %adicionar um para obter 1,...,M
disp(['SER = ' num2str(100*sum(indicesRx~=indicesTx)/N) '%']) %SER
disp(['EVM = ' num2str(ak_evm(m, symbolsRx, 1)) '%'])
%% 5) Avaliar os resultados
%Informações sobre a simulação
disp(['Symbol rate = ' num2str(Rsym/1e6) ' Mbauds'])
disp(['Product of freq. offset by Tsym = ' num2str(freqOffset/Rsym)])
disp(['(this product above varies from 0.001 to 0.2 in papers)'])
disp(['Searched freq. offset in range: [' num2str(minFreqOffset ...
    /1e3) ', ' num2str(maxFreqOffset/1e3) '] kHz']);
disp(['Desired FFT resolution=' num2str(desiredResolutionHz) ' Hz'])
disp(['Used FFT resolution = ' num2str(resolutionHz) ' Hz'])
%Compara com os valores corretos:
phaseError = phaseOffset-estPhaseOffset; %verificar erro de fase
freqError = freqOffset-estFrequencyOffset; %verificar erro de freq.
disp(['IF=' num2str(fIF/1e6) '. Allowed range=[' ...
    num2str(fIFmin/1e6) ', ' num2str(fIFmax/1e6) '] (all in MHz)']);
disp(['Imposed phase offset=' num2str(phaseOffset) ' rad'])
disp(['Estimat. phase offset=' num2str(estPhaseOffset) ' rad'])
disp(['Phase error = ' num2str(phaseError) ' rad'])
disp(['Imposed frequency offset = ' num2str(freqOffset/1e3) ' kHz'])
disp(['Estimated frequency offset = ' ...
    num2str(estFrequencyOffset/1e3) ' kHz'])
disp(['Frequency error = ' num2str(freqError) ' Hz'])
disp(['Error in frequency is ' num2str(freqError*1e6/fc) ' ppm ' ...
    'of carrier = ' num2str(fc/1e3) ' kHz'])