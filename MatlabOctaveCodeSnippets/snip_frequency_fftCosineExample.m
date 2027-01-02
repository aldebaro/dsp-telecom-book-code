function snip_frequency_fftCosineExample(N, alpha)
% function snip_frequency_fftCosineExample(alpha)
% Sobrepõe a DTFT e a FFT de um cosseno janelado,
% assumindo a janela retangular.
% N     - comprimento da FFT
% alpha - especifica a frequência angular do cosseno Wc como
%         Wc=(alpha*2*pi)/Nfft, where Wc is in radians
A=6; %amplitude do cosseno
if alpha > N/2
    error('alpha cannot be larger than N/2')
end
Wc=(alpha*2*pi)/N; %frequência do cosseno em radianos
%% Calcular os valores da DTFT em uma grade fina
M=1000; %número de pontos de amostra para visualização da DTFT
% discretizar o eixo de frequência em um grande número M de pontos:
Omega = linspace(-pi, pi, M); 
%adicionar valores de frequência de interesse para facilitar os gráficos
Omega = sort([Omega -Wc Wc 0]);
Xw = (A/2)*(rect_dtft(Omega+Wc,N) + rect_dtft(Omega-Wc,N)); %DTFT
%% Calcular a DFT
n=0:N-1; x=A*cos(Wc*n); %gerar N amostras do cosseno
Xfft = fftshift(fft(x)); %calcular a FFT com N pontos e deslocamento (shift)
deltaW = 2*pi/N;  %o círculo unitário foi dividido em N fatias
if rem(N,2) == 0
    W_fft = -pi:deltaW:pi-deltaW; %N é par
else
    W_fft = -pi+(deltaW/2):deltaW:pi-(deltaW/2); %N é ímpar
end
%% Plotar e calcular a perda por escalonamento (scalloping loss)
plot(Omega,abs(Xw)),hold on, stem(W_fft,abs(Xfft),'or')
xlabel('Angular frequency \Omega (rad)')
ylabel('|X_w(e^{j\Omega})|'), legend('DTFT','DFT')
grid, axis tight
disp(['Max(abs(FFT))=' num2str(max(abs(Xfft)))])
disp(['Scalloping loss in DTFT=' num2str(A*N/2-max(abs(Xfft)))])
end
function rect_window_dtft = rect_dtft(Omega, N)
    %DTFT da janela retangular
    W_div_2 = Omega/2; %metade dos ângulos (pré-computar para acelerar)
    rect_window_dtft=(sin(N*W_div_2)./sin(W_div_2)).*exp(-1j*W_div_2*(N-1));
    %Usa a regra de L'Hôpital para corrigir NaN se 0/0:
    rect_window_dtft(isnan(rect_window_dtft))=N; 
end