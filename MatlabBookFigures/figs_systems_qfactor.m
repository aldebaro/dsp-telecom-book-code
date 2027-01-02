%% Figura do livro [qfactor_resonator]: Magnitudes das respostas em frequência para dois ressonadores com $H(s)$
%  como na Eq. resonator. O gráfico superior corresponde aos polos $p=-300 \pm j4000$ com $Q\approx 6.6854$
%  e $|H(\aw)|_{\aw=4000}=16.52$ dB. O gráfico inferior corresponde a $p=-3 \pm j4000$ com
%  $Q\approx 666.67$ e $|H(\aw)|_{\aw=4000}=56.48$ dB. As duas dicas de dados (data tips) indicam aproximadamente
%  Frequências de 3 dB.
close all
clf
p1=-300+j*4000; p2=-300-j*4000; %definir um polo e seu conjugado complexo
A=poly([p1 p2]); %convertê-lo em um polinômio A(s)
Q=sqrt(A(3)) / A(2) %encontrar o fator Q deste par de polos
Q=abs(p1) / (2*(-real(p1))) %cálculo alternativo de Q

BW=4000/Q;
w1=3678;
w2=w1+BW;
Q2=4000/(w2-w1)

w = sort([w1 w2 4000 linspace(2000, 8000, 200)]);
ndxW1 = find(w==w1);
ndxW2 = find(w==w2);
ndxW3 = find(w==4000);
[H,w]=freqs(A(3),A,w);
subplot(211)
hdBplot = plot(w,20*log10(abs(H)))
ylabel('|H(\omega)| (dB)');
%xlabel('frequency (rad/s)');
%makedatatip(hdBplot,[ndxW1 ndxW2 ndxW3])
grid
makedatatip(hdBplot,[ndxW2])

[H2,w]=freqs(A(3),A,[0 4000]), 20*log10(abs(H2))

%############# segundo gráfico
subplot(212)
%hphasePlot = plot(w,angle(H))
%ylabel('Phase of H(\omega) (rad)');
%xlabel('frequency (rad/s)');
%grade

p1=-3+j*4000; p2=-3-j*4000; %definir um polo e seu conjugado complexo
Q=abs(p1) / (2*(-real(p1))) %cálculo alternativo de Q
A=poly([p1 p2]); %convertê-lo em um polinômio A(s)
BW=4000/Q;
w1=4000 - BW/2
w2=4000 + BW/2
w = sort([w1 w2 4000 linspace(2000, 8000, 200)]);
ndxW2 = find(w==w2);
[H,w]=freqs(A(3),A,w);
hdBplot2 = plot(w,20*log10(abs(H)))
ylabel('|H(\omega)| (dB)');
xlabel('frequency (rad/s)');
grid
makedatatip(hdBplot2,[ndxW2])

[H3,w]=freqs(A(3),A,[0 4000]), 20*log10(abs(H3))

writeEPS('qfactor_resonator');

