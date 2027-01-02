%Exemplo PAM: transmissão usando conversão ascendente de frequência
%%%%%%%%% Parâmetros a serem alterados / ajustados %%%%%%%%%
M = 8; %número de símbolos da constel., b=log2(M) bits/símbolo
Fs = 20000; %frequência de amostragem, Hz
L = 80; %fator de sobreamostragem. Assumido como um número par
S = 100; %número de símbolos a serem transmitidos
channelNumber = 1; %escolha o canal, de 0 a 3 (2 é o mais difícil)
showPlots = 1; %se 1, alguns gráficos são mostrados
Nequ = 40; %ordem do filtro equalizador
verify_ISI_atTx = 1; %verificar ou não ISI no transmissor
useCorrelationForSync=1; %usar correlação cruzada para sincronismo?
%%%%%%%%% Parâmetros fixos, não há necessidade de alterar %%%%%%%%%
Fc1 = 3000; %canal passa-faixa, frequência inferior da banda passante
Fc2 = 3800; %canal passa-faixa, frequência superior da banda passante
BW = Fc2 - Fc1; %largura de banda aproximada do canal
Fc = (Fc1 + BW/2); %frequência da portadora (Hz)
wc = 2*pi*Fc / Fs; %converter de W em rad/s para w em rad
%tornar todos os canais de fase mínima para simplificar a equalização
ak_getChannel; %invocar o script para obter o canal
B_channel = ak_forceStableMinimumPhase(B_channel,0.1);
h=impz(B_channel,A_channel,400); %h[n] com 400 amostras
h_equalizer=impz(A_channel,B_channel,Nequ+1); %equalizador
p = transpose(fir1(L,(BW/20)/Fs)); %projeto do pulso formatador (filtro FIR)
%garantir que a amostra correspondente ao cursor seja 1
cursorIndex=round((length(p)+1)/2); %assume que length(p) é ímpar
delayInSamples = cursorIndex; %o atraso do filtro é igual ao cursor
scalingFactor = 1/p(cursorIndex); %encontrar o fator de escala...
p = p * scalingFactor; %para fazer p(cursorIndex) = 1
%gerar símbolos PAM em banda base e sinal transmitido
constellat=-(M-1):2:M-1; %Constelação PAM
ind=floor(M*rand(S,1)); %índices aleatórios de 0 a M-1
pamSymbols=transpose(constellat(ind+1)); %sequência de símbolos aleatórios
x=zeros(S*L,1); %pré-aloca espaço em memória
x(1:L:end)=pamSymbols; %completar operação de upsampling
xp=conv(x,p); %Sinal PAM em banda base
if verify_ISI_atTx == 1 %verificar ISI no transmissor
    zz=xp(delayInSamples:L:end);
    disp(['Power of ISI at Tx (should be zero) = ' ...
        num2str(mean((zz(1:S)-pamSymbols).^2)) ' Watts'])
end
%Conversão ascendente de frequência: modular PAM em banda base para wc
filterOrder=transpose(0:length(xp)-1); %eixo do "tempo", como vetor coluna
carrier = cos(wc*filterOrder); %gerar portadora no transmissor
s = xp .* carrier; %sinal transmitido
%Processar o sinal através do canal
z=conv(s,h); %note que z é mais longo que s
%estimar o atraso do canal dentro da banda passante:
%[groupDelay,f]=grpdelay(h,1,linspace(Fc1,Fc2,50),Fs)%wrong in Octave
%[groupDelay,w]=grpdelay(h,1,(2*pi/Fs)*linspace(Fc1,Fc2,50),2*pi);
[groupDelay,w]=grpdelay(h,1,500);
wminNdx=find(w >= (2*pi*Fc1)/Fs,1,'first'); %índices para a banda passante
wmaxNdx=find(w <= (2*pi*Fc2)/Fs,1,'last');
channelDelayInSamples=round(mean(groupDelay(wminNdx:wmaxNdx))); %média
delayInSamples=delayInSamples+channelDelayInSamples;
%gerar AWGN com a potência desejada
SNRdB = 50; %relação sinal-ruído desejada em dB
SNR=10^(0.1*SNRdB); %SNR em escala linear
powerRxSignal = mean(abs(z).^2); %potência do sinal no receptor
noisePower = powerRxSignal/SNR %potência do ruído
r = z + sqrt(noisePower)*randn(size(z)); %adicionar ruído
r = conv(r,h_equalizer);%equalização (pode-se eventualmente desabilitá-la)
%o comando abaixo não funcionou no Octave:
[groupDelay,f]=grpdelay(h_equalizer,1,linspace(Fc1,Fc2,50),Fs);
[groupDelay,w]=grpdelay(h_equalizer,1,500); %primeiro, obter para toda a faixa
wminNdx=find(w >= (2*pi*Fc1)/Fs,1,'first'); %índices para a banda passante
wmaxNdx=find(w <= (2*pi*Fc2)/Fs,1,'last'); %agora apenas para a banda passante:
equalizerDelayInSamples=round(mean(groupDelay(wminNdx:wmaxNdx)))
delayInSamples = delayInSamples + equalizerDelayInSamples;
%regenerar a portadora no receptor
filterOrder=transpose(0:length(r)-1); %eixo do "tempo", como vetor coluna
carrier = cos(wc*filterOrder); %criar portadora
r2 = r .* carrier; %r2 tem imagens em DC e no dobro de wc
%projetar filtro do receptor para eliminar imagens:
%Obs: no MATLAB, firpmord permite especificar a atenuação, por exemplo
%filtro passa-baixas de ordem n=292 (atenuação 0.01):
% [n,fo,mo,w]=firpmord([BW/3 BW/2],[1 0],[0.01 0.01],Fs);
%ou passa-baixas de ordem n=489 (atenuação 0.001) na banda de rejeição:
% [n,fo,mo,w]=firpmord([BW/3 BW/2],[1 0],[0.001 0.001],Fs);
% p_rx = firpm(n,fo,mo,w); %then design the filter with given order
%Em vez de firpm, use firls, suportado tanto pelo Octave quanto pelo Matlab
filterOrder=489; %ordem do filtro
p_rx = firls(filterOrder,[0 BW/Fs BW/Fs 1],[1 1 0 0]); %projetar filtro
disp(['Receiver filter has order = ' num2str(filterOrder)])
xphat = conv(r2,p_rx); %filtrar o sinal recebido
delayInSamples=delayInSamples+round((length(p_rx)-1)/2);
if useCorrelationForSync==1 %use xcorr ou atraso estimado
    [R,lags]=xcorr(xp,xphat,10*delayInSamples);
    maxLag=find(abs(R)==max(abs(R)),1,'first');
    firstSymSample = abs(lags(maxLag)) + round(L/2);
else %simplesmente usar o atraso estimado
    firstSymSample = delayInSamples;
end
pamSymbolsRx=xphat(firstSymSample:L:end); %extrair símbolos
pamSymbolsRx=pamSymbolsRx(1:S); %eliminar a cauda
%normalizar a constelação recebida
txConstellationPower = mean(constellat.^2);
rxConstellationPower = mean(pamSymbolsRx.^2);
pamSymbolsRx = pamSymbolsRx * ...
    sqrt(txConstellationPower/rxConstellationPower);
[chunksRx,r_hat]=ak_pamdemod(pamSymbolsRx,M);%demodulação
SER = 100*sum(pamSymbols ~= r_hat)/S %estimar SER
symError=pamSymbols-pamSymbolsRx;%calcular o erro do sinal
SNRrx_before_detection = 10*log10(mean(pamSymbols.^2)/...
    mean(symError.^2)) %SNR antes da detecção
symError = pamSymbols - r_hat; %após a detecção
SNRrx_after_detection = 10*log10(mean(pamSymbols.^2)/...
    mean(symError.^2))
Rsym = Fs/L; %taxa de símbolos (em bauds)
Rbps = Rsym * log2(M); %taxa de bits (em bps)
disp(['Rate = ' num2str(Rbps) ' bps']) %mostrar taxa
if (showPlots==1) figs_pamSimple; end %mostrar gráficos