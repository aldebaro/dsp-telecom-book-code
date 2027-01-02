%Notação baseada na referência:
%[1] https://en.wikipedia.org/wiki/Undersampling
fc=600e6; %frequência central (da portadora) em Hz
BW=10e3; %largura de banda em banda base (de 0 à frequência máxima) em Hz
fh=fc+BW; %supor um sinal de banda dupla (DSB)
fl=fc-BW;

%Encontrar a frequência de amostragem mínima de acordo com [1]:
nmax=floor(fh/(fh-fl))
fsmin=2*fh/nmax
fsmax=2*fl/(nmax-1)

%Como o fs mínimo pode exigir filtros ideais, encontre outras opções:
%impor o passo (resolução) desta análise:
N=10; %tentar N+1 opções
delta_n=nmax/N; 
%A escolha abaixo pode impactar a inversão de fase:
choose_n_even = 0; %use 1 ou 0 para escolher valores pares ou ímpares de n. 
if choose_n_even == 1 
    n=0:delta_n:nmax;
    n(1)=2;
else
    n=3:delta_n:nmax;
    n(N+1)=nmax;
end
disp('Some possible sampling frequency fs values:')
fs_options=zeros(N+1,2);
for i=1:N+1
    fs_options(i,1)=2*fh/n(i); %fsmin
    fs_options(i,2)=2*fl/(n(i)-1); %fsmax
    disp(['Range of possible fs=[' num2str(fs_options(i,1)) ', ' ...
        num2str(fs_options(i,2)) '] for n=' num2str(n(i))])
end
%escolha alguma fs dentro de um intervalo válido:
option_chosen=5; %você pode fazer um laço aqui: for option_chosen=1:N+1
fs=0.5*(fs_options(option_chosen,1)+fs_options(option_chosen,2)); 
ak_plot_undersampling(fc,fs,BW) %agora plotar 
%caso você tenha feito o loop: pause; end