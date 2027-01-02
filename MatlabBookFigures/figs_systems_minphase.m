%% Figura do livro [minphase_example]: Respostas em frequência de $H_{non}(z)$ e seu de fase mínima
%  contraparte $H_{min}(z)$.
snip_systems_minphase
axis tight
xlabel('Normalized Frequency (\times \pi rad/sample)');
subplot(211), ylabel('Magnitude'), grid
myaxis = axis; myaxis(2)=1; axis(myaxis);
subplot(212), ylabel('Phase (rad)'), grid
myaxis = axis; myaxis(2)=1; axis(myaxis);
writeEPS('minphase_example')

%atraso de grupo
%% Figura do livro [minphase_groupdelay]: Atraso de grupo para os sistemas de fase não mínima e de fase mínima da
%  Fig. minphase_example.
clf
[D,w]=grpdelay(B,A); %atraso de grupo para H(z) original
[Dmin,w]=grpdelay(Bmin,A); w=w/pi; %para H(z) de fase mínima
%w = w/pi;
h = plot(w,D,w,Dmin);
ak_styleCurves(h);
axis tight
xlabel('Normalized Frequency (\times \pi rad/sample)');
myaxis = axis; myaxis(2)=1; axis(myaxis);
ylabel('Group delay (samples)')
legend('non-min','min-phase'), grid
writeEPS('minphase_groupdelay')
