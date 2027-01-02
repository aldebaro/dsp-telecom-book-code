y =[14;50;32767; -32768;14;0]; % exemplo, como vetor coluna
writewav (y ,11025 , ' somename . wav ' , ' 16 r ') % escrever como 16 bits
z = readwav ( ' somename . wav ' , 'r ') ; % evitar normalização
isequal (y , z ) % deve retornar true
% comparar com representação double
yd=double(y); %converter de int16
yd=yd/max(abs(yd)); %normalizar
writewav(yd,11025,'somename.wav','16r') %escrever como 16 bits
z=readwav('somename.wav','r'); %evitar normalização

