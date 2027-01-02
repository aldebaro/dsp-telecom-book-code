%gráficos para a transformada de Laplace
%plotar magnitude e fase de X(s)=(s-a)/[(s-b)(s-c)(s-c*)] variando o
%valores de s em uma grade
% Usa y como linhas e x como colunas para melhor visualização
% isto é: parte imaginária nas linhas e parte real nas colunas.
%% Figura do livro [s_mag]: Magnitude (em dB) de $X(s) = \frac{s-1}{s^3+4s^2+9s+10} =$
%  \frac{s-1}{(s+2)(s+1-j2)(s+1+j2)}$ (Eq. laplace_example).
close all
clf
a=1; b=-2; c=-1+1j*2; %escolha polos e zeros
smin=-3; smax=3;
N=100;
svalues=linspace(smin,smax,N);
N=length(svalues);
Xs=zeros(N,N);
for x=1:N
    for y=1:N
        s=svalues(x)+1j*svalues(y);
        Xs(y,x)=(s-a)/((s-b)*(s-c)*(s-conj(c)));
    end
end

%% Plotar magnitude
clf
%best_view=[13 11];
best_view=[15 9];
meshc(svalues,svalues,20*log10(abs(Xs)));
xlabel('\sigma')
ylabel('j\omega')
zlabel('20 log_{10} |X(s)|');
view(best_view);
writeEPS('s_mag')

%% Plotar fase
%% Figura do livro [s_phase]: Fase (em rad) da Eq. laplace_example.
mesh(svalues,svalues,unwrap(angle(Xs)));
hold on;
%mostrar também a localização de polos e zeros
minValue=-10;
plot3(real(a),imag(a),minValue,'o','markersize',12)
plot3(real(b),imag(b),minValue,'x','markersize',12)
plot3(real(c),imag(c),minValue,'x','markersize',12)
plot3(real(c),-imag(c),minValue,'x','markersize',12)
xlabel('\sigma')
ylabel('j\omega')
zlabel('angle of X(s) (rad)');
view(best_view);
writeEPS('s_phase')

%% Representação por polos e zeros
%% Figura do livro [s_polezero]: Três polos (marcados com `x') e zero (marcado com `o') da Eq.
%  laplace_example.
clf
plot(a,0,'o','markersize',12,'linewidth',2);
hold on
plot(b,0,'x','markersize',12,'linewidth',2);
plot(c,'x','markersize',12,'linewidth',2);
plot(conj(c),'x','markersize',12,'linewidth',2);
xlabel('\sigma')
ylabel('j\omega')
line([-3,3],[0,0],'linewidth',1,'color','k')
line([0,0],[-3,3],'linewidth',1,'color','k')
grid
writeEPS('s_polezero')

%% Sobrepor o eixo jw à magnitude
%% Figura do livro [s_mag_and_jw]: Gráfico da magnitude (em dB) de $X(s) = \frac{s-1}{s^3+4s^2+9s+10}$
%  = \frac{s-1}{(s+2)(s+1-j2)(s+1+j2)}$ (Fig. s_mag) com a identificação do correspondente
%  valores da transformada de Fourier (magnitude).
clf
meshc(svalues,svalues,20*log10(abs(Xs)));
hold on
wfreqs = linspace(-3,3,2*N);
s=1j*wfreqs;
Xs_in_w=(s-a)./((s-b).*(s-c).*(s-conj(c)));
plot3(real(s),imag(s),20*log10(abs(Xs_in_w)),'k','linewidth',2);
%plotar
xlabel('\sigma')
ylabel('j\omega')
zlabel('20 log_{10} |X(s)|');
view(best_view);
writeEPS('s_mag_and_jw')

%plotar apenas a resposta no eixo jw
%% Figura do livro [s_jw]: Os valores da magnitude da transformada de Fourier correspondentes à Fig.
%  s_mag_and_jw.
clf
plot3(real(s),imag(s),20*log10(abs(Xs_in_w)),'k','linewidth',2);
%plotar
xlabel('\sigma')
ylabel('j\omega')
zlabel('20 log_{10} |X(s)|');
view(best_view);
axis([-3 3 -3 3 -60 30])
grid
writeEPS('s_jw')

%plotar a resposta em frequência
%% Figura do livro [s_freqresponse]: Representação bidimensional da Fig. s_jw obtida com
%  comando freqs no MATLAB mostrando o pico em $\aw=2$ rad/s devido ao respectivo polo. Porque o
%  o sinal $x(t)$ é real e $X(\aw)$ exibe simetria hermitiana, apenas os gráficos para $\aw \ge 0$
%  são mostrados.
[B,A]=zp2tf(a,[b;c;conj(c)],1); %em vetores coluna
freqs(B,A)  %calcular a resposta em frequência em rad/s
writeEPS('s_freqresponse')
close all