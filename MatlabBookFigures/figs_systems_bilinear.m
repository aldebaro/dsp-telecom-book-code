%comparar com bilinear sem pré-distorção (pre-warping)
%% Figura do livro [bilinear_freq_responses]: Respostas em frequência de $H_s(\aw_a)$ dadas pela Eq.
%  example_of_Hs, $H_z(e^{j\dw})$ obtido via bilinear com $\fs=10$ Hz e $H_z(e^{j\aw_d \ts})$
%  (de cima para baixo). Note que o empenamento (warping) intrínseco de frequência bilinear converte $\aw_a=20$
%  rad/s em $\aw_d=15.71$ rad/s.
snip_systems_sampling %definir Hs e Hz
subplot(311);
numPeriods = 2; %metade do número de períodos a serem plotados
WradsMax=2*pi*Fs*numPeriods;
N=5000; %pontos da grade
f=linspace(-numPeriods*Fs,numPeriods*Fs,N); %em Hz
w=2*pi*f; %em rad/s
w=[w -20 20]; w=sort(w); %garantir que 20 rad/s esteja em w
H=freqs(Hs_num, Hs_den, w); %H(s)
indicesMax = find(abs(H)==max(abs(H)));
plotHandler=plot(w,20*log10(abs(H)));
xlabel('\omega_a (rad/s)'), ylabel('|H_s(\omega_a)|')
makedatatip(plotHandler, indicesMax(2));
%axis tight
subplot(312);
%truque com freqz para obter w em rad
w=linspace(-numPeriods*2*pi,numPeriods*2*pi,N); %em rad
H=freqz(Hz_num, Hz_den,w,2*pi);
indicesMax = find(abs(H)==max(abs(H)));
plotHandler2=plot(w,20*log10(abs(H)));
xlabel('\Omega (rad)'), ylabel('|H_z(e^{j \Omega})|')
makedatatip(plotHandler2, indicesMax(2));
%axis tight
axis([-12.45 12.45 -120 30])
ak_add3dots
subplot(313);
H=freqz(Hz_num, Hz_den,f,Fs);
indicesMax = find(abs(H)==max(abs(H)));
plotHandler3=plot(2*pi*f,20*log10(abs(H)));
xlabel('\omega_d (rad/s)'), ylabel('|H_z(e^{j \omega_d t_s})|')
makedatatip(plotHandler3, indicesMax(2));
%axis tight
axis([-124.5 124.5 -120 30])
ak_add3dots
writeEPS('bilinear_freq_responses','font12Only')

%% Figura para mostrar a conversão D/C
%% Figura do livro [dc_conversion]: Resultado da conversão de $x[n]$ com espectro $X(e^{j \dw})$ em
%  $x_s(t)$ com $X_s(\aw)=X(e^{j \aw \ts})$ via uma conversão DT/S usando $\fs=10$ Hz.
clf
subplot(211);
H=freqz(Hz_num, Hz_den,w,2*pi);
indicesMax = find(abs(H)==max(abs(H)));
plotHandler2=plot(w,20*log10(abs(H)));
xlabel('\Omega (rad)'), ylabel('|X(e^{j \Omega})|')
myaxis=axis;
axis([myaxis(1) myaxis(2) -100 myaxis(4)])
makedatatip(plotHandler2, indicesMax(2));
%axis tight
ak_add3dots
subplot(212);
H=freqz(Hz_num, Hz_den,f,Fs);
indicesMax = find(abs(H)==max(abs(H)));
plotHandler3=plot(2*pi*f,20*log10(abs(H)));
xlabel('\omega (rad/s)'), ylabel('|X_s(\omega)|')
makedatatip(plotHandler3, indicesMax(2));
myaxis=axis;
axis([myaxis(1) myaxis(2) -100 myaxis(4)])
%axis tight
ak_add3dots
writeEPS('dc_conversion','font12Only')

%comparar com bilinear com pré-distorção (pre-warping)
%% Figura do livro [bilinear_responses_prewarped]: Versão da Fig. bilinear_freq_responses para a qual
%  transformação bilinear usou pré-distorção (pre-warping) para obter $\aw_a=\aw_d=20$ rad/s.
clf
snip_systems_sampling %definir Hs e Hz
%redefinir novamente [Hz_num, Hz_den] usando pré-distorção (pre-warping):
[Hz_num, Hz_den] = bilinear(Hs_num, Hs_den, Fs, 20/(2*pi));
subplot(211);
numPeriods = 2; %metade do número de períodos a serem plotados
WradsMax=2*pi*Fs*numPeriods;
N=1000; %pontos da grade
f=linspace(-numPeriods*Fs,numPeriods*Fs,N); %em Hz
w=2*pi*f; %em rad/s
w=[w -20 20]; w=sort(w); %garantir que 20 rad/s esteja em w
H=freqs(Hs_num, Hs_den, w); %H(s)
indicesMax = find(abs(H)==max(abs(H)));
plotHandler=plot(w,20*log10(abs(H)));
xlabel('\omega_a (rad/s)'), ylabel('|H_s(j \omega_a)|')
makedatatip(plotHandler, indicesMax(2));
subplot(212);
H=freqz(Hz_num, Hz_den,f,Fs);
indicesMax = find(abs(H)==max(abs(H)));
plotHandler3=plot(2*pi*f,20*log10(abs(H)));
xlabel('\omega_d (rad/s)'), ylabel('|H_z(e^{j \omega_d t_s})|')
%axis tight
makedatatip(plotHandler3, indicesMax(2));
axis tight
%axis([-124.5 124.5 -120 30])
ak_add3dots
writeEPS('bilinear_responses_prewarped','font12Only')

%%%%%%%%%%%%%%%%outra figura
%% Figura do livro [bilinear_freqs]: Relação imposta pela transformação bilinear entre $\aw$
%  (rad/s) e $\dw$ (rad) para $\fs = 100$ Hz. Neste caso, a frequência $\aw_0=540.4$ rad/s é
%  mapeado para $\\dw_0=2.433 \\pm k 2 \\pi$ rad.
clf
Fs=100; %frequência de amostragem
Ts=1/Fs; %período de amostragem
smallAngle=0.1; %evitar que a tangente vá para +/- infinito

%mostrar mapeamento
s1 = ak_plotStyle(1);
s2 = ak_plotStyle(2);
s3 = ak_plotStyle(3);
wd=linspace(-pi+smallAngle,pi-smallAngle,1000);
wa=2/Ts*tan(wd/2);
plotHandler=plot(wd,wa, s1.args{:});
makedatatip(plotHandler, 900);
xlabel('\Omega (rad)');
ylabel('\omega (rad/s)');
hold on

%subtrai 2 pi
wa=2/Ts*tan( (wd-2*pi) /2);
plotHandler2=plot(wd-2*pi,wa, s2.args{:});
makedatatip(plotHandler2, 900);

%adicionar 2 pi
wa=2/Ts*tan( (wd+2*pi) /2);
grid
plotHandler3=plot(wd+2*pi,wa, s3.args{:});
makedatatip(plotHandler3, 900);
ak_add3dots

writeEPS('bilinear_freqs')

%% Figura do livro [bilinear_example_differentiator]: $|H(f)|$ correspondente a
%  $H(s)=101(s-1)(s-1)/[(s+1)(s+1-j10)(s+1+j10)]$ da Eq. hs_for_bilinear, para ilustrar a bilinear
%  transformação.
clf
numGridPoints=800;
zlim=2.5;
%Fs_values=[0.1 1 4 10];
%Fs_values=[1 10 100 1000];
Fs_values=[1 3 5 7];
%%%%%%próximo
if 0
    %este foi o exemplo de \figl{s_mag}
    a=1; b=-2; c=-1+1j*2; %escolha polos e zeros
    Hs_num=poly(a);
    Hs_den=poly([b c conj(c)]);
else %mas agora vou usar este que se parece com um diferenciador
    Hs_num=101*poly([1 1]);
    Hs_den=poly([-1 -1+1j*10 -1-1j*10]);
end
w=linspace(0,100,1024);
[H,w]=freqs(Hs_num,Hs_den,w);
plot(w/(2*pi),20*log10(abs(H)));
%xlabel('\omega (rad/s)'), ylabel('|H(\omega)|')
xlabel('f (Hz)'), ylabel('|H(f)|')
writeEPS('bilinear_example_differentiator')

myaxis=[-zlim zlim -zlim zlim -40 40];
subplot(221)
ak_bilinearPlotZPlane(Hs_num, Hs_den, Fs_values(1), zlim, numGridPoints);
[Hz_num, Hz_den] = bilinear(Hs_num, Hs_den, Fs_values(1));
ak_unityCircleInZPlane(Hz_num, Hz_den)
xlabel(''), ylabel('')
axis(myaxis);

subplot(222)
ak_bilinearPlotZPlane(Hs_num, Hs_den, Fs_values(2), zlim, numGridPoints);
[Hz_num, Hz_den] = bilinear(Hs_num, Hs_den, Fs_values(2));
ak_unityCircleInZPlane(Hz_num, Hz_den)
xlabel(''), ylabel(''), zlabel('')
axis(myaxis);

subplot(223)
ak_bilinearPlotZPlane(Hs_num, Hs_den, Fs_values(3), zlim, numGridPoints);
[Hz_num, Hz_den] = bilinear(Hs_num, Hs_den, Fs_values(3));
ak_unityCircleInZPlane(Hz_num, Hz_den)
axis(myaxis);

subplot(224)
ak_bilinearPlotZPlane(Hs_num, Hs_den, Fs_values(4), zlim, numGridPoints);
[Hz_num, Hz_den] = bilinear(Hs_num, Hs_den, Fs_values(4));
ak_unityCircleInZPlane(Hz_num, Hz_den)
zlabel('')
axis(myaxis);

%% Figura do livro [impact_fs_on_bilinear]: Magnitude (em dB) para transformações bilineares de $H(s)$ em
%  Eq. hs_for_bilinear para $\fs=1$ (superior esquerdo), 3 (superior direito), 5 (inferior esquerdo) e 7 Hz. Os valores
%  que $H(z)$ assume para o círculo unitário $|z|=1$ são indicados pelos contornos pretos. O
%  as magnitudes correspondentes da resposta em frequência 2-D são mostradas na Fig. fs_on_bilinear_freqz.
writeEPS('impact_fs_on_bilinear')

%% Figura do livro [fs_on_bilinear_freqz]: Respostas em frequência de $H(z)$ obtido via a bilinear
%  transformação de $H(s)$ na Eq. hs_for_bilinear usando $\fs=$ 1, 3, 5 e 7 Hz.
clf;
for i=1:4
    eval(['subplot(22' num2str(i) ')'])
    [Hz_num, Hz_den] = bilinear(Hs_num, Hs_den, Fs_values(i));
    [H,W]=freqz(Hz_num, Hz_den,3000);
    if 0
        semilogx(W/pi,20*log10(abs(H)));
    else
        plot(W/pi,20*log10(abs(H)));
    end
    axis([0 1 -40 40])
    title(['F_s = ' num2str(Fs_values(i)) ' Hz'])
end
subplot(223), xlabel('Normalized f_N=\Omega/\pi')
subplot(224), xlabel('Normalized f_N=\Omega/\pi')

writeEPS('fs_on_bilinear_freqz','font12Only')