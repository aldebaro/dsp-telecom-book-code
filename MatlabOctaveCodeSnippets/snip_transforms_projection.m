x=[2,2]; %definir um vetor x
y=[5,1]; %definir um vetor y
magx=sqrt(sum(x.*x))%magnitude de x
magy=sqrt(sum(y.*y))%magnitude de y
innerprod=sum(x.*y) %<x,y>=||x|| ||y|| cos(theta)
theta=acos(innerprod / (magx*magy)) %ângulo entre x e y
%obs: poderia usar acosd para ter o ângulo em graus
disp(['Angle is ' num2str(180*theta/pi) ' degrees']);
%verificar se é necessário inverter a direção:
invertDirection=1; if theta>pi/2 invertDirection=-1; end
%encontrar a projeção de x sobre y (chamada p_xy) e p_yx
mag_p_xy = magx*abs(cos(theta)) %magnitude de p_xy
%direções: obtidas como y normalizado por magy, x por magx
y_unitary=y/magy; %normalizar y por magy para obter vet. unitário
p_xy = mag_p_xy * y_unitary* invertDirection %p_xy
mag_p_yx = magy*abs(cos(theta)); %magnitude de p_yx
x_unitary=x/magx; %normalizar x por magx para obter vet. unitário
p_yx = mag_p_yx * x_unitary* invertDirection %p_yx
%testar a ortogonalidade dos vetores de erro:
error_xy = x - p_xy; %sabemos: p_xy + error_xy = x
sum(error_xy.*y) %este produto interno deve ser zero
error_yx = y - p_yx; %sabemos: p_yx + error_yx = y
sum(error_yx.*x) %este produto interno deve ser zero

