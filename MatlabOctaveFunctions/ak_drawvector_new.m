%AK, jan. 2016:
%não consegui fazer esta função funcionar, pois quando expando o eixo,
%os vetores anteriores são modificados incorretamente.
function [ann_handle,figx,figy,orix,oriy]=ak_drawvector(x1,y1,xo,yo)
%function [ann_handle,figx,figy,orix,oriy]=ak_drawvector(x1,y1,xo,yo)
%Desenha uma seta. Exemplos (todos são equivalentes para desenhar um
%vetor do ponto (0,0) até (2,1):
%ak_drawvector(2+j)
%ak_drawvector(2,1)
%ak_drawvector([2,1])
%ak_drawvector([2,1]')
%Exemplo de vetor do ponto (1,2) até (3,4):
%ak_drawvector(3,4,1,2) ou ak_drawvector([3,4,1,2])

if nargin == 1 %um número complexo ou um vetor
    if ~isvector(x1)
        error(['If only one input parameter is used, it must be ' ...
            'a vector or scalar']);
    end        
    switch length(x1)
        case 1
            xo=0; yo=0; % supor que a origem é (0,0) se não especificada
            x=real(x1); %supor que é um número complexo
            y=imag(x1);
        case 2
            xo=0; yo=0; % supor que a origem é (0,0) se não especificada
            x=x1(1); %supor que é um vetor com 2 elementos
            y=x1(2);
        case 4
            x=x1(1); %supor que é um vetor com 4 elementos
            y=x1(2);
            xo=x1(3);
            yo=x1(4);
        otherwise
            error('Vector length must be 1, 2 or 4')
    end
elseif nargin == 4
    %a origem é especificada
    x=x1;
    y=y1;
elseif nargin == 2
    % supor que a origem é (0,0) se não especificada
    xo=0;
    yo=0;
    x=x1;
    y=y1;
end
%eventualmente expandir o eixo para evitar erro de fora dos limites ao desenhar
currentAxis=axis; %supor que é um gráfico 2-d
xmin = min([currentAxis(1) x xo]);
xmax = max([currentAxis(2) x xo]);
ymin = min([currentAxis(3) y yo]);
ymax = max([currentAxis(4) y yo]);
axis([xmin xmax ymin ymax]);

[figx figy] = dsxy2figxy(gca, x, y);
[orix oriy] = dsxy2figxy(gca, xo, yo);
if nargout == 0 %evitar ecoar o handle da anotação
    annotation('arrow',[orix figx],[oriy figy]); 
    return
else
    ann_handle=annotation('arrow',[orix figx],[oriy figy]);
end
end
%Da documentação da MathWorks:
function varargout = dsxy2figxy(varargin)
% dsxy2figxy -- Transformar ponto ou posição do eixo para a figura
% coordenadas.
% Transforma [axx axy] ou [xypos] das coordenadas dos eixos hAx (dados) para
% coords
% em relação ao GCF para posicionar objetos de anotação que usam coordenadas da figura em
% espaço de dados. Os objetos de anotação para os quais isso pode ser usado são
%    arrow, doublearrow, textarrow
%    elipses (as coordenadas devem ser transformadas para [x, y, width, height])
% Note que objetos de anotação line, text e rectangle já estão posicionados
% em um gráfico usando coordenadas dos eixos e deve estar localizado dentro de um eixo.
% Uso: Calcula uma posição e a aplica a uma anotação, ex.:
%   [axx axy] = ginput(2);
%   [figx figy] = getaxannopos(gca, axx, axy);
%   har = annotation('textarrow',figx,figy);
%   set(har,'String',['(' num2str(axx(2)) ',' num2str(axy(2)) ')'])

%% Obter argumentos (apenas uma verificação limitada de argumentos é realizada).
% Determinar se o handle dos eixos foi especificado
if length(varargin{1})== 1 && ishandle(varargin{1}) && ...
        strcmp(get(varargin{1},'type'),'axes')
    hAx = varargin{1};
    varargin = varargin(2:end);
else
    hAx = gca;
end;
% Analisar um vetor de posição ou duas tuplas de pontos 2-D
if length(varargin)==1	% Deve ser um vetor POS de 4 elementos
    pos = varargin{1};
else
    [x,y] = deal(varargin{:});  % Duas tuplas (pontos de início e fim)
end
%% Obter limites
axun = get(hAx,'Units');
set(hAx,'Units','normalized');  % São necessárias unidades normalizadas para fazer a transformação
axpos = get(hAx,'Position');
axlim = axis(hAx);              % Obter os limites dos eixos [xlim ylim (zlim)]
axwidth = diff(axlim(1:2));
axheight = diff(axlim(3:4));
%% Transforma dados do espaço da figura para o espaço dos dados
if exist('x','var')     % Transforma a e retorna um par de pontos
    varargout{1} = (x-axlim(1))*axpos(3)/axwidth + axpos(1);
    varargout{2} = (y-axlim(3))*axpos(4)/axheight + axpos(2);
else                    % Transforma e retorna um retângulo de posição
    pos(1) = (pos(1)-axlim(1))/axwidth*axpos(3) + axpos(1);
    pos(2) = (pos(2)-axlim(3))/axheight*axpos(4) + axpos(2);
    pos(3) = pos(3)*axpos(3)/axwidth;
    pos(4) = pos(4)*axpos(4)/axheight;
    varargout{1} = pos;
end
%% Restaura as unidades dos eixos
set(hAx,'Units',axun)
end