N = 5; %ordem do filtro
[B,A] = butter(N,1,'s'); %protótipo com cutoff=1 rad/s
[Bnew,Anew]=lp2lp(B,A,100); %converter para cutoff=100 rad/s
freqs(Bnew,Anew) %plotar mag (escala linear) e fase

