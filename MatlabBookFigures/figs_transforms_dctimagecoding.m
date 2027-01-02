%% Figura do livro [lenna_eye]: Um zoom da região do olho da imagem Lenna.
myfigure=clf; %obter um handler para manipular a figura
%carregar 256 x 256 pixels em preto e branco de Lenna:
fullPath='lenna_bw.gif' %localização do arquivo
  [lenaImage,map]=imread(fullPath); %ler arquivo
colormap(map); %use o mapa de cores adequado
x1=128; x2=135; y1=160; y2=167; %para pegar um bloco 8x8 próximo ao olho dela
x=lenaImage(x1:x2,y1:y2); %obter a região
x=double(x); %converter x para double em vez de inteiro
%desenhar um retângulo para indicar o bloco:
lenaImage(x1,y1:y2)=1; lenaImage(x2,y1:y2)=1;
lenaImage(x1:x2,y1)=1; lenaImage(x1:x2,y2)=1;
imagesc(lenaImage) %mostrar a imagem
colormap(myfigure, map); %definir mapa de cores em escala de cinza positivo na figura e nos eixos
colormap(gca, map);
if strcmp(getenv('AK_BW_FIGURES'), '1')
    arrowColor = [0 0 0];
    arrowWidth = 1.8;
else
    arrowColor = [1 0 0];
    arrowWidth = 1;
end
annotation(myfigure,'arrow',[0.5393 0.5908],... % Create arrow
    [0.7371 0.5407],'LineWidth',arrowWidth,'Color',arrowColor);
axis equal %corrigir a proporção de aspecto
%Alguns cálculos para praticar:
X=octave_dct2(x); %calcular a DCT direta
x2=octave_idct2(X); %calcular a DCT inversa para verificar
numericError = max(x(:)-x2(:)) %algum erro numérico?
Ah=octave_dctmtx(8); %agora calcular de forma alternativa
X2 = Ah*x*transpose(Ah);
%X2 = transpose(Ah)*x*Ah; %Note: this would be wrong!
numericError2 = max(X(:)-X2(:)) %algum erro numérico?
writeEPS('lenna_eye'); %gravar figura em arquivo EPS
