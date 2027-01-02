M=8; %ordem de modulação
N=10000; %número de símbolos a serem gerados
indices=floor(M*rand(1,N))+1; %índices aleatórios de [1, M]
alphabet=[-(M-1):2:(M-1)]; %símbolos ...,-3,-1,1,3,5,7,...
m=alphabet(indices); %obter N símbolos aleatórios

