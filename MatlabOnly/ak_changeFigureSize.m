function ak_changeFigureSize(width_factor, height_factor)
% function ak_changeFigureSize(width_factor, height_factor)
%Altera o tamanho da figura pelos fatores width_factor e height_factor,
%e posicionar a figura no centro da tela.

%De https://www.cs.cornell.edu/courses/cs100m/2007fa/Graphics/Position.pdf
%set(gcf,'position',[a b H W])
%posiciona o canto inferior esquerdo de uma janela de figura H-por-W em (a, b).

pos=get(gcf, 'Position'); %obter a posição da figura na tela
pos(3)=floor(pos(3)*width_factor); %ajustar a largura
pos(4)=floor(pos(4)*height_factor); %ajustar a altura
set(gcf,'Position',pos);
movegui(gcf,'center')