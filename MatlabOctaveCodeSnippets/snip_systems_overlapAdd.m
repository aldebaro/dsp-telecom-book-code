x=1:1000; %sinal de entrada de duração infinita (ou "longo")
h=ones(1,3); %amostras não nulas da resposta ao impulso de comprimento finito
Nh=length(h); %número de amostras não nulas da resposta ao impulso
Nb=5; %comprimento do bloco (segmento)
Nfft=2^nextpow2(Nh+Nb-1); %escolha um tamanho de FFT potência de 2
Nx = length(x); %número de amostras de entrada
H = fft(h,Nfft); %pré-computar a DFT da resposta ao impulso, com preenchimento com zeros (zero-padding)
beginIndex = 1; %inicializar o índice para a primeira amostra do bloco atual
y = zeros(1,Nh+Nx-1); %pré-alocar espaço para a saída da convolução
while beginIndex <= Nx %laço sobre todos os blocos
    endSample = min(beginIndex+Nb-1,Nx);%última amostra do bloco atual
    Xblock = fft(x(beginIndex:endSample),Nfft); %DFT do bloco
    yblock = ifft(Xblock.*H,Nfft); %obter o resultado da convolução circular
    outputIndex  = min(beginIndex+Nfft-1,Nh+Nx-1); %variável auxiliar
    y(beginIndex:outputIndex) = y(beginIndex:outputIndex) + ...
        yblock(1:outputIndex-beginIndex+1); %adicionar resultado parcial
    beginIndex = beginIndex+Nb; %deslocar início do bloco
end
stem(y-conv(x,h)) %comparar o erro com o resultado de conv