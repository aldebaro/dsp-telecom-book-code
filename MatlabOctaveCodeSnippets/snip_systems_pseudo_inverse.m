test=3; %escolha o caso abaixo
switch test
    case 1 %m>n (sobredeterminado/alto) e colunas linearmente indep.
        X=[1 2 3; -4+1j -5+1j -6+1j;1 0 0;0 1 0]; %4 x 3
    case 2 %n>m (subdeterminado/largo) e linhas linearmente independentes
        X=[1 2 3; -4+1j -5+1j -6+1j]; %2 x 3
    case 3 %nem as linhas nem as colunas de X são linearmente independentes
        %linhas X(2,:)=2*X(1,:) e colunas X(:,4)=3*X(:,1)
        X=[1 2 3 3; 2 4 6 6; -4+1j -5+1j -6+1j -12+3*1j]; %3 x 4
end
Xp_svd = pinv(X) %pseudoinversa via decomposição SVD
Xp_over = inv(X'*X)*X' %válido quando as colunas são linearmente independentes
Xp_under = X'*inv(X*X') %válido quando as linhas são linearmente independentes
rank(X'*X) %X'*X é quadrada, mas pode não ter posto completo
rank(X*X') %X*X' é quadrada, mas pode não ter posto completo
Xhermitian=X'*X*pinv(X) %igual a X' (esta propriedade é sempre válida)
Xhermitian2=pinv(X)*X*X' %igual a X' (a propriedade em si é válida)
maxError_over=max(abs(Xp_svd(:)-Xp_over(:))) %erro para sobredetermin.
maxError_under=max(abs(Xp_svd(:)-Xp_under(:))) %para subdeterminado