function figs_transforms_dtfs_pulse
%% Figura do livro [dtfs_pulse]: Três períodos de cada sinal: trem de pulsos $x[n]$ com $N=20$ e
%  $N_1=10$ e amplitude assumida em volts (a), a magnitude (b) e a fase (c) de sua DTFS.
close all

N=20; N1=10; %é o período e N1 o ciclo de trabalho (duty cycle)
plotPulseDTFSWithPhase(N, N1);
writeEPS('dtfs_pulse','font12Only');

%% Figura do livro [dtfs_pulse_duty_1]: Comportamento quando $N_1$ da Fig. dtfs_pulse é diminuído de $N_1=4$
%  para 1.
N=20; N1=1; %é o período e N1 o ciclo de trabalho (duty cycle)
plotPulseDTFS(N, N1);
writeEPS('dtfs_pulse_duty_1','font12Only');

%% Figura do livro [dtfs_pulse_duty_2]: Comportamento quando $N_1$ da Fig. dtfs_pulse é diminuído de $N_1=4$
%  para 1.
N=20; N1=2; %é o período e N1 o ciclo de trabalho (duty cycle)
plotPulseDTFS(N, N1);
writeEPS('dtfs_pulse_duty_2','font12Only');

%% Figura do livro [dtfs_pulse_duty_3]: Comportamento quando $N_1$ da Fig. dtfs_pulse é diminuído de $N_1=4$
%  para 1.
N=20; N1=3; %é o período e N1 o ciclo de trabalho (duty cycle)
plotPulseDTFS(N, N1);
writeEPS('dtfs_pulse_duty_3','font12Only');

%% Figura do livro [dtfs_pulse_duty_4]: Comportamento quando $N_1$ da Fig. dtfs_pulse é diminuído de $N_1=4$
%  para 1.
N=20; N1=4; %é o período e N1 o ciclo de trabalho (duty cycle)
plotPulseDTFS(N, N1);
writeEPS('dtfs_pulse_duty_4','font12Only');

end

function plotPulseDTFS(N, N1)
clf
xn=[ones(1,N1) zeros(1,N-N1)]; %usado pela FFT e para o gráfico
if 1
    k=0:N-1;
    Xk=(1/N)*(sin(k*N1*pi/N)./sin(k*pi/N)).*exp(-j*k*pi/N*(N1-1));
    Xk(1)=N1/N;
else
    Xk=fft(xn)/N;
end

xnall = [xn xn xn];
Xkall = [Xk Xk Xk];
subplot(211)
stem(0:3*N-1,xnall,'o')
xlabel('n'), ylabel('x[n] (V)')
ak_add3dots
%subplot(212), plot(0:3*N-1,abs(Xkall),'o')
subplot(212), stem(0:3*N-1,abs(Xkall))
hold on, plot(0:3*N-1,abs(Xkall),':r') %ficou feio
%axis([0 60 0 0.5])
ak_add3dots
xlabel('k'), ylabel('|X[k]| (V)')
end

function plotPulseDTFSWithPhase(N, N1)
clf
xn=[ones(1,N1) zeros(1,N-N1)]; %usado pela FFT e para o gráfico
if 1
    k=0:N-1;
    Xk=(1/N)*(sin(k*N1*pi/N)./sin(k*pi/N)).*exp(-j*k*pi/N*(N1-1));
    Xk(1)=N1/N;
else
    Xk=fft(xn)/N;
end

xnall = [xn xn xn];
Xkall = [Xk Xk Xk];
subplot(311)
stem(0:3*N-1,xnall)
xlabel('n'), ylabel('x[n] (V)')
ak_add3dots
subplot(312), stem(0:3*N-1,abs(Xkall))
%hold on, plot(0:3*N-1,abs(Xkall),':r') %ficou feio
if 1 %apenas para embelezar quando N=20 e N1=10
    axis([0 60 0 0.5])
end
ak_add3dots
xlabel('k'), ylabel('|X[k]| (V)')
subplot(313), stem(0:3*N-1,angle(Xkall))
%subplot(313), stem(0:3*N-1,unwrap(angle(Xkall)))
xlabel('k'), ylabel('angle(X[k]), (rad)')
ak_add3dots
end