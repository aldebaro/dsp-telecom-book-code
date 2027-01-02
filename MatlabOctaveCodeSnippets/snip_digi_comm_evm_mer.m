M=64; %ordem de modulação
constellation=ak_qamSquareConstellation(M); %Constelação QAM
Ec=mean(abs(constellation).^2); %energia média da constelação
N=10000; %número de símbolos aleatórios
SNRdB=8; %SNR desejada em dB
noisePower=Ec/(10^(0.1*SNRdB));%potência total de ruído, metade por dimensão
indicesTx=ceil(M*rand(1,N)); %índices, verifique com: hist(indices,M)
transmitSymbols=constellation(indicesTx); %corrigir símbolos
noise=sqrt(noisePower/2)*(randn(1,N)+1j*randn(1,N)); %ruído (complexo)
receiveSymbols=transmitSymbols+noise; %canal AWGN baseado em símbolos
%% 1ª opção) Usando os símbolos transmitidos corretos como referência
evm=ak_evm(transmitSymbols, receiveSymbols); %estimar EVM RMS (%)
mer=ak_mer(transmitSymbols, receiveSymbols); %estimar MER (dB)
mer2=10*log10(1/(evm/100)^2); %MER calculado a partir do EVM
disp(['EVM=' num2str(evm) '%, MER=' num2str(mer) ' dB (correct)'])
%% 2ª opção) Usando os símbolos transmitidos estimados como referência
[indicesRx, estimatedSymbols]=ak_qamdemod(receiveSymbols,M);
evm_est=ak_evm(estimatedSymbols, receiveSymbols); %EVM RMS estim. (%)
mer_est=ak_mer(estimatedSymbols, receiveSymbols); %estimar MER (dB)
disp(['EVM=' num2str(evm_est) '%, MER=' num2str(mer_est) ' dB'])
%% Outras figuras de mérito
snr=10*log10(mean(abs(transmitSymbols).^2)/mean(abs(noise).^2)); %SNR
ser=sum(indicesRx+1 ~= indicesTx)/length(indicesTx); %estimar SER
disp(['SNR=' num2str(snr) ' dB, SER=' num2str(ser) '%'])
plot(real(receiveSymbols),imag(receiveSymbols),'x'), hold on
plot(real(constellation),imag(constellation),'or')