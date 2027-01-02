%Script ak_error_prob.m
power = [0.0150 0.0115 0.0105 0.0253 0] %Watts
%bits = [1.3378 0.5663 0.5057 1.8027 0]
bits=[1 1 1 2 0]

noisePSD_dBm = -140;
noisePSD_N0div2 = 1e-3 * 10^(noisePSD_dBm/10) %converter de dBm para Watts
%ruído para uma dimensão (ou subdimensão)
sigma2 = noisePSD_N0div2;

h=[2 1 0 3]/10^7.7; %canal
Hk = fft(h,N); %use FFT de comprimento N para obter a resposta em frequência do canal
g = abs(Hk).^2

%os primeiros 3 canais serão PAM e o quarto um QAM
%calcular a probabilidade de erro de subsímbolo (por subcanal)
%para PAM
M = 2.^bits;
M(end)=0;

%SNR no transmissor
SNR = power / sigma2;
SNR(4) = power(4) / (2*sigma2); %corrigir para o subcanal QAM
%estimar probabilidade de erro de símbolo
PePAMs = 2*(1-1./M(1:3)).*qfunc(sqrt( (3./(M(1:3).^2 - 1)) .* SNR(1:3)))
PeQAMs = 4*(1-1./sqrt(M(4))).*qfunc(sqrt( (3./(M(4) - 1)) .* SNR(4)))


%SNR no receptor
SNR = (power .* g(1:5)) / sigma2;
SNR(4) = power(4) .* g(4)/ (2*sigma2); %corrigir para o subcanal QAM
%estimar probabilidade de erro de símbolo
PePAMs = 2*(1-1./M(1:3)).*qfunc(sqrt( (3./(M(1:3).^2 - 1)) .* SNR(1:3)))
PeQAMs = 4*(1-1./sqrt(M(4))).*qfunc(sqrt( (3./(M(4) - 1)) .* SNR(4)))
