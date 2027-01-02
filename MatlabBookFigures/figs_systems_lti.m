% Criar figura
%% Figura do livro [ltidiagram]: Diagrama de sistemas, enfatizando os lineares e invariantes no tempo (LTI)
%  sistemas e os sistemas descritos por diferenciais (ou de diferenças) lineares com coeficientes constantes
%  equações (LCCDE).
clf
figure1 = figure(1);

% Criar elipse
annotation(figure1,'ellipse',[0.1245 0.3889 0.374 0.2996]);

% Criar elipse
annotation(figure1,'ellipse',[0.2606 0.3788 0.374 0.2996]);

% Criar textbox
annotation(figure1,'textbox',[0.5134 0.4494 0.128 0.09921],...
    'String',{'Time-','invariant'},...
    'FitBoxToText','off',...
    'LineStyle','none');

% Criar textbox
annotation(figure1,'textbox',[0.1577 0.4673 0.0878 0.05952],...
    'String',{'Linear'},...
    'FitBoxToText','off',...
    'LineStyle','none');

% Criar textbox
annotation(figure1,'textbox',[0.3504 0.5742 0.06036 0.05952],...
    'String',{'LTI'},...
    'FitBoxToText','off',...
    'LineStyle','none');

% Criar textbox
annotation(figure1,'textbox',[0.328 0.477 0.0878 0.05952],...
    'String',{'LCCDE','(rest)'},...
    'FitBoxToText','off',...
    'LineStyle','none');

% Criar elipse
annotation(figure1,'ellipse',[0.3075 0.4212 0.13016 0.13]);

writeEPS('ltidiagram','none')

%% Figura do livro [convolution_example]: Exemplo de convolução entre
%  $x[n]=2\delta[n]-3\delta[n-1]+4\delta[n-2]$ e $h[n]=-2\delta[n]+\delta[n-1]+2\delta[n-2]$. A
%  os gráficos superior esquerdo e superior direito são $x[n]$ e $y[n]$, respectivamente, e cercam o gráfico de $h[n]$.
%  Os outros gráficos são os três impulsos de $x[n]$ (à esquerda) e os termos correspondentes que compõem
%  $y[n]$ (direita).
clf
close all
%ilustrar a convolução
x=[2 -3]; nx=[0 1];
h=[1 -2 1]; nh=[0 1 2];
y=x(1)*[h 0]+x(2)*[0 h];
myaxis=[-1 4 -4 6];

subplot(321);
stem(nx,x); axis(myaxis); 
ylabel('x[n]')
subplot(322);
stem(0:3,y); axis([-1 4 -10 10]); ylabel('y[n]')
subplot(323);
stem(nx(1),x(1)); axis(myaxis); 
ylabel('1st impulse')
subplot(324);
stem(nh+nx(1),x(1)*h); axis(myaxis); 
ylabel('2h[n]')
subplot(325);
stem(nx(2),x(2)); axis(myaxis); 
ylabel('2nd impulse')
subplot(326);
stem(nh+nx(2),x(2)*h); axis(myaxis); 
ylabel('-3h[n-1]')
writeEPS('convolution_example')

%% Figura do livro [continuous_discrete_conv]: Convolução de um pulso $p(t) = 4 \rect(5t-0.5)$ com
%  em si, obtido com a Listagem snip_systems_continuous_discrete_conv.
clf
snip_systems_continuous_discrete_conv
writeEPS('continuous_discrete_conv')