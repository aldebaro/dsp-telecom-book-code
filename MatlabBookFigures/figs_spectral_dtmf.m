%Detecção de Sinais Dual-Tone Multi-Frequency (DTMF)
%Baseado em
%De http://www.mathworks.com/products/demos/signaltlbx/dtmf/dtmfdemo.html
%Copyright 1988-2004 The MathWorks, Inc.
%A sinalização Dual-tone Multi-Frequency (DTMF) é a base para o controle de comunicações de voz e é amplamente utilizada mundialmente na telefonia moderna para discar números e configurar centrais telefônicas. Também é usada em sistemas como correio de voz, correio eletrônico e banco por telefone.
%Um sinal DTMF consiste na soma de duas senoides - ou tons - com frequências obtidas de dois grupos mutuamente exclusivos. Essas frequências foram escolhidas para evitar que quaisquer harmônicos sejam detectados incorretamente pelo receptor como outra frequência DTMF. Cada par de tons contém uma frequência do grupo baixo (697 Hz, 770 Hz, 852 Hz, 941 Hz) e uma frequência do grupo alto (1209 Hz, 1336 Hz, 1477Hz) e representa um símbolo único. As frequências alocadas às teclas do teclado telefônico são mostradas abaixo:
%
%                        1209 Hz   1336 Hz   1477 Hz
%                       _ _ _ _ _ _ _ _ _ _ _ _ _ _ _
%                      |         |         |
%                      |         |   ABC   |   DEF   |
%               697 Hz  |    1    |    2    |    3    |
%                       |_ _ _ _ __ _ _ _ __ _ _ _ _
%                       |         |         |
%                       |   GHI   |   JKL   |   MNO   |
%               770 Hz  |    4    |    5    |    6    |
%                       |_ _ _ _ __ _ _ _ __ _ _ _ _
%                       |         |         |
%                       |   PRS   |   TUV   |   WXY   |
%               852 Hz  |    7    |    8    |    9    |
%                       |_ _ _ _ __ _ _ _ __ _ _ _ _
%                       |         |         |
%                       |         |         |         |
%               941 Hz  |    *    |    0    |    #    |
%                       |_ _ _ _ __ _ _ _ __ _ _ _ _
% Primeiro, vamos gerar os doze pares de frequências
symbol = {'1','2','3','4','5','6','7','8','9','*','0','#'};
lfg = [697 770 852 941]; % Grupo de baixa frequência
hfg = [1209 1336 1477];  % Grupo de alta frequência
f  = [];
for c=1:4,
    for r=1:3,
        f = [ f [lfg(c);hfg(r)] ];
    end
end
%Em seguida, vamos gerar e visualizar os tons DTMF
Fs  = 8000;       % Frequência de amostragem de 8 kHz
N = 800;          % Tons de 100 ms (o padrão da ITU permite duração tão curta quanto 40 ms)
t   = (0:N-1)/Fs; % 800 amostras em Fs
pit = 2*pi*t;

tones = zeros(N,size(f,2));
for toneChoice=1:12,
    % Gerar tom
    tones(:,toneChoice) = sum(sin(f(:,toneChoice)*pit))';
end

if 0
    % Plotar todos os tons
    for toneChoice=1:12,
        subplot(4,3,toneChoice),plot(t*1e3,tones(:,toneChoice));
        title(['Symbol "', symbol{toneChoice},'": [',num2str(f(1,toneChoice)),',',num2str(f(2,toneChoice)),']'])
        set(gca, 'Xlim', [0 25]);
        ylabel('Amplitude');
        if toneChoice>9, xlabel('Time (ms)'); end
    end
    set(gcf, 'Color', [1 1 1], 'Position', [1 1 1280 1024])
    annotation(gcf,'textbox', 'Position',[0.38 0.96 0.45 0.026],...
        'EdgeColor',[1 1 1],...
        'String', '\bf Time response of each tone of the telephone pad', ...
        'FitHeightToText','on');
end

%Vamos reproduzir os tons do número de telefone 508 647 7000, por exemplo. Observe que o símbolo "0" corresponde ao 11º tom.
if 0
    for i=[5 11 8 6 4 7 7 11 11 11],
        p = audioplayer(tones(:,i),Fs);
        play(p)
        pause(0.3)
    end
end

%Observe que o símbolo "0" corresponde ao 11º tom.
%phoneNumber = [9,1,3,2,11,1,7,6,7,4]; %Number 91 3201-7674
phoneNumber = [1,2,3,4,5,6,7,8,9,10,11,12]; %Todos os 12 símbolos em sequência
dtmfSignal = zeros(N*length(phoneNumber),1);
for i=1:length(phoneNumber)
    firstSample = ((i-1)*N)+1;
    lastSample = firstSample+N-1;
    dtmfSignal(firstSample:lastSample)=tones(:,phoneNumber(i));
end

%% Figura do livro [dtmf_spectrogram]: Todos os doze símbolos DTMF, cada um formado pela soma de uma de baixa-
%  componente de frequência (697, 770, 852 ou 941 Hz) e um componente de alta frequência (1209, 1336 ou
%  1477 Hz).
clf
filterBWInHz=40; %largura de banda equivalente da FFT em Hz
samplingFrequency=8000; %frequência de amostragem em Hz
windowShiftInms=1; %deslocamento da janela em milissegundos
thresholdIndB=40; %descarta valores de baixa potência abaixo dele
ak_specgram(dtmfSignal,samplingFrequency,filterBWInHz,windowShiftInms,thresholdIndB)
set(gca,'ytick',[lfg,hfg])
grid
myaxis=axis;
myaxis(3)=520; myaxis(4)=1640;
axis(myaxis)
colorbar

if 0 %caso se queira salvar o sinal (sem espaços de silêncio entre os tons)
    normalizedSignal = dtmfSignal/max(abs(dtmfSignal)); %força para a faixa [-1, 1]
    normalizedSignal = (2^15 - 1)*normalizedSignal; %força para a faixa [-32767, 32767]
    audiowrite('dtmf_tones.wav',int16(normalizedSignal),samplingFrequency)
end

writeEPS('dtmf_spectrogram','font12Only');


phoneNumber = [3,2,11,1,7,6,7,4]; %Número 3201-7674
dtmfSignal = zeros(N*length(phoneNumber),1);
for i=1:length(phoneNumber)
    firstSample = ((i-1)*N)+1;
    lastSample = firstSample+N-1;
    dtmfSignal(firstSample:lastSample)=tones(:,phoneNumber(i));
end
%% Figura do livro [dtmf_spectrogram_exercise]: Oito símbolos DTMF, cada um com duração de 100 ms.
clf
ak_specgram(dtmfSignal,samplingFrequency,filterBWInHz,windowShiftInms,thresholdIndB)
set(gca,'ytick',[lfg,hfg])
grid
myaxis=axis;
myaxis(3)=520; myaxis(4)=1640;
axis(myaxis)
colorbar
writeEPS('dtmf_spectrogram_exercise','font12Only');
