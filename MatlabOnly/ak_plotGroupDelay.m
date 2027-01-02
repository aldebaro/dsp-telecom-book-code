function ak_plotGroupDelay(B,A)
% function ak_plotGroupDelay(B,A)
%Plota tanto o atraso de grupo quanto a fase usando plotyy
gd = grpdelay(B,A,128); %estimar o atraso de grupo
gd(1) = []; %evitar NaN na primeira amostra
[H,w] = freqz(B,A,128); %obter a DTFT em 128 pontos
H(1) = []; w(1) = []; %manter o mesmo tamanho do vetor gd
phase = unwrap(angle(H)); %desenrolar a fase (unwrap) para melhor visualização
ax=plotyy(w,gd,w,phase); %use dois eixos y distintos
ylabel(ax(1),'Group Delay (samples)'); ylabel(ax(2),'Phase (rad)');
xlabel('Frequency \Omega (rad)'); grid;
