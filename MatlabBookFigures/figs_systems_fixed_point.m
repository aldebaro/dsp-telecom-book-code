%Filtro passa-faixa de 8ª ordem
%% Figura do livro [quantized_filter1_zp]: Zeros e polos para os filtros original e quantizado
%  discutido na Fig. quantized_filter1.
clf
Apass=5; %ondulação (ripple) máxima na banda passante
Astop=40; %atenuação mínima na banda de rejeição
Fs=500; % frequência de amostragem
Wr1=10/(Fs/2); 
Wp1=20/(Fs/2); 
Wp2=120/(Fs/2);
Wr2=140/(Fs/2);

[N, Wp] = ellipord([Wp1 Wp2], [Wr1 Wr2], Apass, Astop) %encontrar a ordem
[z,p,k]=ellip(N,Apass,Astop,Wp); %projetar filtro digital elíptico
[B, A]=zp2tf(z,p,k); %converter zp para função de transferência
%B=[ 4.49938252e-002 -1.01952015e-001 7.64466628e-002 -9.01676003e-002 1.41510490e-001 -9.01676003e-002 7.64466628e-002 -1.01952015e-001 4.49938252e-002]
%A=[ 1.00000000e+000 -4.66446742e+000 1.07149840e+001 -1.62396019e+001 1.78271682e+001 -1.43691903e+001 8.29516289e+000 -3.14970301e+000 6.00870577e-001]

%Usando Octave, estude a quantização dos coeficientes do filtro
% o número b de bits é b = is + ds + 1
if 0
    is=7; % número de bits para a parte inteira
    ds=8; % número de bits para a parte decimal
    Bq=fixed(is,ds,B);
    Aq=fixed(is,ds,A);
end
%Os resultados gerados pelo Octave são:
Aq=[  1.00000000e+000 -4.66796875e+000 1.07148438e+001 -1.62421875e+001 1.78242188e+001 -1.43710938e+001 8.29296875e+000 -3.15234375e+000 5.97656250e-001];
Bq=[  4.29687500e-002 -1.05468750e-001 7.42187500e-002 -9.37500000e-002 1.40625000e-001 -9.37500000e-002 7.42187500e-002 -1.05468750e-001 4.29687500e-002];

clf
zplane(B,A);
hold on
s3 = ak_plotStyle(3);
zerosBq = roots(Bq);
polesBq = roots(Aq);
plot(real(zerosBq),imag(zerosBq),'s','Color',s3.color,'MarkerSize',8,'LineWidth',1.5,'Tag','AK_STYLED');
plot(real(polesBq),imag(polesBq),'*','Color',s3.color,'MarkerSize',10,'LineWidth',1.5,'Tag','AK_STYLED');
writeEPS('quantized_filter1_zp');

%% Figura do livro [quantized_filter1]: A resposta em magnitude original do filtro de oitava ordem e
%  sua versão quantizada em Q7.8 de 16 bits por coeficiente ($b_i=7$ e $b_f=8$).
clf
[Hq,w]=freqz(Bq,Aq);
[H,w]=freqz(B,A);
h = plot(w,20*log10(abs(H)), w,20*log10(abs(Hq)));
ak_styleCurves(h);
grid
xlabel('\Omega (rad)');
ylabel('|H(e^{j \Omega})| (dB)');
legend('Original','Quantized');
axis tight
writeEPS('quantized_filter1');

%segundo caso, mais bits
%% Figura do livro [quantized_filter2]: Magnitude do filtro quantizado com Q10.15 usando 26 bits
%  ($b_i=10$ e $b_f=15$) e o filtro original de ordem 8 na Fig. quantized_filter1.
clf
if 0
    is=10; % número de bits para a parte inteira
    ds=15; % número de bits para a parte decimal
    Bq=fixed(is,ds,B);
    Aq=fixed(is,ds,A);
end
%Os resultados gerados pelo Octave são:
Aq=[  1.00000000e+000 -4.66448975e+000 1.07149658e+001 -1.62396240e+001 1.78271484e+001 -1.43692017e+001 8.29513550e+000 -3.14971924e+000 6.00860596e-001];
Bq=[  4.49829102e-002 -1.01959229e-001 7.64465332e-002 -9.01794434e-002 1.41510010e-001 -9.01794434e-002 7.64465332e-002 -1.01959229e-001 4.49829102e-002];

clf
[Hq,w]=freqz(Bq,Aq);
[H,w]=freqz(B,A);
h = plot(w,20*log10(abs(H)), w,20*log10(abs(Hq)));
ak_styleCurves(h);
grid
xlabel('\Omega (rad)');
ylabel('|H(e^{j \Omega})| (dB)');
legend('Original','Quantized');
axis tight
writeEPS('quantized_filter2');

%filtro de ordem mais alta
Astop=80; %atenuação mínima na banda de rejeição

[N, Wp] = ellipord([Wp1 Wp2], [Wr1 Wr2], Apass, Astop) %encontrar a ordem
[z,p,k]=ellip(N,Apass,Astop,Wp); %projetar filtro digital elíptico
[B, A]=zp2tf(z,p,k); %converter zp para função de transferência
if 0
    is=10; % número de bits para a parte inteira
    ds=15; % número de bits para a parte decimal
    Bq=fixed(is,ds,B);
    Aq=fixed(is,ds,A);
end
%Os resultados gerados pelo Octave são:
Bq=[  3.50952148e-003 -1.31225586e-002 1.76086426e-002 -1.65100098e-002 2.35595703e-002 -2.07824707e-002 2.56347656e-003 -3.05175781e-005 -2.59399414e-003 2.07519531e-002 -2.35900879e-002 1.64794922e-002 -1.76391602e-002 1.30920410e-002 -3.54003906e-003];
Aq=[  1.00000000e+000 -8.42071533e+000 3.52041016e+001 -9.73892517e+001 1.99647552e+002 -3.20799896e+002 4.16225616e+002 -4.42569916e+002 3.87353180e+002 -2.77711517e+002 1.60621155e+002 -7.27270508e+001 2.43822937e+001 -5.41464233e+000 5.99670410e-001];

%% Figura do livro [quantized_filter3]: Respostas em magnitude para o filtro original de ordem 14 e sua
%  versão quantizada com $b=26$ bits ($b_i=10$ e $b_f=15$).
clf
[Hq,w]=freqz(Bq,Aq);
[H,w]=freqz(B,A);
h = plot(w,20*log10(abs(H)), w,20*log10(abs(Hq)));
ak_styleCurves(h);
grid
xlabel('\Omega (rad)');
ylabel('|H(e^{j \Omega})| (dB)');
legend('Original','Quantized');
axis tight
writeEPS('quantized_filter3');

%% Figura do livro [quantized_filter3_zp]: Zeros e polos para o filtro correspondente na Fig.
%  quantized_filter3. Observe a ocorrência de polos fora do círculo unitário, que tornam o filtro quantizado
%  filtro instável.
clf
zplane(B,A);
hold on
s3 = ak_plotStyle(3);
zerosBq = roots(Bq);
polesBq = roots(Aq);
plot(real(zerosBq),imag(zerosBq),'s','Color',s3.color,'MarkerSize',8,'LineWidth',1.5,'Tag','AK_STYLED');
plot(real(polesBq),imag(polesBq),'*','Color',s3.color,'MarkerSize',10,'LineWidth',1.5,'Tag','AK_STYLED');
writeEPS('quantized_filter3_zp');
