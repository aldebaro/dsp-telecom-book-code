N=3; %número de pontos da FFT
h=[0.9 -0.3 0]; %resposta ao impulso de comprimento N
H=circulant(h); %criar uma matriz circulante
A=ak_fftmtx(N,1); %matriz DFT inversa ortonormal (as bases são colunas)
[V,D]=eig(H); %decomposição em autovalores
A2=[V(:,1) -V(:,3) -V(:,2)]; %reorganizar os autovetores para corresponder à DFT
max(max(abs(A-A2))) %verificar se as matrizes A e A2 são iguais
fft(h)-transpose(diag(D)) %verificar se os autovalores são valores da DFT
