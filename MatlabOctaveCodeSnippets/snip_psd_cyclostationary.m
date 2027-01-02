numberOfSymbols = 1000;   %número de símbolos a serem transmitidos
Fc = 1000; %frequência da portadora (Hz)
Fs = 8000; %frequência de amostragem (Hz)
df = 80;   %resolução em frequência (ver [Gardner, 1991])
dalpha = 20; %resolução em frequência cíclica
L = 12;  %fator de sobreamostragem
b=4; %número de bits por símbolo
pulseOption=2; %Escolhe uma opção de pulso option=1 ou 2
%% Gerar sinal PAM
Rsym = Fs/L; %taxa de símbolos (bauds)
M=2^b; %ordem da constelação
symbolIndicesTx = floor(M*rand(1,numberOfSymbols)); %símbolos aleatórios
constellation = pammod(0:M-1, M); %Constelação PAM
symbols = pammod(symbolIndicesTx,M); %obter símbolos PAM a partir dos índices
%converter símbolos em uma forma de onda.
switch pulseOption
    case 1
        p = ones(1,L); %definir um pulso formatador retangular simples
    case 2
        r = 0.5; % Fator de roll-off
        delay = 3; %atraso de grupo em símbolos (a Rsym)
        p = ak_rcosine(Rsym,Fs,'fir/normal',r,delay);
end
p = p / (mean(p.^2)); %garantir que o pulso tenha potência unitária
signal = zeros(1,numberOfSymbols*L); %pré-aloca espaço em memória
signal(1:L:end) = symbols; %organizar os símbolos
signal = filter(p,1,signal); %filtragem de formatação de pulso
wc=2*pi*Fc; %frequência da portadora em rad/s
x = real(signal.*exp(1j*wc*(0:length(signal)-1)*(1/Fs)));
%%Análise cicloestacionária
[Sx, alphao, fo] = autofam(x,Fs,df,dalpha); %estimar a SCD
cyclicProfile = max(Sx,[],1); %estimar o perfil cíclico
figure(1), plot(alphao,cyclicProfile/max(cyclicProfile));
if 0
    %comparar com commP25ssca do Matlab (não disponível no Octave)
    [Sx2,alphao2,fo2] = commP25ssca(x',Fs,df,dalpha);
    cyclicProfile2 = max(Sx2,[],1); %estimar o perfil cíclico
    hold on;
    plot(alphao2,cyclicProfile2/max(cyclicProfile2),'r');
    hold off
    figure(2); mesh (alphao, fo, Sx, 'EdgeColor', 'interp') ;
    figure(3); mesh (alphao2, fo2, Sx2, 'EdgeColor', 'interp') ;
end