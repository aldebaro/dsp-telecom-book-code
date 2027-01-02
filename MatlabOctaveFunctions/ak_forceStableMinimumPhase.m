function Bmin = ak_forceStableMinimumPhase(B, tol)
% function Bmin = ak_forceStableMinimumPhase(B, tol)
% B possui os coeficientes reais de um filtro FIR, que são
%o mesmo que as amostras de sua resposta ao impulso.
% Bmin é uma versão de fase mínima de B, com a mesma mag.
if nargin == 1 %tolerância para proximidade ao círculo unitário:
    tol = 1e-3; %tol = eps;
end
B_roots = roots(B); %encontrar as raízes de B(z), seus zeros
B_roots_abs = abs(B_roots); %magnitude das raízes
outsideCircle = find (B_roots_abs > 1); %fora de |z|=1 ?
%não há necessidade de usar conjugado caso assumamos que B é real
%e raízes complexas aparecem em pares conjugados, mas irão
%adotá-lo aqui:
B_roots(outsideCircle)=1./conj(B_roots(outsideCircle));
B_roots_abs = abs(B_roots); %recalcular magnitudes
onCircle = find ( abs(B_roots_abs - 1) < tol); %em |z|=1 ?
%mover todas as raízes no círculo unitário para 1-tol (manter o ângulo)
B_roots(onCircle)=(1-tol)*exp(j*angle(B_roots(onCircle)));
Bmin = poly(B_roots); %compor polinômio
Bmin = sqrt(sum(B.^2)/sum(Bmin.^2)) * Bmin; %equalizar
Bmin = real(Bmin); %combater erros numéricos nos coeficientes