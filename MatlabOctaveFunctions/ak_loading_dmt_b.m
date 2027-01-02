%Script ak_loading_dmt_b.m
%Você pode usar tanto subcanais PAM quanto QAM
N = 8;

showPlots = 1;

totalPower_dBm = 20.4;
totalPower = 1e-3 * 10^(totalPower_dBm/10) %converter de dBm para Watts

noisePSD_dBm = -140;
noisePSD_N0div2 = 1e-3 * 10^(noisePSD_dBm/10) %converter de dBm para Watts

gap_dB = 6;
gap = 10^(gap_dB/10) %converter de dB para linear

%ruído para uma dimensão (ou subdimensão)
sigma2 = noisePSD_N0div2; %por tom (subcanal)

h=[2 1 0 3]/10^7.7; %canal
if showPlots == 1
    freqz(h);
    title('Channel frequency response (positive frequencies only)')
    pause
end
Hk = fft(h,N); %use FFT de comprimento N para obter a resposta em frequência do canal
g = abs(Hk).^2

%Em DMT, sempre que alocamos energia em um subcanal QAM complexo, precisamos
%alocar a mesma quantidade para o seu respectivo subcanal hermitiano. Iremos
%levar isso em conta, assumindo que N é par.
%levar em conta que subcanais QAM têm dimensão igual a 2:
g_secondDimension = g;
g_secondDimension(N/2+1)=[]; %remover o canal PAM de Nyquist
g_secondDimension(1)=[]; %remover o canal PAM DC
g_onlyPAM = [g g_secondDimension];

%agora fazer waterfilling: todos os PAMs são submetidos ao mesmo ruído
[txPower,waterlevel,SNR]=ak_simplewaterfill(g_onlyPAM,sigma2,totalPower,gap);

if showPlots == 1
    %plotar figura de waterfilling em escala linear para todos os subcanais como PAMs
    A=[gap * (sigma2./g_onlyPAM);
        txPower];
    bar(A','stacked')
    xlabel('Tones (k)')
    ylabel('Stacked: inverse SNR (\Gamma\sigma/g) and Tx power')
    hold on
    plot(1:length(txPower),waterlevel*ones(size(txPower)),'-X','markersize',16);
    hold off
    title('Show all subchannels as PAMs')
    pause
end

%reorganizar as coisas, juntando 2 PAMs para criar um subcanal QAM
%sabemos que todo PAM ativo em g tem seu PAM correspondente em
%g_secondDimension com a mesma energia, portanto exclua g_secondDimension e
%multiplicar por 2 a potência dos subcanais QAM
powerPerTone = 2*txPower(1:N);
powerPerTone(1) = txPower(1); %manter a potência do subcanal DC de PAM
powerPerTone(N/2+1) = txPower(N/2+1) %manter a potência do subcanal de Nyquist de PAM

%verificação de sanidade
if (sum(powerPerTone) - totalPower > 1e-15) 
    error('sum(powerPerTone) differs from totalPower!')
end

%reorganizar a potência de ruído levando em conta os subcanais PAM e QAM
noisePower = 2 * sigma2 * ones(size(powerPerTone));
noisePower(1) = sigma2; %manter a potência do subcanal DC de PAM
noisePower(N/2+1) = sigma2; %manter a potência do subcanal de Nyquist de PAM

if showPlots == 1
    %plotar figura de waterfilling em escala linear para todos os subcanais como PAMs
    A=[gap * (noisePower./g);
        powerPerTone];
    bar(A','stacked')
    xlabel('Tones (k)')
    ylabel('Stacked: inverse SNR (\Gamma\sigma/g) and Tx power')
    title('Show subchannels as PAMs and QAMs')    
    pause
end

%recalcular a SNR do receptor
SNR = (powerPerTone.* g) ./ (noisePower)
%para SNR e bits não vamos usar os subcanais negativos
SNR = SNR(1:N/2+1);
SNRdB = 10*log10(SNR)

bitsPerDimension=0.5*log2(1 + SNR/gap);
bits = 2*bitsPerDimension; %válido para subcanais QAM
bits(1) = 0.5*log2(1 + SNR(1)/gap); %corrigir para o subcanal DC PAM
bits(N/2+1) = 0.5*log2(1 + SNR(N/2+1)/gap); %corrigir para o subcanal de Nyquist PAM
bits

%cálculo de margem (Eq. 4.7 na página 296 das notas de Cioffi):
lambda = (SNR/gap) ./ (2.^(2*bitsPerDimension) - 1)
lambda_dB = 10*log10(lambda)
