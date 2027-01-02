%% Figura do livro [freqs_of_interest]: Magnitude da resposta em frequência de um filtro analógico prático
%  em escala linear ($|H(f)|$, superior) e em dB ($20\log_{10}|H(f)|$), que devem ser comparados ao
%  caso ideal da Fig. low_highpass_specs. Três frequências são de interesse: banda passante ($f_p=100$
%  Hz), frequências de corte ($f_c=158.5$ Hz) e de banda de rejeição ($f_r = 500$ Hz).
close all
Wp=2*pi*100;
Ws=2*pi*400;
Ap=1; %atenuação máxima permitida na banda passante em dB
As=20 %atenuação mínima permitida na banda de rejeição em dB
[filterOrder,Wcutoff] = buttord(Wp,Ws,Ap,As,'s')

[B,A]=butter(filterOrder,Wcutoff,'s');

%garantir que as frequências de interesse estejam incluídas na grade w:
fmax=500; %frequência máxima de w (em Hz)
w=sort([Wp Ws Wcutoff linspace(0,2*pi*fmax,200)]);
ndxWp = find(w==Wp); %necessário para makedatatip
ndxWs = find(w==Ws);
ndxWc = find(w==Wcutoff);

[H,w]=freqs(B,A,w);

subplot(211);
hLinearPlot = plot(w/(2*pi),abs(H));
ylabel('|H(f)| (linear)');
makedatatip(hLinearPlot,[ndxWp ndxWc ndxWs])
subplot(212);
hdBplot = plot(w/(2*pi),20*log10(abs(H)))
ylabel('|H(f)| (dB)');
xlabel('frequency (Hz)');
makedatatip(hdBplot,[ndxWp ndxWc ndxWs])

writeEPS('freqs_of_interest');


%plotar resposta em frequência, mostrar H(f) para um polo em s=-2
%% Figura do livro [freq_response_onepole]: Resposta em frequência de $H(\aw) = \frac{1}{j \aw + 2}$
%  representado na forma polar: magnitude (parte superior) e fase (parte inferior). As dicas de dados (data tips) indicam os valores
%  para $\\aw= \\pm 4$ rad/s.
B=1;
A=[1 2];
fmax=3; %frequência máxima de w (em Hz)
w=sort([-4 4 linspace(-2*pi*fmax,2*pi*fmax,200)]);
ndxW1 = find(w==-4);
ndxW2 = find(w==4);
[H,w]=freqs(B,A,w);
subplot(211);
hmagPlot = plot(w,abs(H));
ylabel('|H(f)| (linear)');
makedatatip(hmagPlot,[ndxW1 ndxW2])
subplot(212);
hphasePlot = plot(w,angle(H))
ylabel('Phase of H(f) (rad)');
xlabel('frequency (rad/s)');
makedatatip(hphasePlot,[ndxW1 ndxW2])
writeEPS('freq_response_onepole');

%% Figura do livro [freq_response_onepole_discrete]: Resposta em frequência de $H(e^{j\dw}) = \frac{1}{1 -
%  0.7e^{-j\dw}}$ representado em forma polar: magnitude (acima) e fase (abaixo). As dicas de dados
%  indicar os valores para $\dw=\pi/2$ rad.
clf
%plotar resposta em frequência, mostrar H(f) para um polo em s=-2
B=1;
A=[1 -0.7]; 
fmax=15/2/pi; %frequência máxima de w dividida por 2*pi
w=sort([-pi/2 pi/2 linspace(-2*pi*fmax,2*pi*fmax,200)]);
ndxW1 = find(w==-pi/2);
ndxW2 = find(w==pi/2);
[H,w]=freqz(B,A,w);
subplot(211);
hmagPlot = plot(w,abs(H));
ylabel('|H(e^{j \Omega})| (linear)');
%makedatatip(hmagPlot,[ndxW1 ndxW2])
makedatatip(hmagPlot,[ndxW2])
grid
ak_add3dots
subplot(212);
hphasePlot = plot(w,angle(H))
ylabel('Phase of H(e^{j \Omega}) (rad)');
xlabel('Angular frequency (rad)');
makedatatip(hphasePlot,[ndxW1 ndxW2])
grid
ak_add3dots
writeEPS('freq_response_onepole_discrete');

%% Figura do livro [freqz_onepole_discrete]: Versão da Fig. freq_response_onepole_discrete obtida
%  com o comando freqz(1,[1 -0.7]).
clf
freqz(B,A);
writeEPS('freqz_onepole_discrete');

%% Figura do livro [freq_response_butter6ord]: Polos (esquerda) e magnitude $|H(\aw)|$ (direita) para o
%  filtro Butterworth de sexta ordem da Listagem showQfactors. Os gráficos superiores são obtidos com o par
%  de polos com o menor $Q$, os gráficos do meio com quatro polos e os gráficos inferiores com todos
%  seis polos.
clf
%plota a contribuição de cada polo para H(f)
N=6;
Wc=100;
fmax=2*Wc;
w=linspace(-fmax,fmax,200);
myaxis = [-200 100 -120 120]
[z,p,k]=butter(N,Wc,'s');
somePoles=p(1:2);
subplot(321); zplane([],somePoles); axis(myaxis); xlabel('')
ylabel('j\omega'), title('Used poles')
subplot(322); [H,w]=freqs(1,poly(somePoles),w); plot(w,abs(H));
ylabel('|H(\omega)|')
somePoles=p(1:4);
subplot(323); zplane([],somePoles); axis(myaxis); xlabel('')
ylabel('j\omega')
subplot(324); [H,w]=freqs(1,poly(somePoles),w); plot(w,abs(H));
ylabel('|H(\omega)|')
somePoles=p(1:6);
subplot(325); zplane(z,somePoles); axis(myaxis)
ylabel('j\omega'), xlabel('\sigma')
subplot(326); [H,w]=freqs(k*poly(z),poly(somePoles),w); plot(w,abs(H));
ylabel('|H(\omega)|')
xlabel('\omega (rad/s)')
writeEPS('freq_response_butter6ord');

%% Figura do livro [freq_response_cheby16ord]: Semelhante à Fig. freq_response_butter6ord, mas com um
%  filtro Chebyshev Tipo 1 de sexta ordem. Observe que os polos estão mais próximos do eixo $j \aw$ do que para o
%  Filtro Butterworth e há ondulações na banda passante (um pico para cada polo).
clf
%também plota a contribuição de cada polo para H(f)
N=6;
Rp=1;
[z,p,k]=cheby1(N,Rp,Wc,'s');
somePoles=p(1:2);
subplot(321); zplane([],somePoles); axis(myaxis); xlabel('')
ylabel('j\omega'), title('Used poles')
subplot(322); [H,w]=freqs(1,poly(somePoles),w); plot(w,abs(H));
somePoles=p(1:4);
ylabel('|H(\omega)|')
subplot(323); zplane([],somePoles); axis(myaxis); xlabel('')
ylabel('j\omega')
subplot(324); [H,w]=freqs(1,poly(somePoles),w); plot(w,abs(H));
ylabel('|H(\omega)|')
somePoles=p(1:6);
subplot(325); zplane(z,somePoles); axis(myaxis)
ylabel('j\omega'), xlabel('\sigma')
subplot(326); [H,w]=freqs(k*poly(z),poly(somePoles),w); plot(w,abs(H));
xlabel('\omega (rad/s)')
ylabel('|H(\omega)|')
writeEPS('freq_response_cheby16ord');

%% Figura do livro [freq_response_ellip6ord]: Diagrama de polos e zeros (superior) e magnitude em dB (inferior) para o
%  filtro elíptico de sexta ordem da Listagem showQfactors. Este filtro tem zeros em $\aw = \pm
%  104.6303$, $\pm 116.8868$, $\pm 242.7541$ rad/s, cada um impondo um ``vale'' na magnitude
%  resposta, como a indicada para $\aw = 104.6303$.
close all
figure1=figure(1)
N=6;
Rp=1;
Rs=30;
Wp=Wc;
Wc=150;
fmax=2*Wc;
w=linspace(-fmax,fmax,200);
[z,p,k]=ellip(N,Rp,Rs,Wp,'s');
subplot(211); 
%zplane(z,p); %axis([-200 100 -200 200])
plot(real(z),imag(z),'o','MarkerSize',10)
hold on
plot(real(p),imag(p),'x','MarkerSize',10)
xlabel('Real Part')
ylabel('Imaginary Part')
axis([-50 20 -300 300])
grid
subplot(212); [H,w]=freqs(k*poly(z),poly(p),w); plot(w,20*log10(abs(H)));
xlabel('frequency (rad/s)')
ylabel('20 log_{10} |H(\omega)| (dB)')
axis([-300 300 -50 10])
% Criar textarrow
annotation(figure1,'textarrow',[0.7083 0.6548],[0.3323 0.2282],...
    'TextEdgeColor','none',...
    'String',{'First zero'});

writeEPS('freq_response_ellip6ord');