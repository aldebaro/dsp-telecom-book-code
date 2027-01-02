fs=22050; %frequência de amostragem
r = audiorecorder(fs, 16, 1);%criar objeto audiorecorder
recordblocking(r,5);%gravar 5 s e armazenar dentro do objeto r
y = getaudiodata(r,'int16'); %recuperar amostras como int16
x = double(y); %converter de int16 para double
soundsc(x,fs); %reproduz na frequência de amostragem
soundsc(x,round(fs/2));%reproduz na metade da freq. de amostragem
soundsc(x,2*fs); %reproduz no dobro da frequência de amostragem
w=x(1:2:end); %manter apenas metade das amostras
soundsc(w,fs); %reproduz na frequência de amostragem original
z=zeros(2*length(x),1); %vetor com o dobro do tamanho de x
z(1:2:end)=x;%copiar x nos elementos ímpares de z (os pares são 0)
soundsc(z,fs); %reproduz na frequência de amostragem original

