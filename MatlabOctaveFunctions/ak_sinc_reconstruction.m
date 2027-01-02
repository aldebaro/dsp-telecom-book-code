function [x_reconstructed, x_parcels, t_oversampled, ...
    t_oversampled_expanded] = ak_sinc_reconstruction(n, x, Ts, ...
    n_oversampled, xo, textra)
%function [x_reconstructed, x_parcels, t_oversampled, ...
%    t_oversampled_expanded] = ak_sinc_reconstruction(n, x, Ts, ...
%    n_oversampled, xo, textra)
%% Ilustrar reconstrução sinc perfeita
%Entradas:
%n - vetor com inteiros como abscissa de x
%x - amostras do sinal a ser reconstruído
%Ts - intervalo de amostragem (em segundos)
%n_oversampled - vetor com inteiros como abscissa de x sobreamostrado
%xo - x sobreamostrado, a ser usado para fins de comparação
%textra - tempo extra (em s) a ser adicionado para fins de visualização
%Saídas:
%x_reconstructed - sinal reconstruído
%x_parcels - matriz com os sincs individuais usados em x_reconstructed
%t_oversampled - tempo discreto em segundos, correspondente a
%                entrada n_oversampled multiplicada pelo Ts sobreamostrado
%t_oversampled_expanded - semelhante a t_oversampled, mas com
%                         adição de textra no início e no fim
if nargin < 6
    textra = 0; %5*Ts;
end
if sum(logical(rem(n,1))) ~= 0 %verificar se o vetor tem apenas inteiros
     error('Elements of vector n must be integers!')
end
if sum(logical(rem(n_oversampled,1))) ~= 0 %verificar se são inteiros
     error('Elements of vector n_oversampled must be integers!')
end

num_discrete_samples = length(x);
if length(n) ~= num_discrete_samples
    error('Lengths of n and xn must be the same!')
end

num_oversampled_samples = length(xo);
if length(n_oversampled) ~= num_oversampled_samples
    error('Lengths of n_oversampled and xo must be the same!')
end

%o fator de sobreamostragem pode ser encontrado por
%N_o = L (N-1) + 1, where N is the number of samples
%em x e L é o fator de sobreamostragem
oversampling_factor = (num_oversampled_samples-1) / (num_discrete_samples-1);
if mod(oversampling_factor,1) ~= 0
    error('Oversampling factor must be an integer!')
end
oversampled_Ts = Ts/oversampling_factor;

%% Criar eixo temporal expandido para auxiliar a visualização, se solicitado
%obter o número de amostras a serem adicionadas antes e depois do sinal original
nextra = ceil(textra/oversampled_Ts); 

n_oversampled_expanded = n_oversampled(1)-nextra:n_oversampled(end)+nextra;
t_oversampled_expanded = n_oversampled_expanded*oversampled_Ts;

total_samples = length(t_oversampled_expanded);
%% Encontrar a parcela correspondente a cada sinc e somá-las para
% compor x_reconstructed
x_parcels = zeros(num_discrete_samples, total_samples);
x_reconstructed = zeros(1, total_samples);
for ncounter=1:num_discrete_samples
    this_n = n(ncounter); %valor de n, por exemplo, n=-4
    %Sinc atrasado por this_n*Ts:
    this_sinc=x(ncounter)*sinc((t_oversampled_expanded-this_n*Ts)/Ts);
    x_parcels(ncounter,:)=this_sinc; %salvar esta sinc
    x_reconstructed = x_reconstructed + this_sinc; %adicionar contribuição sinc
end

%criar vetor caso se deseje plotar os resultados
t_oversampled = n_oversampled*oversampled_Ts;
if nargout < 1
    %plotar resultados
    ak_plot_sinc_reconstruction(n, x, Ts, t_oversampled, xo, ...
        t_oversampled_expanded,x_reconstructed,x_parcels);
end
