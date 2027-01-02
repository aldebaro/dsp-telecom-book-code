%obs: estou usando a versão 7 R14 do Matlab. Talvez alguns comandos não existam na 6
clear all;
myimage = imread('image.jpg');  %ler imagem do disco
%você pode usar outras imagens
%myimage = imread('c:\some_image.jpg');  %read image from disk
disp('show image dimension:');
size(myimage)
bwimage=im2bw(myimage);  %convertê-la em uma imagem em preto e branco (binária)
x=im2double(bwimage); %converter imagem binária para doubles, para gravar em arquivo
save 'image.txt' x -ascii  %salvar arquivo
imagesc(myimage); title('original image'); pause %mostrar imagem original
imagesc(bwimage); title('black & white image');