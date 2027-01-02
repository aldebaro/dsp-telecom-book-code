function figs_fskapplication
%Gerar figuras para:
%Script simples para FSK (binário) com demodulação síncrona.
%O bit 0 é representado por f0 Hz e o bit 1 por f1 Hz.

%%%%%%%%%%%%%%%%%%%
%Obter o fluxo de bits de entrada inputBits
%%%%%%%%%%%%%%%%%%%
%use uma imagem binária, com pixels representados por 0 ou 1
inputImage=load('./fsk_data/image.txt');  %carregar imagem do arquivo
inputBits=inputImage(:);   %converter matriz em um vetor coluna

%mostrar a imagem
clf
imagesc(inputImage); title('Original image');
colormap([0 0 0; 1 1 1]);
axis equal
writeEPS('fsk_originalimage');

%exemplo da implementação de V.21 da Texas Instruments
clf
f0 = 980;   %freq. do bit 0
f1 = 1180;   %freq. do bit 1
fsymbol = 300; %100;  %frequência de símbolo, a taxa é R = 1/fsymbol
%(em símbolos/s ou bauds)
Fs = 9600; %8000;   %frequência de amostragem em Hz
isChannelIdeal = 0; %adicionar ruído
plotConstellation(inputBits,f0,f1,fsymbol,Fs,isChannelIdeal)
writeEPS('fsk_nonidealchannel_nonorthogonal');

%exemplo da implementação de V.21 da Texas Instruments
clf
f0 = 980;   %freq. do bit 0
f1 = 1180;   %freq. do bit 1
fsymbol = 300; %100;  %frequência de símbolo, a taxa é R = 1/fsymbol
%(em símbolos/s ou bauds)
Fs = 9600; %8000;   %frequência de amostragem em Hz
isChannelIdeal = 1; %adicionar ruído
plotConstellation(inputBits,f0,f1,fsymbol,Fs,isChannelIdeal)
writeEPS('fsk_idealchannel_nonorthogonal');

%exemplo da implementação de V.21 da Texas Instruments
clf
f0 = 1650;   %freq. do bit 0
f1 = 1850;   %freq. do bit 1
fsymbol = 100;  %frequência de símbolo, a taxa é R = 1/fsymbol
%(em símbolos/s ou bauds)
Fs = 8000;   %frequência de amostragem em Hz
isChannelIdeal = 0; %adicionar ruído
plotConstellation(inputBits,f0,f1,fsymbol,Fs,isChannelIdeal)
writeEPS('fsk_nonidealchannel_orthogonal');

%exemplo da implementação de V.21 da Texas Instruments
clf
f0 = 1650;   %freq. do bit 0
f1 = 1850;   %freq. do bit 1
fsymbol = 100;  %frequência de símbolo, a taxa é R = 1/fsymbol
%(em símbolos/s ou bauds)
Fs = 8000;   %frequência de amostragem em Hz
isChannelIdeal = 1; %adicionar ruído
plotConstellation(inputBits,f0,f1,fsymbol,Fs,isChannelIdeal)
writeEPS('fsk_idealchannel_orthogonal');

end

function plotConstellation(inputBits,f0,f1,fsymbol,Fs,isChannelIdeal)
T_symbolDuration = 1/fsymbol;

%%%%%%%%%%%%%%%%%%%
%Inicializa o transmissor (modulador)
%%%%%%%%%%%%%%%%%%%
T_sample = 1/Fs; %período de amostragem em segundos
t = 0:T_sample:T_symbolDuration-T_sample; %tempo discreto para um símbolo
%criar a forma de onda para cada função de base
basis0 = cos(2*pi*f0*t);
basis1 = cos(2*pi*f1*t);
%normalizar as funções de base pela norma para obter energia unitária
basis0 = basis0 / sqrt(sum(basis0.^2));
basis1 = basis1 / sqrt(sum(basis1.^2));
%organizar as bases como colunas de uma matriz
A=[transpose(basis0) transpose(basis1)];

disp('Power of a basis function');
mean(basis1.^2)

N_samplesPerSymbol = length(basis0); %número de amostras por símbolo, também
%conhecido como fator de "sobreamostragem"
%criar a constelação de símbolos com 2 símbolos
X0 = [1; 0];
X1 = [0; 1];

%%%%%%%%%%%%%%%%%%%
%Modula para transmitir
%%%%%%%%%%%%%%%%%%%
N_symbols = length(inputBits); %número de símbolos (ou bits, pois é binário)
%pré-alocar espaço para toda a duração da mensagem:
x_total=zeros(N_samplesPerSymbol, N_symbols);
for i=1:N_symbols  %i é o i-ésimo símbolo
    if inputBits(i)==1
        X=X1; %transmitir o símbolo correspondente ao bit 1
    else
        X=X0; %transmitir o símbolo correspondente ao bit 0
    end
    x_total(:,i) = A*X; %modular via transformada em bloco
end
%A ideia de usar multiplicação matricial acima é fazer uma conexão
%com transformadas. Alternativamente, pode-se simplesmente fazer o seguinte:
%for i=1:N_symbols  %i is the i-th symbol
%    if inputBits(i)==1
%        x_total(:,i) = basis1;
%    else
%        x_total(:,i) = basis0;
%    end
%end
x_total = x_total(:);  %tornar x_total um vetor coluna (para transmissão)

%%%%%%%%%%%%%%%%%%%
%Transmite o sinal através de um canal ideal
%%%%%%%%%%%%%%%%%%%
%neste caso o canal não altera o sinal de entrada:
if isChannelIdeal == 1
    y_total = x_total; %Received = transmitted
else
    randn('state',0); %definir a semente para repetir o mesmo ruído
    noise = 0.1*randn(size(x_total));
    noisePower = mean(noise.^2)
    signalPower = mean(x_total.^2)
    RSRdB = 10*log10(signalPower/noisePower)
    y_total = x_total + noise; %adicionar ruído gaussiano
end

%%%%%%%%%%%%%%%%%%%
%Inicializa o receptor (demodulador)
%%%%%%%%%%%%%%%%%%%
Ah = A'; %supor que A é unitária e a inversa é a hermitiana

%%%%%%%%%%%%%%%%%%%
%Demodular o sinal recebido
%%%%%%%%%%%%%%%%%%%
%Note que assumimos que as funções de base foram criadas no receptor
%com sincronismo perfeito com o transmissor. Portanto, é um
%recepção "síncrona".
outputBits = zeros(N_symbols,1); %pré-aloca espaço em memória
receivedCoefficients = zeros(2,N_symbols); %pré-aloca espaço em memória
%reorganizar y_total como uma matriz por simplicidade
y=reshape(y_total, N_samplesPerSymbol, N_symbols);

for i=1:N_symbols  %i é o i-ésimo símbolo
    x=y(:,i);
    %demodular via transformada em bloco ("decodificação correlativa")
    X = Ah * x; %calcular o produto interno com cada função de base
    receivedCoefficients(:,i) =X;
    %encontrar o ponto da constelação mais próximo dos coeficientes X:
    distanceToSymbol0 = sqrt(sum( (X-X0).^2 ));
    distanceToSymbol1 = sqrt(sum( (X-X1).^2 ));
    if distanceToSymbol0 < distanceToSymbol1
        outputBits(i) = 0; %o símbolo 0 é o mais próximo
    else
        outputBits(i) = 1; %o símbolo 1 é o mais próximo
    end
end

%%%%%%%%%%%%%%%%%%%
%Avaliação
%%%%%%%%%%%%%%%%%%%
%contar o número de erros:
numErrors = sum(abs(inputBits-outputBits));
BER = 100 * numErrors / length(inputBits);
disp(['BER = ' num2str(BER) ' %']);


%mostrar as constelações
plot(receivedCoefficients(1,:),receivedCoefficients(2,:),'x',...
    'MarkerSize',16); hold on
plot(X0(1),X0(2),'or','MarkerSize',12);
plot(X1(1),X1(2),'or','MarkerSize',12);
title('Transmit ("o") and received ("x") constellations');
xlabel('Coefficient of basis 0 (f0)');
ylabel('Coefficient of basis 1 (f1)');
axis equal
grid
%axis([-0.2 1.2 -0.2 1.2])
end