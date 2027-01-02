window_choice = 1; %escolha uma entre 3 janelas possíveis
alpha=8.5; %especifica a frequência do cosseno
clf, N=32; A=6; %limpar figura, comprimento da FFT, amplitude do cosseno
Wc=(alpha*2*pi)/N; %frequência do cosseno em radianos
n=0:N-1; x=A*cos(Wc*n); %gerar N amostras do cosseno
switch (window_choice)
  case 1
    this_window = rectwin(N);
  case 2
    this_window = hanning(N);
  case 3
    this_window = flattopwin(N);
end
amplitude_scaling = sum(this_window); %normalização coerente de ganho DC
xw = x.* transpose(this_window); %multiplicar no domínio do tempo
Xw_scaled_fft = fft(xw)/amplitude_scaling; %FFT de N pontos e aplica escala
max_fft_amplitude = max(abs(Xw_scaled_fft));
disp(['Max(abs(scaled FFT)) = ' num2str(max_fft_amplitude )])
scalloping_loss=(A/2)-max_fft_amplitude;
disp(['Scalloping loss = ' num2str(scalloping_loss)])
disp(['Correct amplitude (Volts) = ' num2str(A)])
disp(['Estimated amplitude (Volts) = ' num2str(2*max_fft_amplitude)])
amplitude_error = A - 2*max_fft_amplitude;
disp(['Amplitude error (Volts) = ' num2str(amplitude_error)])
disp(['Amplitude error (%) = ' num2str(100*amplitude_error/A)])
ak_impulseplot([A/2, A/2],[Wc,2*pi-Wc]/pi,[]); %plotar impulsos de cosseno
hold on, stem([0:N-1]*(2*pi/N)/pi,abs(Xw_scaled_fft),'or')
xlabel('Angular frequency \Omega (rad) normalized by \pi')
ylabel('Spectrum magnitude'), grid
legend('DTFT (impulse area divided by 2\pi)', 'FFT magnitude')
