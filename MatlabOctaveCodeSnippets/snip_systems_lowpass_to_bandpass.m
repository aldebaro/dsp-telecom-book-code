N = 4; %ordem do protótipo (a ordem passa-faixa é 2N = 8)
[B,A] = butter(N,1,'s'); %protótipo com cutoff=1 rad/s
[Bnew,Anew]=lp2bp(B,A,50,30); %converter para cutoff=50 e BW=30 rad/s
freqs(Bnew,Anew) %plotar mag (escala linear) e fase

