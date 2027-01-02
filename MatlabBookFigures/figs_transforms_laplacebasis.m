clear all
%% Figura do livro [laplace_basis]: Parte real de $e^{st} = e^{(\sigma + j 10 \pi)t}$ para $\sigma = 0.3$
%  (esquerda) e $\sigma = -0.3$ (direita), equivalentemente o núcleo (kernel) de análise $e^{(-\sigma' + j 10 \pi)t}$
%  com $\sigma' = -0.3$ e $\sigma' = 0.3$. A exponencial complexa $e^{j 10 \pi t}$ corresponde
%  a uma frequência de 5 Hz e a envoltória de amplitude é imposta por $e^{\sigma t}$.
clf
sigma = 0.3; w = 2*pi*5; %frequência de 5 Hz
s=sigma+j*w; %definir a variável complexa s
t=linspace(0,3,1000); %intervalo de [0, 3] seg.
x=exp(s*t); %o sinal
envelope = exp(sigma*t); %a envoltória do sinal

s1 = ak_plotStyle(1);
s3 = ak_plotStyle(3);

subplot(121); plot(t,real(x), s1.args{:});
hold on
plot(t,envelope, '--', 'Color', s3.color, 'LineWidth', 1.8, 'Tag', 'AK_STYLED');
grid on;
ylabel('Real\{e^{(0.3+j10 \pi) t}\}');
xlabel('t (s)');

sigma = -0.3; w = 2*pi*5; %frequência de 5 Hz
s=sigma+j*w; %definir a variável complexa s
x=exp(s*t);
envelope = exp(sigma*t);
subplot(122); plot(t,real(x), s1.args{:});
hold on
plot(t,envelope, '--', 'Color', s3.color, 'LineWidth', 1.8, 'Tag', 'AK_STYLED');
grid on;
xlabel('t (s)');
ylabel('Real\{e^{(-0.3+j10 \pi) t}\}');
legend('e^{st}','e^{\sigma t}')

writeEPS('laplace_basis');