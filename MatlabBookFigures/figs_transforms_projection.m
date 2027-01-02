% Criar figura usando entrada manual de anotações (depois aprendi como
% fazer isso "programaticamente"

%Definir vetores
x=[2,2]; %definir um vetor x
y=[5,1]; %definir um vetor y
magx=sqrt(sum(x.*x)) %magnitude de x
magy=sqrt(sum(y.*y)) %magnitude de y
innerprod=sum(x.*y)  %produto interno <x,y>=|x| |y| cos(theta)
theta = acos(innerprod / (magx*magy)) %encontrar o ângulo theta entre x e y
%obs: poderia usar acosd para ter o ângulo em graus
disp(['Angle is ' num2str(180*theta/pi) ' degrees']);
%encontrar a projeção de x sobre y (chamada p_xy) e p_yx
mag_p_xy = magx*cos(theta); %magnitude de p_xy
y_unitary=y/magy; %normalizar y por magy para obter vetor unitário
p_xy = mag_p_xy * y_unitary; %p_xy está na direção de y. 
mag_p_yx = magy*cos(theta); %magnitude de p_yx
x_unitary=x/magx; %normalizar x por magx para obter vetor unitário
p_yx = mag_p_yx * x_unitary; %p_yx está na direção de x.
%testar a ortogonalidade dos vetores de erro
error_xy = x - p_xy; %sabemos: p_xy + error_xy = x
sum(error_xy.*y) %este produto interno deve ser zero
error_yx = y - p_yx; %sabemos: p_yx + error_yx = y
sum(error_yx.*x) %este produto interno deve ser zero

%primeira figura
%criar figura usando a função ak_drawvector
%% Figura do livro [projection_using_innerprod]: A reta perpendicular para obtenção da projeção
%  $\bp_{xy}$ de um vetor $\bx$ sobre $\by$ em $\Re^2$. Note que $\theta = \cos^{-1}(\langle
%  \bx,\by\rangle/(\lVert\bx\rVert \lVert\by\rVert)$ é o ângulo entre $\bx$ e $\by$ e o
%  produto interno $\langle\bx,\by\rangle = \lVert\bp_{xy}\rVert \lVert\by\rVert =$
%  \lVert\bp_{yx}\rVert \lVert\bx\rVert$.
close all
axis([0 5 0 3.5])
%set(gca,'DataAspectRatio',[1 1 1]) %relative magnitudes along each axis
%são iguais entre si
grid

ak_drawvector(x(1),x(2));
text(x(1)-0.2,x(2),'x','FontSize',12,'FontWeight','bold')

ak_drawvector(y(1),y(2));
text(y(1)-0.1,y(2)-0.2,'y','FontSize',12,'FontWeight','bold')

[h,cx,cy]=ak_drawvector(p_xy(1),p_xy(2));
set(h,'color','blue','linewidth',2);
text(p_xy(1)-0.1,p_xy(2)-0.2,'p_{xy}','FontSize',12,'FontWeight','bold',...
    'color','blue')

line([x(1),p_xy(1)],[x(2),p_xy(2)],'LineStyle','-.','color','red',...
    'linewidth',2);

text(0.6,0.3,{'\theta'},'FontWeight','bold','FontSize',14);
set(gcf,'Position',[360 272 652 426]);
writeEPS('projection_using_innerprod');

%segunda figura, plotar vetores
%criar figura usando a função ak_drawvector
%% Figura do livro [projection_vectors]: Projeções de um vetor $\bx$ e $\by$ um sobre o outro. Note
%  os erros são ortogonais às direções das respectivas projeções.
clf
close all
axis([0 5 0 3.5])
%set(gca,'DataAspectRatio',[1 1 1]) %relative magnitudes along each axis
%são iguais entre si
grid
[h,cx,cy]=ak_drawvector(p_xy(1),p_xy(2));
set(h,'color','blue');
text(p_xy(1)-0.1,p_xy(2)-0.2,'p_{xy}','FontSize',12,'FontWeight','bold',...
    'color','blue')

ak_drawvector(x(1),x(2));
text(x(1)-0.2,x(2),'x','FontSize',12,'FontWeight','bold')

ak_drawvector(y(1),y(2));
text(y(1)-0.1,y(2)-0.2,'y','FontSize',12,'FontWeight','bold')

h2=ak_drawvector(p_yx(1),p_yx(2));
set(h2,'color','blue');
text(p_yx(1)+0.1,p_yx(2),'p_{yx}','FontSize',12,'FontWeight','bold',...
    'color','blue')

%error_xy = x - p_xy; %we know: p_xy + error_xy = x
%se quiser mudar a origem:
h3=ak_drawvector(x(1),x(2),p_xy(1),p_xy(2));
%h3=ak_drawvector(error_xy(1),error_xy(2));
text(2-0.1,1,'e_{xy}','FontSize',12,'FontWeight',...
    'bold','color','red')
set(h3,'color','red');

h4=ak_drawvector(y(1),y(2),p_yx(1),p_yx(2));
%h4=ak_drawvector(error_yx(1),error_yx(2));
set(h4,'color','red');
text(4,2,'e_{yx}','FontSize',12,'FontWeight',...
    'bold','color','red')

set(gcf,'Position',[360 272 652 426]);

writeEPS('projection_vectors');
hold off
close all