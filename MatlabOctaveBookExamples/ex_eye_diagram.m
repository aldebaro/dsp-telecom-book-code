%Gera um diagrama de olho 4-PAM com pulso como p[n]
N = 100; %Número de símbolos 
a = [-3 -1 1 3]; % Alfabeto de símbolos
ind = floor(4*rand(N,1)) + 1;  %Inteiros entre 1 e 4
pam = a(ind); % Gerar sequência de símbolos 4-PAM
L = 3; % Fator de sobreamostragem
p = ones(1,L); %use um pulso quadrado como pulso formatador
pams = zeros(size(1:L*N)); %pré-aloca espaço em memória
pams(1:L:L*N) = pam; %sequência {a1 0 0 a2 0 0 a3 ...}
xn = filter(p,1,pams); % Filtragem de formatação de pulso
increment = 3*L; %Número de amostras a serem exibidas
firstSample=1; %Primeira amostra a ser exibida
hold on; %Faz os gráficos se sobreporem
lastSample = length(xn) - increment; %Última amostra
abscissa = 0:increment-1; %Criar um eixo x fixo
for i=firstSample:increment:lastSample
    segment = xn(i:i+increment-1) %mostrar valores
    plot(abscissa,segment,'bx-'); %plotar esses valores
    pause %aguardar o usuário observar a formação do diagrama
end 

