function x_hat=ak_nonuniform_quantizer(x,codebook)
%  function x_hat=ak_nonuniform_quantizer(x,codebook)
%Encontra a saída para um quantizador não uniforme descrito por codebook.
%Entradas:  x são os números escalares de entrada a serem quantizados.
%         codebook - conjunto de níveis de saída do quantizador organizados como um vetor
%Saída: x_hat contém as saídas do quantizador
%Uso:
%x=[1,0,-1,-2,0.1,3], c=[-2,-1,0,1], x_hat=ak_nonuniform_quantizer(x,c)
if ~isvector(x)
   error('Input must be a scalar or a vector');
end
if ~isvector(codebook)
   error('Codebook must be a vector');
end
x=transpose(x(:)); %garantir que x seja um vetor linha
codebook=transpose(codebook(:)); %garantir que constel seja um vetor linha

S=length(x);
x_hat=zeros(1,S); %pré-alocar espaço para S saídas
for i=1:S %laço sobre todos os S vetores de entrada em x
    this_error = x(i) - codebook;
    this_error = this_error .* this_error; %erro quadrático
    [min_value, min_index] = min(this_error);
    x_hat(i) = codebook(min_index);
end