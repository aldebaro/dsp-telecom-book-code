%Executar uma simulação baseada em símbolos para M-QAM quadrado
M=16; %número de símbolos
ebN0_dB = linspace(0,14,20); %SNR em dB
Nsymbols=1e5; %número de símbolos
b=log2(M); %número de bits por símbolo
const=ak_qamSquareConstellation(M); %constelação
Rsym = 400; %taxa de símbolos (bauds)
R = Rsym*b; %taxa em bps
Fs = Rsym; %taxa de amostragem em Hz
Nbits = Nsymbols*log2(M); %Número de bits transmitidos
txIndices = floor(M*rand(1,Nsymbols)); %0 a M-1
symbols = const(txIndices+1);
ebN0 = 10 .^ (0.1*ebN0_dB); %Eb/N0 linear
snr = ebN0 * R / Fs; %SNR linear
Eb=mean(abs(symbols).^2)/R; %energia por bit, observe abs(.)
N0 = Eb ./ ebN0; %PSD unilateral do AWGN
%noisePower é a potência do ruído "por dimensão". Para QAM
%N=2 dimensions and the total noise power is 2*noisePower
noisePower = (N0*Fs)/2; %potência do ruído (sigma^2)
V=length(noisePower); %número de pontos na grade
ser = zeros(1,V); %pré-aloca espaço em memória
for i=1:V
    %gerar ruído complexo
    noise = sqrt(noisePower(i)) * randn(size(symbols))+...
        j * sqrt(noisePower(i)) * randn(size(symbols));
    %AWGN
    receivedSymbols = symbols + noise;
    decodedSymbolIndices=ak_qamdemod(receivedSymbols,M);
     %estimar SER
    ser(i)=sum(decodedSymbolIndices~=txIndices)/Nsymbols;
end
%comparar com a expressão teórica:
qvalues = ak_qfunc(sqrt(3*snr/(M-1)));
temp = (1-1/sqrt(M))*qvalues;
theoreticalSER = 4*(temp  - temp.^2);
clf,semilogy(ebN0_dB,ser,'x',ebN0_dB,theoreticalSER,'--');
xlabel('E_b / N_0 (dB)'); ylabel('SER'); grid;

%usando Matlab:
[berm, serm] = berawgn(ebN0_dB, 'QAM', M);
hold on
semilogy(ebN0_dB,serm,'or');

legend('Simulated','Theoretical','Matlab theo');
