%DMT usando apenas subcanais QAM. Os 2 PAMs não são usados.
N = 8; %Comprimento da FFT
showPlots = 1;
totalPower_dBm = 20.4; %potência total de download
totalPower = 1e-3 * 10^(totalPower_dBm/10) %converter de dBm para Watts
noisePSD_dBm = -140; %Nível de ruído da PSD
noisePSD_N0div2 = 1e-3 * 10^(noisePSD_dBm/10) %de dBm para Watts
gap_dB = 6; %gap para a capacidade (em dB)
gap = 10^(gap_dB/10) %converter de dB para linear
twiceSigma2 = 2 * noisePSD_N0div2; %ruído por subcanal
h=fir1(3,0.5)/10^7; %canal
if showPlots == 1
    freqz(h);
    title('Channel frequency response (positive frequencies only)')
    pause
end
Hk = fft(h,N); %use FFT de comprimento N para obter a resposta em frequência do canal
g = abs(Hk).^2

%desligar os subcanais PAM atribuindo ganho 0 a eles
g(1)=0;
g(N/2+1)=0;

%agora fazer waterfilling: todos os subcanais são submetidos ao mesmo ruído
[txPower,waterlevel,SNR]= ...
    ak_simplewaterfill(g,twiceSigma2,totalPower,gap);

if showPlots == 1
    %plotar figura de waterfilling em escala linear para todos os subcanais como PAMs
    A=[gap * (twiceSigma2./g);
        txPower];
    bar(A','stacked')
    xlabel('Tones (k)')
    ylabel('Stacked: inverse SNR (\Gamma\sigma/g) and Tx power')
    hold on
    plot(1:length(txPower),waterlevel*ones(size(txPower)),'-X','markersize',16);
    hold off
    pause
end

%verificação de sanidade
if (sum(txPower) - totalPower > 1e-15) 
    error('sum(txPower) differs from totalPower!')
end

%para SNR e bits não vamos usar os subcanais negativos
SNR = SNR(1:N/2+1);
SNRdB = 10*log10(SNR)

bitsPerDimension=0.5*log2(1 + SNR/gap);
bits = 2*bitsPerDimension %válido para subcanais QAM

%cálculo de margem (Eq. 4.7 na página 296 das notas de Cioffi):
disp('Assuming a non-integer bitloading');
lambda = (SNR/gap) ./ (2.^(2*bitsPerDimension) - 1)
lambda_dB = 10*log10(lambda)

disp('Assuming an integer (floored) bitloading');
bits = floor(bits);
bitsPerDimension = bits/2;
lambda = (SNR/gap) ./ (2.^(2*bitsPerDimension) - 1)
lambda_dB = 10*log10(lambda)

%taxa
bauds = 4000; 
rate = sum(bits)*bauds