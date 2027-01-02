function [xt, t, x_parcels] = ak_sinc_interpolation(xn, Ts, origin_n0, textra)
%function [xt, t, x_parcels] = ak_sinc_interpolation(xn, Ts, origin_n0, textra)
%Ilustrar interpolação sinc ideal de amostras em tempo discreto xn com
%intervalo de amostragem Ts, começando no índice de amostra origin_n0 e estendendo-se
%por textra segundos em torno de origin_n0*Ts.
if nargin < 2
    Ts = 1;
end
if nargin < 3
    origin_n0 = 0; %supor que x[n] começa em 0
end
if nargin < 4
    textra = 5*Ts;
end
nextra = ceil(textra/Ts);

num_discrete_samples = length(xn);

nstart = origin_n0-nextra;
nend = origin_n0+nextra;

%% Adotar uma taxa de amostragem mais rápida para aumentar a resolução
L=2000; %fator de sobreamostragem
%use m=n*L em vez de n para relacionar m e n
mstart = nstart*L;
mend = nend*L;
total_samples = mend - mstart + 1;

x_parcels = zeros(num_discrete_samples, total_samples);
xt = zeros(1, total_samples);
T=Ts/L; %pequeno intervalo de amostragem para maior resolução
t = (mstart:mend)*T;
n = origin_n0:(origin_n0+num_discrete_samples-1);

for nn=1:num_discrete_samples
    this_n = n(nn);
    %Estamos sempre atrasando os sinais em n*Ts
    my_sinc=xn(nn)*sinc((t-this_n*Ts)/Ts); %sinc centrada em this_n*Ts
    x_parcels(nn,:)=my_sinc;
    xt = xt + my_sinc;
end

if nargout < 1
    plot(t,xt,'LineWidth',1.5);
    C=get(gca,'colororder');
    newcolors = [0.83 0.14 0.14
             1.00 0.54 0.00
             0.47 0.25 0.80];
    C=[C(1,:)
        newcolors
        C(2:end,:)];
    set(gca,'colororder',C);
    [num_colors, ~] = size(C);
    hold on
    for i=1:num_discrete_samples
        j=rem(i,num_colors-1)+2; %pular a cor já utilizada
        plot(t,x_parcels(i,:),'--','Color',C(j,:));
        stem(n*Ts,xn,'Color',C(j,:));
        plot(n(i)*Ts,xn(i),'x','MarkerSize',20,'Color',C(j,:),'LineWidth',2.5);
    end
    y_zeros = t(1):Ts:t(end);
    stem(y_zeros,zeros(1,length(y_zeros)),'o','Color','k');
    xlabel('t (s)');
    ylabel('x(t)')
    hold off
end
