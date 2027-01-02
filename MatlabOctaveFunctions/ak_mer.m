function MERdB = ak_mer(referenceSignal, otherSignal)
% function MERdB = ak_mer(referenceSignal, otherSignal)
%Calcula a Razão de Erro de Modulação (MER), que é uma medida de
%a relação sinal-ruído (SNR) em aplicações de modulação digital.
error = referenceSignal - otherSignal;
mse = mean(abs(error).^2);
MERdB = 10*log10(mean(abs(referenceSignal).^2)/mse);
%Ver, por exemplo, http://www.mathworks.com/help/comm/ref/mermeasurement.html