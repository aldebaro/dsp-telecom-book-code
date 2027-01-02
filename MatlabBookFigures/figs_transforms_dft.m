function figs_transforms_dft

%usando DFT ortonormal
%% Figura do livro [dftexamples]: Cinco sinais cossenoides $x_i[n]=10 \cos(\dw_i n)$ com frequências $\dw_i
%  = 0$, $2 \pi / 32$, $4 \pi /32$, $\pi$, $31 \pi /16$ para $i=0,1,2,16,31$, e a parte real de
%  sua DTFS usando $N=32$ pontos.
clf
N=32;
[Ah,A]=ak_fftmtx(N,2); %DTFS como em fft/N
n=0:N-1; k=n; %definir k para deixar mais claro quando é k e quando é n
x1=10*cos(2*pi*0/32*n); %primeiro sinal: DC
X1=Ah*transpose(x1);
subplot(521); stem(n,x1); ylabel('x_0[n]'); axis([0 31 0 11]);
subplot(522); stem(k,real(X1)); ylabel('Re\{ X_0[k] \}');axis([0 31 0 11])
x2=10*cos(2*pi/32*n); %segundo sinal: cosseno mais lento
X2=Ah*transpose(x2);
subplot(523); stem(n,x2); ylabel('x_1[n]'); axis([0 31 -11 11]);
subplot(524); stem(k,real(X2)); ylabel('Re\{ X_1[k] \}');axis([0 31 0 10])
x3=10*cos(2*pi*2/32*n); %sinal
X3=Ah*transpose(x3);
subplot(525); stem(n,x3); ylabel('x_2[n]'); axis([0 31 -11 11]);
subplot(526); stem(k,real(X3)); ylabel('Re\{ X_2[k] \}');axis([0 31 0 10])
x4=10*cos(2*pi*16/32*n); %sinal
X4=Ah*transpose(x4);
subplot(527); stem(n,x4); ylabel('x_{16}[n]'); axis([0 31 -11 11]);
subplot(528); stem(k,real(X4)); ylabel('Re\{ X_{16}[k] \}');axis([0 31 0 10])
x5=10*cos(2*pi*31/32*n); %sinal
X5=Ah*transpose(x5);
subplot(529); stem(n,x5); ylabel('x_{31}[n]'); xlabel('n'); axis([0 31 -11 11]);
subplot(5,2,10); stem(k,real(X5)); ylabel('Re\{ X_{31}[k] \}');
xlabel('k');axis([0 31 0 10])
x=get(gcf, 'Position'); %obter a posição da figura na tela
x(4)=floor(x(4)*1.2); %ajustar o tamanho tornando-o mais "alto"
set(gcf, 'Position',x);
writeEPS('dftexamples','font12Only')

%outra figura com leitura em Volts
close all
if 0
    clf
    N=32;
    [Ah,A]=ak_fftmtx(N,2); %não ortonormal
    n=0:N-1; k=n; %definir k para deixar mais claro quando é k e quando é n    
    x1=10*cos(2*pi*0/32*n); %primeiro sinal: DC
    X1=Ah*transpose(x1);
    subplot(521); stem(k,real(X1)); ylabel('real\{ X_1[k] \}');axis([0 31 0 11])
    title('Angles from 0 to 2\pi');
    subplot(522); stem(k2,fftshift(real(X1))); axis([-16 15 0 11])
    title('Angles from -\pi to \pi');
    x2=10*cos(2*pi/32*n); %segundo sinal: cosseno mais lento
    X2=Ah*transpose(x2);
    subplot(523); stem(k,real(X2)); ylabel('real\{ X_2[k] \}');axis([0 31 0 11])
    subplot(524); stem(k2,fftshift(real(X2)));  axis([-16 15 0 11])
    x3=10*cos(2*pi*2/32*n); %sinal
    X3=Ah*transpose(x3);
    subplot(525); stem(k,real(X3)); ylabel('real\{ X_3[k] \}');axis([0 31 0 11])
    subplot(526); stem(k2,fftshift(real(X3)));  axis([-16 15 0 11])
    x4=10*cos(2*pi*16/32*n); %sinal
    X4=Ah*transpose(x4);
    subplot(527); stem(k,real(X4)); ylabel('real\{ X_4[k] \}');axis([0 31 0 11])
    subplot(528); stem(k2,fftshift(real(X4))); axis([-16 15 0 11])
    x5=10*cos(2*pi*31/32*n); %sinal
    X5=Ah*transpose(x5);
    subplot(529); stem(k,real(X5)); ylabel('real\{ X_5[k] \}');axis([0 31 0 11]), xlabel('k');
    subplot(5,2,10); stem(k2,fftshift(real(X5)));  axis([-16 15 0 11])
    xlabel('k');
    writeEPS('dftexamples2','font12Only')
end

%exemplo mais complexo
%% Figura do livro [dftexamples3]: Análise com DFT de 32 pontos de $x[n]$ composto por três senoides
%  e um nível DC. De cima para baixo: $x[n]$, parte real, imaginária, magnitude e fase de $X[k]$.
clf
clear all
N=32; %número de pontos da DFT
n=0:N-1; %abscissa para gerar o sinal abaixo
x=2+3*cos(2*pi*6/32*n)+8*sin(2*pi*12/32*n)-...
    + 4*cos(2*pi*7/32*n)+ 6*sin(2*pi*7/32*n);
X=fft(x)/N; %calcular o espectro DTFS via DFT
X(abs(X)<1e-12)=0; %mascarar erros numéricos
k2=-N/2:N/2-1;
subplot(511); stem(n,x); ylabel('x[n]'); xlabel('n'), axis tight
subplot(512); stem(k2,fftshift(real(X))); ylabel('Re\{ X[k] \}'); axis tight
subplot(513); stem(k2,fftshift(imag(X))); ylabel('Im\{ X[k] \}'); axis tight
subplot(514); stem(k2,fftshift(abs(X))); ylabel('Mag\{ X[k] \}'); axis tight
%subplot(515); stem(k2,fftshift(unwrap(angle(X)))); ylabel('Ph\{ X[k] \}'); axis tight
subplot(515); stem(k2,fftshift(angle(X))); ylabel('Ph\{ X[k] \}'); axis tight
xlabel('k')
x=get(gcf, 'Position'); %obter a posição da figura na tela
x(4)=floor(x(4)*1.5); %ajustar o tamanho tornando-o mais "alto"
set(gcf, 'Position',x);
writeEPS('dftexamples3','font12Only')

%exemplo de sinal não periódico
%% Figura do livro [dftexamples4]: Espectro de um sinal $x[n]=4 \cos((2\pi/6)n)$ com período de 6
%  amostras obtidas com uma DFT de 16 pontos, o que criou componentes espúrias.
close all
clf
N=16;
n=0:N-1;
k2=-N/2:N/2-1;
x7=4*cos(2*pi/6*n); %sinal
X7=fft(x7)/N;
subplot(311); stem(n,x7); ylabel('x[n]'); xlabel('n')
subplot(312); stem(k2,fftshift(abs(X7))); ylabel('Mag\{ X[k] \}');
subplot(313); stem(k2,fftshift(unwrap(angle(X7)))); ylabel('Ph\{ X[k] \} (rad)');
xlabel('k')
writeEPS('dftexamples4','font12Only')

%vazamento
%% Figura do livro [leakage]: Repetindo explicitamente o bloco de $N$ amostras de cosseno da Fig.
%  dftexamples4 para indicar que componentes espúrias são uma manifestação da falta de um cosseno perfeito
%  no domínio do tempo.
clf
h1 = stem(n,x7); hold on
h2 = stem(n+N,x7);
ak_styleCurves([h1 h2]);
ak_add3dots
xlabel('n'); ylabel('x[n]')
writeEPS('leakage','font12Only')

%Custo da DFT
%% Figura do livro [dftfftcost]: Custo computacional da DFT calculada via multiplicação matricial
%  versus um algoritmo de FFT. Note que $N=4096$ é usado em padrões como VDSL2, por exemplo, e
%  é claramente inviável usar multiplicação de matrizes.
clf
N=2:200:2^13;
dftCost = N.^2;
fftCost = N.*log2(N);
%plot(N,dftCost,N,fftCost);
h = semilogy(N,dftCost, N,fftCost);
ak_styleCurves(h);
legend1 = legend('DFT matrix mult.: O(N^2)','FFT cost: O(N log_2 N)');
xlabel('Number (N) of points');
ylabel('Estimate of computational cost (log scale)');
set(legend1,'Position',[0.1733 0.7486 0.4415 0.1354]);
%axis tight
axis([0 8192 1 1e8])
grid
writeEPS('dftfftcost');

if 0 %Estou desabilitando as chamadas de função abaixo porque rsmak está em
    %Toolbox de splines do MATLAB e não está no Octave. Não será usado

    % Figura do livro [circledivided3]: Os ângulos correspondentes às potências $W_N^k$ no círculo unitário,
    %  para $N=3,4,5,6$.
    showUnityCircle(3, -1)
    writeEPS('circledivided3');

    % Figura do livro [circledivided4]: Os ângulos correspondentes às potências $W_N^k$ no círculo unitário,
    %  para $N=3,4,5,6$.
    showUnityCircle(4, -1)
    writeEPS('circledivided4');

    % Figura do livro [circledivided5]: Os ângulos correspondentes às potências $W_N^k$ no círculo unitário,
    %  para $N=3,4,5,6$.
    showUnityCircle(5, -1)
    writeEPS('circledivided5');

    % Figura do livro [circledivided6]: Os ângulos correspondentes às potências $W_N^k$ no círculo unitário,
    %  para $N=3,4,5,6$.
    showUnityCircle(6, -1)
    writeEPS('circledivided6');
end

%% Mostrar os ângulos da DFT (frequências angulares) percorrendo no sentido anti-horário
% em vez de seguir a convenção do fator de giro (twiddle factor, sentido horário)
%% Figura do livro [dftcirclecounter4]: Ângulos $\dw_k=0, \pi/2, \pi$ e $3\pi/2$ rad (ou, equivalentemente,
%  frequências angulares em tempo discreto) usadas por uma DFT de $N=4$ pontos quando $k$ varia de $k=0$ a 3,
%  respectivamente.
outputFolder = '../../latex/ak_dspbook/Figures/';
N=4;
showUnityCircle(N, 1) % em vez de showUnityCircle(N, -1)
writeEPS('dftcirclecounter4', 'wider', outputFolder);

%% Figura do livro [dftcirclecounter5]: Ângulos $\dw_k=0, 2\pi/5, 4\pi/5, 6\pi/5$ e $8\pi/5$ rad (isto
%  em graus corresponde a $\degree{0}$, $\degree{72}$, $\degree{144}$, $\degree{-144}$,
%  $\degree{-72}$) usadas por uma DFT de $N=5$ pontos quando $k$ varia de $k=0$ a 4, respectivamente.
N=5;
showUnityCircle(N, 1) % em vez de showUnityCircle(N, -1)
writeEPS('dftcirclecounter5', 'wider', outputFolder);

end

function showUnityCircle(N, one_or_minusone)
clf
if 0
    %as duas instruções abaixo são equivalentes
    %mas não foi possível usar, pois as setas ficariam posicionadas incorretamente
    %set(gca,'DataAspectRatio',[1 1 1])%relative magnitudes along each axis
    axis square
else
    Position = [360 181 560 517]; %redimensionar a figura inteira
end
set(gcf,'Position',Position);
circle = rsmak('circle'); %círculo
fnplt(circle)
k=0:N-1;
W_N = (exp(one_or_minusone*2*pi*1j/N)).^k;
for i=1:N
    ak_drawvector(W_N(i));
    text(real(W_N(i))+0.1,imag(W_N(i))-0.1,...
        ['k=' num2str(k(i))],'FontSize',14,'FontWeight','bold')
end

end