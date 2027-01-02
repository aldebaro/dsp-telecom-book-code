%Plotar constelação (ys foi definido previamente):
plot(real(ys),imag(ys),'x','markersize',20); %recebido
hold on, plot(real(qamSymbols),imag(qamSymbols),'or'); %transmitido
axis equal; axis([-4 4 -4 4]); %força os eixos a terem os mesmos comprimentos
title('Transmitted (o) and received (x) constellations');
xlabel('Real part of QAM symbol m_i');
ylabel('Imaginary part of QAM symbol m_q');

