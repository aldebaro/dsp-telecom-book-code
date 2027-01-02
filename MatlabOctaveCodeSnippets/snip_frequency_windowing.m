W0 = 1; % frequência angular do sinal em rad
A = 3; % amplitude do sinal em V
N = 1000; % duração da janela em amostras
rect_window = ones(1, N); % janela retangular
M = 10000; % amostras para representar sinal de duração infinita
n = 0:M-1; % eixo de tempo discreto de longa duração
x = A*cos(2*pi*W0*n); % sinal de longa duração
xw = x(1:N) .* rect_window; % janelamento
subplot(311)
w=[-W0 W0]; Xw=0.5*pi*[A A]; 
h=ak_impulseplot(Xw,w,[]);
xlabel(''), ylabel('X(e^{j\Omega})')
axis([-pi pi 0 A*N/2+2])
%ak_makedatatip(h,[-W0, Xw(1)])
whereToPlace='auto'; ak_makedatatip(h,[W0, Xw(2)], whereToPlace)
subplot(312)
% discretizar o eixo de frequência em um grande número M de pontos
Omega = linspace(-pi, pi, M); 
%adicionar valores de frequência de interesse para facilitar os gráficos
Omega = sort([Omega -W0 W0 0]);
W_div_2 = Omega/2; %acelera as coisas calculando apenas uma vez
rect_window_dtft=(sin(N*W_div_2)./sin(W_div_2)).*exp(-1j*W_div_2*(N-1));
rect_window_dtft(isnan(rect_window_dtft))=N; %Regra de L'Hôpital para corrigir NaN se 0/0
h=plot(Omega, abs(rect_window_dtft));
xlabel(''), ylabel('W(e^{j\Omega})')
axis([-pi pi 0 A*N/2+2])
whereToPlace='auto'; ak_makedatatip(h,[0, N], whereToPlace)
subplot(313)
W_div_2 = (Omega+W0)/2; %acelera as coisas calculando apenas uma vez
dtft_parcel1=(sin(N*W_div_2)./sin(W_div_2)).*exp(-1j*W_div_2*(N-1));
dtft_parcel1(isnan(dtft_parcel1))=N; %Regra de L'Hôpital para corrigir NaN se 0/0
W_div_2 = (Omega-W0)/2; %acelera as coisas calculando apenas uma vez
dtft_parcel2=(sin(N*W_div_2)./sin(W_div_2)).*exp(-1j*W_div_2*(N-1));
dtft_parcel2(isnan(dtft_parcel2))=N; %Regra de L'Hôpital para corrigir NaN se 0/0
Xw = (A/2)*(dtft_parcel1 + dtft_parcel2);
h=plot(Omega, abs(Xw));
axis([-pi pi 0 A*N/2+2])
W0_index = find(Omega==-W0);
whereToPlace='southeast'; ak_makedatatip(h,[-W0, Xw(W0_index)], whereToPlace)
xlabel('\Omega (rad)'), ylabel('|X_w(e^{j\Omega})|')