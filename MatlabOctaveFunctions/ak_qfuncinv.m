function y=ak_qfuncinv(x)
% function y=ak_qfuncinv(x)
%Função Q inversa usando erfcinv.
y = sqrt(2) * erfcinv(2*x);