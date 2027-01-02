N=256; %número desejado de amostras da janela W
W=rectwin(N); %Janela retangular
W=hamming(N); %Janela de Hamming
W=hanning(N); %Janela de Hann
W=kaiser(N,7.85); %Kaiser com beta=7.85
W=flattopwin(N); %Janela flat top

