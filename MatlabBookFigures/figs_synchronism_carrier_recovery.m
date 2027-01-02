function figs_synchronism_carrier_recovery()
% Invoca repetidamente parte do script ex_fftBasedQAMCarrierRecovery.m
% para plotar uma figura.
N=6; %número de pontos a serem calculados menos 3
zz=linspace(-pi/4,pi/4-(1e-2),N); %intervalo [-pi/4, pi/4[
zz=sort([zz -1e-2 1e-2 0]); %adicionar pontos próximos à singularidade em zero
N=N+3; %atualizar N
estimatorOutput=zeros(1,N);
offsets=zeros(1,N);
for i=1:N
    phaseOffset=zz(i);
    fftPeakPhase=runPartOf_ex_fftBasedQAMCarrierRecovery(phaseOffset);
    if fftPeakPhase > 0
        estimatedPhaseOffset = (fftPeakPhase-pi)/4;
    elseif fftPeakPhase < 0
        estimatedPhaseOffset = (fftPeakPhase+pi)/4;
    else
        estimatedPhaseOffset = 0;
    end
    estimatorOutput(i)=fftPeakPhase;
    offsets(i)=estimatedPhaseOffset;
end
subplot(211)
plot(zz/pi,estimatorOutput/pi);
ylabel('fftPeakPhase')
axis tight
subplot(212)
plot(zz/pi,(zz-offsets)/pi);
ylabel('Estimation error')
xlabel('phaseOffset / pi');
axis tight
writeEPS('fftBasedQAMCarrierRecovery','font12Only');

%mínimos quadrados:
%est=unwrap(out);
%coeffs = polyfit(zz, est, 1);
end

function fftPeakPhase=runPartOf_ex_fftBasedQAMCarrierRecovery(phaseOffset)
%Este script cria todo o processo de conversão ascendente (upconversion) de um sinal
%e então convertendo para baixo (downconverting) com uma portadora que possui uma frequência e
%deslocamentos de fase em relação à portadora do transmissor. Isso requer
%um fator de sobreamostragem (L) relativamente grande. Usa QAM.
%clear *; close all %limpa tudo exceto breakpoints, fecha todas as figuras
%% 0) Definir parâmetros da simulação e também verificar algumas escolhas
fc=1e9; %frequência nominal da portadora (do transmissor) em Hz (1 GHz)
freqOffset=50/1e6*fc; %desvio de frequência (-500 ppm)
worstFreqOffset=(fc/1e6)*800; %pior precisão é de 800 ppm
desiredResolutionHz=1/1e6*fc; %erro máximo desejado/resolução da FFT, 1 ppm
%força freqOffset a coincidir com um bin da FFT via Rsym => Fs
Rsym=desiredResolutionHz*1e4; %taxa de símbolos em bauds (100 Mbauds)
rollOff=0.5; %fator de roll-off para o filtro cosseno levantado
BWqam=(Rsym/2)*(1+rollOff); %Largura de banda do sinal QAM (~7.5 MHz se cosseno elevado)
fIF = 130e6; %frequência intermediária escolhida em Hz
P=4; %potência à qual o sinal será elevado: x^P(t)
%phaseOffset=1.4; %phase offset (to be imposed to the signal) in rad
%escolha uma frequência de amostragem alta o suficiente para representar x^P(t):
maxSignal4Freq = (2*P*fc+P*(fIF+worstFreqOffset+BWqam));
L=ceil(2.2*maxSignal4Freq/Rsym); % fator de sobreamostragem
Fs=L*Rsym; %frequência de amostragem em Hz
M=4; % ordem de modulação (cardinalidade do conjunto de símbolos)
N=500; % número de símbolos a serem gerados
%fIFmin = worstFreqOffset + 4*BWqam; %minimum intermediate frequency
fIFmin = 4*BWqam+3*worstFreqOffset; %frequência intermediária mín.
fIFmax = fc/3-worstFreqOffset-(4/3)*BWqam; %freq. intermediária máx.
if fIF > fIFmax || fIF < fIFmin
    error('fIF is out of suggested range!')
end
if freqOffset > worstFreqOffset %baseado na precisão do oscilador
    error('freqOffset > worstFreqOffset')
end
if (phaseOffset<-pi/4) || (phaseOffset >= pi/4)
    error('phaseOffset out of range [-pi/4, pi/4[!')
end
%% 1) Processamento no transmissor
%Geração QAM:
rng('default'); %Reinicia o gerador de números aleatórios
indicesTx = floor(M*rand(1,N))+1; % índices aleatórios de [1, M]
constellation = ak_qamSquareConstellation(M); %Símbolos QAM
m=constellation(indicesTx); % obter N símbolos aleatórios
m_upsampled = zeros(1,N*L); %pré-alocar espaço com zeros
m_upsampled(1:L:end)=m; % símbolos com L -1 zeros intercalados
Dsym=3; % atraso de grupo, na taxa Rsym (taxa de símbolos de entrada)
p=ak_rcosine(1,L,'fir/sqrt',rollOff,Dsym); %cosseno levantado raiz quadrada
%p=ak_rcosine(1,L,'fir/normal',rollOff,Dsym); %normal raised cosine
%gdelayRC=(length(p)-1)/2; %group delay of this even order RC filter
sbb=conv(m_upsampled,p);%banda base: convoluir símbolos e pulso formatador
n=0:length(sbb)-1; %índice de tempo discreto
wc=(2*pi*fc)/Fs; %converter fc de Hz para radianos
carrierTx=exp(1j*wc*n); %portadora do transmissor (assumir fase igual a 0)
s=real(sbb.*carrierTx); %fazer conversão ascendente (upconvert) para a frequência da portadora
%% 2) Primeira parte do processamento do receptor
wOffset=(2*pi*freqOffset)/Fs; %converter freqOffset de Hz para radianos
wIF=(2*pi*fIF)/Fs; %converter fIF de Hz para radianos
carrierRx=cos((wc+wIF+wOffset)*n+phaseOffset);%Portadora de Rx com deslocamentos (offsets)
r=2*s.*carrierRx; %fazer conversão descendente aproximadamente para banda base
%% 3) Estimar e corrigir deslocamentos (offsets):
r_carrierRecovery = r.^P; %elevar à potência P
%Usará pelo menos a resolução desejada:
Nfft = max(ceil(Fs/desiredResolutionHz),length(r_carrierRecovery));
if Nfft > 2^25 %evitar tamanho de FFT muito grande. 2^25 é um número arbitrário
    Nfft = 2^25; %Modifique de acordo com a RAM do seu computador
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
fftPeakPhase=angle(R(indexMaxPeak));
end