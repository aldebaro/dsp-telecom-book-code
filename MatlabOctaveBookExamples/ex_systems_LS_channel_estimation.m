function [h,h_est,h_est2,h_est3]= ...
    ex_systems_LS_channel_estimation(inputLengthLog2, ...
    inputSequenceChoice, SNRdB)
%function [h,h_est,h_est2,h_est3]= ...
%ex_systems_LS_channel_estimation(inputLengthLog2,inputSequenceChoice)
% inputLengthLog2=12; %the input length is 2^inputLengthLog2-1
% inputSequenceChoice=3; %choose between following options
% SNRdB = 20; %SNR (dB) that determines noise power. Inf is noiseless
inputLength=2^inputLengthLog2-1; %número de amostras de entrada
switch inputSequenceChoice %obs: o sinal de entrada deve ser um vetor coluna
    case 1; x=transpose(1:2^inputLengthLog2-1); %entrada arbitrária
    case 2; x=2*((rand(inputLength,1)>0.5)-0.5); %aleatório
    case 3; x=mseq(2,inputLengthLog2); %sequência de "comprimento máximo"
end
alpha = 1/sum(x.^2); %encontrar o fator de normalização
%% Definir o canal. Exemplo: um filtro de Chebyshev
N=6; R=0.5; Wp=[0.3 0.5]; %ordem, ondulação (ripple) em dB e frequências de corte
[B,A]=cheby1(N,R,Wp); %projetar filtro, obs: pode-se verificar com freqz(B,A)
h=impz(B,A); %obter h longo (comprimento determinado por impzlength.m)
h_power = abs(h).^2; %potência instantânea de h (assumida em Watts)
h_totalEnergy=sum(h_power); %energia total de h (assumida em Joules)
accumulatedEnergySum = cumsum(h_power); %soma acumulada
energyThreshold = 99.99/100; %manter 99.99% da energia total em h
index=find(accumulatedEnergySum > energyThreshold*h_totalEnergy,1);
h=h(1:index); %resposta ao impulso truncada, pode verificar com freqz(h)
%% Passar o sinal pelo canal e adicionar ruído
y=conv(x,h); %passa o sinal de entrada pelo canal
P_receiver = mean(abs(y).^2); %potência do sinal de interesse em Rx
Power_noise = P_receiver / 10^(0.1*SNRdB); %potência do ruído
y=y+sqrt(Power_noise)*randn(size(y)); %adicionar algum ruído
X=convmtx(x,length(h)); %criar matriz de convolução X
mpInv=pinv(X); %pinv é uma estimativa robusta da pseudoinversa
%% Compara técnicas de identificação:
%1) Estimativa LS via pseudoinversa de Moore-Penrose
h_est = mpInv*y; %use a pseudoinversa calculada anteriormente
%2) Assumindo que inv(X'*X) é alpha*I (onde I é a matriz identidade)
h_est2 = alpha*X'*y; %sob essa premissa, não há necessidade de calcular pinv(X)
%3) Procedimento de busca de pico com índice de pico de h conhecido (hpeakIndex)
z=conv(y,flipud(x)); %implementar correlação cruzada via convolução
[maxOutput, maxIndex] = max(abs(z)); %encontrar o pico da saída (R)
[temp, hpeakIndex] = max(abs(h)); %índice do pico da resposta ao impulso
guessFirstIndex = maxIndex-hpeakIndex+1; %índice para obter a resp. ao impulso
h_est3=alpha*z(guessFirstIndex:guessFirstIndex+length(h)-1);%estimar
%% Resultados:
errors=[h-h_est h-h_est2 h-h_est3]; %erro de estimação para 3 estimativas
h_sqrt_norm=mean(abs(h).^2);
disp(['SNR = ' num2str(SNRdB) ' dB and ' ...
    num2str(inputLength) ' training samples'])
disp(['NMSE: ' ...
    num2str(10*log10(mean(abs(errors).^2)/h_sqrt_norm)) ' (dB)'])
spectralDistort=[ak_spectralDistortion(h,h_est,length(h),10), ...
 ak_spectralDistortion(h,h_est2,length(h),10)... %use 10 dB to get
 ak_spectralDistortion(h,h_est3,length(h),10)]; %distorções na banda passante
disp(['Spectral distortions: ' num2str(spectralDistort) ' (dB)'])