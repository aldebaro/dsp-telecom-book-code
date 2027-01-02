M=8; %ordem de modulação (cardinalidade do conjunto de símbolos)
N=10000; %número de símbolos a serem gerados
L=3; %fator de sobreamostragem
indices=floor(M*rand(1,N))+1; %índices aleatórios de [1, M]
alphabet=[-(M-1):2:M-1]; %símbolos ...,-3,-1,1,3,5,7,...
m=alphabet(indices); %obter N símbolos aleatórios
m_upsampled=zeros(1,N*L); %pré-alocar espaço com zeros
m_upsampled(1:L:end)=m; %símbolos com L-1 zeros intercalados
p=ones(1,L); %pulso formatador com forma de onda quadrada
s=conv(m_upsampled,p); %convolver símbolos com o pulso

