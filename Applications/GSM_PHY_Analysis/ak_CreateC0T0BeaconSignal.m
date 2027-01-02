gsm_set; %definir algumas variáveis
global syncBits %o burst SCH tem uma sequência de treinamento mais longa (64 bits) do que o
global debugWithArtificialFile %usar para depuração com rajadas (bursts) pré-definidas
debugWithArtificialFile = 1;
maxNumOf51Multiframes = 3; %número de multiquadros de 51 quadros
showPlots=1; %use 1 para mostrar gráficos intermediários
outputFileName='./GSMSignalFiles/beacon.cfile';
samplesPerBurst=156.25*4; %625 = 156.25 bits/burst e sobreamostragem = 4 (assumido aqui)
guardPeriodLengthMinus2bits=6.25*4; %25 = Quando a sobreamostragem é 4, as funções moduladoras retornam I e Q com
%600 amostras, o que corresponde a 150 bits, e não 148 bits para o
%burst. Então, o período de guarda de 8.25 bits tem apenas 6.25 bits aqui
guardPeriod=zeros(1,guardPeriodLengthMinus2bits); %25 amostras para sobreamostragem = 4

x=[]; %inicializar o array de sinal
frameNumber=0;
for multiframeNumber=1:maxNumOf51Multiframes
    for block=1:5
        %primeiro gerar os dados para o time-slot específico TS0 e
        %para os outros slots TS1 a TS7
        %% Adicionar FB
        %os três bits de cauda antes dos 142 zeros também são zero
        %portanto, há 3 + 142 + 3 zeros no total. 
        %Assumindo os 3 bits de cauda (tail bits) e OSR=4, a primeira amostra
        %dos 142 bits no FB é a amostra 13, e com OSR=1,
        %é a amostra 4
        [fb_tx_burst, I , Q] = gsm_mod_fb(Tb,OSR,BT);
        x=[x I+1j*Q guardPeriod];
        
        numberOfBursts=7; %gerar dados para intervalos de tempo (time-slots) diferentes de TS0
        [signal,nb_tx_burst]=ak_generateNormalBursts(numberOfBursts,guardPeriod);
        x=[x signal]; %o sinal tem 4375 amostras = 7 * 625
        frameNumber=frameNumber+1;
        
        %% Adicionar SB
        %O primeiro SB começa
        %na amostra 5001 = 8 * 625 + 1 amostras. Há 3 de cauda e 39
        %bits de informação antes do início da sequência de treinamento SB,
        %que corresponde a 42*OSR=168 amostras. Portanto,
        %a sequência de treinamento começa na amostra 5169.
        BSIC=[1 0 0 0 0 0];
        %19 bits são usados para identificar o número do quadro (FN) da seguinte forma:
        %=> 11 bits identificam o superquadro dentro do hiperquadro (1 hiperquadro = 2048 superquadros)
        %=> 5 bits especificam o multiquadro dentro do superquadro (1 superquadro = 26 multiquadros de controle)
        %=> 3 bits identificam o bloco de controle dentro do multiquadro de controle (1 multiquadro de controle = 5 blocos de controle)
        %T1   = [ rx_block(24) rx_block(9:16) rx_block(1:2)] * [1 2 4 8 16 32 64 128 256 512 1024]';
        %T2   = rx_block(19:23) * [1 2 4 8 16]';
        %T3M   = [ rx_block(25) rx_block(17:18)] * [1 2 4]';
        data=zeros(1,25);
        data(3:8)=BSIC;
        data(25)=1;
        data(17)=1;
        data(18)=1;
        tx_data = ak_encodeSB(data);
        [sb_tx_burst, I, Q] = gsm_mod_sb(Tb,OSR,BT,tx_data,syncBits); %modular um burst
        x=[x I+1j*Q guardPeriod];
        numberOfBursts=7; %gerar dados para intervalos de tempo (time-slots) diferentes de TS0
        signal=ak_generateNormalBursts(numberOfBursts,guardPeriod);
        x=[x signal];
        
        frameNumber=frameNumber+1;
        
        %% Adicionar BCCH ou CCCH (8 quadros que ocorrem após o SB)
        numberOfBursts=8; %gerar dados para intervalos de tempo (time-slots) diferentes de TS0
        %multiplicar por 8 para levar em conta outros slots de tempo:
        signal=ak_generateNormalBursts(8*numberOfBursts,guardPeriod);
        x=[x signal];
        frameNumber=frameNumber+numberOfBursts;
    end
    %adicionar idle (apenas zeros) no último quadro do multiquadro de 51 quadros
    %isso causa transição abrupta e vazamento espectral. Um profissional
    %implementação faria modulação com transição suave
    %e potência decaindo como uma rampa
    x=[x zeros(1,samplesPerBurst)];
    numberOfBursts=7; %gerar dados para intervalos de tempo (time-slots) diferentes de TS0
    signal=ak_generateNormalBursts(numberOfBursts,guardPeriod);
    x=[x signal];
    frameNumber=frameNumber+1;
end

write_complex_binary(outputFileName, x);
disp(['Wrote ' outputFileName])