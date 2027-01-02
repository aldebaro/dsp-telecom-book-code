function figs_systems_linearphase
% Gera figuras de fase linear / não linear e atraso de grupo do Capítulo 3:
%   - ex_linear_phase
%   - ex_nonlinear_phase
%   - groupDelayLinearPhase
%   - groupDelayNonLinearPhase
%   - compensatingFIRChannel
%   - compensatingButterworthChannel

%% Figura do livro [ex_linear_phase]: Efeito de adicionar uma fase linear $e^{-j 2\pi N_0 k/ N}$ ($N_0=4$
%  e $N=50$) à DTFS de $x[n]$, resultando em uma versão atrasada $y[n]=x[n-4]$ .
close all
N=50; N1=15; %é o período e N1 o ciclo de trabalho (duty cycle)
N0=4; %atraso do sistema
k=0:N-1;
xn=[ones(1,N1) zeros(1,N-N1)]; %usado pela FFT e para o gráfico
Xk=fft(xn)/N; %calcular a DTFS de xn

%dois casos
summedPhase = -2*pi/N*N0*k;
Yk=Xk.*exp(1j*summedPhase);
yn=ifft(Yk)*N;
subplot(311), stem(xn)
xlabel('n'); ylabel('x[n]');
ak_add3dots
subplot(312), stem(real(summedPhase))
xlabel('k'); ylabel('phase');
ak_add3dots
subplot(313), stem(real(yn))
xlabel('n'); ylabel('y[n]');
axis([0 50 0 1.1])
ak_add3dots
max(abs(imag(yn))) %para fins de depuração: verificar simetria hermitiana
writeEPS('ex_linear_phase','font12Only');

%outro caso:
%% Figura do livro [ex_nonlinear_phase]: Efeito de adicionar a fase não linear especificada (superior) ao
%  pulso na Fig. ex_linear_phase, o que leva a um sinal distorcido (abaixo).
clf
summedPhase = -2*[0 ones(1,N/2-1) 0 -ones(1,N/2-1)]; %em rad
Yk=Xk.*exp(1j*summedPhase);

yn=ifft(Yk)*N;
subplot(211), stem(real(summedPhase))
xlabel('k'); ylabel('phase');
ak_add3dots
subplot(212), stem(real(yn))
xlabel('n'); ylabel('y[n]');
ak_add3dots
max(abs(imag(yn))) %para fins de depuração: verificar simetria hermitiana
writeEPS('ex_nonlinear_phase','font12Only');

% Atraso de grupo de filtros FIR de fase linear e fase não linear
%% Figura do livro [groupDelayLinearPhase]: Atraso de grupo e fase para um canal representado por um
%  FIR simétrico com fase linear e atraso de grupo constante de 3 amostras.
clf
h=[0.3 -0.4 0.5 0.8 0.5 -0.4 0.3];
ak_plotGroupDelay(h,1)
writeEPS('groupDelayLinearPhase');

%% Figura do livro [groupDelayNonLinearPhase]: Atraso de grupo e fase para um canal representado por um não-
%  FIR simétrico h=[0.3 -0.4 0.5 0.8 -0.2 0.1 0.5] com fase não linear.
clf
h=[0.3 -0.4 0.5 0.8 -0.2 0.1 0.5];
ak_plotGroupDelay(h,1)
writeEPS('groupDelayNonLinearPhase');

% Comparação de ISI: FIR de fase linear vs. IIR Butterworth de fase não linear
%% Figura do livro [compensatingFIRChannel]: Canal FIR de fase linear obtido com h=fir1(10,0.8). O
%  o sinal de saída foi escalonado para ter a mesma potência que a entrada.
clf
h=fir1(10,0.8);
plotISIExample(h, 1);
writeEPS('compensatingFIRChannel');

%% Figura do livro [compensatingButterworthChannel]: Canal IIR obtido com [B,A]=butter(5,0.8). O
%  o sinal de saída foi escalonado para ter a mesma potência que a entrada.
clf
[B,A]=butter(5,0.8);
plotISIExample(B, A);
writeEPS('compensatingButterworthChannel');

end

function plotISIExample(B, A)
symbols = [1 -1 1 1 -1 -1]; %símbolos binários
L = 4; %sobreamostragem
N = L * length(symbols); %número de amostras
x=zeros(N,1); %alocar espaço
x(1:L:end) = symbols; %criar sinal superamostrado
p=ones(1,L); %pulso formatador
x=filter(p,1,x); %convolver p e x

Px=mean(x.^2);

y = filter(B,A,x); %passa x pelo canal
Py=mean(y.^2);
%simular controle automático de ganho (AGC) perfeito e escalonar a saída
factor = sqrt(Px/Py);
y = factor*y;

myAxis = [0 N -1.5 1.5];
subplot(411), stem(0:N-1,x), axis(myAxis), ylabel('x[n]')
subplot(412), stem(0:N-1,y), axis(myAxis), ylabel('y[n]')
subplot(413), impz(B,A), ylabel('h[n]'), title([])
subplot(414), grpdelay(B,A)
end