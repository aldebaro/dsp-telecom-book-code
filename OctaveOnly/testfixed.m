function [y_cq_iq_pq, y_my, y_matlab]=testfixed
% function [y_cq_iq_pq, y_my, y_matlab]=testfixed
randn('seed',0); %reiniciar a semente de randn
N=100; %número de amostras
x=randn(1,N); %gerar N amostras aleatórias
y=zeros(size(x)); %pré-alocar espaço para a saída
M=4; %ordem do filtro
[B,A]=butter(M,0.3); %projetar filtro IIR
is=4; % número de bits para a parte inteira
ds=4; % número de bits para a parte decimal
xf=fixed(is,ds,x); %criar variáveis em ponto fixo
yf=fixed(is,ds,y);
Bf=fixed(is,ds,B);
Af=fixed(is,ds,A);
acc=fixed(2*is,2*ds+1,0); %acumul. tem precisão dupla
zeroReference=acc; %Não é possível definir acc=0 se acc for FixedPoint
%tudo quantizado: coeficientes, entrada, processamento interno:
y_cq_iq_pq=myFilter(acc,Bf,Af,xf,yf,zeroReference);
%1) sem quantização usando myFilter:
acc=0; zeroReference=acc;
y_my=myFilter(acc,B,A,x,y,zeroReference);
%2) sem quantização usando filter do Matlab:
y_matlab=filter(B,A,x);
if nargout == 0
    clf
    n=0:length(y_my)-1;
    plot(n,y_cq_iq_pq.x,n,y_my,n,y_matlab);
    %plot(n,y_my,n,y_matlab);
    legend('Quantized','Not (my)','Not (Matlab)');
end
endfunction
function y = myFilter(acc,b,a,xn,yn,zeroReference)
M=length(b)-1;
N=length(a)-1;
%Nota: este código não trata o transitório nas primeiras amostras. 
%Assumirá valores 0. Poderia assumir N >= M
for n=N+1:length(xn) %após o transitório
    acc = zeroReference; %reinicia o acumulador
    for i=0:M
        acc = acc + b(i+1)*xn(n-i); %implementa o numerador
    end
    for i=1:N %Note que o código assume A(1) = 1
        acc = acc - a(i+1)*yn(n-i);%implementa o denominador
    end
    yn(n) = acc; %atualizar a saída
end
y=yn;
endfunction