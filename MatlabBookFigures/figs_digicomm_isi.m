function figs_digicomm_isi
% Nota: compensatingFIRChannel, compensatingButterworthChannel,
% groupDelayLinearPhase e groupDelayNonLinearPhase foram movidos para
% figs_systems_linearphase.m (Capítulo 3 do Livro de DSP, fase linear/não linear).

clf
exampleOfISIForSimpleFilter;

matchedFilterWithISI

end

function matchedFilterWithISI
close all, clear all
%mostrar detalhes da operação do MF
randn('state',0); rand('state',0); %reiniciar ambos os geradores
numberOfSymbols=10; %número de símbolos a serem transmitidos
M = 4; %ordem de modulação (número de símbolos)
noisePower=0; %potência do ruído
oversampling=8; %fator de sobreamostragem
p = ones(1,oversampling); %pulso formatador
Ep = sum(p.^2); %energia do pulso, necessária para normalizar em Rx
h_mf = fliplr(p); %resposta ao impulso do filtro casado (MF)
constellation=[-3 -1 1 3]; %Constelação 4-PAM com energia 5
symbolIndicesTx = floor(4*rand(1,numberOfSymbols)); %índices aleatórios
transmittedSymbols=constellation(symbolIndicesTx+1); %símbolos
s = zeros(1,oversampling*numberOfSymbols); %pré-aloca espaço em memória
s(1:oversampling:end) = transmittedSymbols; %obter s sobreamostrado
s = filter(p,1,s); %Sinal PAM
n = sqrt(noisePower)*randn(size(s)); %Ruído gaussiano
%canal com ISI
befor=sum(s.^2)
h=[2 -1];
%[B,A]=butter(3,0.1);
Eh = sum(h.^2);
r = filter(h,1,s);
after=sum(r.^2)
r = r + n; %adicionar ruído
rfiltered = filter(h_mf,1,r); %operação de filtragem casada
rfiltered = rfiltered/Ep/sum(h); %normalizar (os símbolos são multiplicados por p[n] duas vezes)
initialSample = oversampling; %obter a saída da convolução após um período de símbolo
receivedSymbols=rfiltered(oversampling:oversampling:end); %amostrar a saída do MF
symbolIndicesRx = pamdemod(receivedSymbols, M); %demodular símbolos ruidosos
SER=sum(symbolIndicesTx ~= symbolIndicesRx)/numberOfSymbols %Pe
clf; stem(rfiltered); hold; stem(s,'rx')
sampleInstants=[initialSample:oversampling:length(rfiltered)];
stem(sampleInstants,rfiltered(sampleInstants),'k+','markersize',14)
xlabel('n'); ylabel('amplitudes');
legend('MF output','Tx signal','MF sampling'); grid
%stem(n,'g')
SNRdB=10*log10(mean(s.^2)/mean(n.^2));
disp(['SNR at the input of the matched filter: ' num2str(SNRdB) ' dB'])
hold off

end

%Exemplo de ISI
function exampleOfISIForSimpleFilter
h=[1 -0.5]; %exemplo de um canal dispersivo
epsName = 'exampleOfISI';
symbols = [1 -1 1 1 -1 -1]; %símbolos binários
L = 4; %sobreamostragem
N = L * length(symbols); %número de amostras
x=zeros(N,1); %alocar espaço
x(1:L:end) = symbols; %criar sinal superamostrado
p=ones(1,L); %pulso formatador
x=filter(p,1,x); %convolver p e x
y=filter(h,1,x); %passa x pelo canal
myAxis = [0 N -1.5 1.5];
subplot(311), stem(0:N-1,x), axis(myAxis), ylabel('x[n]')
subplot(312), stem(0:N,0.5*[0; x]), axis(myAxis),  ylabel('0.5 x[n-1]')
subplot(313), stem(0:N-1,y), axis(myAxis),  ylabel('y[n]')
xlabel('n');
writeEPS(epsName);
end