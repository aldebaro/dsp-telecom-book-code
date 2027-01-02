N=4; %número de pontos da FFT
X = transpose([-1 -1-j -1 -1+j]); %vetor de transmissão (símbolos QAM)
[Ah, A]=ak_fftmtx(N,1); %matrizes DFT ortonormais, A é a inversa
h = transpose([0.6 0.5 0.3 0]); %resposta ao impulso (de N amostras)
H = circulant(h); %Matriz de canal circulante N x N
D=Ah*H*A; %verificar que a DFT consegue particionar H
maxOutOfDiagonal=max(max(abs(D-diag(diag(D))))) %apenas valores pequenos
eigenvalues=fft(h); %ou, alternativamente, eigenvalues=diag(D)
x = A*X; y = H*x; Y = Ah*y; Xp = Y ./ eigenvalues; %processamento
disp('Compare the received Xp with the transmitted symbols X'); X, Xp