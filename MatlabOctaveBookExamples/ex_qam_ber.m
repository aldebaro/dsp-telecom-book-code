%Executar uma simulação baseada em símbolos para M-QAM quadrado
M=16;
snr_dB = linspace(0,16,100); %SNR em dB
const=ak_qamSquareConstellation(M); %constelação
Nsymbols=1e7; %número de símbolos
txIndices = floor(M*rand(1,Nsymbols)); %0 a M-1
symbols = const(txIndices+1); %símbolos transmitidos
snr = 10 .^ (0.1*snr_dB); %SNR linear
signalPower = mean(abs(symbols).^2); %deve usar abs()
%noisePower é a potência do ruído "por dimensão". Para QAM
%N=2 dimensions and the total noise power is 2*noisePower
noisePower=(signalPower ./ snr)/2; %potência do ruído (sigma^2)
V=length(noisePower); %número de pontos na grade
ser = zeros(1,V); %pré-aloca espaço em memória
for i=1:V
    %ruído complexo
    noise = sqrt(noisePower(i)) * randn(size(symbols))+...
        j * sqrt(noisePower(i)) * randn(size(symbols));    
    receivedSymbols = symbols + noise; %AWGN
    decodedSymbolIndices=ak_qamdemod(receivedSymbols,M);
     %estimar SER
    ser(i)=sum(decodedSymbolIndices~=txIndices)/Nsymbols;
end
%comparar com a expressão teórica:
qvalues = ak_qfunc(sqrt(3*snr/(M-1)));
temp = (1-1/sqrt(M))*qvalues;
theoreticalSER = 4*(temp  - temp.^2);
clf, semilogy(snr_dB,ser,snr_dB,theoreticalSER,'--');
xlabel('SNR (dB)'); ylabel('SER'); grid;
legend('Simulated','Theoretical');
