r=audiorecorder(11025,16,1); %criar objeto audiorecorder
recordblocking(r,5); %gravar 5 segundos e armazenar dentro de r
play(r) %reproduzir o som
y = getaudiodata(r, 'int16'); %extrair amostras como int16
plot(y); %mostrar o gráfico

