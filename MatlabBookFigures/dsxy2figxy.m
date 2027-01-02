function varargout = dsxy2figxy(varargin)
% dsxy2figxy -- Transformar ponto ou posição das coordenadas do eixo para as da figura
% Transforma [axx axy] ou [xypos] das coordenadas dos eixos hAx (dados) para coordenadas
% em relação ao GCF para posicionar objetos de anotação que usam coordenadas da figura em dados
% espaço. Os objetos de anotação para os quais isso pode ser usado são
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