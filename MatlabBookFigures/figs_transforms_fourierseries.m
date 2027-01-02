f0=50; %50 Hz
T0=1/f0;
t=linspace(0,3*T0,1000);

%% Figura do livro [complexexponential0]: Funções de base da série de Fourier para analisar sinais com
%  período $T_0 = 1/50$ segundos. Como as funções base são sinais de valor complexo, os gráficos
%  mostrar suas partes real (superior) e imaginária (inferior).
b0=exp(0*t);
subplot(211); plot(t,real(b0));
subplot(212); plot(t,imag(b0));
xlabel('t (seconds)')
writeEPS('complexexponential0')

%% Figura do livro [complexexponential1]: Funções de base da série de Fourier para analisar sinais com
%  período $T_0 = 1/50$ segundos. Como as funções base são sinais de valor complexo, os gráficos
%  mostrar suas partes real (superior) e imaginária (inferior).
b1=exp(j*2*pi*f0*t);
subplot(211); plot(t,real(b1));
subplot(212); plot(t,imag(b1));
xlabel('t (seconds)')
writeEPS('complexexponential1')

%% Figura do livro [complexexponential2]: Funções de base da série de Fourier para analisar sinais com
%  período $T_0 = 1/50$ segundos. Como as funções base são sinais de valor complexo, os gráficos
%  mostrar suas partes real (superior) e imaginária (inferior).
b2=exp(j*2*pi*2*f0*t);
subplot(211); plot(t,real(b2));
subplot(212); plot(t,imag(b2));
xlabel('t (seconds)')
writeEPS('complexexponential2')

%% Figura do livro [complexexponential3]: Funções de base da série de Fourier para analisar sinais com
%  período $T_0 = 1/50$ segundos. Como as funções base são sinais de valor complexo, os gráficos
%  mostrar suas partes real (superior) e imaginária (inferior).
b3=exp(-j*2*pi*2*f0*t);
subplot(211); plot(t,real(b3));
subplot(212); plot(t,imag(b3));
xlabel('t (seconds)')
writeEPS('complexexponential3')

%Explicação da DTFS
%% Figura do livro [dtfs_example]: DTFS / DFT de $x[n] = 10 \cos (\frac{\pi}{6} n + \pi/3)$ calculada
%  com $N=12$. O gráfico superior é a magnitude obtida com abs(X) e o inferior é a fase
%  obtida com angle(X) (note algumas fases aleatórias quando a magnitude está próxima de zero).
N=12; %período em amostras
Ah=ak_fftmtx(N,2); %Matriz DFT com normalização como na DTFS
n=0:N-1; %abscissa
A=10, x=A*cos(pi/6*n + pi/3); %gerar cosseno com amplitude de 10 V
X=Ah*transpose(x);
k=0:N-1;
subplot(211); stem(k,abs(X)); ylabel('|X[k]| (V)')
subplot(212); hObj=stem(k,angle(X));
%infelizmente não é possível usar makedatatip com stem
%makedatatip(hObj,[1 11]);
text(1,2,'\pi/3')
text(11,-2,'-\pi/3')
xlabel('k'); ylabel('Phase of X[k] (rad)')
writeEPS('dtfs_example')

%% Figura do livro [fftshift_example]: Representação alternativa da DTFS / DFT de $x[n] = 10 \cos
%  (\frac{\pi}{6} n + \pi/3)$ usando fftshift. Compare com a Fig. dtfs_example e note que o
%  os gráficos atuais indicam claramente que, quando $x[n]$ é real, a magnitude e a fase são par e
%  funções ímpares, respectivamente.
k=-N/2:N/2-1;
X(abs(X)<1e-12)=0;
X=fftshift(X);
subplot(211); stem(k,abs(X)); ylabel('|X[k]| (V)')
subplot(212); hObj=stem(k,angle(X));
%infelizmente não é possível usar makedatatip com stem
%makedatatip(hObj,[1 11]);
text(1,1.5,'\pi/3')
text(-1,-1.5,'-\pi/3')
xlabel('k'); ylabel('Phase of X[k] (rad)')
writeEPS('fftshift_example')

%% Figura do livro [complete_dtfs]: Representação completa da DTFS / DFT de $x[n] = 10 \cos
%  (\frac{\pi}{6} n + \pi/3)$ indicando a periodicidade $X[k]=X[k+N]$.
X = [X; X; X];
k = -18:17;
subplot(211); stem(k,abs(X)); ylabel('|X[k]| (V)')
ak_add3dots
subplot(212); stem(k,angle(X)); xlabel('k'); ylabel('Phase of X[k] (rad)')
ak_add3dots
writeEPS('complete_dtfs')

%x(t)=4 + 10\cos(2 \pi 50 t + 2) + 4\sin(2 \pi 150 t - 1)$
%os coeficientes são $c_0 = 4$, $c_1=5e^{j2}$, $c_3=2e^{-j(1+\pi/2)}$,
%$c_{-1}=5e^{-j2}$, $c_{-3}=2e^{j(1+\pi/2)}$. 
%% Figura do livro [simplespectrum]: Espectro de $x(t)=4 + 10\cos(2 \pi 50 t + 2) + 4\sin(2 \pi 150 t -$
%  1)$.
clf
c0=4;
c1=5*exp(j*2);
c3=2*exp(-j*(1+pi/2));
ck=[0 0 conj(c3) 0 conj(c1) c0 c1 0 c3 0 0];
subplot(211); stem(-5:5,abs(ck)); grid
ylabel('|c_k|')
ak_add3dots
subplot(212); stem(-5:5,angle(ck)); grid
ylabel('phase(c_k)')
ak_add3dots
xlabel('k')
writeEPS('simplespectrum')

%% Figura do livro [unilateralsimplespectrum]: Espectro unilateral do sinal (real) $x(t)=4 + 10\cos(2$
%  \pi 50 t + 2) + 4\sin(2 \pi 150 t - 1)$.
clf
c0=4;
c1=2*5*exp(j*2);
c3=2*2*exp(-j*(1+pi/2));
ck=[c0 c1 0 c3 0 0];
subplot(211); stem(0:5,abs(ck));
ylabel('|c_k|')
ak_add3dots
subplot(212); stem(0:5,angle(ck));
ylabel('phase(c_k)')
ak_add3dots
xlabel('k')
writeEPS('unilateralsimplespectrum')

%conversão contínuo => discreto 
%% Figura do livro [continuousdiscretespectra]: Espectro $X(f)$ (superior) e $X(e^{j\dw})$ quando $\fs=60$
%  Hz. Os dois pontos indicados são relacionados por $\\aw=\\dw \\fs$ e a frequência $f=6.238$ Hz é
%  mapeada em $\\dw = 0.6532$ rad. Observe três do número infinito de réplicas de $X(f)$
%  centralizado em $\dw \in \{-2\pi, 0, 2\pi\}$. Neste caso não houve aliasing porque a amostragem
%  o teorema foi obedecido.
clf
%espectro em tempo contínuo 
x1=[zeros(1,40) 3 3 (3:10) 10];
x2=fliplr(x1);
x=[x1 x2];
f=linspace(-30,30,length(x)); %Hz
subplot(211); plot1=plot(f,x);
makedatatip(plot1,62);
axis([-80 80 0 12])
xlabel('f (Hz)');
ylabel('X(f)');
ak_add3dots
%espectro em tempo discreto 
%plotar banda base
fs=60; x=fs*x; %escalar a amplitude
w=linspace(-pi,pi,length(x));
subplot(212); plot2=plot(w,x); hold on
makedatatip(plot2,62);
plot(2*pi+w,x);
plot(-2*pi+w,x);
axis([-10 10 0 602])
xlabel('\Omega (rad)');
ylabel('X(e^{j\Omega})');
ak_add3dots
writeEPS('continuousdiscretespectra')

%calculando a DTFT via DFT
clear all
%% Figura do livro [dtft_via_dft]: DTFT de um pulso aperiódico com $N_1=5$ amostras não nulas e DTFT
%  estimativas obtidas via uma DFT de $N=20$ pontos.
clf
N=20; %Tamanho da DFT
N1=5; %núm. de amostras não nulas no pulso (aperiódico)
x=[ones(1,N1) zeros(1,N-N1)]; %sinal x[n]
N2=512; %núm. de amostras da expressão teórica da DTFT
k=0:N2-1; %índices dos componentes de freq.
wk = k*2*pi/N2; %frequências angulares
Xk_fft = fft(x); %use DFT de N pontos para amostrar a DTFT
Xk_theory=(sin(wk*N1/2)./sin(wk/2)).*exp(-j*wk*(N1-1)/2);
Xk_theory(1) = N1; %tratar 0/0 (NaN) em k=0
s1 = ak_plotStyle(1);
s2 = ak_plotStyle(2);
subplot(211); h1 = stem(2*pi*(0:N-1)/N,abs(Xk_fft));
ak_styleCurves(h1, 'StartIndex', 1);
hold on, plot(wk,abs(Xk_theory), s2.args{:});
grid on;
ylabel('|X[k]|');
subplot(212); h2 = stem(2*pi*(0:N-1)/N,angle(Xk_fft));
ak_styleCurves(h2, 'StartIndex', 1);
hold on, plot(wk,angle(Xk_theory), s2.args{:});
grid on;
ylabel('phase X[k] (rad)');
xlabel('\Omega (rad)');
legend('DFT','DTFT')
writeEPS('dtft_via_dft','font12Only');

clf
n=0:N-1;
subplot(211)
h1 = stem(n,x); ak_styleCurves(h1, 'StartIndex', 1);
hold on
h0 = stem(n-N,zeros(size(x))); ak_styleCurves(h0, 'StartIndex', 1);
ak_add3dots
subplot(212)
h1 = stem(n,x); ak_styleCurves(h1, 'StartIndex', 1);
hold on
h2 = stem(n+N,x); ak_styleCurves(h2, 'StartIndex', 3);
h3 = stem(n-N,x); ak_styleCurves(h3, 'StartIndex', 3);
stem([-N-2 -N-2 -N-1],[0 0 0],'Color',s1.color);
xlabel('n');
ak_add3dots
writeEPS('pulse_and_repetition','font12Only');

%% Figura do livro [N256dtft_via_dft]: Uma versão da Fig. dtft_via_dft usando uma DFT de $N=256$ pontos.
clf
M=5; %núm. de amostras não nulas em um período
x=[ones(1,M) zeros(1,32-M)]; %sinal x[n]
N=256; %núm. de pontos da DFT
k=0:N-1; %índices dos componentes de freq.
Xk_fft = fft(x,N);
subplot(211); stem(k,abs(Xk_fft));
ylabel('|X[k]|');
subplot(212); stem(k,angle(Xk_fft));
ylabel('phase (rad)');
xlabel('k');
writeEPS('N256dtft_via_dft','font12Only');

%% Figura do livro [dtft_via_freqz]: Uma versão da Fig. dtft_via_dft usando freqz com 512 pontos
%  representando apenas a parte positiva do espectro.
clf
freqz(x)
writeEPS('dtft_via_freqz');

%% Figura do livro [replicate_freqz]: Reproduzindo os gráficos gerados por freqz na Fig. dtft_via_freqz.
clf
N=512;
Xk_fft = fft(x,2*N); %queremos apenas freqs. positivas.
Xk_fft = Xk_fft(1:N); %descartar freqs. negativas.
wk=(0:N-1)*(2*pi/(2*N)); %grade de freq. positiva
subplot(211); plot(wk,20*log10(abs(Xk_fft)));
grid; ylabel('|X[k]| (dB)');
subplot(212); plot(wk,angle(Xk_fft)*180/pi);
grid; ylabel('phase (degrees)');
xlabel('\Omega (rad)');
writeEPS('replicate_freqz');

%pares
clf
A=8;
T0=1/50;
x0=zeros(1,100);
x1=A*ones(1,100);
x=[x1 x0 x1 x0 x1 x0 x1 x0];
t=linspace(-2*T0,3*T0,length(x));
subplot(211); plot(t,x);
subplot(212);
n=-10:10;
ck=((-1).^n) .* (A./(pi*(2*n+1)))
stem(n,ck);
subplot(211); axis([-0.04 0.04 -1 9])
writeEPS('squarewavespectrum')