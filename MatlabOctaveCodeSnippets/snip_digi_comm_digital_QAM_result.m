%Plotar constelação:
plot(real(ys),imag(ys),'x','markersize',20); %recebido
hold on
plot(real(qamSymbols),imag(qamSymbols),'or'); %transmitido
axis equal; %fazer a constelação em um quadrado
axis([-4 4 -4 4]) 
title('Transmitted (o) and received (x) constellations');
xlabel('Real part of QAM symbol m_i');
ylabel('Imaginary part of QAM symbol m_q');

