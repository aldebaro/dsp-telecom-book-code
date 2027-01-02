%Executar uma simulação baseada em símbolos para PAM / PSK binário
d=20; %Distância entre símbolos
A=d/2; %Amplitude A=d/2 Volts
Nbits = 1000; %Número de bits transmitidos
bits = rand(1,Nbits)>0.5; %bits (0 ou 1)
symbols = A*2*(bits-0.5); %símbolos (-A ou A)
snr_dB = linspace(0,10,100); %SNR em dB
snr = 10 .^ (0.1*snr_dB); %SNR linear
noisePower = A^2 ./ snr; %potência do ruído (sigma^2)
V=length(noisePower); %número de pontos na grade
ber = zeros(1,V); %pré-aloca espaço em memória
for i=1:V
    %gerar ruído
    noise = sqrt(noisePower(i)) * randn(size(symbols));
    %AWGN
    receivedSymbols = symbols + noise;
    %recuperar bits usando limiar ML igual a 0
    decodedBits = receivedSymbols > 0;
    ber(i) = sum(decodedBits ~= bits)/Nbits; %estimar BER
end
%comparar com a expressão teórica:
if 1 %primeira opção
    theoreticalBER = ak_qfunc(d ./ (2*sqrt(noisePower)) );
else %segunda opção
    theoreticalBER = ak_qfunc(sqrt(snr));
end
clf, semilogy(snr_dB,ber,snr_dB,theoreticalBER,'--');
xlabel('SNR (dB)'); ylabel('BER'); grid;
legend('Simulated','Theoretical');
