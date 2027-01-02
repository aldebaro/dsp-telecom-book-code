%Executar uma simulação baseada em símbolos para PAM / PSK binário
d=20; %Distância entre símbolos
A=d/2; %Amplitude A=d/2 Volts
R = 200; %taxa em bps
Fs = R; %taxa de amostragem em Hz
Nbits = 1e6; %Número de bits transmitidos
bits = rand(1,Nbits)>0.5; %bits (0 ou 1)
symbols = A*2*(bits-0.5); %símbolos (-A ou A)
ebN0_dB = linspace(0,10,100); %Eb/N0 em dB
ebN0 = 10 .^ (0.1*ebN0_dB); %Eb/N0 linear
Eb = A^2/R; %energia por bit, ou Eb=mean(symbols.^2)/R
N0 = Eb ./ ebN0; %PSD unilateral do AWGN
noisePower = N0*Fs/2; %potência do ruído (sigma^2)
V=length(noisePower); %número de pontos na grade
ber = zeros(1,V); %pré-aloca espaço em memória
for i=1:V
    %gerar ruído
    noise = sqrt(noisePower(i)) * randn(size(symbols));    
    receivedSymbols = symbols + noise; %AWGN
    %recuperar bits usando limiar ML igual a 0
    decodedBits = receivedSymbols > 0;
    ber(i) = sum(decodedBits ~= bits)/Nbits; %estimar BER
end
%comparar com a expressão teórica:
theoreticalBER = ak_qfunc(sqrt(2*ebN0));
clf,semilogy(ebN0_dB,ber,ebN0_dB,theoreticalBER,'--');
xlabel('E_b / N_0 (dB)'); ylabel('BER'); grid;
legend('Simulated','Theoretical');

